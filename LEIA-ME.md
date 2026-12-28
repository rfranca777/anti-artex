<!-- Página inicial da cópia pública: os links partem da raiz dessa cópia. -->
# ANTI-ARTEX para Microsoft Sentinel e Microsoft Defender

[English](README.md) | **Português (Brasil)**

Conteúdo comunitário que ajuda a achar e investigar comportamentos vistos em ataques conduzidos por agentes de IA: rajadas rápidas de ferramentas, roubo e reuso de tokens, abuso de identidades e segredos na nuvem, exploração de web e de CI/CD. Instala no seu workspace do Microsoft Sentinel como uma solução: **só modelos, nada liga sozinho**.

É um projeto da comunidade, não um produto da Microsoft, e não tem suporte oficial. **Nada aqui foi validado em produção.** Licença: [MIT](LICENSE).

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FmainTemplate.json/createUIDefinitionUri/https%3A%2F%2Fraw.githubusercontent.com%2Frfranca777%2Fanti-artex%2Fmain%2FSolutions%2FANTI-ARTEX%2FPackage%2FcreateUiDefinition.json)

```mermaid
flowchart LR
  A[Instalar por esta página] --> B[Modelos no seu workspace do Sentinel]
  B --> C[Você liga as regras uma a uma]
  B --> D[Você roda as consultas de caça]
  B --> E[Você abre os workbooks]
  C --> F[Alertas e incidentes]
```

## O que vem

| Conteúdo | Quantidade | Para que serve |
|---|---|---|
| [Modelos de regras analíticas](CATALOGO.md#regras-analíticas) | 10 | Alertas, depois que você cria e habilita a regra. |
| [Consultas de caça do Sentinel](CATALOGO.md#consultas-de-caça-do-sentinel) | 34 | Perguntas que você roda ao investigar. |
| [Consultas de caça do Defender XDR](CATALOGO.md#consultas-de-caça-do-defender-xdr) | 17 | As mesmas caças sobre os dados do Defender, no Advanced hunting. |
| [Workbooks](CATALOGO.md#workbooks) | 3 | Painéis, em inglês e português. |
| [Playbook do resumo no Teams](CATALOGO.md#playbook-watchlists-e-detecções) | 1 | Resumo opcional publicado num canal do Teams. |
| [Watchlists](CATALOGO.md#playbook-watchlists-e-detecções) | 4 | Listas opcionais que as consultas leem. Desligadas até você escolher. |
| [Detecções personalizadas do Defender](CATALOGO.md#playbook-watchlists-e-detecções) | 2 | Opcionais, em prévia. Desligadas, e nascem desabilitadas. |

## Antes de instalar

- Um workspace do Microsoft Sentinel e o papel **Microsoft Sentinel Contributor** (Colaborador do Microsoft Sentinel) no grupo de recursos dele.
- Os dados que você quer pesquisar já conectados. A solução não traz conector.

## Instalar

### Opção 1: portal do Azure

1. Selecione **Deploy to Azure** acima e entre.
2. O portal pergunta **Do you trust the authors code?** O formulário vem do [createUiDefinition.json](Solutions/ANTI-ARTEX/Package/createUiDefinition.json) deste repositório. Selecione **Yes, I trust the authors**.
3. Em **Basics**, escolha a assinatura, o **grupo de recursos do seu workspace do Sentinel** e o **Workspace**.

   ![Aba Basics com assinatura, grupo de recursos e workspace](images/portal-1-basics.png)

4. Em **Content selection**, deixe o padrão. As detecções do Defender ficam desligadas.

   ![Aba de seleção de conteúdo](images/portal-2-content.png)

5. Em **Watchlists**, tudo vem desligado. Leia [watchlists](GUIA.md#watchlists) antes de ligar uma.
6. **Review + create**, espere a validação e selecione **Create**.

   ![Revisar e criar](images/portal-3-review.png)

7. O portal informa **Deployment succeeded**.

   ![Aviso de implantação concluída](images/portal-4-success.png)

### Opção 2: portal Microsoft Defender

O portal Defender não implanta modelos, e esta solução não aparece no **Content hub** dele, porque não está no catálogo da Microsoft. Instale pela opção 1 ou 3 e use por aqui (o workspace precisa estar conectado ao portal Defender; escolha-o em **Workspace**, no alto da página):

| O quê | Onde |
|---|---|
| Regras analíticas | **Investigation & response** > **Detection** > **Analytics** > **Rule templates**, busque `ANTI-ARTEX` |
| Consultas de caça | **Investigation & response** > **Hunts** > **Queries**, busque `ANTI-ARTEX` |
| Workbooks | **Dashboards & reports** > **Workbooks** > **Templates**, busque `ANTI-ARTEX` |
| Resumo no Teams | **Automation** > **Playbook templates** |

![Modelos de regra no portal Defender](images/defender-rules.png)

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

Instala os mesmos modelos da opção 1: watchlists e detecções do Defender ficam desligadas.

## Ligar

1. **Regras:** abra um modelo de regra e selecione **Create rule**. Em **General**, **Status** vem como **Enabled**: troque para **Disabled**, rode a consulta, conte os alertas por dia e só então habilite a regra.
2. **Caças:** abra uma consulta em **Queries** e rode. As chamadas `ANTI-ARTEX XDR` rodam no **Advanced hunting**.
3. **Workbooks:** abra um modelo e use **View template** ou **Save**.
4. **Resumo no Teams:** crie um playbook a partir do modelo e siga [os passos](GUIA.md#playbook-do-resumo-no-teams).

Para atualizar ou remover, veja [atualizar e remover](GUIA.md#atualizar-e-remover).

## O que tem neste repositório

| Caminho | O que é |
|---|---|
| [README.md](README.md), [LEIA-ME.md](LEIA-ME.md) | Esta página, em inglês e português. |
| [CATALOG.md](CATALOG.md), [CATALOGO.md](CATALOGO.md) | Cada regra, consulta e workbook, o que procura e o arquivo. |
| [GUIDE.md](GUIDE.md), [GUIA.md](GUIA.md) | Ruído, limites conhecidos, watchlists, playbook, detecções, atualização e remoção. |
| [Solutions/ANTI-ARTEX/](Solutions/ANTI-ARTEX/) | A solução: o pacote que você implanta e o arquivo de cada item. |
| [Solutions/ANTI-ARTEX/Package/](Solutions/ANTI-ARTEX/Package/) | `mainTemplate.json` (o que é implantado), `createUiDefinition.json` (o formulário do portal) e `3.3.3.zip` (os dois). |
| [Solutions/ANTI-ARTEX/ReleaseNotes.md](Solutions/ANTI-ARTEX/ReleaseNotes.md) | Histórico de versões (em inglês). |
| [coverage/](coverage/) | Para cada cenário de ataque: fonte de dados, tabela, licença e custo. |
| [images/](images/) | Os prints desta página, com nomes de exemplo. |

## Limites

- Uma consulta só enxerga os dados que você conectou, e ausência de resultado não prova que nada aconteceu.
- Leia os [limites conhecidos](GUIA.md#limites-conhecidos) e [como evitar ruído](GUIA.md#como-evitar-ruído) antes de ligar uma regra.
