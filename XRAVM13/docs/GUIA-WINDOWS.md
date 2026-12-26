# 🪟 XRAVM13 no Windows

Windows 10/11, PowerShell 5.1 ou 7. Sem administrador.

## Instalação (dois cliques)

1. Extraia o ZIP do projeto.
2. Abra a pasta `XRAVM13`.
3. Dê dois cliques em `install.cmd`.
4. Espere "Instalação concluída".

Se o Windows mostrar aviso azul: "Mais informações" > "Executar assim mesmo".

## Instalação (PowerShell)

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

## Conferir

```powershell
xravm13 -Doctor
```

```powershell
xravm13 -SelfTest
```

## Usar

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

## Atualizar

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

## Desinstalar

```powershell
xravm13 del
```
