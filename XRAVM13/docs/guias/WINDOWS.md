<p align="center">
  <img src="https://api.iconify.design/mdi/microsoft-windows.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 no Windows</h1>

Windows 10/11, PowerShell 5.1 ou 7. Sem administrador.

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Instalação (dois cliques)
</h2>

1. Extraia o ZIP do projeto.
2. Abra a pasta `XRAVM13`.
3. Dê dois cliques em `install.cmd`.
4. Espere "Instalação concluída".

Se o Windows mostrar aviso azul: "Mais informações" > "Executar assim mesmo".

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Instalação (PowerShell)
</h2>

```powershell
cd $HOME
```

```powershell
git clone https://github.com/ravenastar-js/XRAVM13
```

```powershell
cd XRAVM13\XRAVM13
```

```powershell
.\install.cmd
```

<h2>
  <img src="https://api.iconify.design/mdi/check-decagram.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Conferir
</h2>

```powershell
xravm13 -Doctor
```

```powershell
xravm13 -SelfTest
```

<h2>
  <img src="https://api.iconify.design/mdi/console.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Usar
</h2>

```powershell
xravm13 ravenastar
```

```powershell
xm13 ravenastar -Scan Fast
```

```powershell
xm13 ravenastar -Scan M13
```

Ao final, a GUI `gui.hta` abre com atalho para o `report.html`.

<h2>
  <img src="https://api.iconify.design/mdi/web.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Interface web local
</h2>

```bash
xravm13 -Web
```

Abre em `http://127.0.0.1:17888/`, somente localhost. Busca pelo navegador, mostra o progresso do scan (ex.: 64/113) com botão Cancelar e abre o relatório ao concluir. Porta trocável com `-Port`. Para encerrar um servidor esquecido rodando:

```bash
Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='pwsh.exe'" | Where-Object CommandLine -match '-Web' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar
</h2>

```powershell
cd $HOME\XRAVM13; git pull; cd XRAVM13; .\install.cmd; xravm13
```

```powershell
cd $HOME\XRAVM13
```

```powershell
git pull
```

```powershell
cd XRAVM13
```

```powershell
.\install.cmd
```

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

```powershell
xravm13 del
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e abrir
</h2>

```powershell
cd $HOME\XRAVM13; git pull; cd XRAVM13; .\install.cmd; xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/delete-forever.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Remoção total e reinstalar
</h2>

```powershell
xravm13 del; cd $HOME; Remove-Item -Recurse -Force XRAVM13; git clone https://github.com/ravenastar-js/XRAVM13; cd XRAVM13\XRAVM13; .\install.cmd; xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar e buscar
</h2>

```powershell
cd $HOME\XRAVM13; git pull; cd XRAVM13; .\install.cmd; xravm13 ravenastar
```

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Instalar do zero
</h2>

```powershell
cd $HOME; git clone https://github.com/ravenastar-js/XRAVM13; cd XRAVM13\XRAVM13; .\install.cmd; xravm13
```

<h2>
  <img src="https://api.iconify.design/mdi/stethoscope.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Diagnóstico completo
</h2>

```powershell
xravm13 -Doctor; xravm13 -SelfTest
```

<h2>
  <img src="https://api.iconify.design/mdi/magnify.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Busca rápida
</h2>

```powershell
xravm13 ravenastar -Scan Fast
```

<h2>
  <img src="https://api.iconify.design/mdi/radar.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Busca completa
</h2>

```powershell
xravm13 ravenastar -Scan M13
```

<h2>
  <img src="https://api.iconify.design/mdi/web.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Interface web
</h2>

```powershell
xravm13 -Web
```
