<p align="center">
  <img src="https://api.iconify.design/mdi/database-search.svg?color=%236effa8" width="96" height="96" />
</p>

<h1 align="center">XRAVM13 · Base de dados</h1>

<h2>
  <img src="https://api.iconify.design/mdi/check-decagram.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Auditar e reparar
</h2>

```bash
xravm13 -ValidateDatabase
```

```bash
xravm13 -RepairDatabase
```

<h2>
  <img src="https://api.iconify.design/mdi/download.svg?color=%236effa8" width="22" height="22" style="vertical-align: middle;" />
  Atualizar a base
</h2>

```bash
xravm13 -UpdateDatabase FormatA -DatabaseUrl https://exemplo.com/base.json
```

A atualização exige URL HTTPS explícita, valida os registros, faz backup e regenera subconjuntos e manifesto.
