#!/usr/bin/env bash
# install_appimage.sh — instala/atualiza um AppImage com um nome de comando
# Uso: install_appimage.sh /caminho/para/App.AppImage nome-do-comando
# Ex.: install_appimage.sh ~/Downloads/VSCode.AppImage code

set -euo pipefail

usage() {
  echo "Uso: $0 /caminho/para/App.AppImage nome-do-comando" >&2
  exit 1
}

# Args obrigatórios
[[ ${1-} && ${2-} ]] || usage

SRC="$1"
CMD="$2"

# Valida origem
[[ -f "$SRC" ]] || { echo "Erro: arquivo não encontrado: $SRC" >&2; exit 1; }

# Resolve caminho absoluto
if SRC_ABS=$(readlink -f -- "$SRC" 2>/dev/null); then
  :
else
  SRC_ABS=$(python3 - <<'PY'
import os,sys
print(os.path.abspath(sys.argv[1]))
PY
"$SRC")
fi

# Destinos
if [[ $EUID -eq 0 ]]; then
  APPDIR="/opt/appimages"
  BINDIR="/usr/local/bin"
else
  APPDIR="$HOME/.local/appimages"
  BINDIR="$HOME/.local/bin"
fi

TARGET_APP="$APPDIR/${CMD}.AppImage"
TARGET_BIN="$BINDIR/${CMD}"

mkdir -p "$APPDIR" "$BINDIR"

# Verifica noexec
MOUNT_LINE=$(mount | awk -v p="$(dirname "$TARGET_APP")" '$3==p') || true
if echo "$MOUNT_LINE" | grep -q noexec; then
  echo "Erro: $(dirname "$TARGET_APP") está montado com 'noexec'." >&2
  exit 1
fi

# Checa conflito no PATH
EXISTING_PATH=$(command -v -- "$CMD" || true)
if [[ -n "$EXISTING_PATH" && "$EXISTING_PATH" != "$TARGET_BIN" ]]; then
  echo "Aviso: comando '$CMD' já existe em: $EXISTING_PATH" >&2
  read -r -p "Deseja sobrescrever? [y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || exit 1
fi

# Cria wrapper que executa em background e libera o terminal
create_wrapper() {
  cat > "$TARGET_BIN" <<EOF
#!/usr/bin/env bash
# Executa o AppImage em background, desacoplando do terminal
nohup "$TARGET_APP" "\$@" > /dev/null 2>&1 &
EOF
  chmod +x "$TARGET_BIN"
}

# Instala ou atualiza
if [[ -e "$TARGET_APP" || -e "$TARGET_BIN" ]]; then
  echo "Instalação existente encontrada."
  read -r -p "Atualizar AppImage? [y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || exit 0
  ACTION="Atualizado"
else
  ACTION="Instalado"
fi

cp -f -- "$SRC_ABS" "$TARGET_APP"
chmod +x "$TARGET_APP"
create_wrapper

# PATH (usuário)
if [[ $EUID -ne 0 && ":$PATH:" != *":$BINDIR:"* ]]; then
  echo
  echo "Adicione ao ~/.zshrc ou ~/.bashrc:"
  echo "  export PATH=\"$BINDIR:\$PATH\""
fi

echo
echo "$ACTION com sucesso."
echo "Comando: $CMD"
echo "AppImage: $TARGET_APP"
echo
echo "Teste:"
echo "  $CMD ."
