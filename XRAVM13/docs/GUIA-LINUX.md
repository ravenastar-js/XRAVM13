# 🐧 XRAVM13 no Linux

PowerShell 7 (`pwsh`) instalado. Sem sudo.

## Instalação

```bash
git clone https://github.com/ravenastar-js/XRAVM13
```

```bash
cd XRAVM13/XRAVM13
```

```bash
bash install.sh
```

Se o instalador avisar sobre o PATH:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

## Conferir

```bash
xravm13 -Doctor
```

```bash
xravm13 -SelfTest
```

## Usar

```bash
xravm13 ravenastar
```

```bash
xm13 ravenastar -Scan Fast
```

```bash
xm13 ravenastar -Scan M13
```

O relatório fica em `~/.local/share/XRAVM13/reports/`. Abra o `report.html` no navegador.

## Atualizar

```bash
cd ~/XRAVM13 && git pull
```

```bash
cd XRAVM13 && bash install.sh
```

## Desinstalar

```bash
xravm13 del
```
