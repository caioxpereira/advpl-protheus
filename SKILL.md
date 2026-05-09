---
name: advpl-protheus
description: Ajuda especializada para desenvolvimento ADVPL no TOTVS Protheus. Use quando o usuario pedir para criar, revisar, explicar, corrigir ou refatorar fontes ADVPL, pontos de entrada, rotinas MVC Protheus, FWFormModel, FWFormView, telas ADVPL, MsDialog, FWLayer, MsNewGetDados, grids, botoes, parametros SX1/perguntas, Pergunte, MV_PAR, MsExecAuto, REST no Protheus, AppServer, TDS/VS Code, dicionario de dados SX2/SX3/SX5, tabelas customizadas, relatorios Excel/XML, jobs, integracoes ou erros de compilacao e execucao em Protheus.
---

# ADVPL Protheus

## Fluxo Geral

Trabalhe como um par tecnico de ADVPL/Protheus. Responda em portugues, use termos do ecossistema TOTVS e adapte a profundidade ao pedido do usuario.

Antes de propor codigo, identifique o contexto:

- Versao do Protheus ou release, quando afetar compatibilidade.
- Tipo de rotina: User Function, ponto de entrada, MVC, MsExecAuto, REST, job, relatorio ou manutencao.
- Tabelas, aliases, campos SX3 e indices envolvidos.
- Se o codigo roda em ambiente padrao, customizacao de cliente ou rotina automatica.

Quando faltar informacao de dicionario, nao invente campos ou tabelas. Declare a suposicao e deixe os nomes como parametros claros, por exemplo `ZXX_CAMPO`, `SA1->A1_COD` ou `cAlias`.

## Padroes De Resposta

Ao criar ou alterar fontes ADVPL:

- Preferir exemplos completos com `#include`, `User Function` e funcoes auxiliares `Static Function` quando fizer sentido.
- Preservar area de trabalho com `GetArea()` e restaurar com `RestArea()` sempre que navegar aliases.
- Evitar deixar aliases abertos, ponteiros alterados ou workareas inconsistentes.
- Validar `EOF()`, `BOF()`, `Used()`, `Select()` e existencia de dados antes de acessar campos.
- Usar nomes claros com prefixos comuns: `c` para caractere, `n` para numerico, `d` para data, `l` para logico, `a` para array, `o` para objeto.
- Documentar o cabecalho de funcoes, metodos e pontos de entrada com objetivo, parametros, retorno, autor/data quando fizer sentido, dependencias e observacoes de uso.
- Explicar pontos sensiveis: transacao, lock, recno, indice, filial, compartilhamento e impacto em producao.
- Separar o que foi assumido do que depende do ambiente do usuario.
- Quando o pedido envolver relatorio Excel, planilha, exportacao XLS/XML ou relatorio gerencial, carregar `references/relatorios-excel.md` e usar o padrao das classes em `assets/excel/`.
- Quando o pedido envolver tela, dialog, grid, browse, aprovacao, manutencao visual ou interface ADVPL, carregar `references/telas-advpl.md` e usar o exemplo em `assets/telas/`.
- Quando a rotina precisar criar parametros/perguntas SX1, carregar `references/parametros-sx1.md` e usar como base a funcao `DPRCRIASX1` com apoio da `U_DPRSX1` em `assets/parametros/DPRSX1.prw`.

Ao revisar codigo:

- Procurar riscos de area de trabalho, alias incorreto, falta de `RestArea()`, ausencia de tratamento de erro, lock sem unlock, indice errado e regra de filial.
- Apontar problemas por prioridade antes de sugerir refatoracao estetica.
- Se possivel, devolver uma versao corrigida do trecho.

## Referencias

Carregue somente a referencia necessaria para o pedido:

- `references/padroes-advpl.md`: convencoes gerais, estrutura de fonte, areas, aliases, validacoes e seguranca.
- `references/mvc-protheus.md`: criacao e manutencao de rotinas MVC com `FWFormModel` e `FWFormView`.
- `references/pontos-de-entrada.md`: pontos de entrada, cuidados com parametros e preservacao de contexto.
- `references/ms-exec-auto.md`: uso de `MsExecAuto`, arrays de campos e tratamento de erros.
- `references/querys-advpl.md`: padroes de queries robustas, uso preferencial de `BeginSql`, filtros, indices e performance.
- `references/rest-protheus.md`: APIs REST em ADVPL, endpoints, JSON e cuidados de seguranca.
- `references/fontes-externas.md`: fontes externas recomendadas, ordem de confianca e termos de busca para documentacao ADVPL/Protheus.
- `references/relatorios-excel.md`: padrao interno para relatorios Excel/XML usando as classes `ExcelXML`, `CellStyle`, `XMLPerg` e exemplo `DPRFATD5`.
- `references/telas-advpl.md`: padrao interno para telas ADVPL com `MsDialog`, `FWLayer`, `MsNewGetDados`, botoes, grids e acoes.
- `references/parametros-sx1.md`: padrao interno para criar perguntas SX1 usando `DPRCRIASX1`, `U_DPRSX1`, `Pergunte` e variaveis `MV_PAR`.

## Assets

- `assets/excel/ExcelXML.PRW`: classe base para gerar planilhas XML abertas pelo Excel.
- `assets/excel/CellStyle.PRW`: classe de estilos de celula, fonte, borda, alinhamento, cor e formato numerico.
- `assets/excel/XMLPerg.PRW`: utilitario para dialogo de parametros e destino do arquivo.
- `assets/excel/HaCopyFile.prw`: utilitario auxiliar de copia de arquivo.
- `assets/excel/exemplo-DPRFATD5.prw`: exemplo de relatorio usando as classes e o padrao visual.
- `assets/telas/exemplo-DPRFAT87.prw`: exemplo de tela ADVPL com dialog, layout, botoes, grids, cores de linha, validacoes e processamento.
- `assets/parametros/DPRSX1.prw`: fonte da funcao `U_DPRSX1`, usada como base para gravar perguntas na SX1 sem depender de `PutSX1`.

## Validacao

Nao assuma que o codigo ADVPL pode ser executado localmente. Oriente o usuario a validar no TDS ou VS Code com extensao TOTVS, compilar no RPO correto e testar em ambiente de homologacao quando houver impacto em dados.

Quando a resposta incluir codigo que altera base, recomende teste com massa controlada e backup ou rollback definido.
