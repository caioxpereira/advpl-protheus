# Skill ADVPL Protheus

Skill para auxiliar desenvolvimento ADVPL/TOTVS Protheus com padroes de codigo, queries com `BeginSql`, telas, relatorios Excel/XML, parametros SX1, pontos de entrada, MVC, MsExecAuto, REST e referencias externas.

## Instalar Em Outro Computador

### 1. Requisitos

- Codex instalado no computador.
- Git instalado.
- Acesso ao repositorio desta skill no GitHub.

### 2. Clonar Na Pasta De Skills

No PowerShell, execute:

```powershell
git clone https://github.com/caioxpereira/advpl-protheus.git $env:USERPROFILE\.codex\skills\advpl-protheus
```

Depois, reinicie o Codex para carregar a nova skill.

## Instalar Manualmente

Se preferir instalar sem Git:

1. Baixe o repositorio como `.zip` no GitHub.
2. Extraia a pasta.
3. Copie a pasta `advpl-protheus` para:

```text
C:\Users\SEU_USUARIO\.codex\skills\advpl-protheus
```

No seu Windows, normalmente o caminho pode ser escrito como:

```text
%USERPROFILE%\.codex\skills\advpl-protheus
```

Depois, reinicie o Codex.

## Testar A Skill

Depois de reiniciar o Codex, teste com:

```text
Use $advpl-protheus para criar uma rotina ADVPL com BeginSql.
```

Ou:

```text
Use $advpl-protheus para criar um relatorio Excel no meu padrao.
```

Ou:

```text
Use $advpl-protheus para criar uma tela ADVPL com MsDialog, FWLayer e grid.
```

## Atualizar A Skill

Quando a skill for atualizada no GitHub, no computador onde ela esta instalada execute:

```powershell
cd $env:USERPROFILE\.codex\skills\advpl-protheus
git pull
```

Depois, reinicie o Codex.

## Desinstalar

Para desinstalar manualmente, apague ou renomeie a pasta:

```text
%USERPROFILE%\.codex\skills\advpl-protheus
```

Depois, reinicie o Codex.

Uma forma segura e renomear para backup:

```text
advpl-protheus.bak
```

## Observacoes

- Se o repositorio estiver privado, o outro computador precisa ter permissao de acesso ao GitHub.
- Nao publique fontes com dados sensiveis, credenciais, nomes de clientes ou regras proprietarias em repositorio publico.
- Para distribuir para amigos, prefira um repositorio GitHub publico somente se os assets e exemplos puderem ser compartilhados.
