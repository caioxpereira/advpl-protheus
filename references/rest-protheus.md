# REST Protheus

## Quando Usar

Use esta referencia para criar ou revisar servicos REST em ADVPL, consumo de APIs externas, manipulacao de JSON e integracoes via AppServer.

## Cuidados

- Confirme se o ambiente usa REST nativo do Protheus, framework especifico ou camada customizada.
- Nao exponha credenciais em fonte.
- Valide entrada antes de gravar dados.
- Retorne erros com mensagens claras e sem vazar detalhes sensiveis.
- Para consumo externo, trate timeout, status HTTP, payload invalido e indisponibilidade.

## Boas Praticas

- Separar parsing/validacao, regra de negocio e persistencia.
- Registrar logs uteis para suporte sem gravar dados sensiveis.
- Documentar contrato: metodo, rota, parametros, body e resposta.
- Em endpoints que alteram dados, prever idempotencia quando o integrador pode reenviar requisicoes.
