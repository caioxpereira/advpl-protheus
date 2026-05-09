# Telas ADVPL

## Quando Usar

Use esta referencia quando o usuario pedir tela, dialog, interface, browse, grid, aprovacao, manutencao visual, rotina com botoes ou fluxo operacional em ADVPL/Protheus.

O exemplo base da skill fica em `assets/telas/exemplo-DPRFAT87.prw`.

## Padrao Preferencial

Para telas operacionais customizadas:

- Use `MsDialog` para a janela principal quando a rotina for uma interface manual customizada.
- Use `FWLayer` para organizar regioes da tela em linhas, colunas e paineis.
- Use `MsNewGetDados` quando a tela precisar de grid editavel/visual com `aHeader` e `aCols`.
- Use botoes claros para acoes principais, como aprovar, reprovar, consultar documento, log ou processar.
- Use `LjMsgRun` ou equivalente para carregamentos e processamentos demorados.
- Use `FWAlertError`, `FWAlertInfo` ou retorno visual equivalente para mensagens ao usuario.
- Separe interface, carga de dados, validacao, processamento e persistencia em funcoes diferentes.
- Documente o cabecalho de todas as funcoes.

## Arquitetura Recomendada

Organize uma tela em blocos:

```advpl
#include "protheus.ch"
#include "topconn.ch"

User Function ZTELA()
    Local aArea := GetArea()

    /*/{Protheus.doc} ZTELA
    Abre tela operacional customizada.

    @type        User Function
    @author      Seu Nome
    @since       2026-05-09
    @return      Nil
    @obs         Usa MsDialog, FWLayer e grids MsNewGetDados.
    /*/

    ZTelaValidAcesso()
    ZTelaCarrega()
    ZTelaMonta()

    RestArea(aArea)
Return
```

Funcoes sugeridas:

- `ZTelaValidAcesso()`: valida usuario, parametros e contexto.
- `ZTelaCarrega()`: carrega arrays, queries e dados iniciais.
- `ZTelaMonta()`: monta `MsDialog`, `FWLayer`, paineis, botoes e grids.
- `ZTelaProcessa()`: executa acao principal com validacao e transacao.
- `ZTelaReprova()` ou similar: executa acao alternativa.
- `ZTelaValida()`: centraliza validacoes antes de gravar.
- `ZTelaCorGrid()`: define cor de fundo e fonte por linha/status.
- `ZTelaClick()`: trata duplo clique ou toggle em colunas marcaveis.

## Layout

Com `FWLayer`, prefira:

- Uma area superior para titulo, contexto e acoes principais.
- Uma area central para dados do pedido/documento/cabecalho.
- Uma area maior para grid de itens.
- Uma coluna lateral curta para botoes quando a rotina tiver acoes fixas.

Padrao observado no exemplo:

- `MsAdvSize()` para dimensao da tela.
- `Define MsDialog ... Pixel`.
- `FWLayer():New()` e `Init(oDlg, .F.)`.
- `addLine`, `addCollumn` e `addWindow` para organizar regioes.
- `GetWinPanel()` para obter paineis de trabalho.
- `Activate MsDialog ... Centered`.

## Grids Com MsNewGetDados

Para grid:

- Monte `aHeader` com campos, titulos, picture, tamanho, tipo, validacoes e propriedades.
- Monte `aCols` com os dados da tela.
- Use `MsNewGetDados():New(...)` para vincular grid e arrays.
- Alinhe o browse com `CONTROL_ALIGN_ALLCLIENT`.
- Use `bChange` para controlar linha atual.
- Use `bLDblClick` para acoes por linha.
- Use `SetBlkBackColor()` e `SetBlkColor()` para padronizar cores por status.

Evite deixar regras de negocio espalhadas nos blocos do browse. Leve validacoes complexas para funcoes dedicadas.

## Cores E Feedback Visual

Use cores para comunicar status, mas mantenha significado consistente:

- Linha atual: destaque discreto.
- Erro/reprovado: cor de alerta.
- Aprovado/sucesso: cor positiva.
- Pendente/atencao: cor intermediaria.
- Texto deve manter contraste suficiente.

Quando criar funcao de cor, separar tipo de retorno:

- Fundo.
- Fonte.
- Grid principal.
- Grid secundario.

## Acoes E Transacoes

Para botoes que alteram dados:

- Validar antes de abrir transacao.
- Usar `Begin Transaction` apenas no trecho de persistencia.
- Tratar erros e mensagens ao usuario.
- Evitar fechar a tela antes de confirmar que a operacao terminou.
- Atualizar grid ou contexto visual apos gravacao.

Para botoes de consulta:

- Nao alterar estado da tela sem necessidade.
- Preservar area de trabalho.
- Tratar ausencia de registro ou permissao.

## Querys Em Telas

Quando a tela carregar dados por SQL:

- Priorizar `BeginSql`.
- Evitar `SELECT *` em codigo novo.
- Usar `%Table:ALIAS%`, `%xFilial:ALIAS%` e `%Exp:variavel%`.
- Fechar aliases temporarios antes de recriar.
- Projetar apenas campos necessarios para o grid.
- Manter query em funcao separada da montagem visual.

## Modal De Observacao

Para pedir observacao ou justificativa:

- Usar `MsDialog` pequeno e modal.
- Usar `GET ... MEMO` para texto livre.
- Validar preenchimento quando a justificativa for obrigatoria.
- Retornar valor e decisao do usuario sem gravar diretamente dentro do modal, salvo quando o fluxo exigir.

## Ao Responder Pedido De Tela

Entregue:

- Fonte ADVPL estruturado.
- Cabecalhos documentados.
- Separacao entre tela, query, validacao e processamento.
- Lista de tabelas/campos assumidos.
- Orientacao de compilacao e teste.
- Alerta sobre pontos que dependem de dicionario, permissao, menu ou contexto da rotina padrao.

Se o usuario pedir "no meu padrao de tela", assuma o padrao desta referencia e o exemplo `DPRFAT87`.
