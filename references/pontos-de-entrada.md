# Pontos De Entrada

## Abordagem

Antes de implementar um ponto de entrada, confirme:

- Nome exato do ponto de entrada.
- Rotina padrao onde ele executa.
- Momento de execucao: antes, durante ou depois da gravacao.
- Parametros recebidos e retorno esperado.
- Se pode bloquear operacao, alterar valores ou apenas complementar informacao.

## Cuidados

- Preserve area de trabalho.
- Nao altere aliases padrao sem restaurar.
- Respeite retorno esperado pelo ponto de entrada.
- Evite efeitos colaterais quando o ponto executa muitas vezes no mesmo processo.
- Quando depender de variaveis publicas ou privadas da rotina padrao, sinalize a fragilidade.

## Modelo Geral

```advpl
#include "protheus.ch"

User Function PEEXEMP()
    Local aArea := GetArea()
    Local lRet := .T.

    // Validacoes e customizacoes

    RestArea(aArea)
Return lRet
```

Adapte o tipo de retorno conforme a documentacao do ponto de entrada.
