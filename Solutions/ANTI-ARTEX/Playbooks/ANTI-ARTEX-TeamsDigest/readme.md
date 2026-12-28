# ANTI-ARTEX: Teams digest

Optional scheduled Logic App: it runs the ANTI-ARTEX unified conclusion and posts the rows that need action to Microsoft Teams. It is not triggered by incidents and needs no automation rule.

Each step is separate and has its own confirmation: installing the solution stores the template and creates no Logic App; creating the playbook creates a disabled Logic App and two API connections; the Teams connection is authorized by you; the schedule is turned on by you.

No role is assigned by the template. With the default 70 minute recency and hourly schedule, the same row can be posted twice. The real duration of the queries and the gallery instantiation have not been tested.

The Teams digest runs the workbook conclusion, which did not change with the detection changes: there every successful Device Code sign-in, and a chain of 4 or more stages linked only by IP, are still P1.

## Steps

1. Installing the solution only stores this template: no Logic App is created.
2. Create a playbook from the template, after confirming subscription, resource group and workspace; the Logic App is created disabled.
3. Give the managed identity only Log Analytics Reader on the workspace, with its own approval.
4. Confirm the destination with its owner, then authorize the Microsoft Teams connection (API connection > Edit API connection > Authorize > Save).
5. Turn the schedule on only with a separate approval. Turning it on can send the digest immediately, because the Recurrence trigger has no startTime (https://learn.microsoft.com/en-us/azure/connectors/connectors-native-recurrence), so do not run the trigger manually afterwards.

## PT-BR: ANTI-ARTEX: resumo no Teams

Logic App agendado e opcional: roda a conclusão unificada do ANTI-ARTEX e publica no Microsoft Teams as linhas que pedem ação. Não é disparado por incidentes e não precisa de regra de automação.

Cada passo é separado e tem a própria confirmação: instalar a solução guarda o modelo e não cria Logic App; criar o playbook cria um Logic App desabilitado e duas conexões de API; a conexão do Teams é autorizada por você; a agenda é ligada por você.

O modelo não atribui papel. Com o padrão de 70 minutos de recência e agenda por hora, a mesma linha pode sair em dois posts. A duração real das consultas e a criação pela galeria não foram testadas.

O resumo no Teams roda a conclusão do workbook, que não mudou com as mudanças de detecção: ali todo sign-in bem-sucedido por Device Code, e a cadeia de 4 ou mais estágios ligada só por IP, continuam P1.

1. Instalar a solução só guarda este modelo: nenhum Logic App é criado.
2. Crie o playbook a partir do modelo, depois de confirmar assinatura, grupo de recursos e workspace; o Logic App nasce desabilitado.
3. Dê à managed identity só Log Analytics Reader no workspace, com aprovação própria.
4. Confirme o destino com o responsável e só então autorize a conexão do Microsoft Teams.
5. Ligue a agenda só com uma aprovação separada. Ligar pode enviar o resumo imediatamente, porque o gatilho Recurrence não tem startTime (https://learn.microsoft.com/en-us/azure/connectors/connectors-native-recurrence); por isso, não dispare o gatilho manualmente depois.
