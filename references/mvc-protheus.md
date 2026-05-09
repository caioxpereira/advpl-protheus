# MVC Protheus

## Quando Usar

Use esta referencia para criar ou revisar rotinas MVC com `FWFormModel`, `FWFormView`, browses e formularios de manutencao.

## Estrutura Conceitual

Uma rotina MVC normalmente separa:

- Entrada da rotina, geralmente uma `User Function`.
- ModelDef para estrutura de dados, regras e validacoes.
- ViewDef para interface.
- MenuDef para acoes disponiveis.

## Cuidados

- Confirme tabela principal, chave, indices e campos obrigatorios no dicionario.
- Nao invente campos SX3. Use nomes placeholders se o usuario nao informou.
- Valide regras no model sempre que forem regras de negocio, nao apenas na interface.
- Em tabelas customizadas, confirme prefixo, filial e chave primaria esperada.
- Explique onde o fonte deve ser compilado e como a rotina sera chamada no menu.

## Resposta Recomendada

Ao gerar MVC, entregue:

- Fonte completo em ADVPL.
- Lista de suposicoes sobre tabela/campos.
- Pontos que o usuario precisa ajustar no dicionario.
- Passos de compilacao e teste em homologacao.
