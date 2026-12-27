<p align="center">
  <img src="https://api.iconify.design/mdi/microsoft-windows.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 · Kali Linux via WSL</h1>

Guia do XRAVM13 no Kali Linux rodando via WSL, dentro do Windows. Ao concluir um scan, o relatório completo vai para `C:\Users\Public\XRAVM13`, abre no navegador do Windows e a cópia local do WSL é removida.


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

