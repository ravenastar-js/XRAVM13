#!/usr/bin/env bash
# ⌕ xravm13 · removendo do Linux
set -euo pipefail
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/XRAVM13"
BIN="$HOME/.local/bin"
if [ -n "${TERMUX_VERSION:-}" ] || case "${PREFIX:-}" in *com.termux*) true;; *) false;; esac; then
  BIN="${PREFIX:-$HOME/../usr}/bin"
fi
printf '\033[32m  ⌕ xravm13 · removendo\033[0m\n'
if [ -f "$DEST/XRAVM13.ps1" ] && grep -q '"name": "XRAVM13"' "$DEST/assets/config.json" 2>/dev/null; then
  printf '  ⚠ Isto remove os comandos e apaga TUDO em %s, incluindo relatórios.\n' "$DEST"
  read -r -p '  Digite APAGAR para confirmar: ' answer
  if [ "$answer" != "APAGAR" ]; then
    printf '\033[31m  ✖ Cancelado. Nada foi removido.\033[0m\n'
    exit 2
  fi
  rm -f "$BIN/xravm13" "$BIN/xm13"
  printf '  ✓ Comandos............. removidos de %s\n' "$BIN"
  rm -rf "$DEST"
  printf '\033[32m  ✓ Pasta................ removida\033[0m\n'
else
  rm -f "$BIN/xravm13" "$BIN/xm13"
  printf '  ✓ Comandos............. removidos de %s\n' "$BIN"
  printf '  Pasta instalada não encontrada ou sem assinatura; nada mais foi apagado.\n'
fi
