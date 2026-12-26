# ARCHITECTURE.md

Cada informação tem um único lugar e cada arquivo tem uma única
responsabilidade. Para mudar qualquer coisa, edite só o arquivo indicado
abaixo; o resto se adapta sozinho.

## Onde mudar o quê

| Quero mudar... | Edite apenas... |
|---|---|
| Nome, apelido, versão, repositório | `assets/config.json` |
| Arte do banner | `assets/banner.txt` |
| Símbolos e ícones | `assets/symbols.json`, `assets/glifo.json`, `assets/fingerprint.json` |
| Velocidade padrão | `assets/config.json` → `defaults` |
| Níveis de scan | `assets/config.json` → `scan` |
| Base de sites | `assets/databases/xravm13.json` |
| Detecção e pontuação | `src/worker.ps1` |
| Relatórios | `src/reports.ps1`, modelo em `src/templates.ps1` |
| GUI | `src/gui.ps1`, modelo em `src/templates.ps1` |
| Ajuda e barra de status | `src/console.ps1` |
| Filtros e registro de sessão | `src/scope.ps1` |
| Importação de bases | `src/database.ps1` |
| Instalação e remoção | `install.cmd`/`install.sh`, `scripts/`, `uninstall.sh` |
| Fluxo e parâmetros | `XRAVM13.ps1` |

## Estrutura

```
XRAVM13/
├─ XRAVM13.ps1        entrada: parâmetros, config, fluxo
├─ run/install/uninstall (.cmd e .sh)
├─ xravm13 / xm13     comandos globais (.cmd no Windows, shell no Linux)
├─ assets/            dados: config, banner, símbolos, ícones, base
├─ src/               código, um módulo por responsabilidade
├─ scripts/           instalação e remoção no Windows
├─ docs/              arquitetura e guia rápido
└─ reports/           saída gerada
```

## Padrão

- Funções curtas, um módulo por responsabilidade, sem duplicação.
- Documentação só em blocos de ajuda com símbolo Unicode, sem comentário solto.
- Português, UTF-8: `.ps1` com BOM, `.cmd` com `chcp 65001`, `.sh` com LF.
- Exemplos sempre com `ravenastar`.
- Windows PowerShell 5.1, PowerShell 7 no Windows e no Linux. Sem dependências.

## Fluxo

1. `xravm13`/`xm13` chama `XRAVM13.ps1`, que lê `assets/config.json` e carrega `src/`.
2. Informado o username, a consulta começa: seleção de sites, verificações em
   paralelo, relatórios em `reports/<username>_<data-hora>/`.
3. Ao final, a GUI abre no Windows; o `report.html` é o relatório completo.
