# Conecte seus equipamentos e ferramentas de terceiros

[Página inicial](LEIA-ME.md) | [English](DATA-SOURCES.md) | [Guia](GUIA.md) | [Catálogo](CATALOGO.md)

As regras, consultas de caça e workbooks leem tabelas padrão do Microsoft Sentinel. Um produto que ainda não está lá (um firewall, um servidor web, um EDR ou um appliance com formato próprio) entra por um dos caminhos abaixo. Comece pelo primeiro: o primeiro caminho que serve para o seu produto é o que dá menos trabalho.

## Qual caminho

| Seu produto | Caminho | Mudança no conteúdo |
|---|---|---|
| Envia CEF ou syslog (a maioria dos firewalls, proxies, WAFs, VPNs e appliances) | [A. CEF ou syslog](#a-cef-ou-syslog) | Nenhuma |
| Tem API ou arquivo de log, mas não CEF | [B. Gravar em uma tabela padrão](#b-gravar-em-uma-tabela-padrão) | Nenhuma |
| Já grava uma tabela própria (em geral terminada em `_CL`), por exemplo por uma solução do fabricante na Content hub | [C. Mapear no workbook](#c-mapear-no-workbook) e [D. Adaptar uma regra ou consulta](#d-adaptar-uma-regra-ou-consulta) | Workbook: só configuração. Regras e consultas: mudança de uma linha |

## O que o conteúdo já lê

| Fonte | Tabelas | Quem usa |
|---|---|---|
| Firewalls, proxies e WAFs em CEF | `CommonSecurityLog` | Regras 03 e 10, consultas de caça, workbooks |
| Servidores Linux e appliances em syslog | `Syslog` | Consulta de caça H02-04 |
| Servidores web (IIS) | `W3CIISLog` | Regras 02, 03, 06 e 10, consultas de caça, workbooks |
| Máquinas e identidades (Microsoft Defender XDR) | `Device...`, `Identity...`, `Alert...` | Regras, consultas de caça, workbooks |
| Microsoft Entra ID | `SigninLogs`, `AuditLogs`, `AAD...SignInLogs` | Regras, consultas de caça, workbooks |
| Azure | `AzureActivity`, Key Vault, Storage, Application Gateway, AKS, auditoria SQL | Regras, consultas de caça, workbooks |
| AWS | `AWSCloudTrail`, `AWSGuardDuty` | Regras, consultas de caça, workbooks |
| GitHub e Azure DevOps | tabelas de auditoria do GitHub (legada, V2, V3), `AzureDevOpsAuditing` | Regras, consultas de caça, workbooks |
| EDR de terceiros | sua tabela | Workbooks e consulta de caça 09; regras 01, 02, 06, 08 e 10 com a [função ProcessEventsAll](MANUAL-PT.md#outro-edr-ou-sem-microsoft-defender-for-endpoint) |
| Superfície externa (Microsoft Defender EASM) | `Easm..._CL` | Regra, consultas de caça, workbook |

O [catálogo](CATALOGO.md) mostra os dados que cada item precisa.

Confira o que está chegando, em **Logs**:

```kusto
union withsource=Tabela isfuzzy=true CommonSecurityLog, Syslog, W3CIISLog, SecurityEvent, AzureActivity, SigninLogs, AWSCloudTrail
| where TimeGenerated > ago(1d)
| summarize Linhas = count(), UltimoRegistro = max(TimeGenerated) by Tabela
```

Esta consulta confere só essas sete tabelas; a que faltar no resultado não recebeu dados no último dia. As detecções que dependem dela ficam em silêncio, o que não é o mesmo que estar limpo. Para outras fontes, como os logs do Graph ou o EASM, rode com os nomes das tabelas delas.

## A. CEF ou syslog

Sem mudar consulta: os dados caem em `CommonSecurityLog` ou `Syslog`, que o conteúdo já lê.

1. Na **Content hub**, instale **Common Event Format** ou **Syslog**. Cada um traz o conector pelo Azure Monitor Agent ([visão geral](https://learn.microsoft.com/azure/sentinel/cef-syslog-ama-overview)).
2. Abra o conector **Common Event Format (CEF) via AMA** (ou **Syslog via AMA**), crie a regra de coleta de dados e escolha um encaminhador Linux. Rode no encaminhador o comando de instalação que a página do conector mostra ([passos](https://learn.microsoft.com/azure/sentinel/connect-cef-syslog-ama)).
3. Aponte o appliance para o encaminhador, seguindo o guia do fabricante para CEF ou syslog.
4. Confira quais colunas o produto preenche:

```kusto
CommonSecurityLog
| where TimeGenerated > ago(1d)
| summarize Linhas = count(), IpOrigem = countif(isnotempty(SourceIP)), IpDestino = countif(isnotempty(DestinationIP)),
    Host = countif(isnotempty(DestinationHostName)), URL = countif(isnotempty(RequestURL)) by DeviceVendor, DeviceProduct
```

O conteúdo usa `SourceIP`, `DestinationIP`, `DestinationHostName`, `DestinationPort`, `SourceHostName`, `RequestURL`, `AdditionalExtensions` e `FlexNumber1` (código HTTP). Coluna zerada quer dizer que as detecções que dependem dela não casam com esse produto: mude o formato de log dele ou use o caminho B.

## B. Gravar em uma tabela padrão

Também sem mudar consulta. `CommonSecurityLog` e `Syslog` aceitam a [Logs Ingestion API](https://learn.microsoft.com/azure/azure-monitor/logs/logs-ingestion-api-overview) ([suporte por tabela](https://learn.microsoft.com/azure/azure-monitor/reference/tables-features)). Um script, um Logic App ou o próprio produto envia JSON para uma regra de coleta de dados (DCR), e a transformação da regra grava as colunas padrão. Exemplo de transformação para a API de um firewall:

```kusto
source
| project TimeGenerated = todatetime(timestamp), DeviceVendor = "Contoso", DeviceProduct = "Firewall",
    SourceIP = src, DestinationIP = dst, DestinationHostName = host, DestinationPort = toint(dport),
    RequestURL = url, DeviceAction = action, FlexNumber1 = toint(status)
```

Na DCR, o stream de entrada declara os campos do seu JSON (`timestamp`, `src`, `dst` e assim por diante) e o stream de saída é `Microsoft-CommonSecurityLog`. A identidade que envia os dados precisa do papel **Monitoring Metrics Publisher** na DCR. Configuração completa: [Logs Ingestion API](https://learn.microsoft.com/azure/azure-monitor/logs/logs-ingestion-api-overview).

## C. Mapear no workbook

Sem editar consulta. Abra o workbook **Anti-ARTEX: Agentic Offensive Frameworks Defense** e use **Ambientes conectados** (Connected environments):

- **Personalizar EDR de terceiros**: escolha o produto e o workbook preenche tabela e colunas:

| EDR | Tabela | Host | Processo | Linha de comando | Nome da detecção |
|---|---|---|---|---|---|
| CrowdStrike Falcon Data Replicator | `CrowdStrike_Process_Events_CL` | `aid` | `ImageFileName` | `CommandLine` | none |
| CrowdStrike Falcon API | `CrowdStrikeAlerts` | `AgentId` | `Filename` | `Cmdline` | `DisplayName` |
| SentinelOne | `SentinelOneThreats_CL` | `AgentComputerName` | `FileDisplayName` | `ProcessArguments` | `ThreatName` |
| Trend Vision One | `TrendAI_XDR_OAT_V2_CL` | `detail_endpointHostName_s` | `detail_objectName_s` | `detail_objectCmd_s` | `filters_s` |
| Eventos de processo ASIM | `ASimProcessEventLogs` | `DvcHostname` | `TargetProcessName` | `TargetProcessCommandLine` | `ThreatName` |
| Personalizado | os seus | os seus | os seus | os seus | os seus |

  São os valores que o workbook traz prontos. Versões de conector mudam nomes de coluna: confira os seus com `SuaTabela | getschema` e corrija os campos que forem diferentes.

- **Personalizar tabelas AWS**: outros nomes para as tabelas do CloudTrail e do GuardDuty.
- **Personalizar tabelas, IPs de saída e watchlists**: IPs do seu proxy ou balanceador, nomes das watchlists, ID esperado do Front Door, janela da cadeia e outros nomes para as tabelas web, de auditoria SQL e do GitHub. Para acrescentar servidores web além do IIS, aponte a tabela web para a sua função adaptadora (abaixo).

## Funções adaptadoras

Um adaptador é uma [função salva](https://learn.microsoft.com/azure/azure-monitor/logs/functions) que devolve a tabela padrão mais as linhas do seu produto, renomeadas para as colunas padrão. Escreva uma vez, uma por tipo de dado (**Logs** > **Save** > **Save as function**), e use o nome dela onde vai o nome da tabela. Troque as colunas do lado direito pelas suas.

Servidores web: IIS mais, por exemplo, nginx. Salvo como `WebLogsAll`:

```kusto
union isfuzzy=true W3CIISLog, (Nginx_CL
    | project TimeGenerated, Computer = tostring(host_s), sSiteName = tostring(host_s), cIP = tostring(client_ip_s),
        csMethod = tostring(method_s), csUriStem = tostring(path_s), csUriQuery = tostring(query_s),
        csUserAgent = tostring(user_agent_s), scStatus = tostring(status_d))
```

Firewalls: CEF mais um produto com tabela própria. Salvo como `FirewallLogsAll`:

```kusto
union isfuzzy=true CommonSecurityLog, (MeuFirewall_CL
    | project TimeGenerated, DeviceVendor = "Contoso", DeviceProduct = "Firewall", SourceIP = tostring(src_s),
        DestinationIP = tostring(dst_s), DestinationHostName = tostring(dst_host_s), DestinationPort = toint(dport_d),
        SourceHostName = "", RequestURL = tostring(url_s), AdditionalExtensions = "", FlexNumber1 = toint(status_d))
```

Mantenha os tipos (`tostring`, `toint`): com tipo diferente, o `union` cria uma segunda coluna (por exemplo `DestinationPort_real`) e as detecções podem perder linhas sem erro nenhum. Confira o resultado com `| getschema`. Para mais produtos, acrescente mais partes no mesmo `union`.

## D. Adaptar uma regra ou consulta

Regras e consultas de caça leem nomes de tabela fixos. Para usar um adaptador, a única mudança é o nome:

1. **Analytics** > **Rule templates** > a regra ANTI-ARTEX > **Create rule** ([passos](https://learn.microsoft.com/azure/sentinel/create-analytics-rule-from-template)). Dê um nome novo, por exemplo `ANTI-ARTEX custom: acesso ao serviço de metadados`. Se **Create rule** não estiver disponível porque uma fonte do modelo não está conectada, use **Create** > **Scheduled query rule** e copie a consulta e as configurações do [arquivo da regra](Solutions/ANTI-ARTEX/Analytic%20Rules).
2. Em **Set rule logic**, troque `(W3CIISLog` por `(WebLogsAll` e `(CommonSecurityLog` por `(FirewallLogsAll` (mantenha o parêntese).
3. Rode a consulta uma vez, crie a regra e desative a original, para um mesmo evento não gerar dois alertas.

Numa consulta de caça, copie para **Logs**, faça a mesma mudança e salve como nova consulta.

Com linhas fictícias nesses dois adaptadores, num workspace de demonstração do Log Analytics, a regra 03 (acesso ao serviço de metadados da nuvem) alertou para cada fonte. Teste com os seus dados antes de confiar.

**EDR de terceiros na consulta de caça 09.** Troque `let EdrVendor = "none";` por `let EdrVendor = "custom";`, troque `NoEdrTable_CL` pela sua tabela e, nas quatro linhas seguintes, troque `"none"` pelas suas colunas, nesta ordem: host, processo, linha de comando, nome da detecção.

**Antes de atualizar.** Fazer o deploy de novo com **Create the analytics rules enabled** marcado religa as regras originais ao lado das suas cópias, que têm ID próprio. Desmarque essa opção antes do deploy; se elas já religaram, desative em **Active rules**.

## O que não é coberto

- Provedores de identidade além do Microsoft Entra ID (por exemplo Okta) e Google Cloud não são lidos: use a solução do fabricante na Content hub.
- EDRs além do Microsoft Defender alimentam os workbooks e a consulta de caça 09 sem ajuste. Para as regras agendadas 01, 02, 06, 08 e 10, use a [função ProcessEventsAll](MANUAL-PT.md#outro-edr-ou-sem-microsoft-defender-for-endpoint) do manual.

## Se algo não mostrar nada

| O que você vê | O que significa |
|---|---|
| Um painel ou consulta diz que não há dados | A tabela falta ou está vazia: confira o conector e o nome da tabela |
| Uma regra nunca alerta | Rode a consulta dela em **Logs**; confira as colunas no passo 4 do caminho A e os tipos do adaptador |
