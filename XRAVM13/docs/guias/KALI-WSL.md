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

```bash
cd /home/Kali/XRAVM13 && git pull && cd XRAVM13 && bash install.sh && xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/folder-open.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Relatórios
</h2>

Ao concluir um scan interativo, a pasta completa do relatório é copiada para `C:\Users\Public\XRAVM13`, o `report.html` abre sozinho no navegador do Windows, os caminhos ficam clicáveis no terminal e a cópia local do WSL é removida.


<h2>
  <img src="https://api.iconify.design/mdi/delete-outline.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Desinstalar
</h2>

```bash
xravm13 del
```


<h2>
  <img src="https://api.iconify.design/mdi/delete-forever.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Remoção total e reinstalar
</h2>

```bash
xravm13 del; rm -rf /home/Kali/XRAVM13 && cd /home/Kali && git clone https://github.com/ravenastar-js/XRAVM13 && cd XRAVM13/XRAVM13 && bash install.sh && xravm13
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

