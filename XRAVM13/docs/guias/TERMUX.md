<p align="center">
  <img src="https://api.iconify.design/mdi/android.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 no Termux (Android)</h1>

Sem root, via `proot-distro` com Debian.

<h2>
  <img src="https://api.iconify.design/mdi/android.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  1. Termux
</h2>

```bash
pkg update && pkg install proot-distro
```

```bash
proot-distro install debian
```

```bash
termux-setup-storage
```

Aceite a permissão de arquivos do Android. Isso permite o relatório chegar em `Download/XRAVM13`.

```bash
proot-distro login debian
```

<h2>
  <img src="https://api.iconify.design/mdi/debian.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  2. Dentro do Debian
</h2>

Instale tudo aqui dentro; comandos do Termux não funcionam neste ambiente.

```bash
apt update && apt install -y curl tar git libicu-dev
```

```bash
curl -LO https://github.com/PowerShell/PowerShell/releases/download/v7.6.6/powershell-7.6.6-linux-arm64.tar.gz
```

```bash
mkdir -p /opt/pwsh && tar -xzf powershell-7.6.6-linux-arm64.tar.gz -C /opt/pwsh
```

```bash
chmod +x /opt/pwsh/pwsh && ln -sf /opt/pwsh/pwsh /usr/local/bin/pwsh
```

```bash
git clone https://github.com/ravenastar-js/XRAVM13
```

```bash
cd XRAVM13/XRAVM13 && bash install.sh
```

```bash
export PATH="$HOME/.local/bin:$PATH"
```

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

<h2>
  <img src="https://api.iconify.design/mdi/check-decagram.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  3. Conferir
</h2>

```bash
xravm13 -Doctor
```

A linha **Termux** confirma a detecção do Android/proot e o loading compacto.

```bash
xravm13 -SelfTest
```

<h2>
  <img src="https://api.iconify.design/mdi/console.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  4. Usar
</h2>

```bash
xravm13 ravenastar
```

```bash
xm13 ravenastar -Scan Fast
```

```bash
xm13 ravenastar -Scan M13
```

Ao fim do scan, o `report.html` é copiado para `Download/XRAVM13` no armazenamento do celular, sem abrir nada automaticamente. Abra manualmente pelo gerenciador de arquivos ou navegador.

No Android os padrões são mais leves: concorrência 8 e teto de 5 req/s.

<h2>
  <img src="https://api.iconify.design/mdi/web.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Interface web local
</h2>

```bash
xravm13 -Web
```

Abre em `http://127.0.0.1:17888/`, somente localhost. Busca pelo navegador, mostra o progresso do scan (ex.: 64/113) com botão Cancelar e abre o relatório ao concluir. Porta trocável com `-Port`. Para encerrar um servidor esquecido rodando:

```bash
pkill -f "XRAVM13.ps1 -Web"
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  5. Atualizar
</h2>

```bash
cd ~/XRAVM13 && git fetch origin
```

```bash
git reset --hard origin/main
```

```bash
cd XRAVM13 && bash install.sh
```

O `reset --hard` evita o erro de alteração local fantasma que o git do proot enxerga nos arquivos. Relatórios ficam na cópia instalada, não no clone.

<h2>
  <img src="https://api.iconify.design/mdi/console.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Comandos úteis
</h2>

```bash
xravm13 ravenastar -Scan Fast
```

```bash
xravm13 ravenastar -Scan M13
```

```bash
xravm13 ravenastar,outro-usuario
```

```bash
xravm13 ravenastar -Top 100
```

```bash
xravm13 ravenastar -Category social
```

```bash
xravm13 ravenastar -Variants
```

```bash
xravm13 ravenastar -DomainCheck
```

```bash
xravm13 -DryRun ravenastar
```

```bash
xravm13 -Doctor
```

```bash
xravm13 -SelfTest
```

```bash
xravm13 -Help
```


<h2>
  <img src="https://api.iconify.design/mdi/delete-outline.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  6. Desinstalar
</h2>

```bash
xravm13 del
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e abrir
</h2>

```bash
cd ~/XRAVM13 && git fetch origin && git reset --hard origin/main && cd XRAVM13 && bash install.sh && xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/delete-forever.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Remoção total e reinstalar
</h2>

```bash
xravm13 del; cd ~ && rm -rf XRAVM13 && git clone https://github.com/ravenastar-js/XRAVM13 && cd XRAVM13/XRAVM13 && bash install.sh && xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e buscar
</h2>

```bash
cd ~/XRAVM13 && git fetch origin && git reset --hard origin/main && cd XRAVM13 && bash install.sh && xravm13 ravenastar
```

<h2>
  <img src="https://api.iconify.design/mdi/stethoscope.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Diagnóstico completo
</h2>

```bash
xravm13 -Doctor; xravm13 -SelfTest
```

<h2>
  <img src="https://api.iconify.design/mdi/magnify.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Busca rápida
</h2>

```bash
xravm13 ravenastar -Scan Fast
```

<h2>
  <img src="https://api.iconify.design/mdi/radar.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Busca completa
</h2>

```bash
xravm13 ravenastar -Scan M13
```

<h2>
  <img src="https://api.iconify.design/mdi/web.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Interface web
</h2>

```bash
xravm13 -Web
```
