# Relatorios Excel

## Quando Usar

Use esta referencia sempre que o usuario pedir relatorio Excel, exportacao de planilha, arquivo XLS/XML, relatorio gerencial, acompanhamento comercial ou qualquer saida tabular formatada em ADVPL/Protheus.

O padrao preferencial da skill e usar as classes em `assets/excel/`:

- `ExcelXML.PRW`: classe principal para criar arquivo XML compativel com Excel.
- `CellStyle.PRW`: classe para estilos de celula.
- `XMLPerg.PRW`: dialogo de parametros, destino e confirmacao de geracao.
- `HaCopyFile.prw`: utilitario auxiliar de copia.
- `exemplo-DPRFATD5.prw`: exemplo de uso completo.

## Regra Principal

Quando gerar um relatorio Excel novo:

- Use `ExcelXML():New()` como motor da planilha.
- Use `CellStyle():New()` para todo padrao visual.
- Use `BeginSql` para buscar dados, salvo se o usuario pedir outro padrao.
- Separe a rotina em funcoes pequenas: entrada, parametros, query, estilos, montagem da planilha e gravacao.
- Documente o cabecalho de cada funcao seguindo o padrao da skill.
- Preserve areas com `GetArea()` e `RestArea()`.
- Feche aliases temporarios criados por query.

## Arquitetura Recomendada

Organize relatorios novos com esta estrutura:

```advpl
#include "protheus.ch"
#include "topconn.ch"

User Function ZRELXLS()
    Local aArea := GetArea()

    /*/{Protheus.doc} ZRELXLS
    Gera relatorio Excel no padrao XML customizado.

    @type        User Function
    @author      Seu Nome
    @since       2026-05-09
    @return      Nil
    @obs         Usa as classes ExcelXML e CellStyle.
    /*/

    // Preparar parametros, estilos, query e geracao

    RestArea(aArea)
Return
```

Funcoes sugeridas:

- `ZRelPerg()`: monta ou chama parametros.
- `ZRelQry()`: executa `BeginSql` e retorna alias temporario.
- `ZRelStyle()`: cria estilos `CellStyle`.
- `ZRelMonta()`: monta abas, cabecalhos, colunas e linhas.
- `ZRelGrava()`: chama `GetXML()` e entrega o arquivo.

## Padrao Visual

Use como referencia o exemplo `assets/excel/exemplo-DPRFATD5.prw`.

Padroes observados:

- Fonte principal: `CALIBRI`.
- Titulo: tamanho 18, negrito, cor `#111827`, fundo branco.
- Cabecalho: tamanho 11, negrito, cor `#111827`, fundo `#E5E7EB`.
- Celula texto comum: tamanho 10, cor `#1F2933`, fundo branco.
- Valores monetarios: alinhamento a direita e formato de moeda.
- Numeros decimais: alinhamento a direita e formato `#,##0.00`.
- Datas: formato `Short Date`.
- Status/alertas:
  - Atencao: fonte `#92400E`, fundo `#FEF3C7`.
  - Sucesso: fonte `#065F46`, fundo `#D1FAE5`.
  - Erro: fonte `#991B1B`, fundo `#FEE2E2`.
- Bordas em todos os lados para titulo, cabecalho e linhas de dados.
- `SetWrapText(.T.)` em titulos, cabecalhos e textos longos.

## Recursos Da Classe ExcelXML

Use estes metodos quando apropriado:

- `SetFolder(nFolder)`: seleciona/cria aba.
- `SetFolderName(cName)`: nomeia aba.
- `SetColSize(aColSize)`: define larguras.
- `AddRow(cRowSize, aItens, xStyles, nPos)`: adiciona linha com dados e estilos.
- `SetMerge(nRow, nCol, nRowSize, nColSize)`: mescla celulas.
- `ShowGridLine(lShow)`: controla exibicao de grade.
- `SetZoom(nZoom)`: ajusta zoom.
- `SetPageSetup(...)` e `SetPrintSetup(...)`: configuram impressao.
- `GetXML(cArquivo)`: gera o arquivo.

## Recursos Da Classe CellStyle

Use estes metodos para manter o visual padronizado:

- `SetHAlign("Left"|"Right"|"Center")`
- `SetVAlign(...)`
- `SetFont(cName, nSize, cColor, lBold, lItalic, lUnderline, cVAlign, lStrikeThrough)`
- `SetInterior(cColor, cPattern)`
- `SetBorder("Top"|"Bottom"|"Left"|"Right")`
- `SetWrapText(lWrapText)`
- `SetNumberFormat(cFormat)`
- `SetProtect(lProtect)`

## Querys

Para relatórios, a query deve seguir tambem `references/querys-advpl.md`:

- Priorizar `BeginSql`.
- Evitar `SELECT *`.
- Filtrar por filial quando aplicavel.
- Respeitar `D_E_L_E_T_ = ' '` em tabelas Protheus.
- Usar `%Exp:variavel%` para parametros.
- Ordenar apenas quando a apresentacao exigir.
- Fechar o alias temporario ao final.

## Ao Responder Pedido De Relatorio

Entregue:

- Fonte ADVPL completo ou trecho principal, conforme o pedido.
- Lista dos assets/classes que precisam estar compilados no RPO.
- Explicacao dos estilos criados.
- Query com `BeginSql`.
- Pontos que dependem do dicionario do usuario.
- Orientacao de teste em homologacao.

Se o usuario pedir "no meu padrao de Excel", assuma este padrao da skill.
