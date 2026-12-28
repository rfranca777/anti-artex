<!-- Front page of the public copy: links are relative to the root of that copy. -->
# ANTI-ARTEX for Microsoft Sentinel and Microsoft Defender

**English** | [Português (Brasil)](LEIA-ME.md)

Community content that helps you find and investigate behavior seen in attacks driven by AI agents: fast tool bursts, token theft and replay, abuse of cloud identities and secrets, web and CI/CD exploitation. It installs into your Microsoft Sentinel workspace as a solution: **templates only, nothing turns on by itself**.

This is a community project, not a Microsoft product, with no official support. **Nothing here has been validated in production.** License: [MIT](LICENSE).

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

```mermaid
flowchart LR
  A[Install from this page] --> B[Templates in your Sentinel workspace]
  B --> C[You enable rules one by one]
  B --> D[You run hunting queries]
  B --> E[You open workbooks]
  C --> F[Alerts and incidents]
```

## What you get

| Content | Count | What it is for |
|---|---|---|
| [Analytics rule templates](CATALOG.md#analytics-rules) | 10 | Alerts, once you create and enable a rule. |
| [Sentinel hunting queries](CATALOG.md#sentinel-hunting-queries) | 34 | Questions you run when you investigate. |
| [Defender XDR hunting queries](CATALOG.md#defender-xdr-hunting-queries) | 17 | The same hunts over Defender data, in Advanced hunting. |
| [Workbooks](CATALOG.md#workbooks) | 3 | Dashboards, English and Portuguese. |
| [Teams digest playbook](CATALOG.md#playbook-watchlists-and-detections) | 1 | Optional summary posted to a Teams channel. |
| [Watchlists](CATALOG.md#playbook-watchlists-and-detections) | 4 | Optional lists the queries read. Off unless you choose them. |
| [Defender custom detections](CATALOG.md#playbook-watchlists-and-detections) | 2 | Optional, preview. Off, and created disabled. |

## Before you install

- A Microsoft Sentinel workspace, and the **Microsoft Sentinel Contributor** role on its resource group.
- The data you want to search, already connected. The solution brings no connector.

## Install

### Option 1: Azure portal

1. Select **Deploy to Azure** above and sign in.
2. The portal asks **Do you trust the authors code?** The form comes from [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) in this repository. Select **Yes, I trust the authors**.
3. On **Basics**, pick the subscription, the **resource group of your Sentinel workspace** and the **Workspace**.

   ![Basics tab with subscription, resource group and workspace](images/portal-1-basics.png)

4. On **Content selection**, keep the defaults. Defender custom detections stay off.

   ![Content selection tab](images/portal-2-content.png)

5. On **Watchlists**, everything is off. Read [watchlists](GUIDE.md#watchlists) before you turn one on.
6. **Review + create**, wait for the validation, then **Create**.

   ![Review and create](images/portal-3-review.png)

7. The portal reports **Deployment succeeded**.

   ![Deployment succeeded notification](images/portal-4-success.png)

### Option 2: Microsoft Defender portal

The Defender portal does not deploy templates, and this solution does not appear in its **Content hub**, because it is not in the Microsoft catalog. Install it with option 1 or 3, then work with it here (your workspace must be connected to the Defender portal; pick it in **Workspace** at the top of the page):

| What | Where |
|---|---|
| Analytics rules | **Investigation & response** > **Detection** > **Analytics** > **Rule templates**, search `ANTI-ARTEX` |
| Hunting queries | **Investigation & response** > **Hunts** > **Queries**, search `ANTI-ARTEX` |
| Workbooks | **Dashboards & reports** > **Workbooks** > **Templates**, search `ANTI-ARTEX` |
| Teams digest | **Automation** > **Playbook templates** |

![Rule templates in the Defender portal](images/defender-rules.png)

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

It installs the same templates as option 1: watchlists and Defender detections stay off.

## Turn it on

1. **Rules:** open a rule template and select **Create rule**. On **General**, **Status** comes as **Enabled**: switch it to **Disabled**, run the query, count the alerts per day, and only then enable the rule.
2. **Hunting:** open a query in **Queries** and run it. The ones named `ANTI-ARTEX XDR` run in **Advanced hunting**.
3. **Workbooks:** open a template, then **View template** or **Save**.
4. **Teams digest:** create a playbook from the template and follow [the steps](GUIDE.md#teams-digest-playbook).

To remove or update it, see [update and remove](GUIDE.md#update-and-remove).

## What is in this repository

| Path | What it is |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | This page, in English and Portuguese. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Every rule, query and workbook, what it looks for and its file. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Noise, known limits, watchlists, playbook, detections, update and removal. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | The solution: the package you deploy and the source of each item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (what gets deployed), `createUiDefinition.json` (the portal form) and `3.3.3.zip` (both). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Version history. |
| [coverage/](coverage/) | For each attack scenario: data source, table, license and cost. |
| [images/](images/) | The screenshots on this page, with sample names. |

## Limits

- A query only sees the data you have connected, and no result is not proof that nothing happened.
- Read the [known limits](GUIDE.md#known-limits) and [how to avoid noise](GUIDE.md#how-to-avoid-noise) before you enable a rule.
