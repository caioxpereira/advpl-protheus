# Parametros SX1

## Quando Usar

Use esta referencia sempre que uma rotina ADVPL precisar criar perguntas/parametros SX1, chamar `Pergunte()`, usar variaveis `MV_PARxx`, abrir tela de parametros ou preparar filtros de relatorio.

O padrao interno e:

- Criar uma funcao `DPRCRIASX1(cPerg)` ou equivalente na rotina.
- Dentro dela, chamar `U_DPRSX1(...)` para criar cada pergunta.
- Usar `Pergunte(cPerg, .F.)` para carregar parametros e `Pergunte(cPerg, .T.)` quando o usuario precisar editar.
- Ler os valores via `MV_PAR01`, `MV_PAR02`, etc.

O fonte de referencia da funcao `U_DPRSX1` esta em `assets/parametros/DPRSX1.prw`.

## Regra Principal

Sempre que criar parametros para uma rotina:

- Use como base a funcao `DPRCRIASX1`.
- Use grupo com ate 10 caracteres, normalmente o nome da rotina preenchido com `Padr("NOMEROT", 10)`.
- Crie ordens sequenciais como `"01"`, `"02"`, `"03"`.
- Defina pergunta, variavel, tipo, tamanho, decimal, validacao e F3 quando aplicavel.
- Mantenha perguntas claras e com `?` no final.
- Documente quais `MV_PARxx` serao usados pela rotina.
- Evite criar parametros soltos sem funcao dedicada.

## Exemplo De Uso

```advpl
User Function ZRELCLI()
    Local aArea := GetArea()
    Local cPerg := Padr("ZRELCLI", 10)

    /*/{Protheus.doc} ZRELCLI
    Gera relatorio usando parametros SX1.

    @type        User Function
    @author      Seu Nome
    @since       2026-05-09
    @return      Nil
    @obs         Cria perguntas via DPRCRIASX1 e usa MV_PAR01/MV_PAR02.
    /*/

    DPRCRIASX1(cPerg)
    Pergunte(cPerg, .F.)

    // Usar MV_PAR01, MV_PAR02...

    RestArea(aArea)
Return
```

## Modelo DPRCRIASX1

Adapte este modelo para a rotina:

```advpl
/*/{Protheus.doc} DPRCRIASX1
Cria perguntas SX1 utilizadas pela rotina.

@type        Static Function
@author      Seu Nome
@since       2026-05-09
@param       cPerg, Character, Grupo de perguntas SX1
@return      Nil
@obs         Usa U_DPRSX1 como funcao padrao de inclusao/ajuste na SX1.
/*/
Static Function DPRCRIASX1(cPerg)

    U_DPRSX1(cPerg, "01", "Cliente inicial", "Cliente inicial", "Cliente inicial", "MV_CH1",;
        "C", 6, 0, 0, "G", "", "SA1", "", "",;
        "", "", "", "", "", "",;
        "", "", "",;
        "", "", "",;
        "", "", "",;
        "", "", "",;
        {}, {}, {}, "")

    U_DPRSX1(cPerg, "02", "Cliente final", "Cliente final", "Cliente final", "MV_CH2",;
        "C", 6, 0, 0, "G", "", "SA1", "", "",;
        "", "", "", "", "", "",;
        "", "", "",;
        "", "", "",;
        "", "", "",;
        "", "", "",;
        {}, {}, {}, "")

Return
```

## Relacao Com MV_PAR

Ao usar `Pergunte(cPerg, .F.)`, o Protheus popula `MV_PAR01`, `MV_PAR02` e assim por diante conforme a ordem das perguntas.

Documente sempre:

- `MV_PAR01`: significado.
- `MV_PAR02`: significado.
- Validacoes e valores padrao.
- Tipo esperado de cada parametro.

## Sobre U_DPRSX1

`U_DPRSX1`:

- Preserva area com `GetArea()` e `RestArea()`.
- Usa `SX1` com ordem 1.
- Faz `DbSeek(cGrupo + cOrdem)`.
- Inclui pergunta com `RecLock("SX1", .T.)` quando nao existe.
- Ajusta perguntas antigas sem `?` no final.
- Evita depender de `PutSX1`, que pode falhar em alguns ambientes Protheus 12.

## Cuidados

- Nao recrie parametros sem necessidade a cada execucao se o padrao do cliente preferir carga controlada.
- Validar se SX1 esta disponivel e se o usuario tem permissao para gravar no ambiente.
- Em producao, testar criacao/atualizacao de perguntas em homologacao antes.
- Se usar F3, confirme o cadastro relacionado.
- Para parametros de data, produto, cliente, filial ou vendedor, use validacoes/F3 adequados ao ambiente.

## Ao Responder Pedido Com Parametros

Entregue:

- Funcao principal chamando `DPRCRIASX1(cPerg)`.
- Funcao `DPRCRIASX1` com chamadas `U_DPRSX1`.
- Mapa dos `MV_PARxx`.
- Uso dos parametros em `BeginSql` com `%Exp:MV_PARxx%`.
- Observacoes sobre SX1, F3, validacoes e homologacao.
