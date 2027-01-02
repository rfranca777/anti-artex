# Manual do ANTI-ARTEX: instale, conecte seus dados e entenda cada regra

[Página inicial](LEIA-ME.md) | [English](MANUAL.md) | [Catálogo](CATALOGO.md) | [Guia](GUIA.md)

Versão 3.5.3. Projeto da comunidade, não é produto Microsoft e não tem suporte oficial.

## 1. Antes de começar

Você precisa de um workspace do Microsoft Sentinel e do papel **Microsoft Sentinel Contributor** no grupo de recursos dele. A solução não traz conector de dados: ela lê o que você já coleta. Uma fonte que falta não traz resultado nas consultas dela; o resto continua funcionando.

| Conecte | Regras que leem |
|---|---|
| Microsoft Defender XDR (tabelas Device) | 01, 02, 03, 06, 08, 10 |
| Logs de entrada e de auditoria do Microsoft Entra ID | 04, 06, 07, 09, 13, 15 |
| Entradas de service principal e de identidade gerenciada | 02, 03, 15 |
| Microsoft Graph activity logs (Entra ID P1 ou P2) | 09, 12, 14 |
| Atividade do Office 365 e eventos de risco do Entra ID Protection | 09 |
| Logs web: IIS, App Service, Application Gateway | 02, 03, 06, 10 |
| Firewalls, proxies e WAFs em CEF | 03, 10 |
| Eventos de segurança do Windows (criação de processo, 4688) | 10 |
| Azure Activity, diagnósticos de Key Vault, AKS e Azure SQL | 02, 05, 07, 08, 09, 10 |
| AWS CloudTrail e GuardDuty, auditoria do GitHub | 02, 04, 05 |
| Defender External Attack Surface Management (EASM) | 11 |

## 2. Instale, passo a passo

### Por este repositório

1. Selecione **Deploy to Azure** na [página inicial](LEIA-ME.md) e entre.
2. Escolha a assinatura, o grupo de recursos do seu workspace e o workspace.
3. Mantenha **Create the analytics rules enabled** para as regras já começarem a trabalhar, ou desmarque para ficar só com os modelos.
4. **Review + create** e depois **Create**. A [página inicial](LEIA-ME.md) mostra cada tela.

### Pelo Content Hub (depois que a solução for publicada lá)

Instalar uma solução do Content Hub adiciona modelos; não cria regras ativas ([como o Content Hub funciona](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy)).

1. No Microsoft Sentinel, abra **Content hub**, procure **ANTI-ARTEX** e selecione **Install**.
2. Abra **Analytics** > **Rule templates**, procure **ANTI-ARTEX**, selecione uma regra e escolha **Create rule**, depois **Review + create**. Repita para as regras que você quer.
3. Abra **Workbooks** > **Templates**, procure **ANTI-ARTEX** e use **Save** nos que você quer.
4. Abra **Hunting** > **Queries** e procure **ANTI-ARTEX**. As que têm **XDR** no nome rodam no portal Defender, em **Advanced hunting**, com o workspace conectado ao Defender.
5. Playbooks: **Automation** > **Playbook templates**. As watchlists são modelos separados na pasta da solução, desligadas até você implantar.

### Depois de instalar, confira

Rode em **Logs**. Mostra quais das suas fontes mandaram dados no último dia:

```kusto
union withsource=TableName isfuzzy=true DeviceProcessEvents, SigninLogs, AuditLogs, AADServicePrincipalSignInLogs, MicrosoftGraphActivityLogs, W3CIISLog, CommonSecurityLog, AzureActivity, AWSCloudTrail
| where TimeGenerated > ago(1d)
| summarize Rows = count(), LastRecord = max(TimeGenerated) by TableName
```

## 3. Seus produtos: nomes de tabela

### Firewalls, proxies e WAFs

Produtos que enviam **CEF** caem na tabela padrão `CommonSecurityLog`, que as regras 03 e 10, as consultas de caça e os workbooks leem. Nada a configurar. Palo Alto Networks e Fortinet FortiGate, por exemplo, têm soluções no Content Hub que gravam ali. Confira o que cada produto preenche:

```kusto
CommonSecurityLog
| where TimeGenerated > ago(1d)
| summarize Rows = count(), SourceIP = countif(isnotempty(SourceIP)), URL = countif(isnotempty(RequestURL)) by DeviceVendor, DeviceProduct
```

Um produto que grava tabela própria (muitas vezes terminada em `_CL`) precisa de um pequeno adaptador: veja [conecte seus appliances e ferramentas de terceiros](FONTES-DE-DADOS.md), com os adaptadores para firewalls e servidores web.

### Outro EDR, ou sem Microsoft Defender for Endpoint

As regras 01, 02, 06, 08 e 10 e cerca de metade das consultas de caça leem eventos de processo. O que cada produto manda para o Sentinel muda o que elas enxergam:

| Produto | Tabela no Sentinel | O que as regras recebem |
|---|---|---|
| CrowdStrike Falcon Data Replicator | `CrowdStrike_Process_Events_CL` | Todo início de processo; a máquina aparece pelo id do sensor (`aid`) |
| VMware Carbon Black Cloud | `ASimProcessEventLogs` (conector S3) ou `CarbonBlackEvents_CL` (clássico) | Todo evento de processo |
| SentinelOne | `SentinelOne_CL` (conector clássico) | Só as criações de processo que o SentinelOne alertou |
| Trend Vision One | `TrendAI_XDR_OAT_V2_CL` ou `TrendMicro_XDR_OAT_CL` (clássico) | Só os eventos que o Vision One sinalizou (técnicas de ataque observadas) |

Os conectores novos do SentinelOne gravam tabelas próprias de alertas e atividades, que não alimentam estas regras; para eles, use o workbook.

**Workbooks:** não precisa editar consulta. No workbook principal, **Ambientes conectados** > **Personalizar EDR de terceiros**: escolha seu produto.

**Regras:** salve esta função uma vez e aponte as regras para ela. Ela acrescenta CrowdStrike, Trend Vision One e, pelo parser de processos da própria Microsoft ([`_Im_ProcessCreate`](https://learn.microsoft.com/en-us/azure/sentinel/normalization-schema-process-event)), SentinelOne, Carbon Black e qualquer produto que já esteja nas tabelas de processo do ASIM.

1. Em **Logs**, cole a consulta, selecione **Save** > **Save as function** e dê o nome `ProcessEventsAll`.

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

2. Abra o modelo da regra 01, 02, 06, 08 ou 10, selecione **Create rule** e dê outro nome, por exemplo `ANTI-ARTEX custom: tool bursts`. Se **Create rule** estiver indisponível porque uma fonte não está conectada, selecione **Create** > **Scheduled query rule** e copie a consulta e as configurações do [arquivo da regra](Solutions/ANTI-ARTEX/Analytic%20Rules).
3. Em **Set rule logic**, troque cada `(DeviceProcessEvents` por `(ProcessEventsAll`. Mantenha o parêntese.
4. Rode a consulta uma vez, crie a regra e desative a original, para um evento não alertar duas vezes. Ao implantar a solução de novo, desmarque **Create the analytics rules enabled**, ou as originais voltam a ligar.

Com dados de terceiros, a regra 01 dá P2 (pistas): não há como provar que as duas ações vieram do mesmo processo de trabalho do IIS. Eventos de rede e de arquivo de EDRs de terceiros não são mapeados; o CEF do firewall cobre parte da rede. Sem nenhum EDR? A regra 10 já lê os eventos 4688 do Windows (ligue a auditoria de linha de comando).

A função foi testada com linhas de exemplo num workspace de demonstração e num workspace de laboratório, onde devolveu todas as linhas de processo do Microsoft Defender e uma regra criada com ela rodou; não foi testada com um conector real de fornecedor. Confira suas colunas com `SuaTabela | getschema` e rode a consulta da regra uma vez antes de confiar nela. Um aviso sobre tabelas que o seu workspace não tem é esperado: essas partes são ignoradas.

### Outros nomes

Tabelas da AWS, do servidor web, da auditoria do SQL, do GitHub, IPs de saída e nomes de watchlist mudam no workbook principal, em **Ambientes conectados**. As regras usam os nomes padrão.

## 4. As 15 regras

A severidade é por alerta: um achado P1 chega como High e uma pista P2 como Medium, salvo onde indicado. Cada regra, com consulta e dados, está no [catálogo](CATALOGO.md).

### 01. NemesIIS, o worm Autohunt e persistência por módulo do IIS

- **Dispara quando:** o processo do IIS (`w3wp.exe`) compilou (`vbc.exe`) ou carregou uma DLL `App_Web` compilada do ASP.NET e também abriu um shell ou ferramenta de download (P1 quando o mesmo processo fez as duas coisas, nessa ordem); o worm Autohunt mostra o marcador dele, ou dois ou mais dos sinais (exclusões no Defender, tarefas agendadas novas, um processo alcançando 25 ou mais alvos numa porta); ou um módulo do IIS é instalado ou o `applicationHost.config` muda (P1 quando os dois).
- **Dados e agenda:** tabelas de dispositivo do Defender XDR; a cada hora, últimas 6 horas.
- **Primeiro passo:** isole o servidor, aplique as correções do .NET e do IIS, troque a machineKey, procure web shells.
- **Para estender:** exclua suas contas de implantação; acrescente os processos filhos normais dos seus pools.

### 02. Ritmo de agente, rajada de ferramentas e leitura em massa de segredos

- **Dispara quando:** um IP web pede 20 ou mais caminhos com 10 ou mais erros e 3 ou mais sucessos, ou faz 3 ou mais pedidos com ao menos um levando um marcador público do ARTEX; 3 ou mais ferramentas ofensivas (ou o nome de um framework de agente) rodam numa máquina em 15 minutos; um service principal entra em 3 ou mais recursos com 3 ou mais falhas e ao menos um sucesso; ou uma identidade faz 15 ou mais leituras de segredo, ou envia 15 ou mais comandos SSM (P1 com 40 ou mais e o marcador do mesmo IP).
- **Dados e agenda:** logs web, DeviceProcessEvents, entradas de service principal, diagnóstico do Key Vault, CloudTrail; a cada hora, últimas 3 horas.
- **Primeiro passo:** confirme com o seu red team; se não foi aprovado, isole a máquina ou bloqueie o IP e troque os segredos lidos.
- **Para estender:** acrescente suas ferramentas na lista; exclua seus scanners.

### 03. Consulta ao serviço de metadados e identidade gerenciada de IP novo

- **Dispara quando:** logs web ou de servidor mostram pedidos ao endereço de metadados da nuvem (tentativa P2); ou uma identidade gerenciada entra de um IP não visto para ela em 14 dias (P1 quando esse IP antes consultou o serviço de metadados do app com o mesmo nome).
- **Dados e agenda:** logs web, CEF, DeviceNetworkEvents, entradas de identidade gerenciada; a cada hora.
- **Primeiro passo:** revogue os papéis da identidade, corrija o SSRF, troque o que ela conseguia ler.
- **Ruído conhecido:** uma identidade gerenciada nova ainda não tem histórico, então as primeiras entradas dela podem alertar. Se você a criou de propósito, feche o alerta.
- **Para estender:** acrescente os endereços de metadados das outras nuvens que você usa.

### 04. Adulteração no GitHub, credenciais federadas e identidade web na AWS

- **Dispara quando:** um mesmo usuário do GitHub muda controles (proteção de branch, workflows, membros, segredos, runners) e apaga ou cancela execuções, apaga uma branch ou fecha um pull request em cerca de 3 horas e meia (ou faz 3 ou mais mudanças de controle); uma credencial federada ou segredo de aplicativo muda no Entra ID; ou um `AssumeRoleWithWebIdentity` da AWS vem de IP novo.
- **Dados e agenda:** tabelas de auditoria do GitHub, AuditLogs, CloudTrail; a cada hora.
- **Primeiro passo:** confirme a mudança, revogue tokens, restaure as proteções.
- **Para estender:** liste suas contas de automação para reduzir ruído.

### 05. Persistência e apagamento de logs no plano de controle do Azure e da AWS

- **Dispara quando:** atribuições de papel, `listKeys`, RunCommand, perfil de publicação ou política de acesso de Key Vault têm sucesso (P2; P1 quando quem fez ganhou um papel e o usou naquele escopo em até 60 minutos); configurações de diagnóstico ou workspaces de log são apagados (P1); um pod privilegiado é criado no AKS (P1; tentativa recusada é P2); ou a AWS mostra comandos SSM ou persistência em IAM (P2, P1 quando os dois), CloudTrail parado ou apagado (P1) ou um achado do GuardDuty de severidade 7 ou mais (P1).
- **Dados e agenda:** AzureActivity, auditoria do AKS, CloudTrail, GuardDuty; a cada hora, últimas 3 horas.
- **Primeiro passo:** confira o chamado de mudança; se não houver, revogue a credencial de quem fez e restaure os logs.
- **Para estender:** libere seus pipelines de infraestrutura numa lista.

### 06. Toque em isca

- **Dispara quando:** qualquer coisa entra com, altera, pede ou digita uma isca que você listou na watchlist `ARTEX_Decoys`. Um caminho de isca visto só numa linha de comando é P2. Sem a watchlist, nunca alerta.
- **Dados e agenda:** logs de entrada, de auditoria e web, DeviceProcessEvents; a cada 15 minutos.
- **Primeiro passo:** trate como hostil: nenhum usuário legítimo toca numa isca.
- **Para estender:** acrescente contas de administrador falsas, caminhos de API falsos e nomes de arquivos de segredo falsos, o tipo de isca que um atacante automatizado tenta usar.

### 07. Uso depois da contenção, credencial com papel, Device Code

- **Dispara quando:** um usuário age mais de 2 minutos depois de ter as sessões revogadas, a senha trocada ou a conta desativada; a mesma pessoa adiciona uma credencial e um papel ou permissão em até 60 minutos, em qualquer ordem (P1 quando os dois no mesmo objeto, credencial primeiro); ou uma entrada por Device Code tem sucesso (P1 quando o Entra ID Protection marca risco).
- **Dados e agenda:** AuditLogs, SigninLogs, AzureActivity, diagnóstico do Key Vault; a cada 15 minutos.
- **Primeiro passo:** revogue as sessões de novo, revise os tokens e a credencial nova.
- **Para estender:** bloqueie o Device Code com Acesso Condicional onde ninguém precisa dele.

### 08. Execução em memória no Linux e shell aberto pelo SQL Server

- **Dispara quando:** um processo Linux roda da memória (`memfd`), ou mostra dois ou mais sinais: rodar de `/tmp` ou `/dev/shm`, persistência nova em systemd ou cron, conexão de saída para IP público a partir dessas pastas (P1 com dois ou mais); o SQL Server abre um shell ou ferramenta administrativa (P1); ou a auditoria do SQL mostra um `xp_cmdshell`, `sp_configure` ou comando de linked server bem-sucedido (P1 junto de uma conexão de saída do SQL Server).
- **Dados e agenda:** tabelas de dispositivo, auditoria do SQL; a cada 15 minutos.
- **Primeiro passo:** isole a máquina, colete o processo e a persistência, desligue o `xp_cmdshell`.
- **Para estender:** envie a auditoria do SQL de todo servidor exposto à web.

### 09. Roubo e reuso de token de usuário

- **Dispara quando:** um mesmo token é usado de 2 ou mais redes com outro dispositivo, mudança de navegador para script, ou outra operadora ou país; uma sessão passa para um dispositivo novo ou de um gerenciado para um não gerenciado (só um sistema operacional novo é P2); ou o Entra ID reporta token anômalo.
- **Dados e agenda:** entradas interativas e não interativas, atividade do Graph, atividade do Office, eventos do Identity Protection; a cada 15 minutos, último dia.
- **Primeiro passo:** revogue as sessões, force nova entrada, veja o que o token fez.
- **Para estender:** liste seus endereços de VPN e proxy na watchlist `EgressIPs`.

### 10. Super regra: ritmo de máquina, modelos de IA e caminho de ataque

- **Dispara quando:** uma máquina ou origem web mostra ritmo de máquina (P2); em 15 minutos uma máquina roda artefatos de framework de ataque, configurações de varredura feitas para não chamar atenção, 4 ou mais ferramentas ofensivas, linhas de comando de agente de IA junto de ferramentas, ou pausas repetidas entre comandos de ferramentas; uma máquina chama provedores de modelos de IA enquanto roda ferramentas (2 provedores e 2 ferramentas, ou 10 chamadas em 30 minutos e 3 ferramentas); uma máquina chama 3 provedores 15 vezes ou mais em 30 minutos, com ou sem ferramentas; ou a mesma entidade passa por 3 ou mais estágios (reconhecimento, sondagem, credenciais, execução, impacto na nuvem) em cerca de uma hora (P1 quando uma máquina os faz em ordem).
- **Dados e agenda:** eventos de processo, logs web, CEF, DeviceNetworkEvents, AzureActivity; a cada 15 minutos, últimas 2 horas.
- **Primeiro passo:** contenha a máquina, revogue os tokens e as chaves dela.
- **Para estender:** acrescente seus endereços de proxy em `EgressIPs`.

### 11. Nova exposição externa (Defender EASM)

- **Dispara quando:** comparado com a exportação anterior, um ativo exposto à internet mostra um achado High novo, uma porta de administração ou de banco de dados recém-aberta ou um componente com CVE da lista de explorados da CISA (P1, High). Os demais são Medium.
- **Dados e agenda:** conexão de dados do Defender EASM; a cada hora.
- **Primeiro passo:** feche a porta ou corrija; se precisa ficar no ar, restrinja quem chega nela.
- **Para estender:** acrescente suas portas de risco na lista.

### 12. Rajada de pedidos negados no Microsoft Graph

- **Dispara quando:** uma identidade recebe 100 ou mais respostas 401 ou 403 em 15 minutos (Medium com 5 ou mais endpoints, senão Low).
- **Dados e agenda:** Microsoft Graph activity logs; a cada hora.
- **Primeiro passo:** pergunte ao dono do aplicativo; se ninguém conhece, revogue os segredos dele.
- **Para estender:** suba o limite para integrações barulhentas conhecidas.

### 13. Segredo ou certificado novo em um aplicativo

- **Dispara quando:** uma credencial é adicionada a um aplicativo ou service principal. Um alerta por chave, com os ids que o playbook de revogação precisa. Severidade Medium.
- **Dados e agenda:** AuditLogs; a cada hora.
- **Primeiro passo:** se ninguém esperava, rode o playbook de revogação pelo incidente ([como](API-GRAPH.md#como-revogar)).
- **Ruído conhecido:** criar uma identidade gerenciada (VM, Logic App, Function) pode gerar este alerta, porque o Azure registra o certificado dela ("Added by Managed Service Identity (Add service principal)"). Confirme que o objeto é uma [identidade gerenciada](https://learn.microsoft.com/pt-br/entra/identity/managed-identities-azure-resources/how-to-view-managed-identity-service-principal) que você esperava e feche.
- **Para estender:** coloque seu pipeline de rotação em `ExpectedInitiators`. Se você também usa a regra "NRT New access credential added" da Microsoft, espere dois alertas.

### 14. Leitura de dados sensíveis no Graph muito acima do normal

- **Dispara quando:** um aplicativo agindo sem usuário lê e-mail, arquivos, sites, chats ou objetos do diretório 500 ou mais vezes em uma hora e ao menos 3 vezes a maior hora dos 12 dias anteriores, tendo lido em ao menos 7 desses dias. Severidade Medium.
- **Dados e agenda:** Graph activity logs; a cada hora, referência de 14 dias.
- **Primeiro passo:** pergunte ao dono; sem explicação, revogue e reduza as permissões.
- **Para estender:** ajuste `MinReads` e `Factor` aos seus aplicativos.

### 15. Credencial nova usada de uma rede nova

- **Dispara quando:** uma credencial adicionada nos últimos 7 dias entra de uma rede que as entradas anteriores do service principal (14 dias) não usavam (High quando o país também é novo, senão Medium). Um service principal sem entradas anteriores não alerta.
- **Dados e agenda:** AuditLogs e entradas de service principal; a cada hora, 14 dias.
- **Primeiro passo:** revogue o segredo com o playbook e revise o que o aplicativo fez.
- **Para estender:** ligue junto com a regra 13.

## 5. No dia a dia

- **Ruído:** [como evitar ruído](GUIA.md#como-evitar-ruído) e [limites conhecidos](GUIA.md#limites-conhecidos).
- **Watchlists:** [o que cada lista faz](GUIA.md#watchlists).
- **Atualizar ou remover:** [passos](GUIA.md#atualizar-e-remover).
- **Teste antes** num workspace de laboratório ou piloto: o conteúdo não foi validado contra ataques reais em produção.
