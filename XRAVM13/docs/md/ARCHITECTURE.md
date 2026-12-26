<h1>
  <img src="https://api.iconify.design/mdi/layers-triple.svg?color=%236effa8" width="28" height="28" style="vertical-align: middle;" />
  ARCHITECTURE.md
</h1>

Cada informação tem um único lugar e cada arquivo tem uma única
responsabilidade. Para mudar qualquer coisa, edite só o arquivo indicado
abaixo; o resto se adapta sozinho.

<h2>
  <img src="https://api.iconify.design/mdi/folder-cog-outline.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Onde mudar o quê
</h2>

| Quero mudar... | Edite apenas... |
|---|---|
| Nome, apelido, versão, repositório | `assets/config.json` |
| Arte do banner | `assets/banner.txt` |
| Símbolos e ícones | `assets/symbols.json`, `assets/glifo.json`, `assets/fingerprint.json` |
| Velocidade padrão | `assets/config.json` → `defaults` |
| Níveis de scan | `assets/config.json` → `scan` |
| Base de sites | `assets/databases/xravm13.json` + `manifest.json` gerado |
| Detecção e pontuação | `src/worker.ps1` |
| Relatórios | `src/reports.ps1`, modelo em `src/templates.ps1` |
| GUI | `src/gui.ps1`, modelo em `src/templates.ps1` |
| Ajuda e barra de status | `src/console.ps1` |
| Filtros e registro de sessão | `src/scope.ps1` |
| Importação de bases | `src/database.ps1` |
| Instalação e remoção | `install.cmd`/`install.sh`, `scripts/`, `uninstall.sh` |
| Fluxo e parâmetros | `XRAVM13.ps1` |

<h2>
  <img src="https://api.iconify.design/mdi/file-tree.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Estrutura
</h2>

```
XRAVM13/
├─ XRAVM13.ps1        entrada: parâmetros, config, fluxo
├─ run/install/uninstall (.cmd e .sh)
├─ xravm13 / xm13     comandos globais (.cmd no Windows, shell no Linux)
├─ assets/            dados: config, banner, símbolos, ícones, base
├─ src/               código, um módulo por responsabilidade
├─ scripts/           instalação e remoção no Windows
├─ docs/txt/          guia rápido em texto
├─ docs/md/           guias por sistema e arquitetura
└─ reports/           saída gerada
```

<h2>
  <img src="https://api.iconify.design/mdi/code-json.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Padrão
</h2>

- Funções curtas, um módulo por responsabilidade, sem duplicação.
- Documentação só em blocos de ajuda com símbolo Unicode, sem comentário solto.
- Português, UTF-8: `.ps1` com BOM, `.cmd` com `chcp 65001`, `.sh` com LF.
- Exemplos sempre com `ravenastar`.
- Windows PowerShell 5.1, PowerShell 7 no Windows e no Linux. Sem dependências.

<h2>
  <img src="https://api.iconify.design/mdi/creation.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Fluxo
</h2>

1. `xravm13`/`xm13` chama `XRAVM13.ps1`, que lê `assets/config.json` e carrega `src/`.
2. Informado o username, a consulta começa: seleção de sites, scheduler com
   janela limitada, teto global de taxa, teto por host e retry somente para
   falha transitória.
3. Cada resultado concluído é anexado ao journal `results.ndjson`; `-Resume`
   valida o fingerprint do scan e não repete verificações concluídas.
4. Relatórios completos vão para `reports/<username>_<data-hora>/`; HTML é
   limitado aos resultados relevantes, JSON/NDJSON/CSV preservam tudo.
5. Ao final, a GUI abre no Windows; o `report.html` é o relatório visual.

<h2>
  <img src="https://api.iconify.design/mdi/database-search.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Base e evidência
</h2>

- Dedupe por método + URL de sondagem + payload, fundindo fontes, aliases e
  marcadores sem apagar a proveniência.
- `manifest.json` guarda contagens e SHA-256; subconjunto divergente não é
  confiável e a leitura volta à base completa filtrada.
- Headers de credencial/impersonação são descartados na normalização e de
  novo no worker. Cookies ficam desligados.
- Confiança tem tetos por tipo de evidência: status/redirect isolado não vira
  `Found`; presença + ausência vira `Possible`; bloqueio é inconclusivo.
- Pivots só vêm de `rel="me"` ou descrição pública, nunca de navegação/rodapé.
