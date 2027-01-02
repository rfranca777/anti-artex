# ANTI-ARTEX manual: install, connect your data, understand every rule

[Start page](README.md) | [Português (Brasil)](MANUAL-PT.md) | [Catalog](CATALOG.md) | [Guide](GUIDE.md)

Version 3.5.3. Community project, not a Microsoft product, without official support.

## 1. Before you start

You need a Microsoft Sentinel workspace and the **Microsoft Sentinel Contributor** role on its resource group. The solution brings no data connector: it reads what you already collect. A missing source returns nothing from its queries; the rest keeps working.

| Connect | Rules that read it |
|---|---|
| Microsoft Defender XDR (Device tables) | 01, 02, 03, 06, 08, 10 |
| Microsoft Entra ID sign-in and audit logs | 04, 06, 07, 09, 13, 15 |
| Service principal and managed identity sign-ins | 02, 03, 15 |
| Microsoft Graph activity logs (Entra ID P1 or P2) | 09, 12, 14 |
| Office 365 activity and Entra ID Protection risk events | 09 |
| Web logs: IIS, App Service, Application Gateway | 02, 03, 06, 10 |
| Firewalls, proxies and WAFs in CEF | 03, 10 |
| Windows Security events (process creation, 4688) | 10 |
| Azure Activity, Key Vault, AKS, Azure SQL diagnostics | 02, 05, 07, 08, 09, 10 |
| AWS CloudTrail and GuardDuty, GitHub audit | 02, 04, 05 |
| Defender External Attack Surface Management (EASM) | 11 |

## 2. Install, step by step

### From this repository

1. Select **Deploy to Azure** on the [start page](README.md) and sign in.
2. Pick the subscription, the resource group of your workspace and the workspace.
3. Keep **Create the analytics rules enabled** to get the rules working right away, or clear it to keep only templates.
4. **Review + create**, then **Create**. The [start page](README.md) shows each screen.

### From the Content hub (after the solution is published there)

Installing a Content hub solution adds templates; it doesn't create active rules ([how Content hub works](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy)).

1. In Microsoft Sentinel, open **Content hub**, search **ANTI-ARTEX** and select **Install**.
2. Open **Analytics** > **Rule templates**, search **ANTI-ARTEX**, select a rule and choose **Create rule**, then **Review + create**. Repeat for the rules you want.
3. Open **Workbooks** > **Templates**, search **ANTI-ARTEX** and **Save** the ones you want.
4. Open **Hunting** > **Queries** and search **ANTI-ARTEX**. The ones with **XDR** in the name run in the Defender portal, in **Advanced hunting**, with the workspace connected to Defender.
5. Playbooks: **Automation** > **Playbook templates**. Watchlists are separate templates in the solution folder, off unless you deploy them.

### After installing, check

Run in **Logs**. It shows which of your sources sent data in the last day:

```kusto
union withsource=TableName isfuzzy=true DeviceProcessEvents, SigninLogs, AuditLogs, AADServicePrincipalSignInLogs, MicrosoftGraphActivityLogs, W3CIISLog, CommonSecurityLog, AzureActivity, AWSCloudTrail
| where TimeGenerated > ago(1d)
| summarize Rows = count(), LastRecord = max(TimeGenerated) by TableName
```

## 3. Your products: table names

### Firewalls, proxies and WAFs

Products that send **CEF** land in the standard `CommonSecurityLog` table, which rules 03 and 10, the hunting queries and the workbooks read. Nothing to configure. Palo Alto Networks and Fortinet FortiGate, for example, have Content hub solutions that write there. Check what each product fills in:

```kusto
CommonSecurityLog
| where TimeGenerated > ago(1d)
| summarize Rows = count(), SourceIP = countif(isnotempty(SourceIP)), URL = countif(isnotempty(RequestURL)) by DeviceVendor, DeviceProduct
```

A product that writes its own table instead (often ending in `_CL`) needs a small adapter: see [connect your appliances and third-party tools](DATA-SOURCES.md), with the adapters for firewalls and web servers.

### Another EDR, or no Microsoft Defender for Endpoint

Rules 01, 02, 06, 08 and 10 and about half of the hunting queries read process events. What each product sends to Sentinel changes what they can see:

| Product | Table in Sentinel | What the rules get |
|---|---|---|
| CrowdStrike Falcon Data Replicator | `CrowdStrike_Process_Events_CL` | Every process start; the host shows as the sensor id (`aid`) |
| VMware Carbon Black Cloud | `ASimProcessEventLogs` (S3 connector) or `CarbonBlackEvents_CL` (classic) | Every process event |
| SentinelOne | `SentinelOne_CL` (classic connector) | Only the process creations SentinelOne alerted on |
| Trend Vision One | `TrendAI_XDR_OAT_V2_CL` or `TrendMicro_XDR_OAT_CL` (classic) | Only the events Vision One flagged (observed attack techniques) |

Newer SentinelOne connectors write their own alert and activity tables, which don't feed these rules; use the workbook for them.

**Workbooks:** no query to edit. In the main workbook, **Connected environments** > **Customize third-party EDR**: choose your product.

**Rules:** save this function once, then point the rules to it. It adds CrowdStrike, Trend Vision One and, through Microsoft's built-in process parser [`_Im_ProcessCreate`](https://learn.microsoft.com/en-us/azure/sentinel/normalization-schema-process-event), SentinelOne, Carbon Black and any product already in the ASIM process tables.

1. In **Logs**, paste the query, select **Save** > **Save as function** and name it `ProcessEventsAll`.

<!-- adapter: ProcessEventsAll -->

```kusto
// Microsoft Defender process events plus other EDRs, with the DeviceProcessEvents column names.
let FileOf = (p:string) { tostring(split(replace_string(p, "\\", "/"), "/")[-1]) };
union isfuzzy=true
(datatable(TimeGenerated:datetime, DeviceId:string, DeviceName:string, AccountName:string, FileName:string, FolderPath:string, ProcessCommandLine:string, InitiatingProcessFileName:string, InitiatingProcessCommandLine:string, ParentPath:string)[]),
DeviceProcessEvents,
(CrowdStrike_Process_Events_CL
    | where column_ifexists("event_simpleName", "") in ("ProcessRollup2", "SyntheticProcessRollup2")
    | extend Aid = tostring(column_ifexists("aid", ""))
    | project TimeGenerated, DeviceId = Aid, DeviceName = coalesce(tostring(column_ifexists("ComputerName", "")), Aid), AccountName = tostring(column_ifexists("UserName", "")), FolderPath = tostring(column_ifexists("ImageFileName", "")), ProcessCommandLine = tostring(column_ifexists("CommandLine", "")), ParentPath = tostring(column_ifexists("ParentBaseFileName", "")), InitiatingProcessCommandLine = tostring(column_ifexists("ParentCommandLine", ""))),
(TrendAI_XDR_OAT_V2_CL
    // Process creations only: there the triggering process is the one that created the object (Defender's initiating process).
    | where isnotempty(column_ifexists("detail_objectCmd_s", "")) and column_ifexists("detail_eventSubId_s", "") in~ ("2", "TELEMETRY_PROCESS_CREATE")
    | extend Host = tostring(column_ifexists("detail_endpointHostName_s", ""))
    | project TimeGenerated, DeviceId = coalesce(tostring(column_ifexists("detail_endpointGuid_g", "")), Host), DeviceName = Host, AccountName = coalesce(tostring(column_ifexists("detail_objectUser_s", "")), tostring(column_ifexists("detail_processUser_s", ""))), FolderPath = tostring(column_ifexists("detail_objectName_s", "")), ProcessCommandLine = tostring(column_ifexists("detail_objectCmd_s", "")), ParentPath = tostring(column_ifexists("detail_processName_s", "")), InitiatingProcessCommandLine = tostring(column_ifexists("detail_processCmd_s", ""))),
(_Im_ProcessCreate(starttime=ago(1d))
    | where EventVendor !~ "Microsoft"
    | project TimeGenerated, DeviceId = coalesce(tostring(column_ifexists("DvcId", "")), tostring(DvcHostname)), DeviceName = tostring(DvcHostname), AccountName = tostring(ActorUsername), FolderPath = tostring(TargetProcessName), ProcessCommandLine = tostring(TargetProcessCommandLine), ParentPath = tostring(ActingProcessName), InitiatingProcessCommandLine = tostring(column_ifexists("ActingProcessCommandLine", "")))
| extend FileName = iff(isnotempty(FileName), FileName, FileOf(FolderPath)), InitiatingProcessFileName = iff(isnotempty(InitiatingProcessFileName), InitiatingProcessFileName, FileOf(ParentPath)), AccountName = FileOf(AccountName)
| project-away ParentPath
```

2. Open rule template 01, 02, 06, 08 or 10, select **Create rule** and give it a new name, for example `ANTI-ARTEX custom: tool bursts`. If **Create rule** is unavailable because a data source isn't connected, select **Create** > **Scheduled query rule** and copy the query and settings from the [rule file](Solutions/ANTI-ARTEX/Analytic%20Rules).
3. In **Set rule logic**, replace each `(DeviceProcessEvents` with `(ProcessEventsAll`. Keep the parenthesis.
4. Run the query once, create the rule and disable the original one, so an event doesn't alert twice. When you deploy the solution again, clear **Create the analytics rules enabled**, or the originals turn on again.

With third-party data, rule 01 reports P2 (leads): it can't prove that both actions came from the same IIS worker process. Network and file events from third-party EDRs are not mapped; firewall CEF covers part of the network. No EDR at all? Rule 10 already reads Windows Security events 4688 (turn on command line auditing).

The function was tested with sample rows on a demo workspace and in a lab workspace, where it returned every Microsoft Defender process row and a rule created with it ran; it has not been tested with a live vendor connector. Check your columns with `YourTable | getschema` and run the rule query once before you rely on it. A warning about tables your workspace doesn't have is expected: those parts are skipped.

### Other names

AWS tables, web server, SQL audit, GitHub tables, egress IPs and watchlist names can be changed in the main workbook under **Connected environments**. Rules use the standard names.

## 4. The 15 rules

Severity is per alert: a P1 finding arrives as High and a P2 lead as Medium, except where noted. Every rule, its query and data are in the [catalog](CATALOG.md).

### 01. NemesIIS, the Autohunt worm and IIS module persistence

- **Fires when:** the IIS worker (`w3wp.exe`) compiled (`vbc.exe`) or loaded an ASP.NET compiled `App_Web` DLL and also started a shell or download tool (P1 when the same worker did it, in that order); the Autohunt worm shows its marker, or two or more of its signs (Defender exclusions, new scheduled tasks, one process reaching 25 or more targets on one port); or an IIS module is installed or `applicationHost.config` changes (P1 when both).
- **Data and schedule:** Defender XDR device tables; hourly, last 6 hours.
- **First step:** isolate the server, patch .NET and IIS, rotate the machineKey, look for web shells.
- **Extend:** exclude your deployment accounts; add your application pools' usual child processes.

### 02. Agent cadence, tool bursts and bulk secret reads

- **Fires when:** one web IP requests 20 or more paths with 10 or more errors and 3 or more successes, or makes 3 or more requests with at least one carrying a public ARTEX marker; 3 or more offensive tools (or an agent framework name) run on one host within 15 minutes; a service principal signs in to 3 or more resources with 3 or more failures and at least one success; or one identity makes 15 or more secret reads, or sends 15 or more SSM commands (P1 with 40 or more plus the marker from the same IP).
- **Data and schedule:** web logs, DeviceProcessEvents, service principal sign-ins, Key Vault diagnostics, CloudTrail; hourly, last 3 hours.
- **First step:** confirm with your red team; if not approved, isolate the host or block the IP and rotate the secrets that were read.
- **Extend:** add your tools to the list; exclude your scanners.

### 03. Metadata service probe and managed identity from a new IP

- **Fires when:** web or server logs show requests to the cloud metadata address (P2 attempt); or a managed identity signs in from an IP not seen for it in 14 days (P1 when that IP first probed the metadata service of the app with the same name).
- **Data and schedule:** web logs, CEF, DeviceNetworkEvents, managed identity sign-ins; hourly.
- **First step:** revoke the identity's roles, fix the SSRF, rotate what it could read.
- **Known noise:** a new managed identity has no history yet, so its first sign-ins can alert. If you created it on purpose, close the alert.
- **Extend:** add the metadata addresses of other clouds you use.

### 04. GitHub tampering, federated credentials and AWS web identity

- **Fires when:** one GitHub actor changes controls (branch protection, workflows, members, secrets, runners) and deletes or cancels runs, deletes a branch or closes a pull request within about 3.5 hours (or makes 3 or more control changes); a federated credential or app secret changes in Entra ID; or AWS `AssumeRoleWithWebIdentity` comes from a new IP.
- **Data and schedule:** GitHub audit tables, AuditLogs, CloudTrail; hourly.
- **First step:** confirm the change, revoke tokens, restore protections.
- **Extend:** list your automation accounts to cut noise.

### 05. Azure and AWS control-plane persistence and log tampering

- **Fires when:** role assignments, `listKeys`, RunCommand, publish profile or Key Vault access policy changes succeed (P2; P1 when the actor got a role and used it on that scope within 60 minutes); diagnostic settings or log workspaces are deleted (P1); a privileged pod is created in AKS (P1; a refused attempt is P2); or AWS shows SSM commands or IAM persistence (P2, P1 when both), CloudTrail stopped or deleted (P1) or a GuardDuty finding of severity 7 or higher (P1).
- **Data and schedule:** AzureActivity, AKS audit, CloudTrail, GuardDuty; hourly, last 3 hours.
- **First step:** check the change ticket; if there is none, revoke the actor's credential and restore logging.
- **Extend:** allow-list your infrastructure pipelines.

### 06. Decoy touch

- **Fires when:** anything signs in as, changes, requests or types a decoy you list in the `ARTEX_Decoys` watchlist. A decoy path seen only in a command line is P2. Without the watchlist it never alerts.
- **Data and schedule:** sign-in, audit and web logs, DeviceProcessEvents; every 15 minutes.
- **First step:** treat it as hostile: no legitimate user touches a decoy.
- **Extend:** add fake admin accounts, fake API paths and fake secret file names, the kind of bait an automated attacker tries.

### 07. Use after containment, credential plus role, Device Code

- **Fires when:** a user acts more than 2 minutes after sessions were revoked, the password reset or the account disabled; the same actor adds a credential and a role or permission within 60 minutes, in any order (P1 when both on the same object, credential first); or a Device Code sign-in succeeds (P1 when Entra ID Protection marks risk).
- **Data and schedule:** AuditLogs, SigninLogs, AzureActivity, Key Vault diagnostics; every 15 minutes.
- **First step:** revoke sessions again, review tokens and the new credential.
- **Extend:** block Device Code with Conditional Access where nobody needs it.

### 08. In-memory execution on Linux and SQL Server shell

- **Fires when:** a Linux process runs from memory (`memfd`), or shows two or more signs: running from `/tmp` or `/dev/shm`, new systemd or cron persistence, a public outbound connection from those folders (P1 with two or more); SQL Server starts a shell or admin tool (P1); or SQL audit shows a successful `xp_cmdshell`, `sp_configure` or linked server statement (P1 with an outbound connection from SQL Server).
- **Data and schedule:** device tables, SQL audit; every 15 minutes.
- **First step:** isolate the host, collect the process and persistence, disable `xp_cmdshell`.
- **Extend:** send SQL audit for every server that faces the web.

### 09. User token theft and replay

- **Fires when:** one token is used from 2 or more networks with a different device, a browser to script change, or another network operator or country; a session moves to a new device or from a managed to an unmanaged one (a new operating system alone is P2); or Entra ID reports an anomalous token.
- **Data and schedule:** interactive and non-interactive sign-ins, Graph activity, Office activity, Identity Protection events; every 15 minutes, last day.
- **First step:** revoke sessions, force sign-in again, check what the token did.
- **Extend:** list your VPN and proxy addresses in the `EgressIPs` watchlist.

### 10. Super rule: machine cadence, AI models and attack path

- **Fires when:** one host or web source shows machine timing (P2); within 15 minutes a host runs attack-framework artifacts, scan settings built to avoid notice, 4 or more offensive tools, AI agent command lines with tools, or repeated pauses between tool commands; a host calls AI model providers while running tools (2 providers and 2 tools, or 10 calls in 30 minutes and 3 tools); a host calls 3 providers 15 or more times in 30 minutes, with or without tools; or the same entity goes through 3 or more stages (recon, probing, credentials, execution, cloud impact) within about an hour (P1 when a host does them in order).
- **Data and schedule:** process events, web logs, CEF, DeviceNetworkEvents, AzureActivity; every 15 minutes, last 2 hours.
- **First step:** contain the host, revoke its tokens and keys.
- **Extend:** add your proxy addresses to `EgressIPs`.

### 11. New external exposure (Defender EASM)

- **Fires when:** compared with the previous export, an internet-facing asset shows a new High finding, a newly open administration or database port or a component with a CVE on the CISA exploited list (P1, High). The others are Medium.
- **Data and schedule:** Defender EASM data connection; hourly.
- **First step:** close the port or patch; if it must stay up, restrict who reaches it.
- **Extend:** add your own risky ports to the list.

### 12. Burst of denied Microsoft Graph requests

- **Fires when:** one identity gets 100 or more 401 or 403 answers in 15 minutes (Medium with 5 or more endpoints, Low otherwise).
- **Data and schedule:** Microsoft Graph activity logs; hourly.
- **First step:** ask the application owner; if nobody knows, revoke its secrets.
- **Extend:** raise the threshold for known noisy integrations.

### 13. New secret or certificate on an application

- **Fires when:** a credential is added to an application or service principal. One alert per key, with the ids the revoke playbook needs. Severity Medium.
- **Data and schedule:** AuditLogs; hourly.
- **First step:** if nobody expected it, run the revoke playbook from the incident ([how](GRAPH-API.md#how-to-revoke)).
- **Known noise:** creating a managed identity (VM, Logic App, Function) can raise this alert, because Azure records its certificate ("Added by Managed Service Identity (Add service principal)"). Confirm that the object is a [managed identity](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/how-to-view-managed-identity-service-principal) you expected, then close it.
- **Extend:** put your rotation pipeline in `ExpectedInitiators`. If you also run Microsoft's "NRT New access credential added", expect two alerts.

### 14. Sensitive Graph data read far above normal

- **Fires when:** an application acting without a user reads mail, files, sites, chats or directory objects 500 or more times in an hour and at least 3 times its highest hour of the previous 12 days, after reading on at least 7 of those days. Severity Medium.
- **Data and schedule:** Graph activity logs; hourly, 14 day baseline.
- **First step:** ask the owner; if unexplained, revoke and reduce its permissions.
- **Extend:** adjust `MinReads` and `Factor` to your applications.

### 15. New credential used from a new network

- **Fires when:** a credential added in the last 7 days signs in from a network that the service principal's earlier sign-ins (14 days) had not used (High when the country is new too, otherwise Medium). A service principal without earlier sign-ins doesn't alert.
- **Data and schedule:** AuditLogs and service principal sign-ins; hourly, 14 days.
- **First step:** revoke the secret with the playbook and review what the application did.
- **Extend:** enable it together with rule 13.

## 5. Day to day

- **Noise:** [how to avoid noise](GUIDE.md#how-to-avoid-noise) and [known limits](GUIDE.md#known-limits).
- **Watchlists:** [what each list does](GUIDE.md#watchlists).
- **Update or remove:** [steps](GUIDE.md#update-and-remove).
- **Test first** in a lab or pilot workspace: the content has not been validated against real attacks in production.
