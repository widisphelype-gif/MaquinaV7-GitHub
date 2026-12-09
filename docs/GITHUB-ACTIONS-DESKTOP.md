# MaquinaV7 no GitHub Actions

Esta versão mantém o notebook original de Kaggle como referência e adiciona um segundo modo: iniciar um desktop Ubuntu temporário em um runner do GitHub Actions.

## O que foi adicionado

- Workflow manual `.github/workflows/maquinav7-desktop.yml`.
- Script `scripts/run-maquinav7-actions.sh` para preparar Ubuntu 24.04, KDE Plasma, Prism Launcher (Minecraft Java), Java 17/21, Selkies 2.2.1 e Cloudflare Quick Tunnel.
- Login obrigatório do Selkies. A senha vem de um GitHub Secret, não fica no código e não é impressa nos logs.
- Sessão com duração configurável de 10 a 330 minutos.
- O workflow de validação do notebook continua separado e não foi alterado.

## Configuração obrigatória (uma vez)

1. Abra o repositório no GitHub.
2. Vá em **Settings → Secrets and variables → Actions → New repository secret**.
3. Nome: `MAQUINAV7_PASSWORD`.
4. Valor: crie uma senha forte com pelo menos 16 caracteres. Não envie essa senha no chat e não a coloque em arquivos do repositório.
5. Salve o secret.

Sem esse secret o workflow para antes de abrir a sessão, por segurança.

## Como ligar o desktop

1. Abra a aba **Actions** do repositório.
2. Escolha **MaquinaV7 - Ubuntu Desktop**.
3. Clique em **Run workflow**.
4. Escolha o tempo (por exemplo, 60 minutos) e confirme.
5. Abra a execução e veja o resumo do job. Ele mostra a URL HTTPS e o usuário `jeph`.
6. Entre com a senha que você mesmo colocou no secret `MAQUINAV7_PASSWORD`.

Para desligar antes, cancele a execução do workflow.

## Limites importantes

- É uma VM/runner hospedada e temporária, não uma máquina virtual persistente.
- O desktop só existe enquanto o job estiver executando. Ao terminar/cancelar, a URL deixa de funcionar e os arquivos criados no runner, incluindo instâncias e mundos baixados, são descartados. Faça backup dos mundos antes de encerrar.
- A duração pedida é limitada a 330 minutos; o GitHub também pode encerrar jobs por limites da plataforma ou indisponibilidade.
- Runner hospedado padrão não garante GPU NVIDIA/NVENC. Esta configuração usa codificação por CPU; desempenho e FPS dependem da carga e da rede. Minecraft pode ficar lento e não há garantia de desempenho para jogar.
- Cloudflare Quick Tunnel fornece uma URL pública temporária. A autenticação do Selkies fica ligada; não compartilhe a URL e a senha com outras pessoas.
- O workflow instala pacotes do Ubuntu, Selkies do PyPI e cloudflared do repositório oficial do Cloudflare durante a execução.

## Estrutura

```text
.github/workflows/validate.yml              # valida notebook e cria artefato
.github/workflows/maquinav7-desktop.yml      # inicia desktop temporário
scripts/validate_notebook.py                 # validação
scripts/run-maquinav7-actions.sh             # preparação e inicialização do desktop
notebooks/MaquinaV7-Kaggle-original.ipynb    # notebook original para Kaggle
```

## Notebook Kaggle

O notebook original continua preservado. Ele usa caminhos e pressupostos próprios do Kaggle, por isso não é executado diretamente no runner. O workflow novo reproduz a inicialização necessária para o runner Ubuntu.


### Roblox
O script instala o Sober via Flatpak e cria um atalho na área de trabalho. Sober é um projeto comunitário não oficial para Roblox, não é suportado pela Roblox. **Atenção:** o Sober exige gráficos compatíveis e não oferece suporte garantido a máquinas virtuais sem GPU passthrough; no runner do GitHub Actions, o Roblox pode não abrir ou apresentar falhas gráficas. A instalação do pacote não garante que o jogo funcione nessa VM.
