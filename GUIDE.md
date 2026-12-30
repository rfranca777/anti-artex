# ANTI-ARTEX: guide

[Start page](README.md) | [Português (Brasil)](GUIA.md)

Version 3.5.1 of a solution in the [Content Hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions) format, generated from ANTI-ARTEX 8.0. **It is not listed in the Content Hub catalog.** It is a community project, not a Microsoft product, with no official support. License: [MIT](LICENSE).

## What is included

| Item | Count | Where | How it arrives |
|---|---|---|---|
| Analytics rules (names `ANTI-ARTEX: ...`) | 15 | [Analytic Rules](Solutions/ANTI-ARTEX/Analytic%20Rules/) | Templates and, unless you clear the option, one enabled rule per template. |
| Sentinel hunting queries | 36 (18 from the 8.0 hunts, 16 from the suite, 1 for Defender EASM and 1 for Microsoft Graph) | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Read-only hunting query templates; run or clone them. |
| Defender Advanced Hunting queries (`ANTI-ARTEX XDR`) | 18 | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Read-only hunting query templates; copy the query to Defender Advanced hunting. |
| Workbooks (EN and PT-BR) | 4 | [Workbooks](Solutions/ANTI-ARTEX/Workbooks/) | Templates; they open in English. |
| Watchlists | 4 | [Watchlists](Solutions/ANTI-ARTEX/Watchlists/) | **Off.** Created only if you choose them. |
| Playbooks (Teams digest, revoke application secret) | 2 templates | [Playbooks](Solutions/ANTI-ARTEX/Playbooks/) | Templates only; each Logic App is created disabled and without permissions. |
| Defender custom detections (preview) | 2 | [XDR Detections](Solutions/ANTI-ARTEX/XDR%20Detections/) | **Off.** If chosen, created **disabled**. |
| Coverage by scenario | 19 scenarios | [COVERAGE.md](coverage/COVERAGE.md) | Source, schema, license, scope, latency and cost. |

Package: [mainTemplate.json](Solutions/ANTI-ARTEX/Package/mainTemplate.json), [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) and `3.5.1.zip` (both files), described in the [release notes](Solutions/ANTI-ARTEX/ReleaseNotes.md). 3.3.0 added watchlists, the playbook template, the Defender queries and detections and both languages, and carried the detection changes of 27 December 2026 (see [Known limits](#known-limits)); 3.3.1 removed an internal reference from a query comment, 3.3.2 fixes the deployment form in the Azure portal, 3.3.3 lets the Defender portal list rule 08, 3.4.0 adds the external attack surface content (Defender EASM) and creates the analytics rules enabled, and 3.4.1 fixes the Defender EASM priority and source filtering, runs the exposure rule every hour, starts alert titles with ANTI-ARTEX and adds the daily export script; 3.4.2 lets hunting queries run whole in the portal editors (no blank lines); 3.5.0 adds Microsoft Graph API monitoring rules, a hunting query and a playbook that revokes application secrets; 3.5.1 fixes that playbook, which 3.5.0 could not deploy, two hunting queries (H03-02 and H07-01) that dropped findings when the matching evidence was only outside their time window, and further review findings (entity mappings, H03-01, H03-03, H05-01, hunts 16 and 17, rules 04 and 11).

In the main workbook, the SOC tab became a card that points to the **SOC Wallboard** workbook, which has the same panels. This keeps each resource under the [1 MB limit of Azure Resource Manager](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/best-practices#template-limits); no panel left the solution.

## What turns on

- One **enabled** analytics rule per template, so alerts start right away. Clear `EnableAnalyticsRules` to keep only the [templates](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rule-from-template).
- Hunting queries and workbooks run only when you open or run them.
- Watchlists are created only if you select them.
- Defender custom detections are created only if you select `DeployCustomDetection`, and are created disabled.
- The playbook is a [template](https://learn.microsoft.com/en-us/azure/sentinel/automation/use-playbook-templates): no Logic App, role or automation rule is created by the deployment.

## External attack surface (Defender EASM)

[Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) sees your organization from the outside, the way an attacker does. This content turns that view into action before the attack.

| Piece | What it does |
|---|---|
| Rule `ANTI-ARTEX: New external exposure the attacker can hit` | Compares each EASM export with the previous one and alerts on a new high severity finding, a newly open administration or database port or a newly seen web component CVE that is [known to be exploited](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) (P1). Also alerts when a CVE of an exposed component enters that list. |
| Workbook **Where the attacker aims** and hunting query 18 | Everything that can be hit now, ranked, with the attempts seen in WAF and firewall logs in the last 7 days. |
| `ANTI-ARTEX XDR` hunt 18 | The intrusion graph: exposed IP and port, the machine behind them, the identities that can move from it and the critical asset they reach, with what to cut first. |

**To get data:** in your Defender EASM resource, add a [data connection](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections) to this workspace with **asset data** and **attack surface insights**, daily or weekly (12 hours is not an option). Only approved inventory assets are exported. New connections need the roles **Reader**, **Monitoring Contributor**, **Log Analytics Contributor** and **Monitoring Metrics Publisher** for the **EASM API** application on the workspace resource group. The script `tools/Set-EasmDailyExport.ps1` does both (see the start page).

- The first export is the baseline: new exposure alerts from the second one, except a CVE that CISA added the day before, which alerts even in the first export. The rule runs every hour and looks back 14 days, so a missed weekly export can make the next one a new baseline. A monthly export feeds the hunts and the workbook, not the rule.
- EASM infers CVEs from component versions: confirm the version before you act.
- An IP and an open port that Defender also scanned from the internet ([internet-facing devices](https://learn.microsoft.com/en-us/defender-endpoint/investigate-machines#investigate-internet-facing-devices)) is a strong link to a machine; the same IP or name alone is only a candidate. For an exploited web component, P1 needs that link on a web port and the CVE in that machine's [Defender Vulnerability Management](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicetvmsoftwarevulnerabilities-table) inventory. The path uses the [exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph).
- Without EASM data, the queries say so: unknown, not clean.
- Column names follow Microsoft's [MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions) (`_s`, `_t`); names without the suffix are read too.

## What you need

- **Microsoft Sentinel Contributor** on the workspace resource group to [install content](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy#prerequisites).
- **Data.** The solution brings no connector and requires no set of solutions. Install, from Content Hub, the Microsoft solutions for the sources you have (16, in 8 categories listed in the package description and in [COVERAGE.md](coverage/COVERAGE.md)). For AWS, prefer CloudTrail through the [S3/SQS connector with a federated role](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws).
- **Defender queries.** A Sentinel workspace [onboarded to the Defender portal](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender) and the Defender products that produce each table (listed in each query header; the YAML `description-detailed` repeats them). They arrive as read-only templates under Microsoft Sentinel > Hunting > Queries: run one there, or clone it to keep a saved copy in the workspace. For the `ANTI-ARTEX XDR` queries, copy the query from the YAML file into Defender Advanced hunting (the 17 of 8.0 ran in a lab on 27 December 2026 with this code, H01-02 and H01-03 on a second attempt because the screen failed; hunt 18 ran in a lab on 28 December 2026 with test data). The texts are in English; the language choice exists in the workbooks and the Teams digest. Vulnerability (TVM) tables [do not reach Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/connect-microsoft-365-defender#which-defender-xdr-tables-arent-supported-in-microsoft-sentinel); one query (H02-01) uses them.
- **Defender detections.** Defender XDR and the workspace onboarded to the Defender portal; permission to [manage detections](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-permissions-for-managing-custom-detections).
- **GitHub.** Rule 04, hunt 03 and the workbook read the three audit log tables of the [connectors](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-tables-connectors-reference): `GitHubAuditLogsV2_CL`, `GitHubAuditLogsV3_CL` and the legacy `GitHubAuditLogPolling_CL`. Install only the one you use. In H06-01, GitHub is coverage only.
- **Cost.** In the Analytics plan, the [query price is included](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-platform-logs#table-plans); what costs money is ingestion and retention ([Sentinel billing](https://learn.microsoft.com/en-us/azure/sentinel/billing)).

## How to avoid noise

- The rules arrive enabled: in the first days, count the alerts per day and disable or tune the noisy ones. To roll out one rule at a time, clear `EnableAnalyticsRules` and create each rule from its template.
- **One producer per signal:** do not run a rule and a Defender custom detection for the same behavior, and do not count a Sentinel query and its `ANTI-ARTEX XDR` variant as two findings.
- A rule alerts only on evidence [ingested](https://learn.microsoft.com/en-us/azure/sentinel/ingestion-delay) since its previous run, so the same activity does not alert again on every run.
- In the analytics rules and hunting queries, a generic count (secret reads, `listKeys`) or a Device Code sign-in without a risk signal is P2: a lead, not an incident.
- Also P2 now, not P1, when the link is not proven: chains linked only by IP (rule 10, hunt 16); credential plus role on another object or in reverse order (rule 07); IIS execution without a proven worker process (rule 01); an IMDS probe against another app (rule 03); short and full host names (rule 08); different identities (hunt 12); loopback traffic near Defender collection (hunt 16).
- `EgressIPs`: add your known egress and proxy addresses, so normal traffic is not read as a new origin.
- `ARTEX_Decoys`: put only real decoys there, because a touch on an account, host or web route is P1 (a route seen only in a command line is P2).
- `ARTEX_AnalystWorkstations`: only valid, non-expired entries lower sample handling candidates from P1 to P2.
- `ARTEX_IOCs`: indicator hits are enrichment, never P1 on their own.
- H07-01: without an approved list, only agents with privileged writes are findings, plus an Info row with the inventory count. To list your approved agents, clone it and fill `let ApprovedAgentIds = dynamic([...]);` in the copy.
- Hunting results are leads to review, not verdicts.
- Teams digest: keep `Priorities` at P1 first.

## Known limits

- Rules 02 and 10 can repeat an alert once when a mirrored copy of the same data arrives late.
- The P1 of rule 02 links the marker and the secret reads by IP within 60 minutes, not by identity.
- Rule 10 does not alert again when only a late earlier event completes a chain it had already seen.
- A missed or failed rule run is not covered by the ingestion filter.
- A rule only covers late data up to its window minus its frequency: about 1 h 45 min in rule 10, 2 h in rules 02 and 05, 2 h 45 min in rules 06, 07 and 08 and 5 h in rule 01. Data arriving later does not alert.
- The workbook conclusion and the Teams digest did not change: there every successful Device Code sign-in, and a chain of 4 or more stages linked only by IP, are still P1.
- The Defender XDR variant of H01-02 does not declare missing signals, and its `graph-match` was not handled for large graphs.
- Defender EASM content: see the notes in [External attack surface](#external-attack-surface-defender-easm).

## Watchlists

Before turning any list on, check that none of the aliases `ARTEX_IOCs`, `ARTEX_Decoys`, `EgressIPs` and `ARTEX_AnalystWorkstations` exists in the workspace: the deployment creates or updates it ([watchlist create or update](https://learn.microsoft.com/en-us/rest/api/securityinsights/watchlists/create-or-update)). Use only [incremental mode](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes), never Complete. All lists are off by default.

- `ARTEX_IOCs` (public indicators of ANTI-ARTEX 8.0, sent as CSV): Use only on the first install. If you deploy it again with this option on, rows you removed come back and rows you edited appear twice; rows you added stay. (Seen in a lab test with the REST API on a test list; not tested through the package.)
- `ARTEX_Decoys`, `EgressIPs`, `ARTEX_AnalystWorkstations` (created empty, sent without CSV, and need `confirmCreateNewOrgWatchlists`): If the alias already exists, leave this unchecked. In a lab test with the REST API, a redeploy without CSV rewrote the settings and kept the items; this was not tested through the package.
- The files in [Watchlists](Solutions/ANTI-ARTEX/Watchlists/) are direct PUTs of one list, with the same switches, off by default.

In `ARTEX_Decoys`, add a `Kind` column: `account`, `host` or `path`. Without it, a value matches account names, web path segments and command lines; a value starting with `/` is a route.

Without a list, the parts that look for its entries (IOCs, decoys) find nothing, and the filters that use it are not applied (`EgressIPs`: more rows; `ARTEX_AnalystWorkstations`: no priority demotion). A query with several sources can return partial results instead of empty. No result is not proof that nothing happened.

## Teams digest playbook

Deploying the solution stores a playbook template (**Automation** > **Playbook templates**) and creates no Logic App. The digest runs on a schedule, not on incidents, so it needs no automation rule. Each step is separate, with its own confirmation:

1. Create a playbook from the template. The Logic App is created **disabled** (`EnableAfterDeploy` false).
2. Give its managed identity only [Log Analytics Reader](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/monitor#log-analytics-reader), on the workspace only. The packaged template does not assign roles.
3. Confirm the destination with its owner, then authorize the [Microsoft Teams connection](https://learn.microsoft.com/en-us/connectors/teams/).
4. Turn the schedule on only with a separate approval. Turning it on (or creating it with `EnableAfterDeploy` true) can send the digest immediately, because the [Recurrence trigger](https://learn.microsoft.com/en-us/azure/connectors/connectors-native-recurrence) has no `startTime`; do not run the trigger manually afterwards.

`MessageLanguage` is `en` (default) or `pt`. With the default 70 minute recency and hourly schedule, **the same row can be posted twice**. Each of the five queries carries the whole conclusion guard, and the connector allows [100 seconds per query](https://learn.microsoft.com/en-us/connectors/azuremonitorlogs/): check the duration of the first run in the run history.

## Defender custom detections (preview)

With `DeployCustomDetection` true, the package creates the 2 detections, **disabled**, and registers them as [Defender-level content](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender#install-defender-level-content), the way official solutions do (a deployment with the MicrosoftSecurity extension plus a `CustomDetection` template). If Defender shows the detection as read-only solution content, create a copy, enable the copy, and undo by disabling or deleting the copy.

| Detection | What it looks for | Overlaps |
|---|---|---|
| D01 | each shell, recon or discovery command started by `w3wp.exe` up to 60 min **after** the same instance compiled or loaded `App_Web_*` (derived from hunt H02-01) | rule 01 |
| D02 | each command that creates a Defender exclusion, turns protection off, changes another Defender preference or deletes shadow copies, **followed** by a protection change recorded on the same device within 15 min: **time correlation**; the `Correlation` column says whether the change is of the command's class (derived from hunt H04-01) | rule 01 |

Each result is the command event itself (its `Timestamp` and `ReportId`). D01 requires `DeviceProcessEvents`; without `DeviceImageLoadEvents` it runs with the compile trigger only ([`union isfuzzy=true`](https://learn.microsoft.com/en-us/kusto/query/union-operator)). A custom detection requires [Timestamp, ReportId and the entity identifier from the same event](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-columns-in-the-query-results), so the other hunts do not become detections.

Requirements: a license with Defender XDR and a workspace onboarded to the Defender portal; permission to [manage detections](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-permissions-for-managing-custom-detections). Schedule: 1 hour, with a [fixed 4 hour lookback](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#lookback).

Known limits:

- **D01:** a legitimate application command right after a deployment or restart also alerts.
- **D02:** time correlation per device, not proof of cause. A change is a write (`RegistryValueSet`) under `Windows Defender\Exclusions` or a `DefenderDisabled` event. `TamperingAttempt` is an attempt, not a change ([tamper protection](https://learn.microsoft.com/en-us/defender-endpoint/tamper-protection-overview)). `Correlation = temporal_same_class` when the change is of the command's class, `temporal_only` otherwise.

## Tune rules and detections

1. Run the query over the real window and count alerts per day; set a ceiling.
2. Test legitimate cases (deployment, maintenance, management agents) and missing sources.
3. Measure the source delay ([ingestion latency](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-ingestion-time)) and the billable volume per source.
4. Write down each item you enable or change, so you can undo it:

| Enabled item | Where | Date and who | How to undo |
|---|---|---|---|
| (rule or detection) | (workspace or Defender) | | disable or delete; the original template rule stays as it was |

Updating the solution does not fix rules or copies you already created or enabled ([copies are not overwritten](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender#update-an-installed-solution)).

## Update and remove

- New version: deploy the new `mainTemplate.json` again, keeping the watchlist options off (see the warning above). If you changed any of the enabled rules, or created ANTI-ARTEX rules by hand from the templates, clear `EnableAnalyticsRules` to keep your changes and avoid duplicate rules.
- Incremental deployment [does not delete](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes) what left the package: delete removed items separately.
- Remove: delete the rules in **Analytics** > **Active rules** (search `ANTI-ARTEX`) and the saved workbooks, watchlists, playbooks and custom detections you created. [Deleting the solution in Content hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-delete) removes the templates, not the active rules.
