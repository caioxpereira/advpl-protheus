# Padroes ADVPL

## Estrutura Base

Use uma estrutura simples e previsivel:

```advpl
#include "protheus.ch"

User Function ZMinhaRot()
    Local aArea := GetArea()

    /*/{Protheus.doc} ZMinhaRot
    Descreva de forma objetiva o que a rotina faz.

    @type        User Function
    @author      Seu Nome
    @since       2026-05-09
    @param       Nenhum
    @return      Nil
    @obs         Informe dependencias, tabelas e cuidados relevantes.
    /*/

    // Logica principal

    RestArea(aArea)
Return
```

Para rotinas maiores, mantenha a `User Function` como entrada e mova regras para `Static Function`.

## Cabecalho De Funcoes

Documente o cabecalho das funcoes geradas ou alteradas. O cabecalho deve ajudar manutencao futura, sem virar texto excessivo.

Inclua quando aplicavel:

- Nome e objetivo da rotina.
- Tipo: `User Function`, `Static Function`, metodo, ponto de entrada ou job.
- Autor e data quando o usuario ou projeto usar esse padrao.
- Parametros com tipo esperado.
- Retorno.
- Tabelas, aliases, indices ou rotinas relacionadas.
- Observacoes sobre risco, dependencia de dicionario, transacao ou execucao em lote.

Modelo:

```advpl
/*/{Protheus.doc} NomeFuncao
Resumo objetivo da responsabilidade da funcao.

@type        Static Function
@author      Seu Nome
@since       2026-05-09
@param       cCodigo, Character, Codigo usado na busca
@return      Logical, .T. quando a validacao for aprovada
@obs         Depende da tabela ZXX configurada no dicionario.
/*/
```

## Areas E Aliases

- Preserve a area atual com `GetArea()`.
- Preserve areas especificas com `(cAlias)->(GetArea())` quando a rotina navegar mais de uma tabela.
- Restaure sempre com `RestArea()`.
- Antes de acessar campo, confirme alias aberto e posicionado.

Exemplo:

```advpl
Local aArea := GetArea()
Local aAreaSA1 := {}

DbSelectArea("SA1")
aAreaSA1 := SA1->(GetArea())
SA1->(DbSetOrder(1))

If SA1->(DbSeek(xFilial("SA1") + cCod + cLoja))
    // Usa SA1 com seguranca
EndIf

SA1->(RestArea(aAreaSA1))
RestArea(aArea)
```

## Cuidados Frequentes

- Considere filial com `xFilial()` em buscas por tabelas compartilhadas por filial.
- Evite `DbSelectArea()` sem restaurar contexto.
- Em alteracoes de dados, trate lock, erro e rollback conforme o padrao da rotina.
- Nao misture regra de interface com regra de persistencia quando a rotina crescer.
- Prefira nomes explicitos para aliases customizados e parametros.

## Revisao De Codigo

Ao revisar fonte ADVPL, procure:

- `GetArea()` sem `RestArea()`.
- Alias acessado sem estar aberto ou posicionado.
- `DbSeek()` sem conferir retorno.
- Campos customizados assumidos sem validacao.
- Locks sem liberacao.
- Rotinas que alteram dados fora de transacao quando o contexto exige atomicidade.
