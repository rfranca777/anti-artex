<!-- Front page of the public copy: links are relative to the root of that copy. -->
# ANTI-ARTEX for Microsoft Sentinel and Microsoft Defender

**English** | [Português (Brasil)](LEIA-ME.md)

Community content that helps you find and investigate behavior seen in attacks driven by AI agents: fast tool bursts, token theft and replay, abuse of cloud identities and secrets, web and CI/CD exploitation. It installs into your Microsoft Sentinel workspace as one solution, with the **analytics rules already enabled**, so it starts working on your data right away. With Defender EASM, it also shows **where an attacker can hit you from outside** and the path from that door to your critical assets.

This is a community project, not a Microsoft product, with no official support. License: [MIT](LICENSE).

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

```mermaid
flowchart LR
  A[Deploy from this page] --> B[Rules enabled in your Sentinel workspace]
  B --> C[Alerts and incidents]
  A --> D[Hunting queries and workbooks]
  E[Defender EASM] --> F[Where the attacker aims]
  F --> G[Path to the critical asset]
```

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

## Where the attacker aims

A log tells you where you were hit. [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) shows your organization the way the attacker sees it, so you can close the window before the shot:

- **What can be hit now:** exposed assets with a CVE [known to be exploited](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), an open administration or database port or a high severity finding, with the attempts seen in your WAF and firewall logs.
- **The alert:** a new door (compared with the previous EASM export) raises an incident. An export counts as complete 6 hours after its first rows arrive, so a partial one does not raise false alerts.
- **The intrusion graph:** exposed IP and port, the machine behind them, the identities that can move from it and the critical asset they reach, with what to cut first.

It needs a Defender EASM data connection to your workspace: [how to set it up](GUIDE.md#external-attack-surface-defender-easm).

**Keep it current.** EASM exports daily, weekly or monthly; every 12 hours is not an option. [Set-EasmDailyExport.ps1](tools/Set-EasmDailyExport.ps1) turns on the daily export of asset data and attack surface insights, grants the roles it needs and, if you ask, sets how often discovery runs. The alert rule runs every hour, so a new door raises an incident soon after the data arrives.

Run it in PowerShell on your computer (the built-in identity of Cloud Shell can't get an EASM token). You need permission to assign roles on the workspace resource group (Owner or User Access Administrator) and Contributor on the EASM resource. `-WhatIf` shows the changes without making them; without it, the script asks before each change.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned   # this window only
Install-Module Az.Accounts, Az.Resources -Scope CurrentUser        # first time only
Connect-AzAccount
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/tools/Set-EasmDailyExport.ps1' -OutFile ./Set-EasmDailyExport.ps1
./Set-EasmDailyExport.ps1 -EasmResourceGroupName '<EASM resource group>' -EasmName '<EASM resource>' -WorkspaceResourceGroupName '<workspace resource group>' -WorkspaceName '<workspace>' -WhatIf
```

If the EASM resource or the workspace is in another subscription, add `-EasmSubscriptionId` or `-WorkspaceSubscriptionId`.

## Microsoft Graph API and application secrets

Four rules watch [Microsoft Graph activity logs](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview), Entra audit logs and service principal sign-ins: a burst of denied requests, a new secret or certificate on an application, that new credential being used from a new network, and an application reading far more sensitive data than usual. An analyst can then revoke the secret from the incident with one playbook. [What it monitors, what it needs and how to revoke](GRAPH-API.md).

## Your appliances and third-party tools

The content reads standard Sentinel tables, so most firewalls, proxies and servers work through CEF or syslog with no changes. For products with their own tables or APIs, including third-party EDRs, the manual shows each path, with tested examples: **[Connect your appliances and third-party tools](DATA-SOURCES.md)**.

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
| Teams digest | **Automation** > **Playbook templates** |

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
4. **Teams digest:** create a playbook from the template and follow [the steps](GUIDE.md#teams-digest-playbook).

To remove or update it, see [update and remove](GUIDE.md#update-and-remove).

## How we built it

**In plain words.** In late 2026, public reports described attackers using AI agent frameworks such as ARTEX: software that plans and runs an intrusion at machine speed. We did not start from a blank page. We studied those reports and the Microsoft documentation, turned the behaviors they describe into detections and hunting queries a SOC can run in Sentinel and Defender, installed them in a lab and fixed what failed there.

**In technical terms:**

- **Behavior over indicator lists:** machine cadence and tool bursts, user token replay across devices, cloud identity use after SSRF, federated credential tampering, web worker process chains and decoys.
- **Evidence before P1:** in the attack chain rule and hunt (rule 10, hunt 16), a chain is P1 only when the same identity, process or session links it; a link by IP alone is a P2 lead. Exceptions: rule 02 links the attack marker and the secret reads by IP within 60 minutes, and the workbook conclusion and the Teams digest still show every successful Device Code sign-in and long chains linked only by IP as P1.
- **Noise control:** a rule alerts only on evidence ingested since its previous run; watchlists describe your own egress addresses, analyst machines and decoys.
- **Silent failures:** `union isfuzzy=true` keeps a query running when a table is missing, and also hides a broken part. We run the parts on a workspace and compare column names with the real schema; that is how we found parts that returned nothing without any error.
- **Attack surface:** Defender EASM exposure compared export by export, exploited CVEs from CISA KEV and the Defender exposure graph, to show which open door leads to a critical asset.
- **Checks:** offline tests rebuild the package and compare it byte by byte with the sources; queries run in an isolated lab workspace; test data proves the EASM logic; an independent AI reviewer from a different model family challenges the design.

**Built on public work.** Queries and rules cite their sources. The main ones:

| Topic | Sources |
|---|---|
| AI agent intrusions | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/25/what-defenders-need-to-know-artex-agentic-ai-framework-threat-actors-abuse/), [Google Threat Intelligence](https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks), [Sophos](https://www.sophos.com/en-us/blog/backstage-at-an-artex-financial-campaign), [NVISO](https://blog.nviso.eu/2026/11/23/artex-fog0003-zqagent-backdoor), [CISA](https://www.cisa.gov/news-events/alerts/2026/11/30/defending-against-malicious-use-agentic-offensive-frameworks) |
| ASP.NET and IIS exploitation | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/12/11/critical-asp-net-iis-vulnerabilities-exploitation-mitigation-microsoft-defender-guidance/), [CISA](https://www.cisa.gov/news-events/alerts/2026/12/10/critical-vulnerabilities-impacting-aspnet-and-net-framework-require-immediate-patching), [Huntress](https://www.huntress.com/blog/nemesiis-exploitation-iis-aspnet), [Unit 42](https://unit42.paloaltonetworks.com/nemesiis-cve-2026-142748) |
| Identity and tokens | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/04/06/ai-enabled-device-code-phishing-campaign-april-2026), [Huntress](https://www.huntress.com/blog/device-code-phishing-m365-registrations), [Cisco Talos](https://blog.talosintelligence.com/artoken-inside-an-eviltokens-affiliate-panel-targeting-microsoft-365), [FBI IC3](https://www.ic3.gov/PSA/2026/PSA261205) |
| CI/CD and secrets | [StepSecurity](https://www.stepsecurity.io/blog/wfx-phantom-the-github-actions-secret-stealer), [Wiz](https://www.wiz.io/blog/gheist-attempted-scaled-abuse-of-stolen-github-tokens-stumbles), [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/05/threat-actors-use-agentic-ai-tooling-to-find-and-abuse-exposed-secrets) |
| External attack surface | [Defender EASM data connections](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections), [Azure/MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions), [mr-mongo/MDEASM](https://github.com/mr-mongo/MDEASM), [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), [Exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) |
| Techniques | [MITRE ATT&CK](https://attack.mitre.org/), [OWASP GenAI Security Project](https://genai.owasp.org/) |

Built by [@rfranca777](https://github.com/rfranca777) with GitHub Copilot agents working in separate roles (build, adversarial check, review).

## What is in this repository

| Path | What it is |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | This page, in English and Portuguese. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Every rule, query and workbook, what it looks for and its file. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Noise, known limits, watchlists, playbook, detections, update and removal. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | The solution: the package you deploy and the source of each item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (what gets deployed), `createUiDefinition.json` (the portal form) and `3.5.0.zip` (both). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Version history. |
| [coverage/](coverage/) | For each attack scenario: data source, table, license and cost. |
| [images/](images/) | The screenshots on this page, with sample names. |

## Limits

- A query only sees the data you have connected, and no result is not proof that nothing happened.
- Read the [known limits](GUIDE.md#known-limits) and [how to avoid noise](GUIDE.md#how-to-avoid-noise) to tune the rules to your environment.
