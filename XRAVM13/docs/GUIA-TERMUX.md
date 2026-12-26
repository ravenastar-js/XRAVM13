# 📱 XRAVM13 no Termux (Android)

Sem root, via `proot-distro` com Debian.

## 1. Termux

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

## 2. Dentro do Debian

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

## 3. Conferir

```bash
xravm13 -Doctor
```

A linha **Termux** confirma a detecção do Android/proot e o loading compacto.

```bash
xravm13 -SelfTest
```

## 4. Usar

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

## 5. Atualizar

```bash
cd ~/XRAVM13 && git pull
```

```bash
cd XRAVM13 && bash install.sh
```

## 6. Desinstalar

```bash
xravm13 del
```
