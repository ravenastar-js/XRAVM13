#!/usr/bin/env bash
# ⌕ xravm13 · instalando no Linux (sem sudo)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/XRAVM13"
BIN="$HOME/.local/bin"
# Termux (Android): comandos vão para $PREFIX/bin, que já está no PATH.
if [ -n "${TERMUX_VERSION:-}" ] || case "${PREFIX:-}" in *com.termux*) true;; *) false;; esac; then
  BIN="${PREFIX:-$HOME/../usr}/bin"
  printf '\033[32m  ⌕ Termux detectado (Android)\033[0m\n'
fi
printf '\033[32m  ⌕ xravm13 · instalando em %s\033[0m\n' "$DEST"
if ! command -v pwsh >/dev/null 2>&1; then
  printf '\033[31m  ✖ PowerShell 7 (pwsh) não encontrado.\033[0m\n'
  if [ -n "${TERMUX_VERSION:-}" ] || case "${PREFIX:-}" in *com.termux*) true;; *) false;; esac; then
    printf '    No Termux o pwsh roda via proot-distro (Debian), sem root:\n'
    printf '      pkg install proot-distro\n'
    printf '      proot-distro install debian\n'
    printf '      proot-distro login debian\n'
    printf '    Dentro do Debian, instale o PowerShell linux-arm64 e rode este install.sh de novo.\n'
    printf '    Passo a passo completo: https://github.com/ravenastar-js/XRAVM13/wiki/instalar\n'
  else
    printf '    Instale: https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-linux\n'
  fi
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
