# MsExecAuto

## Quando Usar

Use `MsExecAuto` para automatizar rotinas padrao do Protheus quando a regra deve passar pela validacao oficial da rotina, como inclusao de pedidos, clientes, produtos ou documentos.

## Cuidados

- Monte arrays de campos conforme a rotina automatica esperada.
- Informe operacao correta, como inclusao, alteracao ou exclusao.
- Trate retorno e erros da rotina automatica.
- Evite gravar direto em tabelas padrao quando existe rotina automatica confiavel para o processo.
- Teste em homologacao com massa pequena antes de executar em lote.

## Padrao De Resposta

Ao ajudar com `MsExecAuto`, peca ou destaque:

- Rotina alvo.
- Operacao desejada.
- Campos obrigatorios.
- Origem dos dados.
- Como registrar erros por item processado.

## Esqueleto

```advpl
#include "protheus.ch"

User Function ZAuto()
    Local aArea := GetArea()
    Local aCab  := {}
    Local lOk   := .T.

    // aCab deve ser montado conforme a rotina automatica alvo

    Begin Transaction
        // MsExecAuto({|x,y| RotinaAuto(x,y)}, aCab, 3)
        // Tratar erro conforme padrao da rotina
    End Transaction

    RestArea(aArea)
Return lOk
```

Nao apresente esse esqueleto como codigo final sem adaptar a rotina automatica real.
