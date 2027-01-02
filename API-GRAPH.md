# Monitorar abuso da Microsoft Graph API e revogar secrets de aplicativos

[English](GRAPH-API.md) | [Página inicial](LEIA-ME.md)

Quatro analytics rules, uma hunting query e um playbook da solução ANTI-ARTEX 3.5.3 (projeto da comunidade, não é um produto da Microsoft). "Secret" é o segredo do aplicativo.

## O que monitora

| Conteúdo | O que alerta ou mostra | Dados |
| --- | --- | --- |
| Regra [Burst de requisições negadas](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_12_graph_denied_burst.yaml) | Uma identidade recebe 100 ou mais respostas 401/403 em quaisquer 15 minutos (Medium com 5 ou mais endpoints, senão Low). | [MicrosoftGraphActivityLogs](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview) |
| Regra [Secret ou certificado novo](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_13_graph_new_app_credential.yaml) | Dois alertas diferentes. **Mudança legível:** um alerta por credencial nova, com o ID do objeto, o tipo e o keyId; o playbook pode revogar um secret a partir dele. **Mudança que ela não consegue ler:** um alerta sem keyId; confira no AuditLogs, o playbook não age sobre ele. | [AuditLogs](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/auditlogs) |
| Regra [Credencial nova usada de rede nova](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_15_graph_new_credential_new_network.yaml) | Um secret ou certificado adicionado nos últimos 7 dias entra com sucesso de uma rede (/24 IPv4, /48 IPv6) que o service principal não usava antes de a credencial existir. High quando o país também é novo, senão Medium; uma vez por chave. O playbook pode revogar um secret a partir dele. | AuditLogs e [AADServicePrincipalSignInLogs](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/aadserviceprincipalsigninlogs) |
| Regra [Leitura fora do normal de dados sensíveis](Solutions/ANTI-ARTEX/Analytic%20Rules/AntiARTEX_14_graph_sensitive_read_volume.yaml) | Um aplicativo lê e-mail, arquivos, chats ou objetos do diretório pelo menos 500 vezes em uma hora e 3 vezes a sua maior hora dos 12 dias anteriores. | MicrosoftGraphActivityLogs |
| Hunting query [Uso do Graph por aplicativo](Solutions/ANTI-ARTEX/Hunting%20Queries/AntiARTEX_hunt_19_graph_app_usage.yaml) | Volume, erros, endpoints sensíveis e endereços IP por aplicativo, últimos 7 dias. | MicrosoftGraphActivityLogs |
| Playbook [Revogar secret de aplicativo](Solutions/ANTI-ARTEX/Playbooks/ANTI-ARTEX-RevokeAppSecret/readme.md) | O analista roda num incidente; remove os secrets citados nele. | Microsoft Graph |

A Microsoft já publica [NRT New access credential added](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Entra%20ID/Analytic%20Rules/NRT_NewAppOrServicePrincipalCredential.yaml) e [First access credential added](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Entra%20ID/Analytic%20Rules/FirstAppOrServicePrincipalCredential.yaml). As duas olham quem adicionou a credencial. A regra daqui gera um alerta por chave legível, com o que o playbook precisa para revogá-la. Para não ter dois alertas da mesma mudança, habilite uma delas ou aceite a sobreposição.

## Pré-requisitos e custo

- Microsoft Sentinel e o [diagnostic setting](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/howto-integrate-activity-logs-with-azure-monitor-logs) do Entra enviando **AuditLogs**, **ServicePrincipalSignInLogs** e **MicrosoftGraphActivityLogs** para o workspace. Os sign-in logs e os Graph activity logs exigem [Microsoft Entra ID P1 ou P2](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview#prerequisites).
- Os Graph activity logs podem ser grandes e são cobrados por volume. A Microsoft [estima](https://learn.microsoft.com/en-us/graph/microsoft-graph-activity-logs-overview#cost-planning-estimates) cerca de 15 GiB por mês no Azure Monitor Logs para 1.000 usuários e 1.200 GiB para 100.000. Confira antes o [preço do Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/billing); as regras precisam da tabela no plano Analytics.
- O playbook é um [Logic App](https://azure.microsoft.com/pricing/details/logic-apps/) de consumo, cobrado por ação.

## Como revogar

1. Crie um playbook a partir do modelo **ANTI-ARTEX: Revoke application secret** (Automation > Playbook templates). Ele nasce desabilitado e sem permissão.
2. Dê à managed identity dele o papel **Microsoft Sentinel Responder** no grupo de recursos do workspace, para comentar nos incidentes.
3. Conceda à identidade uma permissão de aplicativo do Microsoft Graph. É preciso um [Privileged Role Administrator](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent):
   - **Privilégio mínimo:** [Application.ReadWrite.OwnedBy](https://learn.microsoft.com/en-us/graph/permissions-reference#applicationreadwriteownedby), com a identidade como [proprietária](https://learn.microsoft.com/en-us/graph/api/application-post-owners) de cada aplicativo ou [service principal](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-post-owners) em que pode agir. Nos demais ela não mexe.
   - **Todos os aplicativos:** Application.ReadWrite.All. É poderosa: quem controla o Logic App também consegue adicionar credenciais a qualquer aplicativo.

```powershell
Connect-MgGraph -Scopes 'Application.ReadWrite.All', 'AppRoleAssignment.ReadWrite.All'
$identity = '<principal ID do Logic App>'
$graph = Get-MgServicePrincipal -Filter "appId eq '00000003-0000-0000-c000-000000000000'"
$role = $graph.AppRoles | Where-Object Value -eq 'Application.ReadWrite.OwnedBy'
New-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $identity -PrincipalId $identity -ResourceId $graph.Id -AppRoleId $role.Id
New-MgApplicationOwnerByRef -ApplicationId '<object ID do aplicativo>' -BodyParameter @{ '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$identity" }
New-MgServicePrincipalOwnerByRef -ServicePrincipalId '<object ID do service principal>' -BodyParameter @{ '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$identity" }
```

Um secret pode estar no aplicativo (app registration) ou no service principal (enterprise application): coloque a identidade como proprietária daquele que o alerta cita.

4. Configure os três conjuntos de papéis ([permissões de playbook do Microsoft Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/automation/run-playbooks)) e habilite o Logic App:

| Quem | Papéis |
| --- | --- |
| Analista que roda o playbook | Microsoft Sentinel Responder e Microsoft Sentinel Playbook Operator |
| Conta de serviço do Microsoft Sentinel | Microsoft Sentinel Automation Contributor no grupo de recursos do playbook (Settings > Playbook permissions) |
| Managed identity do Logic App | Microsoft Sentinel Responder e a permissão do Graph do passo 3 |

5. Abra o incidente da regra de credencial nova, ou da regra de rede nova, e escolha **Run playbook**. Ele só age em incidentes do seu workspace e em alertas dessas duas regras (parâmetro `CredentialRuleIds`: acrescente o ID de uma regra que você criou a partir de um modelo). Ele lê o objeto e chama [application removePassword](https://learn.microsoft.com/en-us/graph/api/application-removepassword) ou [servicePrincipal removePassword](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-removepassword) só se o keyId do alerta for um dos secrets. Cada alerta ganha uma linha no comentário do incidente; um incidente de outro workspace só faz a execução falhar, sem comentário. Se o Microsoft Graph recusar uma remoção por alterações concorrentes (HTTP 409), o playbook espera e tenta de novo. A execução termina como Failed quando um client secret pode continuar ativo: a remoção falhou, o objeto não pôde ser lido (menos HTTP 404, quando ele não existe mais) ou os detalhes do alerta não puderam ser lidos ou não identificam o secret. Certificados e chaves são só informados.

A execução do playbook por você é a aprovação: não há regra de automação. Uma execução trata todos os alertas dessas duas regras no incidente; antes, confira em cada um se o secret não é o que uma rotação legítima acabou de criar.

## Limites

- Tokens já emitidos continuam funcionando: um access token só de aplicativo vale por [60 a 90 minutos](https://learn.microsoft.com/en-us/security/saf/scenarios/minimize-damage/ai-enabled-attacks-secure-app-identities) por padrão. Revise também as permissões e os sign-ins do aplicativo.
- Certificados e federated credentials não são removidos. O playbook informa os certificados; remova-os no app registration.
- O aplicativo nunca é apagado nem desabilitado.
- A regra de rede nova precisa de entradas com sucesso do service principal anteriores à credencial, dentro dos 14 dias que ela lê: sem isso só a regra de credencial nova alerta. Um atacante que entra de uma rede que o aplicativo já usava não é visto.
- A regra de leitura precisa de 7 dias de histórico por aplicativo, avalia só aplicativos agindo com a própria identidade e não vê roubo lento abaixo dos limiares.
- Testado com dados sintéticos no workspace público de demonstração do Log Analytics e offline; as consultas também rodaram num workspace de laboratório. Num tenant de laboratório (31/12/2026), a regra de credencial nova alertou um segredo adicionado a um aplicativo de teste, e o playbook, rodado no incidente com `Application.ReadWrite.OwnedBy`, removeu só esse segredo, manteve o aplicativo, ignorou os alertas de outras regras e comentou o incidente; uma segunda execução não removeu nada e só comentou. Um segundo teste de laboratório cobriu vários secrets de um mesmo aplicativo e um de um service principal. Com a versão anterior, o Graph recusou uma remoção com HTTP 409 e esse secret ficou, enquanto os secrets sem alerta foram mantidos. Com a nova tentativa, todos os secrets citados nos alertas foram removidos. Uma execução em que um secret não pode ser removido ou lido não foi testada num tenant. As outras regras desta página não tiveram cenário simulado, e o PowerShell acima não foi executado num tenant.
