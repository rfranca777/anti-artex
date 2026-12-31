# Connect your appliances and third-party tools

[Start page](README.md) | [Português (Brasil)](FONTES-DE-DADOS.md) | [Guide](GUIDE.md) | [Catalog](CATALOG.md)

The rules, hunting queries and workbooks read standard Microsoft Sentinel tables. A product that isn't there yet (a firewall, a web server, an EDR or an appliance with its own format) comes in through one of the paths below. Start at the top: the first path that fits your product needs the least work.

## Which path

| Your product | Path | Changes to the content |
|---|---|---|
| Sends CEF or syslog (most firewalls, proxies, WAFs, VPNs and appliances) | [A. CEF or syslog](#a-cef-or-syslog) | None |
| Has an API or a log file, but no CEF | [B. Write into a standard table](#b-write-into-a-standard-table) | None |
| Already writes its own table (often ending in `_CL`), for example through a vendor solution from Content hub | [C. Map it in the workbook](#c-map-it-in-the-workbook) and [D. Adapt a rule or a hunt](#d-adapt-a-rule-or-a-hunt) | Workbook: settings only. Rules and hunts: a one-line change |

## What the content already reads

| Source | Tables | Used by |
|---|---|---|
| Firewalls, proxies and WAFs in CEF | `CommonSecurityLog` | Rules 03 and 10, hunting queries, workbooks |
| Linux servers and appliances in syslog | `Syslog` | Hunting query H02-04 |
| Web servers (IIS) | `W3CIISLog` | Rules 02, 03, 06 and 10, hunting queries, workbooks |
| Endpoints and identities (Microsoft Defender XDR) | `Device...`, `Identity...`, `Alert...` | Rules, hunting queries, workbooks |
| Microsoft Entra ID | `SigninLogs`, `AuditLogs`, `AAD...SignInLogs` | Rules, hunting queries, workbooks |
| Azure | `AzureActivity`, Key Vault, Storage, Application Gateway, AKS, SQL audit | Rules, hunting queries, workbooks |
| AWS | `AWSCloudTrail`, `AWSGuardDuty` | Rules, hunting queries, workbooks |
| GitHub and Azure DevOps | GitHub audit tables (legacy, V2, V3), `AzureDevOpsAuditing` | Rules, hunting queries, workbooks |
| Third-party EDR | your table | Workbooks and hunting query 09; rules 01, 02, 06, 08 and 10 with the [ProcessEventsAll function](MANUAL.md#another-edr-or-no-microsoft-defender-for-endpoint) |
| External attack surface (Microsoft Defender EASM) | `Easm..._CL` | Rule, hunting queries, workbook |

The [catalog](CATALOG.md) shows the data each item needs.

Check what arrives, in **Logs**:

```kusto
union withsource=TableName isfuzzy=true CommonSecurityLog, Syslog, W3CIISLog, SecurityEvent, AzureActivity, SigninLogs, AWSCloudTrail
| where TimeGenerated > ago(1d)
| summarize Rows = count(), LastRecord = max(TimeGenerated) by TableName
```

This query checks only these seven tables; one of them missing from the result had no data in the last day. The detections that need it stay quiet, which is not the same as clean. For other sources, such as Graph activity logs or EASM, run it with their table names.

## A. CEF or syslog

No query changes: the data lands in `CommonSecurityLog` or `Syslog`, which the content already reads.

1. In **Content hub**, install **Common Event Format** or **Syslog**. Each brings its connector through the Azure Monitor Agent ([overview](https://learn.microsoft.com/azure/sentinel/cef-syslog-ama-overview)).
2. Open the connector **Common Event Format (CEF) via AMA** (or **Syslog via AMA**), create the data collection rule and choose a Linux log forwarder. Run on the forwarder the installation command shown on the connector page ([steps](https://learn.microsoft.com/azure/sentinel/connect-cef-syslog-ama)).
3. Point the appliance to the forwarder, following the vendor's guide for CEF or syslog.
4. Check which columns the product fills in:

```kusto
CommonSecurityLog
| where TimeGenerated > ago(1d)
| summarize Rows = count(), SourceIP = countif(isnotempty(SourceIP)), DestinationIP = countif(isnotempty(DestinationIP)),
    Host = countif(isnotempty(DestinationHostName)), URL = countif(isnotempty(RequestURL)) by DeviceVendor, DeviceProduct
```

The content uses `SourceIP`, `DestinationIP`, `DestinationHostName`, `DestinationPort`, `SourceHostName`, `RequestURL`, `AdditionalExtensions` and `FlexNumber1` (HTTP status). A column at zero means the detections that use it can't match that product: change the product's log format or use path B.

## B. Write into a standard table

No query changes either. `CommonSecurityLog` and `Syslog` accept the [Logs Ingestion API](https://learn.microsoft.com/azure/azure-monitor/logs/logs-ingestion-api-overview) ([table support](https://learn.microsoft.com/azure/azure-monitor/reference/tables-features)). A script, a Logic App or the product itself sends JSON to a data collection rule (DCR), and the rule's transformation writes the standard columns. Example transformation for a firewall API:

```kusto
source
| project TimeGenerated = todatetime(timestamp), DeviceVendor = "Contoso", DeviceProduct = "Firewall",
    SourceIP = src, DestinationIP = dst, DestinationHostName = host, DestinationPort = toint(dport),
    RequestURL = url, DeviceAction = action, FlexNumber1 = toint(status)
```

In the DCR, the input stream declares the fields of your JSON (`timestamp`, `src`, `dst` and so on) and the output stream is `Microsoft-CommonSecurityLog`. The identity that sends the data needs the **Monitoring Metrics Publisher** role on the DCR. Full configuration: [Logs Ingestion API](https://learn.microsoft.com/azure/azure-monitor/logs/logs-ingestion-api-overview).

## C. Map it in the workbook

No query editing. Open the workbook **Anti-ARTEX: Agentic Offensive Frameworks Defense** and use **Connected environments**:

- **Customize third-party EDR**: choose the product and the workbook fills in the table and columns:

| EDR | Table | Host | Process | Command line | Detection name |
|---|---|---|---|---|---|
| CrowdStrike Falcon Data Replicator | `CrowdStrike_Process_Events_CL` | `aid` | `ImageFileName` | `CommandLine` | none |
| CrowdStrike Falcon API | `CrowdStrikeAlerts` | `AgentId` | `Filename` | `Cmdline` | `DisplayName` |
| SentinelOne | `SentinelOneThreats_CL` | `AgentComputerName` | `FileDisplayName` | `ProcessArguments` | `ThreatName` |
| Trend Vision One | `TrendAI_XDR_OAT_V2_CL` | `detail_endpointHostName_s` | `detail_objectName_s` | `detail_objectCmd_s` | `filters_s` |
| ASIM process events | `ASimProcessEventLogs` | `DvcHostname` | `TargetProcessName` | `TargetProcessCommandLine` | `ThreatName` |
| Custom | yours | yours | yours | yours | yours |

  These are the workbook's presets. Connector versions change column names: check yours with `YourTable | getschema` and correct the fields that differ.

- **Customize AWS table names**: other names for the CloudTrail and GuardDuty tables.
- **Customize tables, Egress IPs & watchlists**: your proxy or load balancer IPs, the watchlist names, the expected Front Door ID, the chain window and other names for the web, SQL audit and GitHub tables. To add web servers other than IIS, set the web table to your adapter function (below).

## Adapter functions

An adapter is a saved [function](https://learn.microsoft.com/azure/azure-monitor/logs/functions) that returns the standard table plus your product's rows, renamed to the standard columns. Write it once, one per kind of data (**Logs** > **Save** > **Save as function**), and use its name wherever the table name goes. Change the columns on the right to yours.

Web servers: IIS plus, for example, nginx. Saved as `WebLogsAll`:

```kusto
union isfuzzy=true W3CIISLog, (Nginx_CL
    | project TimeGenerated, Computer = tostring(host_s), sSiteName = tostring(host_s), cIP = tostring(client_ip_s),
        csMethod = tostring(method_s), csUriStem = tostring(path_s), csUriQuery = tostring(query_s),
        csUserAgent = tostring(user_agent_s), scStatus = tostring(status_d))
```

Firewalls: CEF plus a product with its own table. Saved as `FirewallLogsAll`:

```kusto
union isfuzzy=true CommonSecurityLog, (MyFirewall_CL
    | project TimeGenerated, DeviceVendor = "Contoso", DeviceProduct = "Firewall", SourceIP = tostring(src_s),
        DestinationIP = tostring(dst_s), DestinationHostName = tostring(dst_host_s), DestinationPort = toint(dport_d),
        SourceHostName = "", RequestURL = tostring(url_s), AdditionalExtensions = "", FlexNumber1 = toint(status_d))
```

Keep the types (`tostring`, `toint`): with a different type, `union` adds a second column (for example `DestinationPort_real`) and detections can miss rows without any error. Check the result with `| getschema`. To add more products, add more parts to the same `union`.

## D. Adapt a rule or a hunt

Rules and hunting queries read fixed table names. To use an adapter, the only change is the name:

1. **Analytics** > **Rule templates** > the ANTI-ARTEX rule > **Create rule** ([steps](https://learn.microsoft.com/azure/sentinel/create-analytics-rule-from-template)). Give it a new name, for example `ANTI-ARTEX custom: metadata service access`. If **Create rule** is unavailable because a data source of the template isn't connected, select **Create** > **Scheduled query rule** instead and copy the query and settings from the [rule file](Solutions/ANTI-ARTEX/Analytic%20Rules).
2. In **Set rule logic**, replace `(W3CIISLog` with `(WebLogsAll` and `(CommonSecurityLog` with `(FirewallLogsAll` (keep the parenthesis).
3. Run the query once, create the rule and disable the original, so one event doesn't raise two alerts.

For a hunting query, copy it to **Logs**, make the same change and save it as a new query.

With fictitious rows through these two adapters on a Log Analytics demo workspace, rule 03 (access to the cloud metadata service) alerted for each source. Test with your own data before you rely on it.

**Third-party EDR in hunting query 09.** Change `let EdrVendor = "none";` to `let EdrVendor = "custom";`, replace `NoEdrTable_CL` with your table and, in the four lines that follow, replace `"none"` with your columns, in this order: host, process, command line, detection name.

**Before an update.** Deploying the solution again with **Create the analytics rules enabled** turns the original rules on again next to your copies, which have their own IDs. Clear that option before you deploy; if they already turned on, disable them in **Active rules**.

## Not covered

- Identity providers other than Microsoft Entra ID (for example Okta) and Google Cloud are not read: use the vendor's solution from Content hub.
- EDRs other than Microsoft Defender feed the workbooks and hunting query 09 as they are. For the scheduled rules 01, 02, 06, 08 and 10, use the [ProcessEventsAll function](MANUAL.md#another-edr-or-no-microsoft-defender-for-endpoint) in the manual.

## If something shows nothing

| What you see | What it means |
|---|---|
| A panel or query says there is no data | The table is missing or empty: check the connector and the table name |
| A rule never alerts | Run its query in **Logs**; check the columns in path A step 4 and the adapter types |
