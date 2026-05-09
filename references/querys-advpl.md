# Querys ADVPL

## Preferencia

Priorize `BeginSql` para consultas SQL em ADVPL quando o ambiente e a rotina permitirem. Use abordagens antigas ou montagem manual de string somente quando houver motivo tecnico claro, compatibilidade legada ou limitacao do contexto.

## Objetivo

Escreva querys robustas, legiveis e inteligentes:

- Filtrar cedo para reduzir volume de dados.
- Usar joins explicitos e condicoes claras.
- Respeitar filial, delecao logica e compartilhamento das tabelas.
- Evitar `SELECT *`.
- Nomear aliases SQL de forma curta e consistente.
- Projetar apenas colunas necessarias.
- Considerar indices existentes e campos de maior seletividade.
- Separar regra de negocio complexa em etapas compreensiveis quando isso melhorar manutencao.

## Padrao Com BeginSql

```advpl
#include "protheus.ch"
#include "topconn.ch"

User Function ZQryExemp()
    Local aArea := GetArea()
    Local cAliasQry := GetNextAlias()

    /*/{Protheus.doc} ZQryExemp
    Consulta exemplo usando BeginSql.

    @type        User Function
    @author      Seu Nome
    @since       2026-05-09
    @return      Nil
    @obs         Ajustar campos e filtros conforme dicionario do ambiente.
    /*/

    BeginSql Alias cAliasQry
        SELECT
            SA1.A1_FILIAL,
            SA1.A1_COD,
            SA1.A1_LOJA,
            SA1.A1_NOME
        FROM
            %table:SA1% SA1
        WHERE
            SA1.D_E_L_E_T_ = ' '
            AND SA1.A1_FILIAL = %xFilial:SA1%
            AND SA1.A1_COD = %exp:cCod%
    EndSql

    While !(cAliasQry)->(EOF())
        // Processar registros
        (cAliasQry)->(DbSkip())
    EndDo

    (cAliasQry)->(DbCloseArea())
    RestArea(aArea)
Return
```

## Filtros Obrigatorios Em Tabelas Protheus

Em tabelas padrao ou customizadas com delecao logica:

```sql
TABELA.D_E_L_E_T_ = ' '
```

Quando a tabela usa filial:

```sql
TABELA.CAMPO_FILIAL = %xFilial:TABELA%
```

Confirme o campo de filial real no dicionario. Em tabelas padrao, geralmente segue o prefixo da tabela, como `A1_FILIAL`, `B1_FILIAL` ou `C5_FILIAL`.

## Parametros E Seguranca

- Use macros de expressao do `BeginSql`, como `%exp:variavel%`, para valores vindos do ADVPL.
- Evite concatenar valores diretamente em SQL.
- Normalize datas, strings e numeros antes da query quando a origem puder ser inconsistente.
- Para filtros opcionais, mantenha a logica facil de auditar.

## Performance

Antes de sugerir uma query final, considere:

- Campos usados em `WHERE` e `JOIN`.
- Cardinalidade dos filtros.
- Volume esperado.
- Necessidade real de ordenacao.
- Custo de funcoes no `WHERE`.
- Possibilidade de quebrar uma consulta muito pesada em etapas.

Evite:

- Funcoes sobre campos indexados no `WHERE`, quando impedirem uso eficiente de indice.
- `ORDER BY` sem necessidade.
- Subqueries complexas quando um join simples resolve.
- Buscar campos que nao serao usados.

## Ao Responder Pedidos De Query

Entregue, quando aplicavel:

- Query com `BeginSql`.
- Explicacao curta dos filtros principais.
- Suposicoes sobre tabelas, campos, filial e indices.
- Pontos de performance a validar no ambiente.
- Alternativa somente se o usuario pedir compatibilidade com rotina legada sem `BeginSql`.
