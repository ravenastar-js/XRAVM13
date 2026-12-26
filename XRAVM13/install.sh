#!/usr/bin/env bash
# ⌕ xravm13 · instalando no Linux (sem sudo)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/XRAVM13"
BIN="$HOME/.local/bin"
printf '\033[32m  ⌕ xravm13 · instalando em %s\033[0m\n' "$DEST"
if ! command -v pwsh >/dev/null 2>&1; then
  printf '\033[31m  ✖ PowerShell 7 (pwsh) não encontrado.\033[0m\n'
  printf '    Instale: https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-linux\n'
  exit 1
fi
mkdir -p "$DEST" "$BIN"
if [ "$SRC" != "$DEST" ]; then
  # Atualiza código/dados sem apagar relatórios nem estado da instalação.
  tar --exclude='./reports' --exclude='./.xravm13-state.json' \
      --exclude='./.xravm13-install.json' --exclude='./assets/databases/backups' \
      -cf - -C "$SRC" . | tar -xf - -C "$DEST"
  mkdir -p "$DEST/reports"
fi
chmod +x "$DEST"/xravm13 "$DEST"/xm13 "$DEST"/run.sh "$DEST"/install.sh "$DEST"/uninstall.sh 2>/dev/null || true
ln -sf "$DEST/xravm13" "$BIN/xravm13"
ln -sf "$DEST/xm13" "$BIN/xm13"
printf '  ✓ Comandos............. xravm13 e xm13 em %s\n' "$BIN"
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) printf '  ⚠ Adicione ao PATH: export PATH="$HOME/.local/bin:$PATH"\n' ;;
esac
printf '  ✓ Pasta................ %s\n' "$DEST"
printf '\033[32m  ✓ Instalação concluída. Rode: xravm13 ravenastar\033[0m\n'
