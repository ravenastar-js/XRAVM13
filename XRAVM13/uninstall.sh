#!/usr/bin/env bash
# ⌕ xravm13 · removendo do Linux
set -euo pipefail
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/XRAVM13"
BIN="$HOME/.local/bin"
printf '\033[32m  ⌕ xravm13 · removendo\033[0m\n'
rm -f "$BIN/xravm13" "$BIN/xm13"
printf '  ✓ Comandos............. removidos de %s\n' "$BIN"
if [ -f "$DEST/XRAVM13.ps1" ] && grep -q '"name": "XRAVM13"' "$DEST/assets/config.json" 2>/dev/null; then
  printf '  ⚠ Isto apaga TUDO em %s, incluindo relatórios.\n' "$DEST"
  read -r -p '  Digite APAGAR para confirmar: ' answer
  if [ "$answer" = "APAGAR" ]; then
    rm -rf "$DEST"
    printf '\033[32m  ✓ Pasta................ removida\033[0m\n'
  else
    printf '\033[31m  ✖ Cancelado. Pasta mantida.\033[0m\n'
  fi
fi
