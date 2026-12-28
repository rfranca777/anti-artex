#requires -Version 5.1
<#
.SYNOPSIS
  Turns on the daily Defender EASM export (asset data and attack surface insights) to a Microsoft Sentinel workspace.
.DESCRIPTION
  1. Registers the Microsoft.Insights resource provider on the workspace subscription, if needed.
  2. Grants the "EASM API" application the roles the Log Analytics data connection needs on the workspace resource group:
     Reader, Monitoring Contributor, Log Analytics Contributor and Monitoring Metrics Publisher.
  3. Creates or updates two EASM data connections (assets and attack surface insights) with the chosen frequency. Its own
     connections carry the workspace ID in the name, and a connection to another workspace is never replaced. An inactive
     connection is sent again and reported as a failure if it stays inactive.
  4. With -DiscoveryEveryHours, sets how often every discovery group runs. EASM may reject intervals it does not offer.
  Safe to run again: existing connections are updated, not duplicated. Use -WhatIf to see the changes first.

  Needs the Az.Accounts and Az.Resources modules and a sign-in with Connect-AzAccount (the built-in identity of Azure
  Cloud Shell cannot get an EASM token), permission to assign roles on the workspace resource group (Owner or User Access
  Administrator) and Contributor on the EASM resource. Both resources must be in the same tenant.
  Sources: https://learn.microsoft.com/azure/external-attack-surface-management/data-connections and
  https://github.com/Azure/azure-rest-api-specs/tree/main/specification/riskiq/data-plane/Easm
.EXAMPLE
  ./Set-EasmDailyExport.ps1 -EasmResourceGroupName rg-easm -EasmName contoso-easm -WorkspaceResourceGroupName rg-sentinel -WorkspaceName law-sentinel -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$EasmResourceGroupName,
    [Parameter(Mandatory)][string]$EasmName,
    [Parameter(Mandatory)][string]$WorkspaceResourceGroupName,
    [Parameter(Mandatory)][string]$WorkspaceName,
    [string]$EasmSubscriptionId,
    [string]$WorkspaceSubscriptionId,
    [ValidateSet('daily', 'weekly')][string]$Frequency = 'daily',
    [ValidateRange(12, 720)][int]$DiscoveryEveryHours,
    [ValidateRange(0, 600)][int]$RetrySeconds = 60
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$apiVersion = '2024-10-01-preview'
$roles = @('Reader', 'Monitoring Contributor', 'Log Analytics Contributor', 'Monitoring Metrics Publisher')

foreach ($command in 'Get-AzContext', 'Get-AzAccessToken', 'Get-AzResource', 'New-AzRoleAssignment') {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) { throw 'Install the Az modules first: Install-Module Az.Accounts, Az.Resources -Scope CurrentUser' }
}
$context = Get-AzContext
if (-not $context) { throw 'Sign in first with Connect-AzAccount.' }
if (-not $EasmSubscriptionId) { $EasmSubscriptionId = [string]$context.Subscription.Id }
if (-not $WorkspaceSubscriptionId) { $WorkspaceSubscriptionId = [string]$context.Subscription.Id }

$easmId = "/subscriptions/$EasmSubscriptionId/resourceGroups/$EasmResourceGroupName/providers/Microsoft.Easm/workspaces/$EasmName"
$endpoint = [string](Get-AzResource -ResourceId $easmId -ApiVersion '2023-04-01-preview').Properties.dataPlaneEndpoint
if (-not $endpoint) { throw "No data plane endpoint on $EasmName." }
$workspaceRid = "/subscriptions/$WorkspaceSubscriptionId/resourceGroups/$WorkspaceResourceGroupName/providers/Microsoft.OperationalInsights/workspaces/$WorkspaceName"
$workspaceId = [string](Get-AzResource -ResourceId $workspaceRid -ApiVersion '2023-09-01').Properties.customerId
if (-not $workspaceId) { throw "No workspace ID on $WorkspaceName." }
$scope = "/subscriptions/$WorkspaceSubscriptionId/resourceGroups/$WorkspaceResourceGroupName"

# The token comes first, so a sign-in that cannot reach EASM changes nothing.
try { $access = Get-AzAccessToken -ResourceUrl 'https://easm.defender.microsoft.com' }
catch { throw "No EASM token for this sign-in. Azure Cloud Shell's built-in identity cannot get one: run the script from PowerShell after Connect-AzAccount. $($_.Exception.Message)" }
$token = if ($access.Token -is [securestring]) { (New-Object System.Net.NetworkCredential('', $access.Token)).Password } else { [string]$access.Token }

$hostUrl = if ($endpoint -match '^https?://') { $endpoint.TrimEnd('/') } else { 'https://' + $endpoint.TrimEnd('/') }
$base = "$hostUrl/subscriptions/$EasmSubscriptionId/resourceGroups/$([Uri]::EscapeDataString($EasmResourceGroupName))/workspaces/$([Uri]::EscapeDataString($EasmName))"

function Get-Value($Object, [string]$Name) {
    if ($null -ne $Object -and $Object.PSObject.Properties[$Name]) { return $Object.PSObject.Properties[$Name].Value }
    return $null
}
function Invoke-Easm([string]$Method, [string]$Uri, $Body) {
    $request = @{ Method = $Method; Uri = $Uri; Headers = @{ Authorization = "Bearer $token" } }
    if ($null -ne $Body) { $request.Body = ($Body | ConvertTo-Json -Depth 10 -Compress); $request.ContentType = 'application/json' }
    return Invoke-RestMethod @request
}
function Get-EasmList([string]$Path) {
    $next = "$base$Path`?api-version=$apiVersion"
    while ($next) {
        $page = Invoke-Easm 'GET' $next $null
        foreach ($item in @(Get-Value $page 'value')) { if ($null -ne $item) { $item } }
        $next = Get-Value $page 'nextLink'
    }
}
function Get-WorkspaceConnection {
    Get-EasmList '/dataConnections' | Where-Object { (Get-Value $_ 'kind') -eq 'logAnalytics' -and (Get-Value (Get-Value $_ 'properties') 'workspaceId') -eq $workspaceId }
}

# Plan before any change: reuse this workspace's connection for each content, or a name of its own for this workspace,
# so an export to another workspace is never replaced.
$all = @(Get-EasmList '/dataConnections')
$suffix = $workspaceId -replace '[^0-9a-zA-Z]', ''
$suffix = $suffix.Substring(0, [Math]::Min(8, $suffix.Length)).ToLowerInvariant()
$plan = @(foreach ($content in 'assets', 'attackSurfaceInsights') {
    $match = Get-WorkspaceConnection | Where-Object { (Get-Value $_ 'content') -eq $content } | Select-Object -First 1
    $name = if ($match) { [string]$match.name } else { "anti-artex-$($content.ToLowerInvariant())-$suffix" }
    if (-not $match -and @($all | Where-Object { (Get-Value $_ 'name') -eq $name }).Count) {
        throw "The data connection '$name' already sends other data or goes to another workspace. Rename or remove it in Defender EASM; nothing was changed."
    }
    [pscustomobject]@{ Content = $content; Match = $match; Name = $name }
})

$provider = "/subscriptions/$WorkspaceSubscriptionId/providers/Microsoft.Insights"
$state = ((Invoke-AzRestMethod -Method GET -Path "$provider`?api-version=2021-04-01").Content | ConvertFrom-Json).registrationState
if ($state -ne 'Registered' -and $PSCmdlet.ShouldProcess('Microsoft.Insights resource provider', 'register')) {
    $null = Invoke-AzRestMethod -Method POST -Path "$provider/register?api-version=2021-04-01"
}

$principal = @(Get-AzADServicePrincipal -DisplayName 'EASM API')
if ($principal.Count -ne 1) { throw 'The "EASM API" application was not found in this tenant. Create the Defender EASM resource first.' }
$assigned = @(Get-AzRoleAssignment -ObjectId $principal[0].Id -Scope $scope | ForEach-Object { $_.RoleDefinitionName })
foreach ($role in $roles) {
    if ($assigned -contains $role) { Write-Host "Role already assigned: $role"; continue }
    if ($PSCmdlet.ShouldProcess($scope, "assign '$role' to EASM API")) {
        $null = New-AzRoleAssignment -ObjectId $principal[0].Id -RoleDefinitionName $role -Scope $scope
    }
}

foreach ($item in $plan) {
    $content = $item.Content
    $name = $item.Name
    $active = Get-Value $item.Match 'active'
    if ($item.Match -and (Get-Value $item.Match 'frequency') -eq $Frequency -and $active -ne $false) { Write-Host "Already exporting ${content}: $Frequency ($name)"; continue }
    if ($active -eq $false) { Write-Warning "The connection $name is inactive: $(Get-Value $item.Match 'inactiveMessage')" }
    if (-not $PSCmdlet.ShouldProcess("EASM data connection $name", "export $content $Frequency to workspace $WorkspaceName")) { continue }
    $body = [ordered]@{ kind = 'logAnalytics'; name = $name; content = $content; frequency = $Frequency; properties = @{ workspaceId = $workspaceId } }
    for ($attempt = 1; ; $attempt++) {
        try {
            $null = Invoke-Easm 'PUT' "$base/dataConnections/$([Uri]::EscapeDataString($name))?api-version=$apiVersion" $body
            break
        } catch {
            if ($attempt -ge 5) { throw }
            Write-Warning "Attempt $attempt failed (new role assignments take a few minutes): $($_.Exception.Message)"
            Start-Sleep -Seconds $RetrySeconds
        }
    }
    Write-Host "Export on: $content $Frequency ($name)"
}

if ($DiscoveryEveryHours) {
    $interval = [long]$DiscoveryEveryHours * 3600000
    foreach ($group in @(Get-EasmList '/discoGroups')) {
        if ((Get-Value $group 'frequencyMilliseconds') -eq $interval) { continue }
        if (-not $PSCmdlet.ShouldProcess("discovery group $($group.name)", "run every $DiscoveryEveryHours hours")) { continue }
        # A PUT replaces the group, so every current setting goes back unchanged except the interval.
        $body = [ordered]@{ name = $group.name; frequencyMilliseconds = $interval }
        foreach ($field in 'description', 'tier', 'seeds', 'names', 'excludes', 'templateId') {
            $property = $group.PSObject.Properties[$field]
            if ($property -and $null -ne $property.Value) { $body[$field] = $property.Value }
        }
        $null = Invoke-Easm 'PUT' "$base/discoGroups/$([Uri]::EscapeDataString($group.name))?api-version=$apiVersion" $body
        Write-Host "Discovery every $DiscoveryEveryHours hours: $($group.name)"
    }
}

if (-not $WhatIfPreference) {
    $mine = @(Get-WorkspaceConnection)
    $mine | ForEach-Object { [pscustomobject]@{ Name = $_.name; Content = (Get-Value $_ 'content'); Frequency = (Get-Value $_ 'frequency'); Active = (Get-Value $_ 'active'); Message = (Get-Value $_ 'inactiveMessage') } }
    $inactive = @($mine | Where-Object { (Get-Value $_ 'active') -eq $false })
    if ($inactive.Count) {
        foreach ($connection in $inactive) { Write-Warning "Not exporting: $($connection.name). $(Get-Value $connection 'inactiveMessage')" }
        Write-Warning 'Check the roles above, wait a few minutes and run the script again.'
        exit 1
    }
    Write-Host 'The first data takes about 30 minutes. Then check it in Logs:'
    Write-Host 'union withsource=Table isfuzzy=true EasmRisk_CL, EasmAssetWebComponent_CL, EasmHostAsset_CL, EasmIpAddressAsset_CL | summarize Rows=count(), Last=max(TimeGenerated) by Table'
}
