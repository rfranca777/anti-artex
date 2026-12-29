# ANTI-ARTEX: Revoke application secret

Run it from an incident of the rule **New secret or certificate on an application or service principal** or **New application credential used from a new network**. It acts only on incidents of its workspace and on alerts of those rules (parameter CredentialRuleIds). For each it reads the object id, type and key id from the custom details, checks that they are GUIDs, reads the object with Microsoft Graph and calls [application removePassword](https://learn.microsoft.com/en-us/graph/api/application-removepassword) or [servicePrincipal removePassword](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-removepassword) only if that key id is one of its secrets. Every alert of an incident of its workspace gets a line in the incident comment; a payload it does not understand is commented and fails the run, and an incident of another workspace fails the run without a comment. It never deletes an application; certificates are reported and left for you.

Removing a secret does not revoke tokens already issued: an app-only access token is valid for 60 to 90 minutes by default ([Secure app identities](https://learn.microsoft.com/en-us/security/saf/scenarios/minimize-damage/ai-enabled-attacks-secure-app-identities)). The playbook was not run in a tenant.

## Steps

1. Installing the solution only stores this template; create a playbook from it: the Logic App is created disabled and with no role.
2. Give its managed identity Microsoft Sentinel Responder on the workspace resource group, so it can comment on incidents.
3. Grant the Microsoft Graph application permission: Application.ReadWrite.OwnedBy and add the identity as owner of the applications it may act on, or Application.ReadWrite.All for every application (https://learn.microsoft.com/en-us/graph/permissions-reference#applicationreadwriteownedby).
4. Allow Microsoft Sentinel to run playbooks of this resource group (Settings > Playbook permissions gives its service account Microsoft Sentinel Automation Contributor). The analyst needs Microsoft Sentinel Responder and Microsoft Sentinel Playbook Operator.
5. Enable the Logic App and run it from the incident (Run playbook), after checking that the secret is not the one a legitimate rotation just created.

## PT-BR: ANTI-ARTEX: revogar secret de aplicativo

Rode a partir de um incidente da regra **New secret or certificate on an application or service principal** ou **New application credential used from a new network**. Ele só age em incidentes do seu workspace e em alertas dessas regras (parâmetro CredentialRuleIds). Para cada um, lê o ID do objeto, o tipo e o keyId nos custom details, confere que são GUIDs, lê o objeto no Microsoft Graph e chama [application removePassword](https://learn.microsoft.com/en-us/graph/api/application-removepassword) ou [servicePrincipal removePassword](https://learn.microsoft.com/en-us/graph/api/serviceprincipal-removepassword) só se aquele keyId for um dos secrets. Cada alerta de um incidente do seu workspace ganha uma linha no comentário; um payload que ele não entende é comentado e a execução falha, e um incidente de outro workspace faz a execução falhar sem comentário. Nunca apaga um aplicativo; certificados são informados e ficam para você.

Remover um secret não revoga tokens já emitidos: um access token só de aplicativo vale de 60 a 90 minutos por padrão ([Secure app identities](https://learn.microsoft.com/en-us/security/saf/scenarios/minimize-damage/ai-enabled-attacks-secure-app-identities)). O playbook não foi executado num tenant.

1. Instalar a solução só guarda este modelo; crie o playbook a partir dele: o Logic App nasce desabilitado e sem papel.
2. Dê à managed identity o papel Microsoft Sentinel Responder no grupo de recursos do workspace, para comentar nos incidentes.
3. Conceda a permissão de aplicativo do Microsoft Graph: Application.ReadWrite.OwnedBy e adicione a identidade como proprietária dos aplicativos em que pode agir, ou Application.ReadWrite.All para todos os aplicativos (https://learn.microsoft.com/en-us/graph/permissions-reference#applicationreadwriteownedby).
4. Permita que o Microsoft Sentinel rode playbooks deste grupo de recursos (Settings > Playbook permissions dá à conta de serviço dele o papel Microsoft Sentinel Automation Contributor). O analista precisa de Microsoft Sentinel Responder e Microsoft Sentinel Playbook Operator.
5. Habilite o Logic App e rode a partir do incidente (Run playbook), depois de conferir que o secret não é o que uma rotação legítima acabou de criar.
