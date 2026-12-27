<p align="center">
  <img src="https://api.iconify.design/mdi/file-document.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 · Relatórios</h1>

<h2>
  <img src="https://api.iconify.design/mdi/folder-open.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Arquivos gerados
</h2>

Cada scan gera uma pasta em `reports/` com `report.html`, `report.json`, `report.csv`, `report.md`, `report.txt`, `report.ndjson`, `results.ndjson`, `audit.jsonl`, `graph.json`, `graph.dot`, `manifest.json`, `scan-state.json` e `scope-session.json`. No Windows, também `gui.hta`. No WSL, a pasta completa é copiada para `C:\Users\Public\XRAVM13` e a cópia local é removida. No Termux, o `report.html` é copiado para `Download/XRAVM13`.

<h2>
  <img src="https://api.iconify.design/mdi/history.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Retomar e comparar
</h2>

```bash
xravm13 ravenastar -OutputDir ./reports/caso-1 -Resume
```

```bash
xravm13 ravenastar -CompareTo ./reports/caso-anterior
```
