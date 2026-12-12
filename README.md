# MaquinaV7 — GitHub Edition

Projeto baseado no notebook original **MaquinaV7 — Ubuntu Cloud Desktop**.

## Dois modos separados

1. **Validar e empacotar:** o workflow `MaquinaV7 - Validate` verifica o notebook e gera um ZIP.
2. **Abrir desktop temporário:** o workflow `MaquinaV7 - Ubuntu Desktop` inicia Ubuntu 24.04 + KDE Plasma + Selkies + Prism Launcher (Minecraft Java) e cria uma URL HTTPS temporária para acessar pelo navegador.

## Iniciar o desktop

Antes da primeira execução, configure o secret `MAQUINAV7_PASSWORD` em **Settings → Secrets and variables → Actions**. Use uma senha forte com pelo menos 16 caracteres. Ela não deve ser publicada nem enviada no chat.

Depois:
1. Abra **Actions**.
2. Selecione **MaquinaV7 - Ubuntu Desktop**.
3. Clique em **Run workflow** e escolha entre 10 e 330 minutos.
4. Abra o resumo da execução para pegar a URL HTTPS.
5. Acesse a URL e entre com usuário `jeph` e a senha configurada no secret.
6. Abra **Minecraft (Prism Launcher)** no menu KDE ou pelo atalho na área de trabalho. Entre com sua conta Microsoft que tenha Minecraft Java.

Para encerrar antes, cancele o workflow.

Consulte [docs/GITHUB-ACTIONS-DESKTOP.md](docs/GITHUB-ACTIONS-DESKTOP.md) para instruções e limitações completas.

## Limitações

- O runner é temporário. Não é uma VM permanente e os arquivos do runner, incluindo o Minecraft e os mundos baixados, são apagados quando o job termina. Faça backup dos mundos antes de encerrar.
- O job pode ser encerrado pelos limites ou regras do GitHub.
- GPU NVIDIA/NVENC não é garantida; a configuração usa CPU. Minecraft pode ter desempenho baixo.
- O Cloudflare Quick Tunnel gera uma URL pública temporária, protegida pelo login do Selkies. Não compartilhe URL e senha.
- O notebook original foi escrito para Kaggle e permanece como referência; não é executado diretamente pelo workflow novo.


## Google Colab com GPU

[![Abrir MaquinaV7 no Google Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/widisphelype-gif/MaquinaV7-GitHub/blob/main/notebooks/MaquinaV7-Colab-GPU.ipynb)

O notebook integrado está em [notebooks/MaquinaV7-Colab-GPU.ipynb](notebooks/MaquinaV7-Colab-GPU.ipynb). Abra pelo botão acima, selecione GPU em **Ambiente de execução → Alterar tipo de ambiente de execução** e execute as células em ordem.

**Atenção:** o Colab gratuito não permite desktops remotos/controle remoto. A parte de desktop remoto só deve ser usada em runtime pago com saldo positivo de unidades de computação, de acordo com as [regras oficiais do Colab](https://research.google.com/colaboratory/intl/pt-BR/faq.html). O tipo de GPU e o acesso variam; não há garantia de NVENC, OpenGL/Vulkan ou FPS.

## Estrutura

```text
.github/workflows/validate.yml
.github/workflows/maquinav7-desktop.yml
docs/GITHUB-ACTIONS-DESKTOP.md
notebooks/MaquinaV7-Kaggle-original.ipynb
scripts/validate_notebook.py
scripts/run-maquinav7-actions.sh
requirements-dev.txt
README.md
```


### Roblox
O script instala o Sober via Flatpak e cria um atalho na área de trabalho. Sober é um projeto comunitário não oficial para Roblox, não é suportado pela Roblox. **Atenção:** o Sober exige gráficos compatíveis e não oferece suporte garantido a máquinas virtuais sem GPU passthrough; no runner do GitHub Actions, o Roblox pode não abrir ou apresentar falhas gráficas. A instalação do pacote não garante que o jogo funcione nessa VM.
