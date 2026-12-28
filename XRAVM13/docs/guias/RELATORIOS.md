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

<h2>
  <img src="https://api.iconify.design/mdi/pin.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Quadro investigativo
</h2>

No `report.html`, cada card tem **Adicionar ao quadro**. Na aba **Quadro investigativo** os cards fixados viram um board arrastável, no espírito do INV·BOARD: notas, nós e zonas editáveis, conexões com rótulo, cor e tipo de linha, observação por card, busca, organizar em grade, desfazer/refazer e minimapa. A curadoria fica salva no navegador daquele relatório, sem alterar os dados do scan.

**PDF do quadro** imprime só o board. **Exportar quadro** baixa `inv-<quantidade>.json` no formato do INV·BOARD (ravenastar.com/inv), com hash SHA-256 do caso, e **Importar** traz de volta um JSON exportado do quadro ou do INV·BOARD.
