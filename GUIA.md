# ANTI-ARTEX: guia

[Página inicial](LEIA-ME.md) | [English](GUIDE.md)

Versão 3.5.1 de uma solução no formato do [Content Hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions), gerada a partir do ANTI-ARTEX 8.0. **Não está no catálogo da Content Hub.** É um projeto da comunidade, não um produto da Microsoft, e não tem suporte oficial. Licença: [MIT](LICENSE).

## O que vem

| Item | Quantidade | Onde | Como chega |
|---|---|---|---|
| Analytics rules (nomes `ANTI-ARTEX: ...`) | 15 | [Analytic Rules](Solutions/ANTI-ARTEX/Analytic%20Rules/) | Modelos e, se você não desmarcar a opção, uma regra habilitada por modelo. |
| Hunting queries do Sentinel | 36 (18 dos hunts da 8.0, 16 da suíte, 1 do Defender EASM e 1 do Microsoft Graph) | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Modelos de consulta somente leitura; execute ou clone. |
| Consultas do Defender Advanced Hunting (`ANTI-ARTEX XDR`) | 18 | [Hunting Queries](Solutions/ANTI-ARTEX/Hunting%20Queries/) | Modelos de consulta somente leitura; copie a consulta para o Advanced hunting do Defender. |
| Workbooks (EN e PT-BR) | 4 | [Workbooks](Solutions/ANTI-ARTEX/Workbooks/) | Modelos; abrem em inglês. |
| Watchlists | 4 | [Watchlists](Solutions/ANTI-ARTEX/Watchlists/) | **Desligadas.** Criadas só se você escolher. |
| Playbooks (resumo no Teams, revogar secret de aplicativo) | 2 modelos | [Playbooks](Solutions/ANTI-ARTEX/Playbooks/) | Só os modelos; cada Logic App nasce desabilitado e sem permissão. |
| Custom detections do Defender (prévia) | 2 | [XDR Detections](Solutions/ANTI-ARTEX/XDR%20Detections/) | **Desligadas.** Se escolhidas, nascem **desabilitadas**. |
| Cobertura por cenário | 19 cenários | [COBERTURA.md](coverage/COBERTURA.md) | Fonte, esquema, licença, escopo, latência e custo. |

Pacote: [mainTemplate.json](Solutions/ANTI-ARTEX/Package/mainTemplate.json), [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) e `3.5.1.zip` (os dois arquivos), descritos nas [notas de versão](Solutions/ANTI-ARTEX/ReleaseNotes.md). A 3.3.0 acrescentou watchlists, o modelo de playbook, as consultas e detections do Defender e os dois idiomas, e levou as mudanças de detecção de 27/12/2026 (veja [Limites conhecidos](#limites-conhecidos)); a 3.3.1 tirou uma referência interna de um comentário de consulta, a 3.3.2 corrige o formulário de instalação no portal do Azure, a 3.3.3 faz o portal Defender listar a regra 08, a 3.4.0 acrescenta o conteúdo de superfície externa (Defender EASM) e cria as regras já habilitadas, e a 3.4.1 corrige a prioridade e o filtro de origem do Defender EASM, roda a regra de exposição a cada hora, começa os títulos dos alertas com ANTI-ARTEX e acrescenta o script da exportação diária; a 3.4.2 faz as hunting queries rodarem inteiras nos editores dos portais (sem linhas em branco); a 3.5.0 acrescenta regras de monitoramento da Microsoft Graph API, uma hunting query e um playbook que revoga secrets de aplicativos; a 3.5.1 corrige esse playbook, cujo deploy falhava na 3.5.0, duas hunting queries (H03-02 e H07-01) que descartavam achados quando o indício correspondente ficava só fora da janela de tempo e outros achados da revisão (mapeamento de entidades, H03-01, H03-03, H05-01, hunts 16 e 17, regras 04 e 11).

No workbook principal, a aba SOC virou um cartão que aponta para o workbook **SOC Wallboard**, que tem os mesmos painéis. Isso mantém cada recurso abaixo do [limite de 1 MB do Azure Resource Manager](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/best-practices#template-limits); nenhum painel saiu da solução.

## O que liga

- Uma analytics rule **habilitada** por modelo, para os alertas começarem já. Desmarque `EnableAnalyticsRules` para ficar só com os [modelos](https://learn.microsoft.com/en-us/azure/sentinel/create-analytics-rule-from-template).
- Hunting queries e workbooks só rodam quando você os abre ou executa.
- Watchlists só são criadas se você as selecionar.
- As custom detections do Defender só são criadas se você selecionar `DeployCustomDetection`, e nascem desabilitadas.
- O playbook é um [modelo](https://learn.microsoft.com/en-us/azure/sentinel/automation/use-playbook-templates): o deploy não cria Logic App, papel nem regra de automação.

## Superfície externa (Defender EASM)

O [Defender EASM](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/overview) enxerga a sua organização de fora, do jeito que um atacante enxerga. Este conteúdo transforma essa visão em ação antes do ataque.

| Peça | O que faz |
|---|---|
| Regra `ANTI-ARTEX: New external exposure the attacker can hit` | Compara cada exportação do EASM com a anterior e alerta para um achado novo de severidade alta, uma porta de administração ou de banco de dados recém-aberta ou uma CVE de componente web que aparece agora e é [sabidamente explorada](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) (P1). Alerta também quando uma CVE de um componente exposto entra nessa lista. |
| Workbook **Where the attacker aims** e hunting query 18 | Tudo o que pode ser atingido agora, em ordem de prioridade, com as tentativas vistas nos logs de WAF e firewall nos últimos 7 dias. |
| Hunt 18 `ANTI-ARTEX XDR` | O grafo de intrusão: IP e porta expostos, a máquina atrás deles, as identidades que podem se mover a partir dela e o ativo crítico que alcançam, com o que cortar primeiro. |

**Para ter dados:** no seu recurso do Defender EASM, crie uma [data connection](https://learn.microsoft.com/en-us/azure/external-attack-surface-management/data-connections) para este workspace com **asset data** e **attack surface insights**, diária ou semanal (12 horas não é uma opção). Só os ativos aprovados no inventário são exportados. Conexões novas precisam dos papéis **Reader**, **Monitoring Contributor**, **Log Analytics Contributor** e **Monitoring Metrics Publisher** para o aplicativo **EASM API** no grupo de recursos do workspace. O script `tools/Set-EasmDailyExport.ps1` faz as duas coisas (veja a página inicial).

- A primeira exportação é a baseline: exposição nova alerta a partir da segunda, menos uma CVE que a CISA incluiu no dia anterior, que alerta já na primeira. A regra roda a cada hora e olha 14 dias, então uma exportação semanal que falhe pode fazer da seguinte uma nova baseline. Uma exportação mensal alimenta as hunting queries e o workbook, não a regra.
- O EASM deduz as CVEs pela versão do componente: confirme a versão antes de agir.
- IP e porta aberta que o Defender também viu numa varredura da internet ([dispositivos voltados para a internet](https://learn.microsoft.com/en-us/defender-endpoint/investigate-machines#investigate-internet-facing-devices)) são um vínculo forte com a máquina; o mesmo IP ou nome sozinho é só candidato. Para um componente web explorado, P1 exige esse vínculo numa porta web e a CVE no inventário do [Defender Vulnerability Management](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicetvmsoftwarevulnerabilities-table) daquela máquina. O caminho usa o [exposure graph](https://learn.microsoft.com/en-us/security-exposure-management/query-enterprise-exposure-graph).
- Sem dados do EASM, as consultas dizem isso: desconhecido, não limpo.
- Os nomes de coluna seguem o [MDEASM-Solutions](https://github.com/Azure/MDEASM-Solutions) da Microsoft (`_s`, `_t`); nomes sem o sufixo também são lidos.

## O que é preciso

- **Microsoft Sentinel Contributor** no grupo de recursos do workspace para [instalar conteúdo](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-deploy#prerequisites).
- **Dados.** A solução não traz conector nem exige nenhum conjunto de soluções. Instale, pela Content Hub, as soluções da Microsoft das fontes que você tem (16, em 8 categorias listadas na descrição do pacote e em [COBERTURA.md](coverage/COBERTURA.md)). Para AWS, prefira o CloudTrail pelo [conector S3/SQS com role federada](https://learn.microsoft.com/en-us/azure/sentinel/connect-aws).
- **Consultas do Defender.** Workspace do Sentinel [integrado ao portal Defender](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-microsoft-defender) e os produtos Defender que geram cada tabela (listados no cabeçalho de cada consulta; o `description-detailed` do YAML repete). Elas chegam como modelos somente leitura em Microsoft Sentinel > Hunting > Queries: execute ali ou clone para guardar uma cópia salva no workspace. Para as consultas `ANTI-ARTEX XDR`, copie a consulta do arquivo YAML para o Advanced hunting do Defender (as 17 da 8.0 rodaram num laboratório em 27/12/2026 com este código, a H01-02 e a H01-03 na segunda tentativa por falha da tela; o hunt 18 rodou num laboratório em 28/12/2026 com dados de teste). Os textos estão em inglês; a escolha de idioma existe nos workbooks e no resumo do Teams. Tabelas de vulnerabilidade (TVM) [não chegam ao Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/connect-microsoft-365-defender#which-defender-xdr-tables-arent-supported-in-microsoft-sentinel); uma consulta (H02-01) as usa.
- **Detections do Defender.** Defender XDR e workspace integrado ao portal Defender; permissão de [gerenciar detecções](https://learn.microsoft.com/en-us/defender-xdr/custom-detection-rules#required-permissions-for-managing-custom-detections).
- **GitHub.** A regra 04, o hunt 03 e o workbook leem as três tabelas de audit log dos [conectores](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-tables-connectors-reference): `GitHubAuditLogsV2_CL`, `GitHubAuditLogsV3_CL` e a antiga `GitHubAuditLogPolling_CL`. Instale só a que você usa. Na H06-01, o GitHub é só cobertura.
- **Custo.** No plano Analytics, o [preço da consulta está incluído](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-platform-logs#table-plans); o que custa é ingerir e reter ([cobrança do Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/billing)).

## Como evitar ruído

- As regras chegam habilitadas: nos primeiros dias, conte os alertas por dia e desligue ou ajuste as ruidosas. Para ligar uma de cada vez, desmarque `EnableAnalyticsRules` e crie cada regra a partir do modelo.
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
- Conteúdo do Defender EASM: veja as notas em [Superfície externa](#superfície-externa-defender-easm).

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

`MessageLanguage` é `en` (padrão) ou `pt`. Com o padrão de 70 minutos de recência e agenda por hora, **a mesma linha pode sair em dois posts**. Cada uma das cinco consultas carrega a guarda inteira da conclusão, e o conector permite [100 segundos por consulta](https://learn.microsoft.com/en-us/connectors/azuremonitorlogs/): confira a duração da primeira execução no histórico de execuções.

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

## Ajustar regras e detecções

1. Rode a consulta na janela real e conte alertas por dia; defina um teto.
2. Teste casos legítimos (deployment, manutenção, agentes de gestão) e fontes ausentes.
3. Meça o atraso da fonte ([latência de ingestão](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-ingestion-time)) e o volume faturável por fonte.
4. Anote cada item ligado ou alterado, para poder desfazer:

| Item ligado | Onde | Data e quem | Como desfazer |
|---|---|---|---|
| (regra ou detecção) | (workspace ou Defender) | | desligar ou excluir; a regra original do modelo continua como estava |

Atualizar a solução não corrige regras nem cópias que você já criou ou ativou ([cópias não são sobrescritas](https://learn.microsoft.com/en-us/defender-xdr/content-hub-defender#update-an-installed-solution)).

## Atualizar e remover

- Nova versão: faça o deploy do novo `mainTemplate.json` de novo, mantendo as opções de watchlist desligadas (veja o aviso acima). Se você mudou alguma regra habilitada, ou criou regras ANTI-ARTEX à mão a partir dos modelos, desmarque `EnableAnalyticsRules` para manter as mudanças e não duplicar regras.
- O deployment incremental [não apaga](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes) o que saiu do pacote: apague à parte os itens retirados.
- Remover: apague as regras em **Analytics** > **Active rules** (busque `ANTI-ARTEX`) e os workbooks salvos, watchlists, playbooks e custom detections que você criou. [Apagar a solução na Content Hub](https://learn.microsoft.com/en-us/azure/sentinel/sentinel-solutions-delete) remove os modelos, não as regras ativas.
