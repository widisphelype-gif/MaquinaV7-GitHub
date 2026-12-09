#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="/opt/maquinav7"
PORT="8080"
RUN_USER="maquinav7"
SELKIES_BIN="${ROOT_DIR}/venv/bin/selkies"
PASSWORD_FILE="/home/${RUN_USER}/.config/selkies/password"
LOG_DIR="${ROOT_DIR}/Logs"
mkdir -p "$LOG_DIR"

if [[ -z "${MAQUINAV7_PASSWORD:-}" ]]; then
  echo "::error::Configure o GitHub Secret MAQUINAV7_PASSWORD antes de iniciar."
  exit 1
fi
if [[ ${#MAQUINAV7_PASSWORD} -lt 16 ]]; then
  echo "::error::MAQUINAV7_PASSWORD precisa ter pelo menos 16 caracteres."
  exit 1
fi
echo "::add-mask::${MAQUINAV7_PASSWORD}"

cleanup() {
  set +e
  [[ -n "${TUNNEL_PID:-}" ]] && kill "$TUNNEL_PID" 2>/dev/null
  [[ -n "${SELKIES_PID:-}" ]] && kill "$SELKIES_PID" 2>/dev/null
}
trap cleanup EXIT INT TERM

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates curl wget git dbus-x11 x11-utils x11-xserver-utils \
  plasma-desktop plasma-workspace kwin-x11 dolphin konsole \
  pulseaudio pulseaudio-utils \
  python3 python3-venv python3-pip \
  ffmpeg mesa-utils libgl1 libegl1 \
  gstreamer1.0-tools gstreamer1.0-plugins-base \
  gstreamer1.0-plugins-good gstreamer1.0-plugins-bad \
  gstreamer1.0-plugins-ugly gstreamer1.0-libav \
  fonts-liberation fonts-noto-color-emoji unzip zip wget gpg sudo

# Prism Launcher (Minecraft Java): repositório oficial do projeto para Ubuntu.
curl --retry 5 --retry-all-errors --retry-delay 3 -fsSL \
  https://prism-launcher-for-debian.github.io/repo/prismlauncher.gpg \
  -o /usr/share/keyrings/prismlauncher-archive-keyring.gpg
chmod 644 /usr/share/keyrings/prismlauncher-archive-keyring.gpg
UBUNTU_SUITE="$(. /etc/os-release; echo "${UBUNTU_CODENAME:-${VERSION_CODENAME}}")"
cat > /etc/apt/sources.list.d/prismlauncher.sources <<EOF
Types: deb
URIs: https://prism-launcher-for-debian.github.io/repo
Suites: ${UBUNTU_SUITE}
Components: main
Signed-By: /usr/share/keyrings/prismlauncher-archive-keyring.gpg
EOF
apt-get update
# Java 17 atende Minecraft 1.17–1.20.4; Java 21 atende versões 1.20.5+.
apt-get install -y --no-install-recommends prismlauncher openjdk-17-jre openjdk-21-jre

# Roblox Player via Sober (Flatpak/Flathub). Projeto comunitário, não oficial.
apt-get install -y --no-install-recommends flatpak xdg-desktop-portal xdg-desktop-portal-gtk
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --system --noninteractive -y flathub org.vinegarhq.Sober

if ! id "$RUN_USER" >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash "$RUN_USER"
fi
# Permite administração via sudo sem senha nesta VM temporária do próprio usuário.
usermod -aG sudo "$RUN_USER"
printf '%s\n' "$RUN_USER ALL=(ALL:ALL) NOPASSWD:ALL" > /etc/sudoers.d/maquinav7
chmod 440 /etc/sudoers.d/maquinav7
visudo -cf /etc/sudoers.d/maquinav7
install -d -o "$RUN_USER" -g "$RUN_USER" \
  "/home/$RUN_USER/.config/selkies" \
  "/home/$RUN_USER/Desktop" \
  "$ROOT_DIR"
chown -R "$RUN_USER:$RUN_USER" "$ROOT_DIR"

# Atalho visível na área de trabalho do KDE.
cat > "/home/$RUN_USER/Desktop/Minecraft.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Minecraft (Prism Launcher)
Comment=Iniciar Minecraft Java pelo Prism Launcher
Exec=prismlauncher
Icon=applications-games
Terminal=false
Categories=Game;
EOF
chown "$RUN_USER:$RUN_USER" "/home/$RUN_USER/Desktop/Minecraft.desktop"
chmod 755 "/home/$RUN_USER/Desktop/Minecraft.desktop"

cat > "/home/$RUN_USER/Desktop/Roblox.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Roblox (Sober)
Comment=Iniciar Roblox pelo Sober
Exec=flatpak run org.vinegarhq.Sober
Icon=org.vinegarhq.Sober
Terminal=false
Categories=Game;
EOF
chown "$RUN_USER:$RUN_USER" "/home/$RUN_USER/Desktop/Roblox.desktop"
chmod 755 "/home/$RUN_USER/Desktop/Roblox.desktop"

printf '%s' "$MAQUINAV7_PASSWORD" > "$PASSWORD_FILE"
chmod 600 "$PASSWORD_FILE"
chown "$RUN_USER:$RUN_USER" "$PASSWORD_FILE"
unset MAQUINAV7_PASSWORD
PASSWORD_VALUE="$(cat "$PASSWORD_FILE")"

python3 -m venv "$ROOT_DIR/venv"
"$ROOT_DIR/venv/bin/python" -m pip install --upgrade pip
"$ROOT_DIR/venv/bin/pip" install "selkies==2.2.1"

# Diretório de sessão do usuário do desktop.
install -d -o "$RUN_USER" -g "$RUN_USER" "/run/user/$(id -u "$RUN_USER")"
RUNTIME_DIR="/run/user/$(id -u "$RUN_USER")"
install -d -o "$RUN_USER" -g "$RUN_USER" "$RUNTIME_DIR/pulse"
chown "$RUN_USER:$RUN_USER" "$RUNTIME_DIR"
chmod 700 "$RUNTIME_DIR"

# Áudio desativado para evitar falhas de inicialização; desktop funciona sem ele.

# KDE Plasma + Selkies: transporte WebSocket funciona pelo túnel HTTP/TCP.
SELKIES_ENV=(
  "HOME=/home/$RUN_USER"
  "USER=$RUN_USER"
  "LOGNAME=$RUN_USER"
  "PATH=$ROOT_DIR/venv/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
  "LANG=C.UTF-8"
  "XDG_CURRENT_DESKTOP=KDE"
  "XDG_SESSION_DESKTOP=KDE"
  "XDG_SESSION_TYPE=x11"
  "KDE_FULL_SESSION=true"
  "QT_X11_NO_MITSHM=1"
  "XDG_RUNTIME_DIR=$RUNTIME_DIR"
  "PULSE_RUNTIME_PATH=$RUNTIME_DIR/pulse"
  "PULSE_SERVER=unix:$RUNTIME_DIR/pulse/native"
  "SELKIES_WAYLAND=false"
  "SELKIES_PORT=$PORT"
  "SELKIES_PUBLIC=false"
  "SELKIES_ENABLE_HTTPS=false"
  "SELKIES_ENABLE_BASIC_AUTH=true"
  "SELKIES_BASIC_AUTH_USER=jeph"
  "SELKIES_BASIC_AUTH_PASSWORD_FILE=$PASSWORD_FILE"
  "SELKIES_BASIC_AUTH_PASSWORD=$PASSWORD_VALUE"
  "SELKIES_MODE=websockets"
  "SELKIES_ENCODER=h264enc"
  "SELKIES_USE_CPU=true"
  "SELKIES_FRAMERATE=30"
  "SELKIES_VIDEO_BITRATE=6000"
  "SELKIES_VIDEO_CRF=25"
  "SELKIES_AUDIO_ENABLED=false"
  "SELKIES_AUDIO_ON_START=false"
  "SELKIES_AUDIO_DEVICE_NAME=output.monitor"
  "SELKIES_AUDIO_BITRATE=128000"
  "SELKIES_AUDIO_CHANNELS=2"
  "SELKIES_MICROPHONE_ENABLED=false"
  "SELKIES_MICROPHONE_ON_START=never"
  "SELKIES_ENABLE_CLIPBOARD=true"
  "SELKIES_ENABLE_BINARY_CLIPBOARD=true"
  "SELKIES_CLIPBOARD_SEAMLESS=true"
  "SELKIES_FILE_TRANSFERS=upload,download"
  "SELKIES_FILE_MANAGER_PATH=/home/$RUN_USER/Desktop"
  "SELKIES_ENABLE_RESIZE=true"
  "SELKIES_SCALING_DPI=96"
  "SELKIES_ENABLE_CURSORS=true"
  "SELKIES_USE_BROWSER_CURSORS=true"
  "SELKIES_ENABLE_SHARING=false"
  "SELKIES_ENABLE_SHARED=false"
  "SELKIES_UI_TITLE=MaquinaV7 - Ubuntu Cloud Desktop"
)

# Selkies session cria os barramentos D-Bus e o Xvfb; inicia o KDE em X11.
if ! command -v startplasma-x11 >/dev/null 2>&1; then
  echo "::error::O comando startplasma-x11 não foi instalado pelo KDE Plasma."
  exit 1
fi

runuser -u "$RUN_USER" -- env "${SELKIES_ENV[@]}" \
  "$SELKIES_BIN" session \
  --session=startplasma-x11 --port="$PORT" --enable-https=false \
  --enable-basic-auth=true --mode=websockets --encoder=h264enc \
  --enable-resize=true --ui-title="MaquinaV7 - Ubuntu Cloud Desktop" \
  >"$LOG_DIR/selkies.log" 2>&1 &
SELKIES_PID=$!
unset PASSWORD_VALUE SELKIES_ENV

echo "Aguardando Selkies iniciar..."
for i in $(seq 1 120); do
  CODE="$(curl -sS -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/" || true)"
  if [[ "$CODE" == "200" || "$CODE" == "401" || "$CODE" == "403" ]]; then
    break
  fi
  if ! kill -0 "$SELKIES_PID" 2>/dev/null; then
    echo "::error::Selkies encerrou durante a inicialização."
    tail -n 100 "$LOG_DIR/selkies.log" || true
    exit 1
  fi
  sleep 2
done
if [[ "${CODE:-000}" != "200" && "${CODE:-000}" != "401" && "${CODE:-000}" != "403" ]]; then
  echo "::error::Selkies não respondeu na porta $PORT."
  tail -n 100 "$LOG_DIR/selkies.log" || true
  exit 1
fi

# Quick Tunnel cria URL pública temporária. O acesso continua protegido pelo login do Selkies.
curl -fsSL https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 \
  -o "$ROOT_DIR/cloudflared"
chmod 755 "$ROOT_DIR/cloudflared"
PUBLIC_URL=""
# Quick Tunnels podem responder 429 quando o IP do runner está temporariamente limitado.
# Tenta novamente com espera crescente antes de declarar falha.
for attempt in 1 2 3 4; do
  : > "$LOG_DIR/cloudflared.log"
  "$ROOT_DIR/cloudflared" tunnel --no-autoupdate --url "http://127.0.0.1:$PORT" \
    >"$LOG_DIR/cloudflared.log" 2>&1 &
  TUNNEL_PID=$!

  for i in $(seq 1 45); do
    PUBLIC_URL="$(grep -Eo 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG_DIR/cloudflared.log" | head -n 1 || true)"
    [[ -n "$PUBLIC_URL" ]] && break
    if ! kill -0 "$TUNNEL_PID" 2>/dev/null; then
      break
    fi
    sleep 2
  done

  [[ -n "$PUBLIC_URL" ]] && break
  kill "$TUNNEL_PID" 2>/dev/null || true
  wait "$TUNNEL_PID" 2>/dev/null || true
  TUNNEL_PID=""
  if (( attempt < 4 )); then
    WAIT_SECONDS=$((attempt * 20))
    echo "Cloudflare não criou o túnel (tentativa $attempt/4). Nova tentativa em $WAIT_SECONDS segundos..."
    sleep "$WAIT_SECONDS"
  fi
done

if [[ -z "$PUBLIC_URL" ]]; then
  echo "::error::Cloudflare não conseguiu criar o Quick Tunnel após 4 tentativas."
  tail -n 80 "$LOG_DIR/cloudflared.log" || true
  exit 1
fi

echo "::notice title=MaquinaV7 pronta::URL: $PUBLIC_URL | Usuário: jeph | Senha: a que você salvou em MAQUINAV7_PASSWORD"
echo "URL_DO_DESKTOP=$PUBLIC_URL" >> "$GITHUB_STEP_SUMMARY"
{
  echo "## MaquinaV7 — sessão iniciada"
  echo ""
  echo "- **URL:** $PUBLIC_URL"
  echo "- **Usuário:** jeph"
  echo "- **Senha:** use o valor configurado no Secret `MAQUINAV7_PASSWORD` (não aparece nos logs)."
  echo "- **Desktop:** Ubuntu + KDE Plasma (X11) + Selkies"
  echo "- **Transporte:** WebSocket via HTTPS Tunnel"
  echo "- **Tempo:** sessão temporária do GitHub Actions."
} >> "$GITHUB_STEP_SUMMARY"

DURATION="${MAQUINAV7_DURATION_MINUTES:-60}"
if ! [[ "$DURATION" =~ ^[0-9]+$ ]] || (( DURATION < 10 || DURATION > 330 )); then
  echo "::error::Duração inválida. Use um número entre 10 e 330 minutos."
  exit 1
fi
echo "MaquinaV7 ficará ativa por até $DURATION minutos. Não feche esta execução."
for ((minute=1; minute<=DURATION; minute++)); do
  if ! kill -0 "$SELKIES_PID" 2>/dev/null; then
    echo "::error::O processo Selkies parou."
    tail -n 100 "$LOG_DIR/selkies.log" || true
    exit 1
  fi
  if ! kill -0 "$TUNNEL_PID" 2>/dev/null; then
    echo "::error::O túnel Cloudflare parou."
    tail -n 100 "$LOG_DIR/cloudflared.log" || true
    exit 1
  fi
  sleep 60
done
echo "Tempo solicitado concluído; a sessão será encerrada."
