<#
.SYNOPSIS
  ▤ reports.ps1 — Relatórios: arquivos de saída e resumo no console.
#>

<#
.SYNOPSIS
  ✕ ConvertTo-HtmlSafe — Escapa texto para o relatório HTML.
#>
function ConvertTo-HtmlSafe {
    param([string]$Text)
    if (-not $Text) { return '' }
    return [System.Net.WebUtility]::HtmlEncode($Text)
}

<#
.SYNOPSIS
  ▤ Write-Reports — Relatórios HTML, JSON, CSV, TXT e Markdown, com manifesto.
#>
function Write-Reports {
    param($Results, $Meta, [string]$OutDir, $DorkList, $DomainList)
    if (-not (Test-Path -LiteralPath $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
    $formats = @($Format)
    if ($formats -contains 'All') { $formats = @('Html', 'Json', 'Csv', 'Txt', 'Markdown') }
    $written = @()
    $sorted = @($Results | Sort-Object username, @{Expression = {
        switch ($_.status) { 'Found' { 0 } 'Possible' { 1 } 'Blocked' { 2 }
            'Inconclusive' { 3 } 'PossibleNotFound' { 4 } 'NotFound' { 5 } default { 6 } }
    }}, @{Expression = 'confidence'; Descending = $true}, site)

    if ($formats -contains 'Json') {
        $path = Join-Path $OutDir 'report.json'
        [ordered]@{ meta = $Meta; results = $sorted; dorks = @($DorkList); domains = @($DomainList) } |
            ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $path -Encoding UTF8
        $written += $path
    }
    if ($formats -contains 'Csv') {
        $path = Join-Path $OutDir 'report.csv'
        $sorted | Select-Object username, site, category, status, confidence, httpStatus,
            url, finalUrl, title, description,
            @{Name = 'linkedHandles'; Expression = { @($_.linkedHandles) -join ';' }},
            @{Name = 'signals'; Expression = { @($_.signals) -join '; ' }},
            elapsedMs, bodySha256, checkedAt, source |
            Export-Csv -LiteralPath $path -Encoding UTF8
        $written += $path
    }
    if ($formats -contains 'Txt') {
        $path = Join-Path $OutDir 'report.txt'
        $lines = @(
            (Get-BannerText)
            "XRAVM13 $script:ToolVersion - relatório OSINT por username"
            "Gerado: $($Meta.generatedAt)  Caso: $($Meta.caseId)"
            "Finalidade: $($Meta.purpose)"
            "Usernames: $($Meta.usernames -join ', ')  Sites verificados: $($Meta.sitesChecked)"
            "Resumo: Found=$($Meta.counts.Found) Possible=$($Meta.counts.Possible) Blocked=$($Meta.counts.Blocked) Inconclusive=$($Meta.counts.Inconclusive) NotFound=$($Meta.counts.NotFound) Error=$($Meta.counts.Error)"
            'Match não prova identidade. Corrobore nome, foto, bio, links e histórico.'
            ''
        )
        foreach ($r in $sorted) {
            if ($r.status -in @('Found', 'Possible', 'Blocked', 'Inconclusive')) {
                $lines += "[$($r.status) $($r.confidence)%] $($r.username) @ $($r.site) ($($r.category)) HTTP $($r.httpStatus)"
                $lines += "  $($r.url)"
                if ($r.title) { $lines += "  Título: $($r.title)" }
                if (@($r.linkedHandles).Count -gt 0) { $lines += "  Handles vinculados: $(@($r.linkedHandles) -join ', ')" }
                $lines += "  Sinais: $(@($r.signals) -join '; ')"
            }
        }
        if (@($DorkList).Count -gt 0) {
            $lines += ''; $lines += 'DORKS DE PIVOT (abrir manualmente)'
            foreach ($d in $DorkList) { $lines += "  [$($d.engine)] $($d.query) -> $($d.url)" }
        }
        $lines | Set-Content -LiteralPath $path -Encoding UTF8
        $written += $path
    }
    if ($formats -contains 'Markdown') {
        $path = Join-Path $OutDir 'report.md'
        $md = @(
            '```text', (Get-BannerText), '```', '',
            "# XRAVM13 - $($Meta.usernames -join ', ')", '',
            "- **Gerado:** $($Meta.generatedAt)",
            "- **Caso:** $($Meta.caseId) | **Finalidade:** $($Meta.purpose)",
            "- **Resumo:** Found $($Meta.counts.Found) | Possible $($Meta.counts.Possible) | Blocked $($Meta.counts.Blocked) | Inconclusive $($Meta.counts.Inconclusive) | NotFound $($Meta.counts.NotFound)",
            '', '> Match não prova identidade. Corrobore antes de concluir.', '',
            '| Username | Site | Categoria | Status | Conf. | URL |',
            '|---|---|---|---|---:|---|'
        )
        foreach ($r in $sorted) {
            if ($r.status -in @('Found', 'Possible', 'Blocked', 'Inconclusive')) {
                $md += "| $($r.username) | $($r.site) | $($r.category) | $($r.status) | $($r.confidence)% | $($r.url) |"
            }
        }
        $md | Set-Content -LiteralPath $path -Encoding UTF8
        $written += $path
    }
    if ($formats -contains 'Html') {
        $path = Join-Path $OutDir 'report.html'
        $rows = ''
        $cardIndex = 0
        foreach ($r in $sorted) {
            $cls = $r.status.ToLowerInvariant()
            $img = ''
            if ($r.image -match '^https?://') {
                $img = "<img class='avatar' src='$(ConvertTo-HtmlSafe $r.image)' alt='' loading='lazy' referrerpolicy='no-referrer'>"
            }
            $linked = ''
            if (@($r.linkedHandles).Count -gt 0) {
                $linked = "<div class='linked'>⎇ pivots: $(ConvertTo-HtmlSafe (@($r.linkedHandles) -join ', '))</div>"
            }
            $searchText = ConvertTo-HtmlSafe ("$($r.site) $($r.category) $($r.status) $($r.url) $($r.username)".ToLowerInvariant())
            $delay = [Math]::Min($cardIndex * 40, 600)
            $cardIndex++
            $rows += "<article class='card $cls' data-status='$cls' data-search='$searchText' style='animation-delay:${delay}ms'>$img<div class='body'>" +
                "<div class='top'><strong>$(ConvertTo-HtmlSafe $r.site)</strong>" +
                "<span class='badge'>$(ConvertTo-HtmlSafe $r.status) $($r.confidence)%</span></div>" +
                "<div class='meta'>@$(ConvertTo-HtmlSafe $r.username) &middot; $(ConvertTo-HtmlSafe $r.category) &middot; HTTP $($r.httpStatus)</div>" +
                "<div class='conf'><i style='--w:$($r.confidence)%'></i></div>" +
                "<a href='$(ConvertTo-HtmlSafe $r.url)' target='_blank' rel='noopener noreferrer'>$(ConvertTo-HtmlSafe $r.url)</a>" +
                "<button class='copy-btn' data-url='$(ConvertTo-HtmlSafe $r.url)'>copiar</button>" +
                $(if ($r.title) { "<div class='title'>$(ConvertTo-HtmlSafe $r.title)</div>" } else { '' }) +
                $(if ($r.description) { "<p>$(ConvertTo-HtmlSafe $r.description)</p>" } else { '' }) +
                $linked +
                "<div class='signals'>$(@($r.signals) | ForEach-Object { "<span>$(ConvertTo-HtmlSafe $_)</span>" })</div>" +
                "<div class='extra'>" +
                "<div class='row'><span class='k'>fonte</span><span class='v'>$(ConvertTo-HtmlSafe $r.source)</span></div>" +
                "<div class='row'><span class='k'>tempo</span><span class='v'>$($r.elapsedMs) ms</span></div>" +
                "<div class='row'><span class='k'>verificado</span><span class='v'>$(try { ([DateTimeOffset]::Parse([string]$r.checkedAt)).ToString('dd/MM/yyyy HH:mm:ss') } catch { ConvertTo-HtmlSafe $r.checkedAt })</span></div>" +
                $(if ($r.finalUrl -and $r.finalUrl -ne $r.url) { "<div class='row'><span class='k'>url final</span><span class='v'>$(ConvertTo-HtmlSafe $r.finalUrl)</span></div>" } else { '' }) +
                $(if ($r.bodySha256) { "<div class='row'><span class='k'>sha-256</span><span class='v hash'>$(ConvertTo-HtmlSafe $r.bodySha256)</span></div>" } else { '' }) +
                '</div>' +
                '</div></article>'
        }
        $dorkHtml = ''
        if (@($DorkList).Count -gt 0) {
            $items = ''
            foreach ($d in $DorkList) {
                $items += "<li><a href='$(ConvertTo-HtmlSafe $d.url)' target='_blank' rel='noopener noreferrer'>⌕ [$($d.engine)] $(ConvertTo-HtmlSafe $d.query)</a></li>"
            }
            $dorkHtml = "<section><h2>DORKS DE PIVOT</h2><ul class='dorks'>$items</ul></section>"
        }
        $stats = @(
            "<div class='stat'><b>$($Meta.counts.Found)</b><span>Found</span></div>"
            "<div class='stat possible'><b>$($Meta.counts.Possible)</b><span>Possible</span></div>"
            "<div class='stat blocked'><b>$($Meta.counts.Blocked)</b><span>Blocked</span></div>"
            "<div class='stat'><b>$($Meta.counts.Inconclusive)</b><span>Inconclusive</span></div>"
            "<div class='stat'><b>$($Meta.counts.NotFound)</b><span>NotFound</span></div>"
            "<div class='stat'><b>$($Meta.sitesChecked)</b><span>Sites</span></div>"
        ) -join ''
        $icon = { param($Name) "<svg class='ico' aria-hidden='true'><use href='#i-$Name'/></svg>" }
        $hits = $Meta.counts.Found + $Meta.counts.Possible
        $chips = @(
            "<span class='chip'>$(& $icon 'user') @$(ConvertTo-HtmlSafe ($Meta.usernames -join ', @'))</span>"
            "<span class='chip'>$(& $icon 'radar') scan $(ConvertTo-HtmlSafe ([string]$Meta.parameters.scan))</span>"
            "<span class='chip'>$(& $icon 'globe') $($Meta.sitesChecked) sites</span>"
            "<span class='chip'>$(& $icon 'check') $hits achados</span>"
            "<span class='chip amber'>$(& $icon 'shield') fontes públicas, sem login</span>"
        ) -join ''
        $tiles = @(
            "<div class='tile'>$(& $icon 'target')<div><small>Finalidade</small><strong>$(ConvertTo-HtmlSafe $Meta.purpose)</strong></div></div>"
            "<div class='tile'>$(& $icon 'folder')<div><small>Caso</small><strong>$(ConvertTo-HtmlSafe $Meta.caseId)</strong></div></div>"
            "<div class='tile'>$(& $icon 'clock')<div><small>Gerado em</small><strong>$(ConvertTo-HtmlSafe $Meta.generatedAt)</strong></div></div>"
            "<div class='tile'>$(& $icon 'shield')<div><small>Custódia</small><strong>manifest.json · SHA-256</strong></div></div>"
        ) -join ''
        $ringOff = if ($Meta.sitesChecked -gt 0) {
            [Math]::Round(289 * (1 - [Math]::Min(1, $hits / $Meta.sitesChecked)), 1)
        } else { 289 }
        $html = Get-ReportTemplate
        $html = $html.Replace('__TITLE__', (ConvertTo-HtmlSafe ($Meta.usernames -join ', ')))
        $html = $html.Replace('__USERNAMES__', (ConvertTo-HtmlSafe ($Meta.usernames -join ',')))
        $html = $html.Replace('__TOPMETA__', "v$script:ToolVersion · $(ConvertTo-HtmlSafe $Meta.generatedAt)")
        $html = $html.Replace('__DESC__', "Finalidade registrada: $(ConvertTo-HtmlSafe $Meta.purpose). Somente superfícies públicas, sem login e sem interação com os perfis.")
        $html = $html.Replace('__CHIPS__', $chips)
        $html = $html.Replace('__TILES__', $tiles)
        $html = $html.Replace('__HITS__', [string]$hits)
        $html = $html.Replace('__SITES__', [string]$Meta.sitesChecked)
        $html = $html.Replace('__RING_OFF__', $ringOff.ToString([Globalization.CultureInfo]::InvariantCulture))
        $html = $html.Replace('__STATS__', $stats)
        $html = $html.Replace('__GLYPHS__', (Get-GlyphSprite))
        $html = $html.Replace('__BANNER__', (ConvertTo-HtmlSafe (Get-BannerText)))
        $html = $html.Replace('__FINGERPRINT__', (Get-FingerprintSvg))
        $html = $html.Replace('__CARDS__', $rows)
        $html = $html.Replace('__DORKS__', $dorkHtml)
        $html = $html.Replace('__FOOTER__', "Gerado localmente pelo XRAVM13 $script:ToolVersion · https://github.com/ravenastar-js/XRAVM13 · Hashes e cadeia de custódia: manifest.json · Bases legais: LEGAL.md")
        if ($html -match '__[A-Z]+__') { throw "Modelo do relatório com marcador não substituído: $($Matches[0])" }
        [IO.File]::WriteAllText($path, $html, (New-Object Text.UTF8Encoding($false)))
        $written += $path
    }

    $auditPath = Join-Path $OutDir 'audit.jsonl'
    $auditLines = @($sorted | ForEach-Object {
        [ordered]@{
            checkedAt = $_.checkedAt; username = $_.username; site = $_.site
            url = $_.url; probeUrl = $_.probeUrl; httpStatus = $_.httpStatus
            status = $_.status; confidence = $_.confidence; bodySha256 = $_.bodySha256
        } | ConvertTo-Json -Compress
    })
    $auditLines | Set-Content -LiteralPath $auditPath -Encoding UTF8
    $written += $auditPath

    $manifestPath = Join-Path $OutDir 'manifest.json'
    $fileHashes = @()
    foreach ($f in $written) {
        $fileHashes += [ordered]@{
            file = (Split-Path -Leaf $f)
            sha256 = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant()
            bytes = (Get-Item -LiteralPath $f).Length
        }
    }
    [ordered]@{
        schema = 'xravm13-manifest/1'; tool = "$script:ToolName $script:ToolVersion"
        generatedAt = $Meta.generatedAt; caseId = $Meta.caseId
        purpose = $Meta.purpose; authorizedBy = $Meta.authorizedBy
        database = $Meta.database; databaseSha256 = $Meta.databaseSha256
        scopeSha256 = $Meta.scopeSha256; parameters = $Meta.parameters
        counts = $Meta.counts; files = $fileHashes
        custodyNote = 'Preserve esta pasta sem editar os relatórios. Recalcule os SHA-256 para verificar integridade.'
    } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding UTF8
    $written += $manifestPath
    return $written
}

<#
.SYNOPSIS
  ▦ Show-Summary — Resumo final da consulta no console.
#>
function Show-Summary {
    param($Results, [string]$OutDir)
    if ($Quiet) { return }
    $groups = $Results | Group-Object status
    $count = { param($n) $g = $groups | Where-Object { $_.Name -eq $n }; if ($g) { $g.Count } else { 0 } }
    Write-Host ''
    Write-C "  $(Get-Symbol 'ui' 'summary') RESUMO" 'DarkGreen'
    Write-C ("  $(Get-Symbol 'status' 'found') Found ............ {0}" -f (& $count 'Found')) 'Green'
    Write-C ("  $(Get-Symbol 'status' 'possible') Possible ......... {0}" -f (& $count 'Possible')) 'Yellow'
    Write-C ("  $(Get-Symbol 'status' 'blocked') Blocked .......... {0}  (login/captcha/anti-bot, sem bypass)" -f (& $count 'Blocked')) 'Magenta'
    Write-C ("  $(Get-Symbol 'status' 'inconclusive') Inconclusive ..... {0}" -f (& $count 'Inconclusive')) 'DarkYellow'
    Write-C ("  $(Get-Symbol 'status' 'notFound') NotFound ......... {0}" -f (& $count 'NotFound')) 'DarkGray'
    Write-C ("  $(Get-Symbol 'status' 'error') Error ............ {0}" -f (& $count 'Error')) 'Red'
    $pivots = @($Results | Where-Object { $_.status -in @('Found', 'Possible') } |
        ForEach-Object { @($_.linkedHandles) } | Sort-Object -Unique)
    if ($pivots.Count -gt 0) {
        Write-C "  $(Get-Symbol 'actions' 'pivot') Pivots (handles vinculados): $($pivots -join ', ')" 'Cyan'
    }
    Write-Link "  $(Get-Symbol 'ui' 'folder') Relatórios: $OutDir" ('file:///' + ($OutDir -replace '\\', '/')) 'Cyan'
    Write-C "  $(Get-Symbol 'actions' 'warning') Lembrete: match != identidade. Corrobore antes de concluir." 'DarkGray'
    Write-Host ''
}
