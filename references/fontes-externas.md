# Fontes Externas

## Prioridade De Busca

Quando precisar consultar documentacao externa sobre ADVPL/Protheus, priorize fontes nesta ordem:

1. Documentacao oficial TOTVS TDN.
2. Central de Atendimento TOTVS.
3. Portal TOTVS Developers para APIs, integracoes e documentacao moderna.
4. Base interna do usuario, quando ele fornecer fontes, padroes ou documentacao do cliente.
5. Forum TOTVS para discussoes, duvidas recorrentes e indicios de comportamento.
6. Fontes independentes e GitHub somente como apoio, exemplos e pesquisa comparativa, nunca como autoridade final.

Sempre que usar fonte externa, prefira citar ou mencionar a origem consultada. Se houver conflito entre fonte oficial e fonte independente, siga a fonte oficial ou destaque a divergencia.

## Links Uteis

- TDN AdvPL: https://tdn.totvs.com/display/tec/AdvPL
- TDN comandos AdvPL: https://tdn.totvs.com/display/tec/AdvPL+-+Comandos
- TDN ProtheusDOC: https://tdn.totvs.com/display/tec/ProtheusDOC
- Central de Atendimento TOTVS - Customizacoes ADVPL: https://centraldeatendimento.totvs.com/hc/pt-br/sections/1500001533641-Customiza%C3%A7%C3%B5es-ADVPL
- Central de Atendimento TOTVS - Web Service ADVPL: https://centraldeatendimento.totvs.com/hc/pt-br/sections/1500001567342-ADVPL-Web-Service
- TOTVS Developers: https://developers.totvs.com/
- Forum TOTVS: https://forum.totvs.io/

## Fontes De Apoio

Use estas fontes para exemplos, discussoes, artigos praticos e comparacao de abordagens. Valide sempre contra documentacao oficial, dicionario real do ambiente e testes em homologacao:

- Terminal de Informacao: https://terminaldeinformacao.com/
- BlackTDN: https://www.blacktdn.com.br/
- Protheus ADVPL: https://protheusadvpl.com.br/
- GitHub: https://github.com/

## Padrao De Busca

Use buscas objetivas combinando produto, tecnologia e assunto:

```text
site:tdn.totvs.com ADVPL <funcao-ou-comando>
site:tdn.totvs.com Protheus <assunto>
site:centraldeatendimento.totvs.com ADVPL <erro-ou-rotina>
site:developers.totvs.com Protheus API <assunto>
site:forum.totvs.io ADVPL <erro-ou-assunto>
site:terminaldeinformacao.com ADVPL <assunto>
site:blacktdn.com.br ADVPL <funcao-ou-rotina>
site:protheusadvpl.com.br ADVPL <assunto>
site:github.com ADVPL Protheus <assunto>
```

Exemplos:

```text
site:tdn.totvs.com ADVPL BeginSql
site:tdn.totvs.com ProtheusDOC ADVPL
site:centraldeatendimento.totvs.com MsExecAuto pedido de venda Protheus
site:centraldeatendimento.totvs.com ADVPL erro variable does not exist
site:developers.totvs.com Protheus REST API
site:forum.totvs.io FWRest Protheus
site:terminaldeinformacao.com MVC Protheus
site:blacktdn.com.br BeginSql ADVPL
site:protheusadvpl.com.br ponto de entrada ADVPL
site:github.com ADVPL Protheus FWRest
```

## GitHub

Use o GitHub para encontrar exemplos e projetos abertos, principalmente com estas buscas:

```text
ADVPL Protheus
TLPP
FWRest
MVC Protheus
BeginSql ADVPL
MsExecAuto Protheus
```

Ao usar exemplos do GitHub:

- Verifique data do repositorio, atividade, contexto e licenca.
- Nao assuma que o codigo compila no ambiente do usuario.
- Nao copie codigo inteiro sem necessidade.
- Extraia padroes e adapte ao dicionario, release e regra de negocio do usuario.
- Prefira exemplos pequenos e explique o que foi inferido.

## Regras Para Usar Informacao Externa

- Verifique a data, release ou versao citada quando a informacao puder variar por ambiente.
- Nao copie exemplos externos sem adaptar ao contexto do usuario.
- Nao trate artigo antigo como verdade absoluta para release atual.
- Quando a documentacao estiver incompleta, diga que a resposta e uma inferencia tecnica.
- Para pontos de entrada, confirme nome, parametros e retorno esperado na fonte oficial ou na documentacao do cliente.
- Para tabelas e campos, priorize o dicionario real do ambiente do usuario.

## Fontes Independentes

Fontes independentes podem ajudar a descobrir tabelas, campos, exemplos e discussoes, mas devem ser usadas com cuidado. Antes de aplicar em codigo final, valide contra:

- Dicionario do ambiente.
- Documentacao oficial.
- Padrao interno do cliente.
- Teste em homologacao.
