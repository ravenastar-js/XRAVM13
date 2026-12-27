<p align="center">
  <img src="https://api.iconify.design/mdi/microsoft-windows.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 · Kali Linux via WSL</h1>

Guia do XRAVM13 no Kali Linux rodando via WSL, dentro do Windows. Ao concluir um scan, o relatório completo vai para `C:\Users\Public\XRAVM13`, abre no navegador do Windows e a cópia local do WSL é removida.

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Instalar o PowerShell 7
</h2>

```bash
sudo apt update && sudo apt install -y curl tar libicu-dev git
```

```bash
curl -LO https://github.com/PowerShell/PowerShell/releases/download/v7.6.6/powershell-7.6.6-linux-x64.tar.gz
```

```bash
sudo mkdir -p /opt/pwsh && sudo tar -xzf powershell-7.6.6-linux-x64.tar.gz -C /opt/pwsh
```

```bash
sudo chmod +x /opt/pwsh/pwsh && sudo ln -sf /opt/pwsh/pwsh /usr/local/bin/pwsh
```

```bash
pwsh --version
```

```bash
rm powershell-7.6.6-linux-x64.tar.gz
```

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Instalar a ferramenta
</h2>

```bash
git clone https://github.com/ravenastar-js/XRAVM13.git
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
  <img src="https://api.iconify.design/mdi/play.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Usar
</h2>

```bash
xravm13 ravenastar
```

```bash
xravm13 -Web
```

Interface web em `http://127.0.0.1:17888/`, somente localhost, com progresso e botão Cancelar. Para encerrar um servidor esquecido:

```bash
pkill -f "XRAVM13.ps1 -Web"
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar
</h2>

A partir da pasta onde o clone está. Como root, `~` é `/root` e pode não ser onde você clonou: nesse caso usa o caminho completo, por exemplo `cd /home/Kali/XRAVM13`.

```bash
cd XRAVM13 && git pull
```

```bash
cd XRAVM13 && bash install.sh
```

Se o `git pull` reclamar de alteração local, força a sincronização:

```bash
cd XRAVM13 && git fetch origin
```

```bash
git reset --hard origin/main
```

```bash
cd XRAVM13 && bash install.sh
```

<h2>
  <img src="https://api.iconify.design/mdi/folder-open.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Relatórios
</h2>

Ao concluir um scan interativo, a pasta completa do relatório é copiada para `C:\Users\Public\XRAVM13`, o `report.html` abre sozinho no navegador do Windows, os caminhos ficam clicáveis no terminal e a cópia local do WSL é removida.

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
  Desinstalar
</h2>

```bash
xravm13 del
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e abrir
</h2>

```bash
cd /home/Kali/XRAVM13 && git pull && cd XRAVM13 && bash install.sh && xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/delete-forever.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Remoção total e reinstalar
</h2>

```bash
xravm13 del; rm -rf /home/Kali/XRAVM13 && cd /home/Kali && git clone https://github.com/ravenastar-js/XRAVM13 && cd XRAVM13/XRAVM13 && bash install.sh && xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e buscar
</h2>

```bash
cd /home/Kali/XRAVM13 && git pull && cd XRAVM13 && bash install.sh && xravm13 ravenastar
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
