# Monitor Microsoft Graph API abuse and revoke application secrets

[Português (Brasil)](API-GRAPH.md) | [Start page](README.md)

Four analytics rules, one hunting query and one playbook of the ANTI-ARTEX solution 3.5.3 (community project, not a Microsoft product).

## What it monitors

| Content | Raises an alert or shows | Data |
| --- | --- | --- |
| Rule [Burst of denied requests](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_12_graph_denied_burst.yaml) | One identity gets 100 or more 401/403 answers within any 15 minutes (Medium with 5 or more endpoints, else Low). | [MicrosoftGraphActivityLogs](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview) |
| Rule [New secret or certificate](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_13_graph_new_app_credential.yaml) | Two different alerts. **Readable change:** one alert per new credential, with its object ID, type and key ID; the playbook can revoke a secret from it. **Change it cannot read:** an alert without a key ID; check it in AuditLogs, the playbook does not act on it. | [AuditLogs](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/auditlogs) |
| Rule [New credential used from a new network](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_15_graph_new_credential_new_network.yaml) | A secret or certificate added in the last 7 days signs in successfully from a network (/24 IPv4, /48 IPv6) the service principal did not use before the credential existed. High when the country is new too, else Medium; once per key. The playbook can revoke a secret from it. | AuditLogs and [AADServicePrincipalSignInLogs](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/aadserviceprincipalsigninlogs) |
| Rule [Unusual reading of sensitive data](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_14_graph_sensitive_read_volume.yaml) | An application reads mail, files, chats or directory objects at least 500 times in an hour and 3 times its own highest hour of the previous 12 days. | MicrosoftGraphActivityLogs |
| Hunting query [Graph use by application](Solutions/ANTI-ARTEX/Hunting%20Queries/AntiARTEX_hunt_19_graph_app_usage.yaml) | Volume, errors, sensitive endpoints and IP addresses per application, last 7 days. | MicrosoftGraphActivityLogs |
| Playbook [Revoke application secret](Solutions/ANTI-ARTEX/Playbooks/ANTI-ARTEX-RevokeAppSecret/readme.md) | Run by an analyst on an incident; removes the secrets named in it. | Microsoft Graph |

Microsoft already publishes [NRT New access credential added](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Entra%20ID/Analytic%20Rules/NRT_NewAppOrServicePrincipalCredential.yaml) and [First access credential added](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Entra%20ID/Analytic%20Rules/FirstAppOrServicePrincipalCredential.yaml). Both are about who added the credential. The rule here gives one alert per readable key with what the playbook needs to revoke it. To avoid two alerts for one change, enable one of them or accept the overlap.

## Prerequisites and cost

- Microsoft Sentinel and the Entra [diagnostic setting](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-integrate-activity-logs-with-azure-monitor-logs) sending **AuditLogs**, **ServicePrincipalSignInLogs** and **MicrosoftGraphActivityLogs** to the workspace. Sign-in logs and Graph activity logs need [Microsoft Entra ID P1 or P2](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview#prerequisites).
- Graph activity logs can be large and are billed by volume. Microsoft [estimates](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview#cost-planning-estimates) about 15 GiB per month in Azure Monitor Logs for 1,000 users and 1,200 GiB for 100,000. Check your [Sentinel pricing](https://learn.microsoft.com/en-us/azure/sentinel/billing) first; the rules need the table in the Analytics plan.
- The playbook is a Consumption [Logic App](https://azure.microsoft.com/pricing/details/logic-apps/), billed per action.

## How to revoke

1. Create a playbook from the template **ANTI-ARTEX: Revoke application secret** (Automation > Playbook templates). It is created disabled and has no permission.
2. Give its managed identity **Microsoft Sentinel Responder** on the workspace resource group, to comment on incidents.
3. Grant the identity one Microsoft Graph application permission. A [Privileged Role Administrator](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent) is needed:
   - **Least privilege:** [Application.ReadWrite.OwnedBy](https://learn.microsoft.com/en-us/graph/permissions-reference#applicationreadwriteownedby), and add the identity as [owner](https://learn.microsoft.com/en-us/graph/api/application-post-owners) of each application or [service principal](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-post-owners) it may act on. It cannot touch the others.
   - **Every application:** Application.ReadWrite.All. This is powerful: whoever controls the Logic App can also add credentials to any application.

```powershell
Connect-MgGraph -Scopes 'Application.ReadWrite.All', 'AppRoleAssignment.ReadWrite.All'
$identity = '<principal ID of the Logic App>'
$graph = Get-MgServicePrincipal -Filter "appId eq '00000003-0000-0000-c000-000000000000'"
$role = $graph.AppRoles | Where-Object Value -eq 'Application.ReadWrite.OwnedBy'
New-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $identity -PrincipalId $identity -ResourceId $graph.Id -AppRoleId $role.Id
New-MgApplicationOwnerByRef -ApplicationId '<object ID of the application>' -BodyParameter @{ '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$identity" }
New-MgServicePrincipalOwnerByRef -ServicePrincipalId '<object ID of the service principal>' -BodyParameter @{ '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$identity" }
```

A secret can sit on the application (app registration) or on the service principal (enterprise application): add the identity as owner of the one the alert names.

4. Set up the three sets of roles ([Microsoft Sentinel playbook permissions](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks)), then enable the Logic App:

| Who | Roles |
| --- | --- |
| Analyst who runs the playbook | Microsoft Sentinel Responder and Microsoft Sentinel Playbook Operator |
| Microsoft Sentinel service account | Microsoft Sentinel Automation Contributor on the playbook resource group (Settings > Playbook permissions) |
| Managed identity of the Logic App | Microsoft Sentinel Responder, and the Graph permission of step 3 |

5. Open the incident of the new credential rule, or of the new network rule, and choose **Run playbook**. It acts only on incidents of its workspace and on alerts of those two rules (parameter `CredentialRuleIds`: add the ID of a rule you created yourself from a template). It reads the object, and calls [application removePassword](https://learn.microsoft.com/en-us/graph/api/application-removepassword) or [servicePrincipal removePassword](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-removepassword) only if the key ID of the alert is one of its secrets. Each alert gets a line in the incident comment; an incident of another workspace only fails the run, without a comment. If Microsoft Graph refuses a removal because of concurrent changes (HTTP 409), the playbook waits and tries again. The run ends as Failed when a client secret may still be active: the removal failed, the object could not be read (except HTTP 404, when it no longer exists), or the alert details could not be read or do not identify the secret. Certificates and keys are only reported.

Your run of the playbook is the approval: there is no automation rule. One run handles every alert of those two rules in the incident, so check first, for each of them, that the secret is not one that a legitimate rotation just created.

## Limits

- Tokens already issued keep working: an app-only access token is valid for [60 to 90 minutes](https://learn.microsoft.com/en-us/security/saf/scenarios/minimize-damage/ai-enabled-attacks-secure-app-identities) by default. To stop the application sooner or longer, also review its permissions and sign-ins.
- Certificates and federated credentials are not removed. The playbook reports certificates; remove them in the app registration.
- The application is never deleted or disabled.
- The new network rule needs successful sign-ins of the service principal from before the credential existed, within its 14 day lookback: without them only the new credential rule alerts. An attacker who signs in from a network the application already used is not seen.
- The reading rule needs 7 days of history per application, evaluates only applications acting with their own identity and misses slow theft below the thresholds.
- Tested with synthetic data on the public Log Analytics demo workspace and offline; the queries also ran in a lab workspace. In a lab tenant (31 Dec 2026) the new credential rule alerted on a secret added to a test application, and the playbook, run from the incident with `Application.ReadWrite.OwnedBy`, removed only that secret, kept the application, skipped the alerts of other rules and commented the incident; a second run removed nothing and only commented. A second lab test covered several secrets of one application and one of a service principal. With the earlier version, Graph refused one removal with HTTP 409 and that secret stayed, while the secrets with no alert were kept. With the retry, every secret named in the alerts was removed. A run in which a secret cannot be removed or read was not tested in a tenant. The other rules of this page had no scenario simulated, and the PowerShell above was not run in a tenant.
