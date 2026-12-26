<#
.SYNOPSIS
  ⚑ scope.ps1 — Escopo e seleção: registro de sessão, filtros e variantes.
#>

<#
.SYNOPSIS
  ✎ New-ScopeTemplate — Cria o modelo de escopo formal para preencher.
#>
function New-ScopeTemplate {
    param([string]$Path)
    $template = [ordered]@{
        schema = 'xravm13-scope/1'
        caseId = 'PREENCHER-001'
        purpose = 'PREENCHER: finalidade legítima e específica da investigação'
        legalBasisOrAuthorization = 'PREENCHER: autorização, contrato, ordem, pesquisa ou autoauditoria'
        authorizedBy = 'PREENCHER: nome de quem autorizou'
        emergencyContact = 'PREENCHER: contato de emergência'
        createdAt = (Get-Date).ToString('o')
        expiresAt = (Get-Date).AddDays(30).ToString('o')
        allowedUsernames = @('PREENCHER_USERNAME')
        allowedCategories = @()
        allowedSites = @()
        denySites = @()
        includeNsfw = $false
        maxRatePerSecond = 6
        maxConcurrency = 8
        notes = 'allowedCategories/allowedSites vazios = sem restrição adicional (NSFW continua fora sem includeNsfw). Use "*" em allowedUsernames apenas com justificativa no campo purpose.'
    }
    $template | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $Path -Encoding UTF8
    return $Path
}

<#
.SYNOPSIS
  ⚑ Read-Scope — Lê e valida um arquivo de escopo formal.
#>
function Read-Scope {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { throw "Arquivo de escopo não encontrado: $Path" }
    $scope = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($field in @('purpose', 'legalBasisOrAuthorization', 'authorizedBy', 'expiresAt', 'allowedUsernames')) {
        $value = Get-Prop $scope $field $null
        if ($null -eq $value -or ([string]$value) -match 'PREENCHER') {
            throw "Escopo incompleto: preencha o campo '$field' em $Path"
        }
    }
    $expires = if ($scope.expiresAt -is [datetime]) { $scope.expiresAt } else {
        [datetime]::Parse([string]$scope.expiresAt, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::RoundtripKind)
    }
    if ($expires -lt (Get-Date)) { throw "Escopo expirado em $($scope.expiresAt). Renove a autorização." }
    $allowedNames = @((Get-Prop $scope 'allowedUsernames' @()) |
        ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ })
    if ($allowedNames.Count -eq 0) { throw "Escopo incompleto: allowedUsernames vazio em $Path" }
    foreach ($allowedName in $allowedNames) {
        if ($allowedName -ne '*' -and $allowedName -notmatch '^[A-Za-z0-9][A-Za-z0-9\._\-]{0,63}$') {
            throw "Escopo inválido: username permitido fora do formato suportado: $allowedName"
        }
    }
    foreach ($numericField in @('maxRatePerSecond', 'maxConcurrency')) {
        $numericValue = Get-Prop $scope $numericField $null
        if ($null -ne $numericValue) {
            $parsed = ConvertTo-NumberOrDefault $numericValue -1
            if ($parsed -lt 1 -or $parsed -gt 1000) {
                throw "Escopo inválido: $numericField deve ser número entre 1 e 1000"
            }
        }
    }
    $nsfwValue = Get-Prop $scope 'includeNsfw' $false
    if ($nsfwValue -is [string] -and $nsfwValue -notmatch '^(?i:true|false)$') {
        throw 'Escopo inválido: includeNsfw deve ser true ou false (booleano JSON)'
    }
    $scope | Add-Member -NotePropertyName _path -NotePropertyValue (Resolve-Path -LiteralPath $Path).Path -Force
    $scope | Add-Member -NotePropertyName _sha256 -NotePropertyValue `
        (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() -Force
    return $scope
}

<#
.SYNOPSIS
  ↯ New-AutoScope — Registro automático de sessão, sem perguntas.
#>
function New-AutoScope {
    param([string[]]$Usernames, [string]$OutDir)
    if (-not (Test-Path -LiteralPath $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
    $path = Join-Path $OutDir 'scope-session.json'
    $operator = $AuthorizedBy
    if (-not $operator) { $operator = 'operador local' }
    $doc = [ordered]@{
        schema = 'xravm13-scope/1'; caseId = "sessão-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        purpose = $Purpose
        legalBasisOrAuthorization = 'Solicitação direta do operador na linha de comando; somente fontes públicas, sem interação com perfis'
        authorizedBy = $operator
        emergencyContact = ''; createdAt = (Get-Date).ToString('o')
        expiresAt = (Get-Date).AddHours(12).ToString('o')
        allowedUsernames = @($Usernames); allowedCategories = @(); allowedSites = @()
        denySites = @(); includeNsfw = [bool]$IncludeNsfw
        maxRatePerSecond = $RatePerSecond; maxConcurrency = $Concurrency
    }
    $doc | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $path -Encoding UTF8
    return (Read-Scope $path)
}

<#
.SYNOPSIS
  ✓ Test-ScopeAllowsUsername — Confere se o username está dentro do escopo.
#>
function Test-ScopeAllowsUsername {
    param($Scope, [string]$Name)
    $allowed = @((Get-Prop $Scope 'allowedUsernames' @()) | ForEach-Object { [string]$_ })
    if ($allowed -contains '*') { return $true }
    foreach ($a in $allowed) { if ($a -ieq $Name) { return $true } }
    return $false
}

<#
.SYNOPSIS
  ◎ Select-Sites — Aplica filtros de categoria, site, NSFW e rank.
#>
function Select-Sites {
    param($Sites, $Scope)
    $selected = @($Sites)
    if ($Category) {
        $cats = @($Category -join ',' -split ',' | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ })
        $selected = @($selected | Where-Object { $cats -contains ([string]$_.category).ToLowerInvariant() })
    }
    if ($ExcludeCategory) {
        $cats = @($ExcludeCategory -join ',' -split ',' | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ })
        $selected = @($selected | Where-Object { $cats -notcontains ([string]$_.category).ToLowerInvariant() })
    }
    if ($Site) {
        $names = @($Site -join ',' -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $filtered = @()
        foreach ($site in $selected) {
            $labels = @($site.name) + @($site.aliases)
            $match = $false
            foreach ($needle in $names) {
                foreach ($label in $labels) {
                    if ($label.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
                        $match = $true; break
                    }
                }
                if ($match) { break }
            }
            if ($match) { $filtered += $site }
        }
        $selected = @($filtered)
    }
    if ($ExcludeSite) {
        $names = @($ExcludeSite -join ',' -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $filtered = @()
        foreach ($site in $selected) {
            $labels = @($site.name) + @($site.aliases)
            $match = $false
            foreach ($needle in $names) {
                foreach ($label in $labels) {
                    if ($label.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
                        $match = $true; break
                    }
                }
                if ($match) { break }
            }
            if (-not $match) { $filtered += $site }
        }
        $selected = @($filtered)
    }
    $scopeCats = @((Get-Prop $Scope 'allowedCategories' @()) | ForEach-Object { ([string]$_).ToLowerInvariant() })
    if ($scopeCats.Count -gt 0) {
        $selected = @($selected | Where-Object { $scopeCats -contains ([string]$_.category).ToLowerInvariant() })
    }
    $scopeSites = @((Get-Prop $Scope 'allowedSites' @()) | ForEach-Object { [string]$_ })
    if ($scopeSites.Count -gt 0) {
        $selected = @($selected | Where-Object {
            $scopeSites -contains $_.name -or
            @($_.aliases | Where-Object { $scopeSites -contains $_ }).Count -gt 0 })
    }
    $deny = @((Get-Prop $Scope 'denySites' @()) | ForEach-Object { [string]$_ })
    if ($deny.Count -gt 0) {
        $selected = @($selected | Where-Object {
            $deny -notcontains $_.name -and
            @($_.aliases | Where-Object { $deny -contains $_ }).Count -eq 0 })
    }
    $nsfwAllowed = $IncludeNsfw -and
        ($null -eq $Scope -or
         (ConvertTo-BoolStrict (Get-Prop $Scope 'includeNsfw' $false) $false))
    if (-not $nsfwAllowed) {
        $selected = @($selected | Where-Object { -not $_.nsfw })
    }
    $selected = @($selected | Sort-Object rank, name)
    if ($Top -gt 0 -and $selected.Count -gt $Top) { $selected = @($selected[0..($Top - 1)]) }
    return $selected
}

<#
.SYNOPSIS
  ⇄ Get-UsernameVariants — Variações de separador do username.
#>
function Get-UsernameVariants {
    param([string]$Name)
    $variants = New-Object System.Collections.Generic.List[string]
    $add = {
        param($v)
        if ($v -and $v -ine $Name -and -not $variants.Contains($v)) { $variants.Add($v) }
    }
    foreach ($sep in @('_', '-', '.')) {
        & $add ($Name -replace '[_\-\.]', $sep)
    }
    & $add ($Name -replace '[_\-\.]', '')
    return $variants.ToArray()
}
