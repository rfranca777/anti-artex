<!-- Front page of the public copy: links are relative to the root of that copy. -->
# ANTI-ARTEX for Microsoft Sentinel and Microsoft Defender

**English** | [Português (Brasil)](LEIA-ME.md)

![Version](https://img.shields.io/badge/version-3.5.3-0078D4) ![Analytics rules](https://img.shields.io/badge/analytics_rules-15-D13438) ![Hunting queries](https://img.shields.io/badge/hunting_queries-54-8764B8) ![Workbooks](https://img.shields.io/badge/workbooks-4-107C10) ![MITRE ATT&CK](https://img.shields.io/badge/ATT%26CK_techniques-24-5C2D91) ![License](https://img.shields.io/badge/license-MIT-555555)

### AI agents attack at machine speed. ANTI-ARTEX watches how they behave, from identity to cloud, and helps you answer.

**One deployment** brings 15 analytics rules (already enabled), 54 hunting queries for Microsoft Sentinel and Defender XDR, 4 workbooks, response playbooks, watchlists and an outside view of your attack surface. The parts work together: rules raise incidents, hunts and workbooks explain them, a playbook removes a leaked application secret and Defender EASM shows which open door to close first.

It looks for the behavior seen in attacks driven by AI agents: fast tool bursts, token theft and replay, abuse of cloud identities and secrets, web and CI/CD exploitation. 24 MITRE ATT&CK techniques across 11 tactics are mapped in its rules and queries.

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

This is a community project, not a Microsoft product, with no official support. License: [MIT](LICENSE). It has been proposed to the Microsoft Sentinel Content Hub as a community solution ([Azure-Sentinel#16082](https://github.com/Azure/Azure-Sentinel/pull/16082), in review).

**By [Rafael França](https://github.com/rfranca777)**, built with GitHub Copilot agents in separate roles. Current version 3.5.3: see [what changed](#versions) and the [contact](#author-and-contact).

## One solution, one loop

```mermaid
flowchart LR
  subgraph data[Your data]
    d1[Entra ID and Microsoft Graph]
    d2[Endpoints, servers and web]
    d3[Azure, AWS and CI/CD]
    d4[External surface: Defender EASM]
  end
  subgraph detect[Detect]
    r[15 analytics rules]
  end
  subgraph investigate[Investigate]
    i[Incidents]
    h[54 hunting queries<br>Sentinel and Defender XDR]
    w[4 workbooks]
  end
  subgraph respond[Respond]
    p1[Revoke the leaked app secret]
    p2[Teams digest]
  end
  data --> r --> i --> h --> w
  i --> p1
  w --> p2
  t[Watchlists and decoys] --> r
```

- **Works from day one:** the rules are created enabled; one option keeps only the templates.
- **Behavior, not IP lists:** machine cadence, tool bursts, token replay across devices and attack paths.
- **Two portals, one story:** 36 hunts in Sentinel and 18 in Defender XDR, including the intrusion graph.
- **Response included:** revoke a leaked application secret from the incident and post a Teams digest.
- **Says what it cannot see:** missing sources are shown, so an empty screen is not read as safe.
- **Outside view:** Defender EASM shows what an attacker can hit and the path to your critical assets.
- **English and Portuguese:** workbooks and the descriptions of rules and queries.

## What you get

| Content | Count | What it is for |
|---|---|---|
| [Analytics rules](CATALOG.md#analytics-rules) | 15 | Alerts from the first day; one option keeps only the templates. |
| [Sentinel hunting queries](CATALOG.md#sentinel-hunting-queries) | 36 | Questions you run when you investigate. |
| [Defender XDR hunting queries](CATALOG.md#defender-xdr-hunting-queries) | 18 | The same hunts over Defender data, in Advanced hunting, and the intrusion graph. |
| [Workbooks](CATALOG.md#workbooks) | 4 | Dashboards, English and Portuguese, including where the attacker aims. |
| [Teams digest playbook](CATALOG.md#playbook-watchlists-and-detections) | 1 | Optional summary posted to a Teams channel. |
| [Revoke application secret playbook](GRAPH-API.md#how-to-revoke) | 1 | Run by an analyst on an incident: removes the leaked application secret. |
| [Watchlists](CATALOG.md#playbook-watchlists-and-detections) | 4 | Optional lists the queries read. Off unless you choose them. |
| [Defender custom detections](CATALOG.md#playbook-watchlists-and-detections) | 2 | Optional, preview. Off, and created disabled. |

## The 15 analytics rules

The names link to each rule. Full descriptions and data tables are in the [catalog](CATALOG.md#analytics-rules).

### Identity and tokens

| Rule | Severity | What it catches |
|---|---|---|
| [User token theft and replay across devices](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_09_user_token_replay_cross_device.yaml) | High | The same token from different networks or devices, a session moving from a managed to an unmanaged device, and Entra anomalous token. |
| [Use after containment, credential plus role, Device Code](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_07_identity_post_containment_and_pair.yaml) | High | Activity after sessions were revoked, a new credential followed by a privileged role within 60 minutes, and Device Code sign-in. |

### Microsoft Graph and application secrets

| Rule | Severity | What it catches |
|---|---|---|
| [New secret or certificate on an application](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_13_graph_new_app_credential.yaml) | Medium | One alert per new credential, with what the revoke playbook needs. |
| [New credential used from a new network](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_15_graph_new_credential_new_network.yaml) | Medium, High from a new country | The new credential signs in from a network the application did not use before. |
| [Burst of denied Graph requests](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_12_graph_denied_burst.yaml) | Medium or Low | 100 or more 401 or 403 answers in 15 minutes: someone probing what a stolen secret or token reaches. |
| [Far more sensitive data read than usual](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_14_graph_sensitive_read_volume.yaml) | Medium | Mail, files, chats or directory: 500 or more reads in an hour and 3 times the highest hour of the previous 12 days. |

### AI agent behavior and attack path

| Rule | Severity | What it catches |
|---|---|---|
| [Agent cadence, tool burst and bulk secret reads](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_02_artex_agentic_toolburst.yaml) | High | Web cadence that turns errors into success, offensive tool bursts, service principal bursts and mass secret reads. |
| [Super rule: cadence, model failover and attack path](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_10_artex_super_rule_attackpath.yaml) | High | Metronomic timing, failover between AI model APIs next to tool execution, and chained attack stages. |

### Web, servers and databases

| Rule | Severity | What it catches |
|---|---|---|
| [NemesIIS, Autohunt worm and IIS module persistence](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_01_nemesiis_autohunt.yaml) | High | Execution from the IIS worker after compilation (CVE-2026-142748), worm signals and IIS module changes. |
| [Linux in-memory execution and SQL Server shell](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_08_linux_memfd_and_sql_postexploit.yaml) | High | Execution from memory with persistence or outbound traffic, and SQL Server spawning a shell. |

### Cloud, multicloud and CI/CD

| Rule | Severity | What it catches |
|---|---|---|
| [SSRF to the metadata service and Managed Identity from a new IP](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_03_ssrf_imds_external_mi.yaml) | High | Requests to the cloud metadata service and Managed Identity sign-ins from an unseen address. |
| [Azure and AWS control plane persistence and log tampering](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_05_multicloud_azure_aws_gcp.yaml) | High | Role assignments, RunCommand, storage key listing, privileged pods and deleted diagnostic settings. |
| [GitHub tampering, federated credentials and AWS web identity](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_04_cicd_github_entra_oidc.yaml) | High | Changes to GitHub controls, new federated credentials and AWS web identity from a new address. |

### Traps and external exposure

| Rule | Severity | What it catches |
|---|---|---|
| [Decoy touch](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_06_artex_decoy_touch.yaml) | High | Any touch of a decoy you list in the decoy watchlist: a legitimate user does not touch it. |
| [New external exposure](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_11_easm_new_exposure.yaml) | Medium | A new door open to the internet, seen by Defender EASM: a severe finding, an administration or database port or an exploited CVE. |

## Hunting: 54 queries in two portals

When you investigate, the hunts answer the next question. The Defender XDR ones have `XDR` in the name.

| Domain | Examples of what they look for |
|---|---|
| Identity and tokens | workload identities, distributed spray and Device Code, hybrid directory reuse, user token replay |
| Web, IIS and Linux web servers | NemesIIS, the Autohunt worm, path bypass, direct to origin, compromised Linux web servers |
| Azure, multicloud and containers | Key Vault and data pivot, Kudu and Azure Arc, AKS, container registry and DNS tunneling, AWS |
| Endpoints and supply chain | hijacked signed updaters, ClickFix, tampering with protection |
| Microsoft 365 and data | mail rules, secret searches in mail and SharePoint, mass download |
| CI/CD | runner token probes, pipeline and federation changes, AWS Systems Manager |
| AI agents and shadow AI | MCP server credential access, coding agent startup hooks |
| Attack path and health | paths to critical assets in the exposure graph, meta-hunt across domains, sources that stopped sending |

Every query, with what it looks for: [Sentinel](CATALOG.md#sentinel-hunting-queries) and [Defender XDR](CATALOG.md#defender-xdr-hunting-queries).

## Four workbooks

| ![SOC War Room Wallboard workbook](images/workbook-soc-wallboard.png) | ![Agentic offensive frameworks defense workbook](images/workbook-agentic-attack.png) |
|---|---|
| **SOC War Room Wallboard:** one status line and the numbers for the SOC screen. | **Agentic Attack Defense:** what is urgent and which sources are missing, in 13 tabs. |
| ![Behavioral hunting suite workbook](images/workbook-hunting-suite.png) | ![External exposure workbook](images/workbook-exposure.png) |
| **Hunting Suite:** behavioral hunts by domain, explained in plain and technical language. | **Exposure:** where the attacker aims, from Defender EASM. |

Screenshots from a workspace with little data: missing sources are shown as missing, not as safe.

## Respond and tune

- **[Revoke the application secret](GRAPH-API.md#how-to-revoke):** an analyst runs the playbook on the incident and the leaked secret is removed.
- **[Teams digest](GUIDE.md#teams-digest-playbook):** a summary posted to a Teams channel.
- **[Watchlists](GUIDE.md#watchlists):** your egress addresses, analyst machines, decoys and indicators, for less noise and decoy alerts.
- **[Defender custom detections](CATALOG.md#playbook-watchlists-and-detections):** optional, preview, created disabled.

## Microsoft Graph API and application secrets

Four rules watch [Microsoft Graph activity logs](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview), Entra audit logs and service principal sign-ins: a burst of denied requests, a new secret or certificate on an application, that new credential being used from a new network, and an application reading far more sensitive data than usual. An analyst can then revoke the secret from the incident with one playbook. [What it monitors, what it needs and how to revoke](GRAPH-API.md).

## Where the attacker aims

A log tells you where you were hit. [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) shows your organization the way the attacker sees it, so you can close the window before the shot:

- **What can be hit now:** exposed assets with a CVE [known to be exploited](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), an open administration or database port or a high severity finding, with the attempts seen in your WAF and firewall logs.
- **The alert:** a new door (compared with the previous EASM export) raises an incident. An export counts as complete 6 hours after its first rows arrive, so a partial one does not raise false alerts.
- **The intrusion graph:** exposed IP and port, the machine behind them, the identities that can move from it and the critical asset they reach, with what to cut first.

It needs a Defender EASM data connection to your workspace: [how to set it up](GUIDE.md#external-attack-surface-defender-easm).

<details>
<summary><b>Keep the EASM export daily</b></summary>

EASM exports daily, weekly or monthly; every 12 hours is not an option. [Set-EasmDailyExport.ps1](tools/Set-EasmDailyExport.ps1) turns on the daily export of asset data and attack surface insights, grants the roles it needs and, if you ask, sets how often discovery runs. The alert rule runs every hour, so a new door raises an incident soon after the data arrives.

Run it in PowerShell on your computer (the built-in identity of Cloud Shell can't get an EASM token). You need permission to assign roles on the workspace resource group (Owner or User Access Administrator) and Contributor on the EASM resource. `-WhatIf` shows the changes without making them; without it, the script asks before each change.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned   # this window only
Install-Module Az.Accounts, Az.Resources -Scope CurrentUser        # first time only
Connect-AzAccount
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/tools/Set-EasmDailyExport.ps1' -OutFile ./Set-EasmDailyExport.ps1
./Set-EasmDailyExport.ps1 -EasmResourceGroupName '<EASM resource group>' -EasmName '<EASM resource>' -WorkspaceResourceGroupName '<workspace resource group>' -WorkspaceName '<workspace>' -WhatIf
```

If the EASM resource or the workspace is in another subscription, add `-EasmSubscriptionId` or `-WorkspaceSubscriptionId`.

</details>

## Your appliances and third-party tools

The content reads standard Sentinel tables, so most firewalls, proxies and servers work through CEF or syslog with no changes. For products with their own tables or APIs, **[Connect your appliances and third-party tools](DATA-SOURCES.md)** shows each path. The **[manual](MANUAL.md)** has the step-by-step install, what each of the 15 rules does and how to feed them with another EDR (CrowdStrike, SentinelOne, Trend, Carbon Black).

## Prerequisites

**To install:** a Microsoft Sentinel workspace and the **Microsoft Sentinel Contributor** role on its resource group. The solution brings no data connector: it reads what you connect.

**Recommended for full coverage.** A missing source returns nothing from its queries; the others keep working.

| Connect | What it feeds | Requirement |
|---|---|---|
| [Microsoft Defender XDR](https://learn.microsoft.com/en-us/azure/sentinel/connect-microsoft-365-defender) connector, with the raw event tables | Endpoint, identity, email and cloud app behavior | Licenses of the Defender products |
| [Microsoft Entra ID](https://learn.microsoft.com/en-us/azure/sentinel/connect-azure-active-directory): sign-in, audit and [Graph activity logs](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview) | Token theft and replay, cloud identity abuse | Entra ID P1 or P2 for sign-in and Graph logs |
| [Azure Activity](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/activity-log) and [diagnostic settings](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings) of Key Vault, Storage, AKS, Azure SQL, App Service and WAF | Cloud secrets and web exploitation | Ingestion cost (Azure Activity is free) |
| [IIS logs](https://learn.microsoft.com/en-us/azure/azure-monitor/vm/data-collection-iis), [Windows security events](https://learn.microsoft.com/en-us/azure/sentinel/windows-security-event-id-reference) and [CEF or syslog](https://learn.microsoft.com/en-us/azure/sentinel/cef-syslog-ama-overview) from firewalls, proxies and Linux | Web attacks, attempts from outside and server behavior | See [Connect your appliances](DATA-SOURCES.md) |
| [Microsoft 365 audit](https://learn.microsoft.com/en-us/purview/audit-search), [AWS](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws), GitHub Enterprise and [Azure DevOps auditing](https://learn.microsoft.com/en-us/azure/devops/organizations/audit/azure-devops-auditing), if you use them | Mail and files, multicloud and CI/CD | The licenses of each product |
| [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) with approved assets and a daily export | Where the attacker aims | [Billed per asset](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/understanding-billable-assets), 30-day trial |
| Defender for Endpoint [internet-facing devices](https://learn.microsoft.com/en-us/defender-endpoint/investigate-machines#investigate-internet-facing-devices), [vulnerability management](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicetvmsoftwarevulnerabilities-table) and [Security Exposure Management](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) with critical assets marked | The path from the open door to the critical asset, and the CVE confirmed on the machine (P1) | Defender licenses |
| [Watchlists](GUIDE.md#watchlists): your egress addresses, analyst machines and decoys | Less noise, and decoy alerts | Optional |

Keep the tables the rules read in the [Analytics tier](https://learn.microsoft.com/azure/sentinel/manage-table-tiers-retention-isoc#compare-the-analytics-and-data-lake-tiers) and turn on [rule health monitoring](https://learn.microsoft.com/en-us/azure/sentinel/monitor-analytics-rule-integrity).

## Install

### Option 1: Azure portal

1. Select **Deploy to Azure** above and sign in.
2. The portal asks **Do you trust the authors code?** The form comes from [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) in this repository. Select **Yes, I trust the authors**.
3. On **Basics**, pick the subscription, the **resource group of your Sentinel workspace** and the **Workspace**.

   ![Basics tab with subscription, resource group and workspace](images/portal-1-basics.png)

4. On **Content selection**, keep the defaults: the analytics rules are **created enabled**. Clear **Create the analytics rules enabled** to keep only the templates, or if you already created ANTI-ARTEX rules by hand (to avoid duplicates). Defender custom detections stay off.

   ![Content selection tab](images/portal-2-content.png)

5. On **Watchlists**, everything is off. Read [watchlists](GUIDE.md#watchlists) before you turn one on.
6. **Review + create**, wait for the validation, then **Create**.

   ![Review and create](images/portal-3-review.png)

7. The portal reports **Deployment succeeded**.

   ![Deployment succeeded notification](images/portal-4-success.png)

### Option 2: Microsoft Defender portal

The Defender portal does not deploy templates. Install with option 1 or 3, then work with it here (your workspace must be connected to the Defender portal; pick it in **Workspace** at the top of the page):

| What | Where |
|---|---|
| Analytics rules | **Investigation & response** > **Detection** > **Analytics** > **Active rules** (enabled) and **Rule templates**, search `ANTI-ARTEX` |
| Hunting queries | **Investigation & response** > **Hunts** > **Queries**, search `ANTI-ARTEX` |
| Workbooks | **Dashboards & reports** > **Workbooks** > **Templates**, search `ANTI-ARTEX` |
| Playbooks (Teams digest and secret revocation) | **Automation** > **Playbook templates** |

The screenshots below are from before the Microsoft Graph rules: they list 11 of the 15 rules and 1 of the 2 playbooks.

![ANTI-ARTEX analytics rules, enabled, in the Defender portal](images/defender-active-rules.png)

![Hunting queries in the Defender portal](images/defender-hunting.png)

![Workbook templates in the Defender portal](images/defender-workbooks.png)

![Playbook template in the Defender portal](images/defender-playbook.png)

The same content is in the Azure portal under **Microsoft Sentinel**: **Analytics**, **Hunting**, **Workbooks** and **Automation**.

### Option 3: Azure PowerShell

In [Cloud Shell](https://shell.azure.com) (PowerShell), change the four values and run:

```powershell
$subscription = '<subscription name or ID>'
$group        = '<resource group of the workspace>'
$workspace    = '<workspace name>'
$region       = '<workspace region, for example eastus2>'

Set-AzContext -Subscription $subscription
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/Solutions/ANTI-ARTEX/Package/mainTemplate.json' -OutFile ./antiartex.json
New-AzResourceGroupDeployment -ResourceGroupName $group -TemplateFile ./antiartex.json -TemplateParameterObject @{ workspace = $workspace; 'workspace-location' = $region }
```

It installs the same as option 1, with the rules enabled. Add `EnableAnalyticsRules = $false` to the parameters to keep only the templates.

## After installing

1. **Rules:** they are already enabled. Check them in **Analytics** > **Active rules** (search `ANTI-ARTEX`). In the first days, watch the alerts per day and tune or disable the noisy ones.
2. **Hunting:** open a query in **Queries** and run it. The ones named `ANTI-ARTEX XDR` run in **Advanced hunting**.
3. **Workbooks:** open a template, then **View template** or **Save**.
4. **Secret revocation:** create a playbook from the template and follow [how to revoke](GRAPH-API.md#how-to-revoke).
5. **Teams digest:** create a playbook from the template and follow [the steps](GUIDE.md#teams-digest-playbook).

To remove or update it, see [update and remove](GUIDE.md#update-and-remove).

## How we built it

**In plain words.** In late 2026, public reports described attackers using AI agent frameworks such as ARTEX: software that plans and runs an intrusion at machine speed. We did not start from a blank page. We studied those reports and the Microsoft documentation, turned the behaviors they describe into detections and hunting queries a SOC can run in Sentinel and Defender, installed them in a lab and fixed what failed there.

**In technical terms:**

- **Behavior over indicator lists:** machine cadence and tool bursts, user token replay across devices, cloud identity use after SSRF, federated credential tampering, web worker process chains and decoys.
- **Evidence before P1:** in the attack chain rule and hunt (rule 10, hunt 16), a chain is P1 only when the same identity, process or session links it; a link by IP alone is a P2 lead. Exceptions: rule 02 links the attack marker and the secret reads by IP within 60 minutes, and the workbook conclusion and the Teams digest still show every successful Device Code sign-in and long chains linked only by IP as P1.
- **Noise control:** a rule alerts only on evidence ingested since its previous run; watchlists describe your own egress addresses, analyst machines and decoys.
- **Silent failures:** `union isfuzzy=true` keeps a query running when a table is missing, and also hides a broken part. We run the parts on a workspace and compare column names with the real schema; that is how we found parts that returned nothing without any error.
- **Attack surface:** Defender EASM exposure compared export by export, exploited CVEs from CISA KEV and the Defender exposure graph, to show which open door leads to a critical asset.
- **Checks:** offline tests rebuild the package and compare it byte by byte with the sources; queries run in an isolated lab workspace; test data proves the EASM logic; an independent AI reviewer from a different model family challenges the design. Version 3.5.2: deployed over the previous version in an isolated lab workspace, where the 15 rules stayed enabled and ran without failure, the Defender XDR queries changed since 3.5.0 ran, and the revoke playbook removed only the test secret named in the alert; nothing was tested against a real attack. Version 3.5.3 changes only that playbook: the retry after HTTP 409 was tested in the same lab with several secrets; its failure paths were checked offline, and Azure accepted the template. The solution proposed to the Content Hub (3.5.1) was checked with the official Azure-Sentinel tools.

**Built on public work.** Queries and rules cite their sources. The main ones:

| Topic | Sources |
|---|---|
| AI agent intrusions | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/25/what-defenders-need-to-know-artex-agentic-ai-framework-threat-actors-abuse/), [Google Threat Intelligence](https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks), [Sophos](https://www.sophos.com/en-us/blog/backstage-at-an-artex-financial-campaign), [NVISO](https://blog.nviso.eu/2026/11/23/artex-fog0003-zqagent-backdoor), [CISA](https://www.cisa.gov/news-events/alerts/2026/11/30/defending-against-malicious-use-agentic-offensive-frameworks) |
| ASP.NET and IIS exploitation | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/12/11/critical-asp-net-iis-vulnerabilities-exploitation-mitigation-microsoft-defender-guidance/), [CISA](https://www.cisa.gov/news-events/alerts/2026/12/10/critical-vulnerabilities-impacting-aspnet-and-net-framework-require-immediate-patching), [Huntress](https://www.huntress.com/blog/nemesiis-exploitation-iis-aspnet), [Unit 42](https://unit42.paloaltonetworks.com/nemesiis-cve-2026-142748) |
| Identity and tokens | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/04/06/ai-enabled-device-code-phishing-campaign-april-2026), [Huntress](https://www.huntress.com/blog/device-code-phishing-m365-registrations), [Cisco Talos](https://blog.talosintelligence.com/artoken-inside-an-eviltokens-affiliate-panel-targeting-microsoft-365), [FBI IC3](https://www.ic3.gov/PSA/2026/PSA261205) |
| CI/CD and secrets | [StepSecurity](https://www.stepsecurity.io/blog/wfx-phantom-the-github-actions-secret-stealer), [Wiz](https://www.wiz.io/blog/gheist-attempted-scaled-abuse-of-stolen-github-tokens-stumbles), [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/05/threat-actors-use-agentic-ai-tooling-to-find-and-abuse-exposed-secrets) |
| External attack surface | [Defender EASM data connections](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections), [Azure/MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions), [mr-mongo/MDEASM](https://github.com/mr-mongo/MDEASM), [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), [Exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) |
| Techniques | [MITRE ATT&CK](https://attack.mitre.org/), [OWASP GenAI Security Project](https://genai.owasp.org/) |

## Versions

| Version | Date | What changed |
|---|---|---|
| **3.5.3** (current) | 1 Jan 2027 | Revoke playbook only: retries when Microsoft Graph refuses a removal with HTTP 409, and the run fails when a client secret may still be active. |
| 3.5.2 | 30 Dec 2026 | Public IPv6 sources are seen, identities are grouped by object id, failed operations no longer count and a later AKS chain is no longer hidden; adds a [manual](MANUAL.md) with a process-event adapter for other EDRs. |
| 3.5.1 | 29 Dec 2026 | Fixes from the Content Hub review; the secret revocation playbook now deploys. |
| 3.5.0 | 28 Dec 2026 | Microsoft Graph API: 4 rules, a hunting query and the revocation playbook. |
| 3.4 | 28 Dec 2026 | External attack surface with Defender EASM: rule, hunt, intrusion graph and workbook. |
| 3.3 | 27 and 28 Dec 2026 | Complete pack: watchlists, Teams digest, Defender hunting and detections, English and Portuguese. |
| 3.2 | 23 to 27 Dec 2026 | First versions, built from the ANTI-ARTEX 8.0 workbook (not published). |

Full history: [release notes](Solutions/ANTI-ARTEX/ReleaseNotes.md).

## Author and contact

Created and maintained by **Rafael França** ([@rfranca777](https://github.com/rfranca777)). Development used GitHub Copilot AI agents in separate roles (build, adversarial check, review by a different model), under the author's decisions. Questions, false positives and ideas: [open an issue](https://github.com/rfranca777/anti-artex/issues). Community project, no official support.

## What is in this repository

| Path | What it is |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | This page, in English and Portuguese. |
| [MANUAL.md](MANUAL.md), [MANUAL-PT.md](MANUAL-PT.md) | Step-by-step install, table names and other EDRs, what each rule does and how to extend it. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Every rule, query and workbook, what it looks for and its file. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Noise, known limits, watchlists, playbook, detections, update and removal. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | The solution: the package you deploy and the source of each item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (what gets deployed), `createUiDefinition.json` (the portal form) and `3.5.3.zip` (both). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Version history. |
| [coverage/](coverage/) | For each attack scenario: data source, table, license and cost. |
| [images/](images/) | The screenshots on this page, with sample names. |

## Limits

- A query only sees the data you have connected, and no result is not proof that nothing happened.
- Try it first in a lab or pilot workspace: it has not been validated against real attacks in production.
- Read the [known limits](GUIDE.md#known-limits) and [how to avoid noise](GUIDE.md#how-to-avoid-noise) to tune the rules to your environment.
