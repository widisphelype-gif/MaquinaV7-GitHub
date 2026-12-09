# MaquinaV7 — GitHub Edition

Projeto preparado a partir do notebook original `MaquinaV7 — Ubuntu Cloud Desktop`.

## O que esta versão faz no GitHub

- Guarda o notebook original, sem resultados de execução que poderiam conter URL ou senha de uma sessão antiga.
- Usa GitHub Actions para validar o JSON do notebook e a sintaxe Python de todas as células.
- Gera um ZIP do projeto como artefato em cada execução bem-sucedida.

## Limite importante do GitHub Actions

O runner hospedado pelo GitHub é temporário. Ele serve para CI/testes e termina quando o workflow acaba. Portanto, esta configuração **não transforma Actions em um servidor Ubuntu permanente**, nem promete um desktop XFCE/Selkies acessível 24 horas. O notebook original foi escrito para Kaggle (`/kaggle/working`) e contém instalação de XFCE4, Selkies e Cloudflare Tunnel; não é correto simplesmente executá-lo num runner padrão e anunciar isso como um desktop estável.

Para ter um desktop remoto persistente, rode o ambiente em uma máquina/VM que você controla (ou num provedor que permita esse uso). O GitHub Actions pode validar e empacotar o projeto, ou automatizar deploy para essa máquina com credenciais guardadas em GitHub Secrets.

## Estrutura

```text
.github/workflows/validate.yml  # CI: valida e empacota
notebooks/MaquinaV7-Kaggle-original.ipynb
scripts/validate_notebook.py
requirements-dev.txt
README.md
```

## Como usar

1. Crie um repositório no GitHub chamado `MaquinaV7-GitHub`.
2. Envie todos os arquivos desta pasta para a branch `main`.
3. Abra **Actions** e execute o workflow `MaquinaV7 - Validate` (ou faça um push).
4. Quando terminar, abra a execução e baixe o artefato `MaquinaV7-GitHub` na seção **Artifacts**.

## Notebook original

O notebook foi mantido como referência. Ele foi criado para um ambiente Kaggle compatível com Ubuntu, não para GitHub Actions. Para executar no Kaggle, envie o arquivo da pasta `notebooks/` como notebook e siga as células na ordem indicada nele.

## Segurança

- Não coloque senhas, tokens, cookies ou credenciais no notebook nem no repositório.
- Use `Settings → Secrets and variables → Actions` para credenciais de deploy, se futuramente configurar um servidor próprio.
- A URL de um Cloudflare Quick Tunnel é pública; proteja o serviço com autenticação forte.
