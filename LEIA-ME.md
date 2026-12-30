<!-- Página inicial da cópia pública: os links partem da raiz dessa cópia. -->
# ANTI-ARTEX para Microsoft Sentinel e Microsoft Defender

[English](README.md) | **Português (Brasil)**

Conteúdo comunitário que ajuda a achar e investigar comportamentos vistos em ataques conduzidos por agentes de IA: rajadas rápidas de ferramentas, roubo e reuso de tokens, abuso de identidades e segredos na nuvem, exploração de web e de CI/CD. Instala no seu workspace do Microsoft Sentinel como uma solução única, com as **regras analíticas já habilitadas**, para começar a trabalhar nos seus dados na hora. Com o Defender EASM, mostra também **por onde um atacante pode atingir você de fora** e o caminho dessa porta até os seus ativos críticos.

É um projeto da comunidade, não um produto da Microsoft, e não tem suporte oficial. Licença: [MIT](LICENSE).

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

```mermaid
flowchart LR
  A[Instalar por esta página] --> B[Regras habilitadas no seu workspace do Sentinel]
  B --> C[Alertas e incidentes]
  A --> D[Consultas de caça e workbooks]
  E[Defender EASM] --> F[Onde o atacante mira]
  F --> G[Caminho até o ativo crítico]
```

## O que vem

| Conteúdo | Quantidade | Para que serve |
|---|---|---|
| [Regras analíticas](CATALOGO.md#regras-analíticas) | 15 | Alertas desde o primeiro dia; uma opção deixa só os modelos. |
| [Consultas de caça do Sentinel](CATALOGO.md#consultas-de-caça-do-sentinel) | 36 | Perguntas que você roda ao investigar. |
| [Consultas de caça do Defender XDR](CATALOGO.md#consultas-de-caça-do-defender-xdr) | 18 | As mesmas caças sobre os dados do Defender, no Advanced hunting, e o grafo de intrusão. |
| [Workbooks](CATALOGO.md#workbooks) | 4 | Painéis, em inglês e português, incluindo onde o atacante mira. |
| [Playbook do resumo no Teams](CATALOGO.md#playbook-watchlists-e-detecções) | 1 | Resumo opcional publicado num canal do Teams. |
| [Playbook para revogar segredo de aplicação](API-GRAPH.md#como-revogar) | 1 | O analista roda no incidente: remove o segredo vazado da aplicação. |
| [Watchlists](CATALOGO.md#playbook-watchlists-e-detecções) | 4 | Listas opcionais que as consultas leem. Desligadas até você escolher. |
| [Detecções personalizadas do Defender](CATALOGO.md#playbook-watchlists-e-detecções) | 2 | Opcionais, em prévia. Desligadas, e nascem desabilitadas. |

## Onde o atacante mira

O log conta onde você foi atingido. O [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) mostra a sua organização do jeito que o atacante vê, para você sair da janela antes do tiro:

- **O que pode ser atingido agora:** ativos expostos com CVE [sabidamente explorada](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), porta de administração ou de banco de dados aberta ou achado de severidade alta, com as tentativas vistas no WAF e no firewall.
- **O alerta:** porta nova (em comparação com a exportação anterior do EASM) vira incidente. Uma exportação conta como completa 6 horas depois de chegarem as primeiras linhas, para que uma parcial não gere alerta falso.
- **O grafo de intrusão:** IP e porta expostos, a máquina atrás deles, as identidades que podem se mover a partir dela e o ativo crítico que alcançam, com o que cortar primeiro.

Precisa de uma data connection do Defender EASM para o seu workspace: [como configurar](GUIA.md#superfície-externa-defender-easm).

**Manter atualizado.** O EASM exporta diariamente, semanalmente ou mensalmente; a cada 12 horas não é uma opção. O [Set-EasmDailyExport.ps1](tools/Set-EasmDailyExport.ps1) liga a exportação diária dos dados de ativos e dos insights de superfície de ataque, concede os papéis necessários e, se você pedir, ajusta a frequência da descoberta. A regra de alerta roda a cada hora, então uma porta nova vira incidente logo depois que o dado chega.

Rode no PowerShell do seu computador (a identidade padrão do Cloud Shell não obtém token do EASM). Você precisa de permissão para atribuir papéis no grupo de recursos do workspace (Owner ou User Access Administrator) e de Contributor no recurso do EASM. Com `-WhatIf`, o script mostra as mudanças sem fazer nada; sem ele, pergunta antes de cada mudança.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned   # só nesta janela
Install-Module Az.Accounts, Az.Resources -Scope CurrentUser        # só na primeira vez
Connect-AzAccount
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/tools/Set-EasmDailyExport.ps1' -OutFile ./Set-EasmDailyExport.ps1
./Set-EasmDailyExport.ps1 -EasmResourceGroupName '<grupo do EASM>' -EasmName '<recurso do EASM>' -WorkspaceResourceGroupName '<grupo do workspace>' -WorkspaceName '<workspace>' -WhatIf
```

Se o recurso do EASM ou o workspace estiver em outra assinatura, acrescente `-EasmSubscriptionId` ou `-WorkspaceSubscriptionId`.

## Microsoft Graph API e segredos de aplicações

Quatro regras vigiam os [logs de atividade do Microsoft Graph](https://learn.microsoft.com/pt-br/graph/microsoft-graph-activity-logs-overview), os logs de auditoria do Entra e as entradas de service principal: uma rajada de pedidos negados, um segredo ou certificado novo numa aplicação, essa credencial nova sendo usada de uma rede nova e uma aplicação lendo muito mais dados sensíveis que o normal. O analista pode então revogar o segredo no próprio incidente com um playbook. [O que monitora, o que precisa e como revogar](API-GRAPH.md).

## Seus equipamentos e ferramentas de terceiros

O conteúdo lê as tabelas padrão do Sentinel, então a maioria dos firewalls, proxies e servidores funciona por CEF ou syslog sem mudança nenhuma. Para produtos com tabela ou API própria, inclusive EDRs de terceiros, o manual mostra cada caminho, com exemplos testados: **[Conecte seus equipamentos e ferramentas de terceiros](FONTES-DE-DADOS.md)**.

## Pré-requisitos

**Para instalar:** um workspace do Microsoft Sentinel e o papel **Microsoft Sentinel Contributor** (Colaborador do Microsoft Sentinel) no grupo de recursos dele. A solução não traz conector: ela lê o que você conecta.

**Recomendado para cobertura completa.** Uma fonte ausente faz as consultas dela não devolverem nada; as outras continuam funcionando.

| Conecte | O que alimenta | Requisito |
|---|---|---|
| Conector do [Microsoft Defender XDR](https://learn.microsoft.com/en-us/azure/sentinel/connect-microsoft-365-defender), com as tabelas de eventos brutos | Comportamento em endpoint, identidade, e-mail e aplicativos de nuvem | Licenças dos produtos Defender |
| [Microsoft Entra ID](https://learn.microsoft.com/en-us/azure/sentinel/connect-azure-active-directory): logs de entrada, auditoria e [logs de atividade do Graph](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview) | Roubo e reuso de token, abuso de identidade na nuvem | Entra ID P1 ou P2 para entradas e Graph |
| [Azure Activity](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/activity-log) e [configurações de diagnóstico](https://learn.microsoft.com/en-us/azure/azure-monitor/platform/diagnostic-settings) de Key Vault, Storage, AKS, Azure SQL, App Service e WAF | Segredos na nuvem e exploração web | Custo de ingestão (Azure Activity é gratuito) |
| [Logs do IIS](https://learn.microsoft.com/en-us/azure/azure-monitor/vm/data-collection-iis), [eventos de segurança do Windows](https://learn.microsoft.com/en-us/azure/sentinel/windows-security-event-id-reference) e [CEF ou syslog](https://learn.microsoft.com/en-us/azure/sentinel/cef-syslog-ama-overview) de firewalls, proxies e Linux | Ataques web, tentativas vindas de fora e comportamento em servidores | Veja [Conecte seus equipamentos](FONTES-DE-DADOS.md) |
| [Auditoria do Microsoft 365](https://learn.microsoft.com/en-us/purview/audit-search), [AWS](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws), GitHub Enterprise e [auditoria do Azure DevOps](https://learn.microsoft.com/en-us/azure/devops/organizations/audit/azure-devops-auditing), se você usa | E-mail e arquivos, multinuvem e CI/CD | Licenças de cada produto |
| [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) com ativos aprovados e exportação diária | Onde o atacante mira | [Cobrado por ativo](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/understanding-billable-assets), 30 dias de teste |
| [Dispositivos voltados para a internet](https://learn.microsoft.com/en-us/defender-endpoint/investigate-machines#investigate-internet-facing-devices) no Defender for Endpoint, [gerenciamento de vulnerabilidades](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicetvmsoftwarevulnerabilities-table) e [Security Exposure Management](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) com os ativos críticos marcados | O caminho da porta aberta até o ativo crítico e a CVE confirmada na máquina (P1) | Licenças do Defender |
| [Watchlists](GUIA.md#watchlists): seus endereços de saída, máquinas de analistas e iscas | Menos ruído e alertas de isca | Opcional |

Mantenha as tabelas que as regras leem no [tier Analytics](https://learn.microsoft.com/azure/sentinel/manage-table-tiers-retention-isoc#compare-the-analytics-and-data-lake-tiers) e ligue o [monitoramento de saúde das regras](https://learn.microsoft.com/en-us/azure/sentinel/monitor-analytics-rule-integrity).

## Instalar

### Opção 1: portal do Azure

1. Selecione **Deploy to Azure** acima e entre.
2. O portal pergunta **Do you trust the authors code?** O formulário vem do [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) deste repositório. Selecione **Yes, I trust the authors**.
3. Em **Basics**, escolha a assinatura, o **grupo de recursos do seu workspace do Sentinel** e o **Workspace**.

   ![Aba Basics com assinatura, grupo de recursos e workspace](images/portal-1-basics.png)

4. Em **Content selection**, deixe o padrão: as regras analíticas são **criadas já habilitadas**. Desmarque **Create the analytics rules enabled** para ficar só com os modelos, ou se você já criou regras ANTI-ARTEX à mão (para não duplicar). As detecções do Defender ficam desligadas.

   ![Aba de seleção de conteúdo](images/portal-2-content.png)

5. Em **Watchlists**, tudo vem desligado. Leia [watchlists](GUIA.md#watchlists) antes de ligar uma.
6. **Review + create**, espere a validação e selecione **Create**.

   ![Revisar e criar](images/portal-3-review.png)

7. O portal informa **Deployment succeeded**.

   ![Aviso de implantação concluída](images/portal-4-success.png)

### Opção 2: portal Microsoft Defender

O portal Defender não implanta modelos. Instale pela opção 1 ou 3 e use por aqui (o workspace precisa estar conectado ao portal Defender; escolha-o em **Workspace**, no alto da página):

| O quê | Onde |
|---|---|
| Regras analíticas | **Investigation & response** > **Detection** > **Analytics** > **Active rules** (habilitadas) e **Rule templates**, busque `ANTI-ARTEX` |
| Consultas de caça | **Investigation & response** > **Hunts** > **Queries**, busque `ANTI-ARTEX` |
| Workbooks | **Dashboards & reports** > **Workbooks** > **Templates**, busque `ANTI-ARTEX` |
| Resumo no Teams | **Automation** > **Playbook templates** |

![Regras analíticas ANTI-ARTEX, habilitadas, no portal Defender](images/defender-active-rules.png)

![Consultas de caça no portal Defender](images/defender-hunting.png)

![Modelos de workbook no portal Defender](images/defender-workbooks.png)

![Modelo de playbook no portal Defender](images/defender-playbook.png)

O mesmo conteúdo aparece no portal do Azure em **Microsoft Sentinel**: **Analytics**, **Hunting**, **Workbooks** e **Automation**.

### Opção 3: Azure PowerShell

No [Cloud Shell](https://shell.azure.com) (PowerShell), troque os quatro valores e rode:

```powershell
$subscription = '<nome ou ID da assinatura>'
$group        = '<grupo de recursos do workspace>'
$workspace    = '<nome do workspace>'
$region       = '<região do workspace, por exemplo eastus2>'

Set-AzContext -Subscription $subscription
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/Solutions/ANTI-ARTEX/Package/mainTemplate.json' -OutFile ./antiartex.json
New-AzResourceGroupDeployment -ResourceGroupName $group -TemplateFile ./antiartex.json -TemplateParameterObject @{ workspace = $workspace; 'workspace-location' = $region }
```

Instala o mesmo que a opção 1, com as regras habilitadas. Acrescente `EnableAnalyticsRules = $false` aos parâmetros para ficar só com os modelos.

## Depois de instalar

1. **Regras:** já estão habilitadas. Confira em **Analytics** > **Active rules** (busque `ANTI-ARTEX`). Nos primeiros dias, acompanhe os alertas por dia e ajuste ou desligue as ruidosas.
2. **Caças:** abra uma consulta em **Queries** e rode. As chamadas `ANTI-ARTEX XDR` rodam no **Advanced hunting**.
3. **Workbooks:** abra um modelo e use **View template** ou **Save**.
4. **Resumo no Teams:** crie um playbook a partir do modelo e siga [os passos](GUIA.md#playbook-do-resumo-no-teams).

Para atualizar ou remover, veja [atualizar e remover](GUIA.md#atualizar-e-remover).

## Como construímos

**Em palavras simples.** No fim de 2026, relatos públicos descreveram atacantes usando frameworks de agentes de IA como o ARTEX: software que planeja e executa uma invasão na velocidade da máquina. Não partimos do zero. Estudamos esses relatos e a documentação da Microsoft, transformamos os comportamentos descritos em detecções e consultas de caça que um SOC roda no Sentinel e no Defender, instalamos num laboratório e corrigimos o que falhou ali.

**Em termos técnicos:**

- **Comportamento em vez de listas de indicadores:** cadence de máquina e rajadas de ferramentas, replay de token de usuário entre dispositivos, uso de identidade de nuvem depois de SSRF, adulteração de credencial federada, cadeias de processos do worker web e decoys.
- **Evidência antes do P1:** na regra e no hunt de cadeia de ataque (regra 10, hunt 16), uma cadeia só é P1 quando a mesma identidade, processo ou sessão a liga; vínculo só por IP é pista P2. Exceções: a regra 02 liga o marcador do ataque e as leituras de segredo por IP em 60 minutos, e a conclusão do workbook e o resumo do Teams ainda mostram como P1 todo sign-in bem-sucedido por Device Code e cadeias longas ligadas só por IP.
- **Controle de ruído:** a regra só alerta sobre evidência ingerida desde a execução anterior; as watchlists descrevem os seus endereços de saída, máquinas de analistas e decoys.
- **Falhas silenciosas:** `union isfuzzy=true` mantém a consulta de pé quando falta uma tabela e também esconde uma parte quebrada. Rodamos as partes num workspace e conferimos os nomes de coluna com o esquema real; assim achamos partes que não devolviam nada sem erro nenhum.
- **Superfície externa:** exposição do Defender EASM comparada exportação a exportação, CVEs exploradas do CISA KEV e o grafo de exposição do Defender, para mostrar qual porta aberta leva a um ativo crítico.
- **Verificação:** testes offline regeram o pacote e o comparam byte a byte com as fontes; as consultas rodam num workspace de laboratório isolado; dados de teste provam a lógica do EASM; um revisor de IA independente, de outra família de modelo, ataca o desenho.

**Construído sobre trabalho público.** As consultas e regras citam as fontes. As principais:

| Tema | Fontes |
|---|---|
| Invasões com agentes de IA | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/25/what-defenders-need-to-know-artex-agentic-ai-framework-threat-actors-abuse/), [Google Threat Intelligence](https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks), [Sophos](https://www.sophos.com/en-us/blog/backstage-at-an-artex-financial-campaign), [NVISO](https://blog.nviso.eu/2026/11/23/artex-fog0003-zqagent-backdoor), [CISA](https://www.cisa.gov/news-events/alerts/2026/11/30/defending-against-malicious-use-agentic-offensive-frameworks) |
| Exploração de ASP.NET e IIS | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/12/11/critical-asp-net-iis-vulnerabilities-exploitation-mitigation-microsoft-defender-guidance/), [CISA](https://www.cisa.gov/news-events/alerts/2026/12/10/critical-vulnerabilities-impacting-aspnet-and-net-framework-require-immediate-patching), [Huntress](https://www.huntress.com/blog/nemesiis-exploitation-iis-aspnet), [Unit 42](https://unit42.paloaltonetworks.com/nemesiis-cve-2026-142748) |
| Identidade e tokens | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/04/06/ai-enabled-device-code-phishing-campaign-april-2026), [Huntress](https://www.huntress.com/blog/device-code-phishing-m365-registrations), [Cisco Talos](https://blog.talosintelligence.com/artoken-inside-an-eviltokens-affiliate-panel-targeting-microsoft-365), [FBI IC3](https://www.ic3.gov/PSA/2026/PSA261205) |
| CI/CD e segredos | [StepSecurity](https://www.stepsecurity.io/blog/wfx-phantom-the-github-actions-secret-stealer), [Wiz](https://www.wiz.io/blog/gheist-attempted-scaled-abuse-of-stolen-github-tokens-stumbles), [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/05/threat-actors-use-agentic-ai-tooling-to-find-and-abuse-exposed-secrets) |
| Superfície externa | [Data connections do Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections), [Azure/MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions), [mr-mongo/MDEASM](https://github.com/mr-mongo/MDEASM), [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), [Exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) |
| Técnicas | [MITRE ATT&CK](https://attack.mitre.org/), [OWASP GenAI Security Project](https://genai.owasp.org/) |

Feito por [@rfranca777](https://github.com/rfranca777) com agentes do GitHub Copilot em papéis separados (construção, checagem adversária, revisão).

## O que tem neste repositório

| Caminho | O que é |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | Esta página, em inglês e português. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Cada regra, consulta e workbook, o que procura e o arquivo. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Ruído, limites conhecidos, watchlists, playbook, detecções, atualização e remoção. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | A solução: o pacote que você implanta e o arquivo de cada item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (o que é implantado), `createUiDefinition.json` (o formulário do portal) e `3.5.1.zip` (os dois). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Histórico de versões (em inglês). |
| [coverage/](coverage/) | Para cada cenário de ataque: fonte de dados, tabela, licença e custo. |
| [images/](images/) | Os prints desta página, com nomes de exemplo. |

## Limites

- Uma consulta só enxerga os dados que você conectou, e ausência de resultado não prova que nada aconteceu.
- Leia os [limites conhecidos](GUIA.md#limites-conhecidos) e [como evitar ruído](GUIA.md#como-evitar-ruído) para ajustar as regras ao seu ambiente.
