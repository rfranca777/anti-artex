# Pacote completo ANTI-ARTEX para Microsoft Sentinel e Microsoft Defender

[English](README.md)

Versão 3.3.2 de uma solução no formato do [Content Hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), gerada a partir do ANTI-ARTEX 8.0. **Não está no catálogo da Content Hub e nada aqui foi validado em produção.** É um projeto da comunidade, não um produto da Microsoft, e não tem suporte oficial. Licença: [MIT](LICENSE).

## Comece aqui

1. Faça o deploy do [mainTemplate.json](Solutions/ANTI-ARTEX/Package/mainTemplate.json) no grupo de recursos do workspace (passos abaixo). As watchlists ficam desligadas até você escolher.
2. Conecte as fontes de dados que você tem. Consulta com fonte ausente volta vazia, parcial ou falha.
3. Abra **Workbooks** > **Templates** > o workbook Anti-ARTEX e leia primeiro a conclusão.
4. Rode as hunting queries de que precisar. Depois de instalada a solução, elas aparecem em [Hunting > Queries](https://learn.microsoft.com/en-us/azure/sentinel/hunting#hunting-queries) como [modelos de consulta somente leitura](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy#enable-content-items-in-a-solution) (não conferimos essa tela para este pacote). As chamadas `ANTI-ARTEX XDR` rodam no portal do Microsoft Defender.
5. Crie as regras a partir dos modelos uma de cada vez: primeiro desligada, rode a consulta, conte os alertas e só então ligue.

## O que vem

| Item | Quantidade | Onde | Como chega |
|---|---|---|---|
| Analytics rules (nomes `ANTI-ARTEX: ...`) | 10 | [Analytic Rules](Solutions/ANTI-ARTEX/Analytic%20Rules/) | Modelos. Nenhuma regra é criada nem ligada. |
| Hunting queries do Sentinel | 34 (18 dos hunts da 8.0 e 16 da suíte) | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Modelos de consulta somente leitura; execute ou clone. |
| Consultas do Defender Advanced Hunting (`ANTI-ARTEX XDR`) | 17 | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Modelos de consulta somente leitura; copie a consulta para o Advanced hunting do Defender. |
| Workbooks (EN e PT-BR) | 3 | [Workbooks](Solutions/ANTI-ARTEX/Workbooks/) | Modelos; abrem em inglês. |
| Watchlists | 4 | [Watchlists](Solutions/ANTI-ARTEX/Watchlists/) | **Desligadas.** Criadas só se você escolher. |
| Playbook do resumo no Teams | 1 modelo | [Playbooks](Solutions/ANTI-ARTEX/Playbooks/) | Só o modelo; o Logic App nasce desabilitado. |
| Custom detections do Defender (prévia) | 2 | [XDR Detections](Solutions/ANTI-ARTEX/XDR%20Detections/) | **Desligadas.** Se escolhidas, nascem **desabilitadas**. |
| Cobertura por cenário | 16 cenários | [COBERTURA.md](coverage/COBERTURA.md) | Fonte, esquema, licença, escopo, latência e custo. |

Pacote: [mainTemplate.json](Solutions/ANTI-ARTEX/Package/mainTemplate.json), [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) e `3.3.2.zip` (os dois arquivos), descritos nas [notas de versão](Solutions/ANTI-ARTEX/ReleaseNotes.md). A 3.3.0 acrescentou watchlists, o modelo de playbook, as consultas e detections do Defender e os dois idiomas, e levou as mudanças de detecção de 27/12/2026 (veja [Limites conhecidos](#limites-conhecidos)); a 3.3.1 tirou uma referência interna de um comentário de consulta, e a 3.3.2 corrige o formulário de instalação no portal do Azure.

No workbook principal, a aba SOC virou um cartão que aponta para o workbook **SOC Wallboard**, que tem os mesmos painéis. Isso mantém cada recurso abaixo do [limite de 1 MB do Azure Resource Manager](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/best-practices#template-limits); nenhum painel saiu da solução.

## O que liga

Nada sozinho:

- As regras são [modelos](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rule-from-template): uma regra só existe depois que você a cria.
- Hunting queries e workbooks só rodam quando você os abre ou executa.
- Watchlists só são criadas se você as selecionar.
- As custom detections do Defender só são criadas se você selecionar `DeployCustomDetection`, e nascem desabilitadas.
- O playbook é um [modelo](https://learn.microsoft.com/en-us/azure/sentinel/automation/use-playbook-templates): o deploy não cria Logic App, papel nem regra de automação.

## O que é preciso

- **Microsoft Sentinel Contributor** no grupo de recursos do workspace para [instalar conteúdo](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy#prerequisites).
- **Dados.** A solução não traz conector nem exige nenhum conjunto de soluções. Instale, pela Content Hub, as soluções da Microsoft das fontes que você tem (16, em 8 categorias listadas na descrição do pacote e em [COBERTURA.md](coverage/COBERTURA.md)). Para AWS, prefira o CloudTrail pelo [conector S3/SQS com role federada](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws).
- **Consultas do Defender.** Workspace do Sentinel [integrado ao portal Defender](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender) e os produtos Defender que geram cada tabela (listados no cabeçalho de cada consulta; o `description-detailed` do YAML repete). Elas chegam como modelos somente leitura em Microsoft Sentinel > Hunting > Queries: execute ali ou clone para guardar uma cópia salva no workspace (não testado com este pacote). Para as consultas `ANTI-ARTEX XDR`, o caminho testado é copiar a consulta do arquivo YAML para o Advanced hunting do Defender (as 17 rodaram num laboratório em 27/12/2026 com este código, a H01-02 e a H01-03 na segunda tentativa por falha da tela; clonar a partir do item instalado não foi testado). Os textos estão em inglês; a escolha de idioma existe nos workbooks e no resumo do Teams. Tabelas de vulnerabilidade (TVM) [não chegam ao Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/connect-microsoft-365-defender#which-defender-xdr-tables-arent-supported-in-microsoft-sentinel); uma consulta (H02-01) as usa.
- **Detections do Defender.** Defender XDR e workspace integrado ao portal Defender; permissão de [gerenciar detecções](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-permissions-for-managing-custom-detections).
- **GitHub.** A regra 04, o hunt 03 e o workbook leem as três tabelas de audit log dos [conectores](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-tables-connectors-reference): `GitHubAuditLogsV2_CL`, `GitHubAuditLogsV3_CL` e a antiga `GitHubAuditLogPolling_CL`. Instale só a que você usa. Na H06-01, o GitHub é só cobertura.
- **Custo.** No plano Analytics, o [preço da consulta está incluído](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-platform-logs#table-plans); o que custa é ingerir e reter ([cobrança do Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/billing)).

## Como evitar ruído

- Ligue uma regra de cada vez, depois de rodar a consulta dela na janela real e contar alertas por dia.
- **Um produtor por sinal:** não rode uma regra e uma custom detection do Defender para o mesmo comportamento, e não conte uma consulta do Sentinel e a variante `ANTI-ARTEX XDR` como dois achados.
- A regra só alerta sobre evidência [ingerida](https://learn.microsoft.com/en-us/azure/sentinel/ingestion-delay) desde a execução anterior, então a mesma atividade não alerta de novo a cada execução.
- Nas regras e nas hunting queries, contagem genérica (leitura de secrets, `listKeys`) ou sign-in por Device Code sem sinal de risco é P2: pista, não incidente.
- Também viram P2 quando o vínculo não é provado: cadeia ligada só por IP (regra 10, hunt 16); credencial e papel em outro objeto ou na ordem inversa (regra 07); execução no IIS sem processo de trabalho comprovado (regra 01); probing do IMDS contra outro app (regra 03); nome curto e completo de host (regra 08); identidades diferentes (hunt 12); loopback perto de coleta do Defender (hunt 16).
- `EgressIPs`: cadastre os endereços de egress e proxy conhecidos, para o tráfego normal não virar origem nova.
- `ARTEX_Decoys`: coloque só decoys reais, porque um toque em conta, host ou rota web é P1 (rota vista só em linha de comando é P2).
- `ARTEX_AnalystWorkstations`: só entradas válidas e não vencidas rebaixam candidatos de manuseio de amostra de P1 para P2.
- `ARTEX_IOCs`: acerto de indicador é enriquecimento, nunca P1 sozinho.
- H07-01: sem lista de aprovados, só agentes com escrita privilegiada viram achado, mais uma linha Info com a contagem do inventário. Para cadastrar os aprovados, clone a consulta e preencha `let ApprovedAgentIds = dynamic([...]);` na cópia.
- Resultado de hunting é pista para revisar, não veredito.
- Resumo no Teams: comece com `Priorities` em P1.

## Limites conhecidos

- As regras 02 e 10 podem repetir um alerta uma vez quando uma cópia espelhada dos mesmos dados chega atrasada.
- O P1 da regra 02 liga o marcador e as leituras de secrets por IP em até 60 minutos, não por identidade.
- A regra 10 não alerta de novo quando só um evento anterior atrasado completa uma cadeia que ela já tinha visto.
- Uma execução de regra perdida ou com falha não é coberta pelo filtro de ingestão.
- A regra só cobre dado atrasado até a janela menos a frequência: cerca de 1 h 45 min na regra 10, 2 h nas regras 02 e 05, 2 h 45 min nas regras 06, 07 e 08 e 5 h na regra 01. Dado que chega depois não alerta.
- A conclusão do workbook e o resumo do Teams não mudaram: ali todo sign-in bem-sucedido por Device Code, e a cadeia de 4 ou mais estágios ligada só por IP, continuam P1.
- A variante Defender XDR da H01-02 não declara sinais ausentes, e o `graph-match` dela não foi tratado para grafos grandes.
- Nada foi validado em produção.

## Watchlists

Antes de ligar qualquer lista, confira que nenhum dos aliases `ARTEX_IOCs`, `ARTEX_Decoys`, `EgressIPs` e `ARTEX_AnalystWorkstations` existe no workspace: o deploy cria ou atualiza a lista ([criar ou atualizar watchlist](https://learn.microsoft.com/en-us/rest/api/securityinsights/watchlists/create-or-update)). Use só o [modo incremental](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes), nunca Complete. Todas as listas vêm desligadas.

- `ARTEX_IOCs` (indicadores públicos do ANTI-ARTEX 8.0, enviada como CSV): Use só na primeira instalação. Ao implantar de novo com esta opção, linhas que você apagou voltam e linhas que você editou aparecem duas vezes; as que você acrescentou ficam. (Visto num teste de laboratório com a API REST numa lista de teste; não testado pelo pacote.)
- `ARTEX_Decoys`, `EgressIPs`, `ARTEX_AnalystWorkstations` (criadas vazias, enviadas sem CSV, e pedem `confirmCreateNewOrgWatchlists`): Se o alias já existir, deixe esta opção desmarcada. Num teste de laboratório com a API REST, um novo deploy sem CSV regravou as configurações e manteve os itens; isso não foi testado pelo pacote.
- Os arquivos em [Watchlists](Solutions/ANTI-ARTEX/Watchlists/) são PUTs diretos de uma lista, com as mesmas chaves, desligadas por padrão.

Na `ARTEX_Decoys`, use a coluna `Kind`: `account`, `host` ou `path`. Sem ela, o valor casa nomes de conta, trechos de caminho web e linhas de comando; valor que começa com `/` é rota.

Sem uma lista, as partes que procuram as entradas dela (IOCs, decoys) não acham nada, e os filtros que a usam não são aplicados (`EgressIPs`: mais linhas; `ARTEX_AnalystWorkstations`: nenhum rebaixamento de prioridade). Uma consulta com várias fontes pode devolver resultado parcial em vez de vazio. Ausência de resultado não prova que nada aconteceu.

## Playbook do resumo no Teams

O deploy da solução guarda um modelo de playbook (**Automation** > **Playbook templates**) e não cria Logic App. O resumo roda em agenda, não em incidentes, então não precisa de regra de automação. Cada passo é separado, com confirmação própria:

1. Crie um playbook a partir do modelo. O Logic App nasce **desabilitado** (`EnableAfterDeploy` false).
2. Dê à managed identity dele só [Log Analytics Reader](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/monitor#log-analytics-reader), só no workspace. O modelo empacotado não atribui papel.
3. Confirme o destino com o responsável e só então autorize a [conexão do Microsoft Teams](https://learn.microsoft.com/en-us/connectors/teams/).
4. Ligue a agenda só com uma aprovação separada. Ligar (ou criar com `EnableAfterDeploy` true) pode enviar o resumo imediatamente, porque o [gatilho Recurrence](https://learn.microsoft.com/en-us/azure/connectors/connectors-native-recurrence) não tem `startTime`; não dispare o gatilho manualmente depois.

`MessageLanguage` é `en` (padrão) ou `pt`. Com o padrão de 70 minutos de recência e agenda por hora, **a mesma linha pode sair em dois posts**. Cada uma das cinco consultas carrega a guarda inteira da conclusão; o conector permite [100 segundos por consulta](https://learn.microsoft.com/en-us/connectors/azuremonitorlogs/), e a duração real não foi medida. Criar o playbook pela galeria não foi testado em tenant.

## Instalar no Microsoft Sentinel

Como a solução não está no catálogo, ela não aparece na busca da Content Hub. Faça o deploy do `mainTemplate.json`, que é o [método de teste do repositório oficial](https://github.com/Azure/Azure-Sentinel/blob/master/Tools/Create-Azure-Sentinel-Solution/V3/README.md):

1. No portal do Azure, abra **Deploy a custom template** > **Build your own template in the editor** (nomes do portal em inglês) > carregue `mainTemplate.json`.
2. Escolha a assinatura e o grupo de recursos do workspace.
3. Preencha **Workspace** (nome) e **Workspace-location** (a região do workspace, por exemplo `eastus`).
4. **Review + create** > **Create**.

Ou, no Cloud Shell (PowerShell) já conectado:

```powershell
New-AzResourceGroupDeployment -ResourceGroupName <grupo> -TemplateFile .\mainTemplate.json `
  -TemplateParameterObject @{ workspace = '<nome-do-workspace>'; 'workspace-location' = '<regiao>' }
```

As opções `DeployAnalyticsRule`, `DeployWorkbook`, `DeployHuntingQuery` e `DeployPlaybook` desligam partes e a `DeployCustomDetection` inclui as 2 regras desligadas; o pacote registrado lista só o que foi escolhido. Não faça um novo deploy com `DeployCustomDetection` marcada sem antes conferir se uma regra com o mesmo ID já está em uso. As três listas da organização também pedem `confirmCreateNewOrgWatchlists` verdadeiro; sem ela nada é criado. Essa lista condicional não foi conferida pela Content Hub.

### No portal do Microsoft Defender

Conteúdo do Sentinel pertence ao workspace: depois do deploy, use-o no portal Defender em **Microsoft Sentinel**. A experiência do Sentinel no portal do Azure [termina em 31/03/2027](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy). A instalação pela Content Hub do Defender ([como funciona](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender)) só existe para soluções publicadas.

## Custom detections do Defender (prévia)

Com `DeployCustomDetection` verdadeiro, o pacote cria as 2 detections, **desabilitadas**, e as registra como [conteúdo de nível Defender](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender#install-defender-level-content), como fazem as soluções oficiais (um deployment com a extensão MicrosoftSecurity mais um modelo `CustomDetection`). Se o Defender mostrar a detecção como conteúdo somente leitura da solução, crie uma cópia, habilite a cópia e desfaça desabilitando ou apagando a cópia.

| Detecção | O que procura | Sobrepõe |
|---|---|---|
| D01 | cada comando de shell, recon ou discovery disparado pelo `w3wp.exe` até 60 min **depois** de a mesma instância compilar ou carregar `App_Web_*` (derivada do hunt H02-01) | regra 01 |
| D02 | cada comando que cria Defender exclusion, desliga proteção, muda outra preferência do Defender ou apaga shadow copies, **seguido** de mudança de proteção registrada no mesmo dispositivo em até 15 min: **correlação temporal**; a coluna `Correlation` diz se a mudança é da mesma classe do comando (derivada do hunt H04-01) | regra 01 |

Cada resultado é o próprio evento do comando (`Timestamp` e `ReportId` dele). A D01 exige `DeviceProcessEvents`; sem `DeviceImageLoadEvents`, ela roda só com o gatilho de compilação ([`union isfuzzy=true`](https://learn.microsoft.com/en-us/kusto/query/union-operator)). Uma custom detection exige [Timestamp, ReportId e o identificador da entidade do mesmo evento](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-columns-in-the-query-results), por isso os demais hunts não viram detecção.

Requisitos: licença com Defender XDR e workspace integrado ao portal Defender; permissão de [gerenciar detecções](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-permissions-for-managing-custom-detections). Agenda: 1 hora, com [janela fixa de 4 horas](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#lookback).

Limites conhecidos:

- **D01:** um comando legítimo da aplicação logo após um deployment ou reinício também alerta.
- **D02:** correlação temporal por dispositivo, não prova de causa. Conta como mudança a gravação (`RegistryValueSet`) em `Windows Defender\Exclusions` ou o evento `DefenderDisabled`. `TamperingAttempt` é tentativa, não mudança ([tamper protection](https://learn.microsoft.com/en-us/defender-endpoint/tamper-protection-overview)). `Correlation = temporal_same_class` quando a mudança é da classe do comando, `temporal_only` nos demais casos.

## Antes de ligar qualquer regra ou detecção

1. Rode a consulta na janela real e conte alertas por dia; defina um teto.
2. Teste casos legítimos (deployment, manutenção, agentes de gestão) e fontes ausentes.
3. Meça o atraso da fonte ([latência de ingestão](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-ingestion-time)) e o volume faturável por fonte.
4. Anote cada item ligado, para poder desfazer:

| Item ligado | Onde | Data e quem | Como desfazer |
|---|---|---|---|
| (regra ou detecção) | (workspace ou Defender) | | desligar ou excluir; a regra original do modelo continua como estava |

Atualizar a solução não corrige regras nem cópias que você já criou ou ativou ([cópias não são sobrescritas](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender#update-an-installed-solution)).

## Atualizar e remover

- Nova versão: faça o deploy do novo `mainTemplate.json` de novo, mantendo as opções de watchlist desligadas (veja o aviso acima).
- O deployment incremental [não apaga](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes) o que saiu do pacote: apague à parte os itens retirados.
- Remover: [exclua a solução pela Content Hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-delete) (não conferido para um pacote com deploy fora do catálogo). Regras criadas, workbooks salvos, watchlists, playbooks e custom detections são removidos à parte.
