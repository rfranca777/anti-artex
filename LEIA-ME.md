<!-- Página inicial da cópia pública: os links partem da raiz dessa cópia. -->
# ANTI-ARTEX para Microsoft Sentinel e Microsoft Defender

[English](README.md) | **Português (Brasil)**

![Versão](https://img.shields.io/badge/vers%C3%A3o-3.5.3-0078D4) ![Regras analíticas](https://img.shields.io/badge/regras_anal%C3%ADticas-15-D13438) ![Consultas de caça](https://img.shields.io/badge/consultas_de_ca%C3%A7a-54-8764B8) ![Workbooks](https://img.shields.io/badge/workbooks-4-107C10) ![MITRE ATT&CK](https://img.shields.io/badge/t%C3%A9cnicas_ATT%26CK-24-5C2D91) ![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-555555)

### Agentes de IA atacam na velocidade da máquina. O ANTI-ARTEX observa como eles se comportam, da identidade à nuvem, e ajuda você a responder.

**Uma implantação** traz 15 regras analíticas (já habilitadas), 54 consultas de caça para o Microsoft Sentinel e o Defender XDR, 4 workbooks, playbooks de resposta, watchlists e a visão de fora da sua superfície de ataque. As partes trabalham juntas: as regras abrem incidentes, as caças e os workbooks explicam, um playbook remove o segredo vazado de uma aplicação e o Defender EASM mostra qual porta aberta fechar primeiro.

Ele procura o comportamento visto em ataques conduzidos por agentes de IA: rajadas rápidas de ferramentas, roubo e reuso de tokens, abuso de identidades e segredos na nuvem, exploração de web e de CI/CD. Há 24 técnicas MITRE ATT&CK em 11 táticas mapeadas nas regras e consultas.

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

É um projeto da comunidade, não um produto da Microsoft, e não tem suporte oficial. Licença: [MIT](LICENSE). Foi proposto ao Content Hub do Microsoft Sentinel como solução da comunidade ([Azure-Sentinel#16082](https://github.com/Azure/Azure-Sentinel/pull/16082), em revisão).

**Por [Rafael França](https://github.com/rfranca777)**, com agentes do GitHub Copilot em papéis separados. Versão atual 3.5.3: veja [o que mudou](#versões) e o [contato](#autor-e-contato).

## Uma solução, um ciclo

```mermaid
flowchart LR
  subgraph dados[Seus dados]
    d1[Entra ID e Microsoft Graph]
    d2[Endpoints, servidores e web]
    d3[Azure, AWS e CI/CD]
    d4[Superfície externa: Defender EASM]
  end
  subgraph detectar[Detectar]
    r[15 regras analíticas]
  end
  subgraph investigar[Investigar]
    i[Incidentes]
    h[54 consultas de caça<br>Sentinel e Defender XDR]
    w[4 workbooks]
  end
  subgraph responder[Responder]
    p1[Revogar o segredo vazado]
    p2[Resumo no Teams]
  end
  dados --> r --> i --> h --> w
  i --> p1
  w --> p2
  t[Watchlists e iscas] --> r
```

- **Funciona desde o primeiro dia:** as regras são criadas habilitadas; uma opção deixa só os modelos.
- **Comportamento, não listas de IP:** cadência de máquina, rajadas de ferramentas, reuso de token entre dispositivos e caminhos de ataque.
- **Dois portais, uma história:** 36 caças no Sentinel e 18 no Defender XDR, com o grafo de intrusão.
- **Resposta incluída:** revogue o segredo vazado de uma aplicação a partir do incidente e publique um resumo no Teams.
- **Diz o que não consegue ver:** as fontes ausentes aparecem, então uma tela vazia não passa por segura.
- **Visão de fora:** o Defender EASM mostra o que o atacante pode atingir e o caminho até os seus ativos críticos.
- **Em inglês e português:** os workbooks e as descrições das regras e consultas.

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

## As 15 regras analíticas

Os nomes levam a cada regra. As descrições completas e as tabelas de dados estão no [catálogo](CATALOGO.md#regras-analíticas).

### Identidade e tokens

| Regra | Severidade | O que pega |
|---|---|---|
| [Roubo e reuso de token de usuário entre dispositivos](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_09_user_token_replay_cross_device.yaml) | Alta | O mesmo token vindo de redes ou dispositivos diferentes, uma sessão que passa de um dispositivo gerenciado para um não gerenciado e o token anômalo do Entra. |
| [Uso depois da contenção, credencial mais função, Device Code](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_07_identity_post_containment_and_pair.yaml) | Alta | Atividade depois das sessões revogadas, credencial nova seguida de função privilegiada em até 60 minutos e entrada por Device Code. |

### Microsoft Graph e segredos de aplicações

| Regra | Severidade | O que pega |
|---|---|---|
| [Segredo ou certificado novo numa aplicação](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_13_graph_new_app_credential.yaml) | Média | Um alerta por credencial nova, com o que o playbook de revogação precisa. |
| [Credencial nova usada de uma rede nova](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_15_graph_new_credential_new_network.yaml) | Média, Alta se o país é novo | A credencial nova entra de uma rede que a aplicação não usava. |
| [Rajada de pedidos negados no Graph](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_12_graph_denied_burst.yaml) | Média ou Baixa | 100 ou mais respostas 401 ou 403 em 15 minutos: alguém testando o que um segredo ou token roubado alcança. |
| [Leitura de dados sensíveis muito acima do normal](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_14_graph_sensitive_read_volume.yaml) | Média | E-mail, arquivos, chats ou diretório: 500 ou mais leituras numa hora e 3 vezes a maior hora dos 12 dias anteriores. |

### Comportamento de agente de IA e cadeia de ataque

| Regra | Severidade | O que pega |
|---|---|---|
| [Cadência de agente, rajada de ferramentas e leitura em massa de segredos](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_02_artex_agentic_toolburst.yaml) | Alta | Cadência web que transforma erro em sucesso, rajadas de ferramentas ofensivas, rajadas de service principal e leitura de segredos em massa. |
| [Super regra: cadência, troca de modelo e caminho de ataque](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_10_artex_super_rule_attackpath.yaml) | Alta | Ritmo de metrônomo, troca entre APIs de modelos de IA junto da execução de ferramentas e etapas de ataque encadeadas. |

### Web, servidores e bancos de dados

| Regra | Severidade | O que pega |
|---|---|---|
| [NemesIIS, worm Autohunt e persistência em módulo do IIS](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_01_nemesiis_autohunt.yaml) | Alta | Execução a partir do processo do IIS depois de compilar (CVE-2026-142748), sinais do worm e mudanças em módulos do IIS. |
| [Execução em memória no Linux e shell no SQL Server](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_08_linux_memfd_and_sql_postexploit.yaml) | Alta | Execução direto da memória com persistência ou saída de rede, e o SQL Server abrindo um shell. |

### Nuvem, multinuvem e CI/CD

| Regra | Severidade | O que pega |
|---|---|---|
| [SSRF ao serviço de metadados e Managed Identity de IP novo](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_03_ssrf_imds_external_mi.yaml) | Alta | Pedidos ao serviço de metadados da nuvem e entradas de Managed Identity de um endereço nunca visto. |
| [Persistência no plano de controle do Azure e da AWS e adulteração de logs](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_05_multicloud_azure_aws_gcp.yaml) | Alta | Atribuições de função, RunCommand, listagem de chaves de storage, pods privilegiados e configurações de diagnóstico apagadas. |
| [Adulteração no GitHub, credenciais federadas e identidade web na AWS](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_04_cicd_github_entra_oidc.yaml) | Alta | Mudanças em controles do GitHub, credenciais federadas novas e identidade web da AWS de um endereço novo. |

### Iscas e exposição externa

| Regra | Severidade | O que pega |
|---|---|---|
| [Toque numa isca](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_06_artex_decoy_touch.yaml) | Alta | Qualquer toque numa isca que você listar na watchlist de iscas: um usuário legítimo não encosta nela. |
| [Exposição externa nova](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_11_easm_new_exposure.yaml) | Média | Uma porta nova aberta para a internet, vista pelo Defender EASM: achado severo, porta de administração ou de banco de dados ou CVE explorada. |

## Caça: 54 consultas em dois portais

Quando você investiga, as caças respondem à próxima pergunta. As do Defender XDR têm `XDR` no nome.

| Domínio | Exemplos do que procuram |
|---|---|
| Identidade e tokens | identidades de workload, spray distribuído e Device Code, reuso no diretório híbrido, reuso de token de usuário |
| Web, IIS e servidores web Linux | NemesIIS, o worm Autohunt, desvio de caminho, acesso direto à origem, servidores web Linux comprometidos |
| Azure, multinuvem e contêineres | Key Vault e salto para os dados, Kudu e Azure Arc, AKS, registro de contêiner e túnel por DNS, AWS |
| Endpoints e cadeia de suprimentos | atualizadores assinados sequestrados, ClickFix, adulteração da proteção |
| Microsoft 365 e dados | regras de e-mail, busca de segredos no e-mail e no SharePoint, download em massa |
| CI/CD | sondagem de token em runners, mudanças em pipelines e federação, AWS Systems Manager |
| Agentes de IA e IA paralela | acesso a credenciais por servidores MCP, ganchos de inicialização de agentes de código |
| Caminho de ataque e saúde | caminhos até ativos críticos no grafo de exposição, meta-caça entre domínios, fontes que pararam de enviar |

Cada consulta, com o que procura: [Sentinel](CATALOGO.md#consultas-de-caça-do-sentinel) e [Defender XDR](CATALOGO.md#consultas-de-caça-do-defender-xdr).

## Quatro workbooks

| ![Workbook do SOC War Room](images/workbook-soc-wallboard.png) | ![Workbook de defesa contra frameworks agênticos](images/workbook-agentic-attack.png) |
|---|---|
| **SOC War Room Wallboard:** uma linha de estado e os números para a tela do SOC. | **Agentic Attack Defense:** o que é urgente e quais fontes faltam, em 13 abas. |
| ![Workbook de caça comportamental](images/workbook-hunting-suite.png) | ![Workbook de exposição externa](images/workbook-exposure.png) |
| **Hunting Suite:** caças comportamentais por domínio, explicadas em linguagem simples e técnica. | **Exposure:** onde o atacante mira, pelo Defender EASM. |

Capturas de um workspace com poucos dados: as fontes que faltam aparecem como ausentes, não como seguras.

## Responder e ajustar

- **[Revogar o segredo da aplicação](API-GRAPH.md#como-revogar):** o analista roda o playbook no incidente e o segredo vazado sai da aplicação.
- **[Resumo no Teams](GUIA.md#playbook-do-resumo-no-teams):** um resumo publicado num canal do Teams.
- **[Watchlists](GUIA.md#watchlists):** seus endereços de saída, máquinas de analistas, iscas e indicadores, para menos ruído e alertas de isca.
- **[Detecções personalizadas do Defender](CATALOGO.md#playbook-watchlists-e-detecções):** opcionais, em prévia, nascem desabilitadas.

## Microsoft Graph API e segredos de aplicações

Quatro regras vigiam os [logs de atividade do Microsoft Graph](https://learn.microsoft.com/pt-br/graph/microsoft-graph-activity-logs-overview), os logs de auditoria do Entra e as entradas de service principal: uma rajada de pedidos negados, um segredo ou certificado novo numa aplicação, essa credencial nova sendo usada de uma rede nova e uma aplicação lendo muito mais dados sensíveis que o normal. O analista pode então revogar o segredo no próprio incidente com um playbook. [O que monitora, o que precisa e como revogar](API-GRAPH.md).

## Onde o atacante mira

O log conta onde você foi atingido. O [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) mostra a sua organização do jeito que o atacante vê, para você sair da janela antes do tiro:

- **O que pode ser atingido agora:** ativos expostos com CVE [sabidamente explorada](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), porta de administração ou de banco de dados aberta ou achado de severidade alta, com as tentativas vistas no WAF e no firewall.
- **O alerta:** porta nova (em comparação com a exportação anterior do EASM) vira incidente. Uma exportação conta como completa 6 horas depois de chegarem as primeiras linhas, para que uma parcial não gere alerta falso.
- **O grafo de intrusão:** IP e porta expostos, a máquina atrás deles, as identidades que podem se mover a partir dela e o ativo crítico que alcançam, com o que cortar primeiro.

Precisa de uma data connection do Defender EASM para o seu workspace: [como configurar](GUIA.md#superfície-externa-defender-easm).

<details>
<summary><b>Manter a exportação do EASM diária</b></summary>

O EASM exporta diariamente, semanalmente ou mensalmente; a cada 12 horas não é uma opção. O [Set-EasmDailyExport.ps1](tools/Set-EasmDailyExport.ps1) liga a exportação diária dos dados de ativos e dos insights de superfície de ataque, concede os papéis necessários e, se você pedir, ajusta a frequência da descoberta. A regra de alerta roda a cada hora, então uma porta nova vira incidente logo depois que o dado chega.

Rode no PowerShell do seu computador (a identidade padrão do Cloud Shell não obtém token do EASM). Você precisa de permissão para atribuir papéis no grupo de recursos do workspace (Owner ou User Access Administrator) e de Contributor no recurso do EASM. Com `-WhatIf`, o script mostra as mudanças sem fazer nada; sem ele, pergunta antes de cada mudança.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned   # só nesta janela
Install-Module Az.Accounts, Az.Resources -Scope CurrentUser        # só na primeira vez
Connect-AzAccount
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/rfranca777/anti-artex/main/tools/Set-EasmDailyExport.ps1' -OutFile ./Set-EasmDailyExport.ps1
./Set-EasmDailyExport.ps1 -EasmResourceGroupName '<grupo do EASM>' -EasmName '<recurso do EASM>' -WorkspaceResourceGroupName '<grupo do workspace>' -WorkspaceName '<workspace>' -WhatIf
```

Se o recurso do EASM ou o workspace estiver em outra assinatura, acrescente `-EasmSubscriptionId` ou `-WorkspaceSubscriptionId`.

</details>

## Seus equipamentos e ferramentas de terceiros

O conteúdo lê as tabelas padrão do Sentinel, então a maioria dos firewalls, proxies e servidores funciona por CEF ou syslog sem mudança nenhuma. Para produtos com tabela ou API própria, **[Conecte seus equipamentos e ferramentas de terceiros](FONTES-DE-DADOS.md)** mostra cada caminho. O **[manual](MANUAL-PT.md)** traz a instalação passo a passo, o que cada uma das 15 regras faz e como alimentá-las com outro EDR (CrowdStrike, SentinelOne, Trend, Carbon Black).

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
| Playbooks (resumo no Teams e revogação de segredo) | **Automation** > **Playbook templates** |

Os prints abaixo são de antes das regras do Microsoft Graph: mostram 11 das 15 regras e 1 dos 2 playbooks.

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
4. **Revogação de segredo:** crie um playbook a partir do modelo e siga [como revogar](API-GRAPH.md#como-revogar).
5. **Resumo no Teams:** crie um playbook a partir do modelo e siga [os passos](GUIA.md#playbook-do-resumo-no-teams).

Para atualizar ou remover, veja [atualizar e remover](GUIA.md#atualizar-e-remover).

## Como construímos

**Em palavras simples.** No fim de 2026, relatos públicos descreveram atacantes usando frameworks de agentes de IA como o ARTEX: software que planeja e executa uma invasão na velocidade da máquina. Não partimos do zero. Estudamos esses relatos e a documentação da Microsoft, transformamos os comportamentos descritos em detecções e consultas de caça que um SOC roda no Sentinel e no Defender, instalamos num laboratório e corrigimos o que falhou ali.

**Em termos técnicos:**

- **Comportamento em vez de listas de indicadores:** cadence de máquina e rajadas de ferramentas, replay de token de usuário entre dispositivos, uso de identidade de nuvem depois de SSRF, adulteração de credencial federada, cadeias de processos do worker web e decoys.
- **Evidência antes do P1:** na regra e no hunt de cadeia de ataque (regra 10, hunt 16), uma cadeia só é P1 quando a mesma identidade, processo ou sessão a liga; vínculo só por IP é pista P2. Exceções: a regra 02 liga o marcador do ataque e as leituras de segredo por IP em 60 minutos, e a conclusão do workbook e o resumo do Teams ainda mostram como P1 todo sign-in bem-sucedido por Device Code e cadeias longas ligadas só por IP.
- **Controle de ruído:** a regra só alerta sobre evidência ingerida desde a execução anterior; as watchlists descrevem os seus endereços de saída, máquinas de analistas e decoys.
- **Falhas silenciosas:** `union isfuzzy=true` mantém a consulta de pé quando falta uma tabela e também esconde uma parte quebrada. Rodamos as partes num workspace e conferimos os nomes de coluna com o esquema real; assim achamos partes que não devolviam nada sem erro nenhum.
- **Superfície externa:** exposição do Defender EASM comparada exportação a exportação, CVEs exploradas do CISA KEV e o grafo de exposição do Defender, para mostrar qual porta aberta leva a um ativo crítico.
- **Verificação:** testes offline regeram o pacote e o comparam byte a byte com as fontes; as consultas rodam num workspace de laboratório isolado; dados de teste provam a lógica do EASM; um revisor de IA independente, de outra família de modelo, ataca o desenho. Versão 3.5.2: implantada sobre a anterior num workspace de laboratório isolado, onde as 15 regras continuaram habilitadas e rodaram sem falha, as consultas do Defender XDR alteradas desde a 3.5.0 rodaram e o playbook de revogação removeu só o segredo de teste citado no alerta; nada foi testado contra um ataque real. A versão 3.5.3 muda só esse playbook: a nova tentativa depois do HTTP 409 foi testada no mesmo laboratório com vários segredos; os caminhos de falha foram conferidos offline, e o Azure aceitou o modelo. A solução proposta ao Content Hub (3.5.1) foi conferida com as ferramentas oficiais do Azure-Sentinel.

**Construído sobre trabalho público.** As consultas e regras citam as fontes. As principais:

| Tema | Fontes |
|---|---|
| Invasões com agentes de IA | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/25/what-defenders-need-to-know-artex-agentic-ai-framework-threat-actors-abuse/), [Google Threat Intelligence](https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks), [Sophos](https://www.sophos.com/en-us/blog/backstage-at-an-artex-financial-campaign), [NVISO](https://blog.nviso.eu/2026/11/23/artex-fog0003-zqagent-backdoor), [CISA](https://www.cisa.gov/news-events/alerts/2026/11/30/defending-against-malicious-use-agentic-offensive-frameworks) |
| Exploração de ASP.NET e IIS | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/12/11/critical-asp-net-iis-vulnerabilities-exploitation-mitigation-microsoft-defender-guidance/), [CISA](https://www.cisa.gov/news-events/alerts/2026/12/10/critical-vulnerabilities-impacting-aspnet-and-net-framework-require-immediate-patching), [Huntress](https://www.huntress.com/blog/nemesiis-exploitation-iis-aspnet), [Unit 42](https://unit42.paloaltonetworks.com/nemesiis-cve-2026-142748) |
| Identidade e tokens | [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/04/06/ai-enabled-device-code-phishing-campaign-april-2026), [Huntress](https://www.huntress.com/blog/device-code-phishing-m365-registrations), [Cisco Talos](https://blog.talosintelligence.com/artoken-inside-an-eviltokens-affiliate-panel-targeting-microsoft-365), [FBI IC3](https://www.ic3.gov/PSA/2026/PSA261205) |
| CI/CD e segredos | [StepSecurity](https://www.stepsecurity.io/blog/wfx-phantom-the-github-actions-secret-stealer), [Wiz](https://www.wiz.io/blog/gheist-attempted-scaled-abuse-of-stolen-github-tokens-stumbles), [Microsoft](https://www.microsoft.com/en-us/security/blog/2026/11/05/threat-actors-use-agentic-ai-tooling-to-find-and-abuse-exposed-secrets) |
| Superfície externa | [Data connections do Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections), [Azure/MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions), [mr-mongo/MDEASM](https://github.com/mr-mongo/MDEASM), [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog), [Exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph) |
| Técnicas | [MITRE ATT&CK](https://attack.mitre.org/), [OWASP GenAI Security Project](https://genai.owasp.org/) |

## Versões

| Versão | Data | O que mudou |
|---|---|---|
| **3.5.3** (atual) | 01/01/2027 | Só o playbook de revogação: tenta de novo quando o Microsoft Graph recusa uma remoção com HTTP 409, e a execução falha quando um client secret pode continuar ativo. |
| 3.5.2 | 30/12/2026 | Origens IPv6 públicas passam a ser vistas, identidades são agrupadas pelo id, operações que falharam não contam e uma cadeia posterior no AKS não fica mais escondida; traz um [manual](MANUAL-PT.md) com adaptador de eventos de processo para outros EDRs. |
| 3.5.1 | 29/12/2026 | Correções da revisão do Content Hub; o playbook de revogação de segredo passa a ser implantado. |
| 3.5.0 | 28/12/2026 | Microsoft Graph API: 4 regras, uma consulta de caça e o playbook de revogação. |
| 3.4 | 28/12/2026 | Superfície externa com Defender EASM: regra, caça, grafo de intrusão e workbook. |
| 3.3 | 27 e 28/12/2026 | Pacote completo: watchlists, resumo no Teams, caças e detecções do Defender, inglês e português. |
| 3.2 | 23 a 27/12/2026 | Primeiras versões, a partir do workbook ANTI-ARTEX 8.0 (não publicadas). |

Histórico completo: [notas de versão](Solutions/ANTI-ARTEX/ReleaseNotes.md) (em inglês).

## Autor e contato

Criado e mantido por **Rafael França** ([@rfranca777](https://github.com/rfranca777)). O desenvolvimento usou agentes de IA do GitHub Copilot em papéis separados (construção, checagem adversária e revisão por outro modelo), com as decisões do autor. Dúvidas, falsos positivos e ideias: [abra uma issue](https://github.com/rfranca777/anti-artex/issues). Projeto da comunidade, sem suporte oficial.

## O que tem neste repositório

| Caminho | O que é |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | Esta página, em inglês e português. |
| [MANUAL.md](MANUAL.md), [MANUAL-PT.md](MANUAL-PT.md) | Instalação passo a passo, nomes de tabela e outros EDRs, o que cada regra faz e como estender. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Cada regra, consulta e workbook, o que procura e o arquivo. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Ruído, limites conhecidos, watchlists, playbook, detecções, atualização e remoção. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | A solução: o pacote que você implanta e o arquivo de cada item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (o que é implantado), `createUiDefinition.json` (o formulário do portal) e `3.5.3.zip` (os dois). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Histórico de versões (em inglês). |
| [coverage/](coverage/) | Para cada cenário de ataque: fonte de dados, tabela, licença e custo. |
| [images/](images/) | Os prints desta página, com nomes de exemplo. |

## Limites

- Uma consulta só enxerga os dados que você conectou, e ausência de resultado não prova que nada aconteceu.
- Teste primeiro num workspace de laboratório ou piloto: não foi validado contra ataques reais em produção.
- Leia os [limites conhecidos](GUIA.md#limites-conhecidos) e [como evitar ruído](GUIA.md#como-evitar-ruído) para ajustar as regras ao seu ambiente.
