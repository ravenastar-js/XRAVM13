<#
.SYNOPSIS
  ▤ reports.ps1 — Relatórios, grafo, diff, manifesto e resumo.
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
  ⚿ Get-SafeReportUrl — Link clicável somente HTTP/HTTPS público.
#>
function Get-SafeReportUrl {
    param([string]$Url)
    if (-not $Url) { return '#' }
    $check = Test-SafePublicUrl $Url
    if ($check.Ok) { return $Url }
    return '#'
}

<#
.SYNOPSIS
  ▣ Get-SiteLogoHtml — Ícone do site no card, pelo domínio público.
  Só o domínio vai para logo.debounce.com, sem username, caminho ou
  referrer; sem domínio válido ou se a imagem falhar, cai para ◆.
#>
function Get-SiteLogoHtml {
    param([string]$Url)
    $domain = ''
    try {
        $uri = [Uri]$Url
        if ($uri.Scheme -in @('http', 'https')) { $domain = $uri.Host.ToLowerInvariant() }
    } catch { $domain = '' }
    if ($domain -match '^\d+\.\d+\.\d+\.\d+$' -or
        $domain -notmatch '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$') {
        return "<span class='hk-logo' aria-hidden='true'>◆</span>"
    }
    $src = 'https://logo.debounce.com/' + [Uri]::EscapeDataString($domain)
    return "<span class='hk-logo'><img src='$(ConvertTo-HtmlSafe $src)' alt='' loading='lazy' referrerpolicy='no-referrer' onerror=`"this.parentNode.textContent='◆'`"></span>"
}

<#
.SYNOPSIS
  ▤ Get-SortedResults — Ordem estável: username, relevância, confiança, site.
#>
function Get-SortedResults {
    param($Results)
    return @($Results | Sort-Object username, @{ Expression = {
        switch ($_.status) {
            'Found' { 0 } 'Possible' { 1 } 'Blocked' { 2 } 'Inconclusive' { 3 }
            'Error' { 4 } 'Invalid' { 5 } 'PossibleNotFound' { 6 } 'NotFound' { 7 }
            default { 8 }
        }
    } }, @{ Expression = 'confidence'; Descending = $true }, site)
}

<#
.SYNOPSIS
  ▤ Write-GraphReports — Grafo de pivots em JSON e DOT, sem serviço externo.
#>
function Write-GraphReports {
    param($Results, $Meta, [string]$OutDir)
    $nodes = [ordered]@{}
    $edges = New-Object System.Collections.Generic.List[object]
    $addNode = {
        param($Id, $Label, $Type, $Status = '', $Url = '')
        if (-not $nodes.Contains($Id)) {
            $nodes[$Id] = [ordered]@{
                id = $Id; label = $Label; type = $Type; status = $Status; url = $Url }
        }
    }
    foreach ($username in @($Meta.usernames)) {
        & $addNode "username:$username" "@$username" 'username'
    }
    foreach ($r in @($Results | Where-Object {
        $_.status -in @('Found', 'Possible', 'Blocked', 'Inconclusive') })) {
        $siteId = "site:$($r.username)|$($r.site)|$($r.url)"
        & $addNode $siteId $r.site 'site' $r.status $r.url
        $edges.Add([ordered]@{
            from = "username:$($r.username)"; to = $siteId
            type = $r.status.ToLowerInvariant(); confidence = [int]$r.confidence
            url = $r.url })
        foreach ($pivot in @($r.pivotDetails)) {
            if (-not $pivot) { continue }
            $pivotId = "pivot:$($pivot.platform)|$($pivot.handle)"
            & $addNode $pivotId "$($pivot.platform): $($pivot.handle)" 'pivot' '' $pivot.url
            $edges.Add([ordered]@{
                from = $siteId; to = $pivotId; type = 'linked_handle'
                confidence = [int]$r.confidence; url = $pivot.url })
        }
    }
    $graph = [ordered]@{
        schema = 'xravm13-graph/1'; generatedAt = $Meta.generatedAt
        caseId = $Meta.caseId; usernames = @($Meta.usernames)
        nodes = @($nodes.Values | ForEach-Object { $_ }); edges = @($edges.ToArray())
        disclaimer = 'Aresta indica link público encontrado, não identidade comprovada.'
    }
    $jsonPath = Join-Path $OutDir 'graph.json'
    [void](Write-JsonAtomic $jsonPath $graph 8)
    $dot = New-Object Text.StringBuilder
    [void]$dot.AppendLine('digraph XRAVM13 {')
    [void]$dot.AppendLine('  rankdir=LR;')
    [void]$dot.AppendLine('  node [shape=box, style=rounded];')
    $escapeDot = {
        param($Text)
        return (([string]$Text) -replace '\\', '\\' -replace '"', '\"' -replace '[\r\n]+', ' ')
    }
    foreach ($node in @($nodes.Values | ForEach-Object { $_ })) {
        $label = & $escapeDot $node.label
        $type = & $escapeDot $node.type
        [void]$dot.AppendLine("  `"$(& $escapeDot $node.id)`" [label=`"$label`", type=`"$type`"];")
    }
    foreach ($edge in @($edges.ToArray())) {
        [void]$dot.AppendLine("  `"$(& $escapeDot $edge.from)`" -> `"$(& $escapeDot $edge.to)`" [label=`"$(& $escapeDot $edge.type) $($edge.confidence)%`"];")
    }
    [void]$dot.AppendLine('}')
    $dotPath = Join-Path $OutDir 'graph.dot'
    [void](Write-TextAtomic $dotPath $dot.ToString())
    return @($jsonPath, $dotPath)
}

<#
.SYNOPSIS
  ▤ Write-DiffReport — Compara o scan atual com um report.json anterior.
#>
function Write-DiffReport {
    param($Results, $PreviousResults, [string]$OutDir)
    $current = @{}; $previous = @{}
    foreach ($r in @($Results)) { $current[(Get-ResultKey $r)] = $r }
    foreach ($r in @($PreviousResults)) { $previous[(Get-ResultKey $r)] = $r }
    $new = @(); $removed = @(); $changed = @(); $unchanged = 0
    foreach ($key in $current.Keys) {
        if (-not $previous.ContainsKey($key)) {
            $r = $current[$key]
            $new += [ordered]@{ username = $r.username; site = $r.site; url = $r.url
                status = $r.status; confidence = [int]$r.confidence }
        } else {
            $r = $current[$key]; $old = $previous[$key]
            if ($r.status -ne $old.status -or [int]$r.confidence -ne [int]$old.confidence) {
                $changed += [ordered]@{
                    username = $r.username; site = $r.site; url = $r.url
                    fromStatus = $old.status; toStatus = $r.status
                    fromConfidence = [int]$old.confidence
                    toConfidence = [int]$r.confidence }
            } else { $unchanged++ }
        }
    }
    foreach ($key in $previous.Keys) {
        if (-not $current.ContainsKey($key)) {
            $r = $previous[$key]
            $removed += [ordered]@{ username = $r.username; site = $r.site; url = $r.url
                status = $r.status; confidence = [int]$r.confidence }
        }
    }
    $diff = [ordered]@{
        schema = 'xravm13-diff/1'; generatedAt = (Get-Date).ToUniversalTime().ToString('o')
        summary = [ordered]@{
            new = $new.Count; removed = $removed.Count
            changed = $changed.Count; unchanged = $unchanged }
        new = @($new | Sort-Object username, site)
        removed = @($removed | Sort-Object username, site)
        changed = @($changed | Sort-Object username, site)
    }
    $jsonPath = Join-Path $OutDir 'diff.json'
    [void](Write-JsonAtomic $jsonPath $diff 8)
    $md = New-Object Text.StringBuilder
    [void]$md.AppendLine('# XRAVM13 - diff entre scans')
    [void]$md.AppendLine('')
    [void]$md.AppendLine("- Novos: $($new.Count)")
    [void]$md.AppendLine("- Removidos: $($removed.Count)")
    [void]$md.AppendLine("- Alterados: $($changed.Count)")
    [void]$md.AppendLine("- Inalterados: $unchanged")
    [void]$md.AppendLine('')
    [void]$md.AppendLine('> Mudança de status pode ser bloqueio, regra da base ou alteração do site. Não prova mudança de identidade.')
    foreach ($section in @(
        @{ Title = 'Novos'; Items = $new },
        @{ Title = 'Removidos'; Items = $removed })) {
        [void]$md.AppendLine(''); [void]$md.AppendLine("## $($section.Title)")
        foreach ($item in @($section.Items)) {
            [void]$md.AppendLine("- $(ConvertTo-MarkdownSafe $item.username) @ $(ConvertTo-MarkdownSafe $item.site): $($item.status) $($item.confidence)% - $(ConvertTo-MarkdownSafe $item.url)")
        }
    }
    [void]$md.AppendLine(''); [void]$md.AppendLine('## Alterados')
    foreach ($item in @($changed)) {
        [void]$md.AppendLine("- $(ConvertTo-MarkdownSafe $item.username) @ $(ConvertTo-MarkdownSafe $item.site): $($item.fromStatus) $($item.fromConfidence)% -> $($item.toStatus) $($item.toConfidence)%")
    }
    $mdPath = Join-Path $OutDir 'diff.md'
    [void](Write-TextAtomic $mdPath $md.ToString())
    return [pscustomobject]@{
        Summary = $diff.summary; Paths = @($jsonPath, $mdPath); Diff = $diff }
}

<#
.SYNOPSIS
  ⚿ Write-ReportManifest — Hashes de todos os artefatos finais do scan.
#>
function Write-ReportManifest {
    param($Meta, [string]$OutDir)
    $known = @('report.html', 'report.json', 'report.ndjson', 'report.csv',
        'report.txt', 'report.md', 'results.ndjson', 'audit.jsonl', 'graph.json',
        'graph.dot', 'diff.json', 'diff.md', 'gui.hta', 'scope-session.json',
        'scan-state.json')
    $fileHashes = @()
    foreach ($name in $known) {
        $path = Join-Path $OutDir $name
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            $fileHashes += [ordered]@{
                file = $name; sha256 = Get-FileSha256 $path
                bytes = (Get-Item -LiteralPath $path).Length }
        }
    }
    $manifest = [ordered]@{
        schema = 'xravm13-manifest/1'; tool = $Meta.tool
        generatedAt = (Get-Date).ToUniversalTime().ToString('o')
        scanGeneratedAt = $Meta.generatedAt; scanId = $Meta.scanId
        caseId = $Meta.caseId; purpose = $Meta.purpose
        authorizedBy = $Meta.authorizedBy
        database = $Meta.database; databaseSha256 = $Meta.databaseSha256
        databaseManifestSha256 = $Meta.databaseManifestSha256
        scopeSha256 = $Meta.scopeSha256; parameters = $Meta.parameters
        counts = $Meta.counts; files = $fileHashes
        custodyNote = 'Preserve esta pasta sem editar os relatórios. Recalcule os SHA-256 para verificar integridade. O manifesto não hasheia a si mesmo.'
    }
    $path = Join-Path $OutDir 'manifest.json'
    [void](Write-JsonAtomic $path $manifest 10)
    return $path
}

<#
.SYNOPSIS
  ▤ Get-CsvExportParameters — Parâmetros do Export-Csv por versão.
  No PowerShell 7, -NoTypeInformation é obsoleto e gera aviso; no
  Windows PowerShell 5.1, ele ainda é necessário para não gravar a
  linha de tipo no CSV.
#>
function Get-CsvExportParameters {
    param([string]$Path, [version]$Version = $PSVersionTable.PSVersion)
    $parameters = @{ LiteralPath = $Path; Encoding = 'UTF8' }
    if ($Version.Major -lt 6) { $parameters.NoTypeInformation = $true }
    return $parameters
}

<#
.SYNOPSIS
  ▤ Write-Reports — HTML, JSON, NDJSON, CSV, TXT, Markdown e grafo.
  O report.html mantém o modelo e os cards originais do projeto.
#>
function Get-BannerCanvas {
    $lines = @((Get-BannerText) -split "`r?`n" | Where-Object { $_ -ne '' })
    $json = ($lines | ConvertTo-Json -Compress)
    return @"
<canvas id='bannerCanvas' class='banner-canvas' width='620' height='90' role='img' aria-label='XRAVM13'></canvas>
<script>
(function () {
  var lines = $json;
  var canvas = document.getElementById('bannerCanvas');
  function draw() {
    var dpr = window.devicePixelRatio || 1;
    var cssW = canvas.clientWidth || 620;
    var cssH = cssW * 90 / 620;
    canvas.style.height = cssH + 'px';
    canvas.width = Math.round(cssW * dpr);
    canvas.height = Math.round(cssH * dpr);
    var ctx = canvas.getContext('2d');
    ctx.setTransform(canvas.width / 620, 0, 0, canvas.height / 90, 0, 0);
    ctx.clearRect(0, 0, 620, 90);
    var grad = ctx.createLinearGradient(0, 0, 0, 90);
    grad.addColorStop(0, '#5ff2bb'); grad.addColorStop(.55, '#2ee6a6'); grad.addColorStop(1, '#12b57e');
    ctx.fillStyle = grad;
    ctx.shadowColor = 'rgba(46,230,166,.45)'; ctx.shadowBlur = 8;
    var cw = 10, ch = 15, t = 3.5;
    lines.forEach(function (line, row) {
      var y = row * ch;
      for (var col = 0; col < line.length; col++) {
        var x = col * cw, c = line[col];
        if (c === '\u2588') { ctx.fillRect(x, y, cw, ch); }
        else if (c === '\u2551') { ctx.fillRect(x + (cw - t) / 2, y, t, ch); }
        else if (c === '\u2550') { ctx.fillRect(x, y + (ch - t) / 2, cw, t); }
        else if (c === '\u2554') { ctx.fillRect(x, y, t, ch); ctx.fillRect(x, y, cw, t); }
        else if (c === '\u2557') { ctx.fillRect(x + cw - t, y, t, ch); ctx.fillRect(x, y, cw, t); }
        else if (c === '\u255a') { ctx.fillRect(x, y, t, ch); ctx.fillRect(x, y + ch - t, cw, t); }
        else if (c === '\u255d') { ctx.fillRect(x + cw - t, y, t, ch); ctx.fillRect(x, y + ch - t, cw, t); }
      }
    });
  }
  draw();
  window.addEventListener('resize', draw);
})();
</script>
"@
}

function Write-Reports {
    param($Results, $Meta, [string]$OutDir, $DorkList, $DomainList)
    if (-not (Test-Path -LiteralPath $OutDir)) {
        New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    }
    $formats = @($Format)
    if ($formats -contains 'All') {
        $formats = @('Html', 'Json', 'Csv', 'Txt', 'Markdown', 'Ndjson', 'Graph')
    }
    $written = @()
    $sorted = Get-SortedResults $Results
    $relevant = @($sorted | Where-Object {
        $_.status -in @('Found', 'Possible', 'Blocked', 'Inconclusive', 'Error', 'Invalid') })

    if ($formats -contains 'Json') {
        $path = Join-Path $OutDir 'report.json'
        [void](Write-JsonAtomic $path ([ordered]@{
            meta = $Meta; results = $sorted
            dorks = @($DorkList); domains = @($DomainList) }) 10)
        $written += $path
    }
    if ($formats -contains 'Ndjson') {
        $path = Join-Path $OutDir 'report.ndjson'
        $writer = New-Object IO.StreamWriter($path, $false,
            (New-Object Text.UTF8Encoding($false)))
        try {
            foreach ($r in $sorted) {
                $writer.WriteLine(($r | ConvertTo-Json -Compress -Depth 10))
            }
        } finally { $writer.Dispose() }
        $written += $path
    }
    if ($formats -contains 'Csv') {
        $path = Join-Path $OutDir 'report.csv'
        $rows = @($sorted | ForEach-Object {
            [pscustomobject][ordered]@{
                username = (ConvertTo-CsvSafeText $_.username)
                site = (ConvertTo-CsvSafeText $_.site)
                aliases = (ConvertTo-CsvSafeText (@($_.aliases) -join ';'))
                category = (ConvertTo-CsvSafeText $_.category)
                status = $_.status; confidence = [int]$_.confidence
                httpStatus = [int]$_.httpStatus
                url = (ConvertTo-CsvSafeText $_.url)
                finalUrl = (ConvertTo-CsvSafeText $_.finalUrl)
                title = (ConvertTo-CsvSafeText $_.title)
                description = (ConvertTo-CsvSafeText $_.description)
                linkedHandles = (ConvertTo-CsvSafeText (@($_.linkedHandles) -join ';'))
                signals = (ConvertTo-CsvSafeText (@($_.signals) -join '; '))
                blockReason = (ConvertTo-CsvSafeText $_.blockReason)
                errorKind = (ConvertTo-CsvSafeText $_.errorKind)
                attempts = [int](Get-Prop $_ 'attempts' 1)
                elapsedMs = [int]$_.elapsedMs; bodySha256 = $_.bodySha256
                checkedAt = $_.checkedAt; source = ConvertTo-CsvSafeText $_.source
            }
        })
        $csvParameters = Get-CsvExportParameters $path
        $rows | Export-Csv @csvParameters
        $written += $path
    }
    if ($formats -contains 'Txt') {
        $path = Join-Path $OutDir 'report.txt'
        $text = New-Object Text.StringBuilder
        [void]$text.AppendLine((Get-BannerText))
        [void]$text.AppendLine("XRAVM13 $script:ToolVersion - relatório OSINT por username")
        [void]$text.AppendLine("Gerado: $($Meta.generatedAt)  Caso: $($Meta.caseId)  Scan: $($Meta.scanId)")
        [void]$text.AppendLine("Finalidade: $($Meta.purpose)")
        [void]$text.AppendLine("Usernames: $($Meta.usernames -join ', ')  Sites verificados: $($Meta.sitesChecked)")
        [void]$text.AppendLine("Resumo: Found=$($Meta.counts.Found) Possible=$($Meta.counts.Possible) Blocked=$($Meta.counts.Blocked) Inconclusive=$($Meta.counts.Inconclusive) NotFound=$($Meta.counts.NotFound) Error=$($Meta.counts.Error) Invalid=$($Meta.counts.Invalid)")
        [void]$text.AppendLine('Match não prova identidade. Corrobore nome, foto, bio, links e histórico.')
        [void]$text.AppendLine('')
        foreach ($r in $relevant) {
            [void]$text.AppendLine("[$($r.status) $($r.confidence)%] $($r.username) @ $($r.site) ($($r.category)) HTTP $($r.httpStatus)")
            [void]$text.AppendLine("  $($r.url)")
            if ($r.title) { [void]$text.AppendLine("  Título: $($r.title)") }
            if (@($r.pivotDetails).Count -gt 0) {
                $pivots = @($r.pivotDetails | ForEach-Object { "$($_.platform):$($_.handle)" })
                [void]$text.AppendLine("  Pivots: $($pivots -join ', ')")
            }
            if ($r.blockReason) { [void]$text.AppendLine("  Bloqueio: $($r.blockReason)") }
            if ($r.error) { [void]$text.AppendLine("  Erro: $($r.error)") }
            [void]$text.AppendLine("  Sinais: $(@($r.signals) -join '; ')")
        }
        if (@($DomainList).Count -gt 0) {
            [void]$text.AppendLine(''); [void]$text.AppendLine('DOMÍNIOS (RDAP)')
            foreach ($d in $DomainList) {
                [void]$text.AppendLine("  $($d.domain) $($d.status) - $($d.detail)")
            }
        }
        if (@($DorkList).Count -gt 0) {
            [void]$text.AppendLine(''); [void]$text.AppendLine('DORKS DE PIVOT (abrir manualmente)')
            foreach ($d in $DorkList) {
                [void]$text.AppendLine("  [$($d.engine)] $($d.query) -> $($d.url)")
            }
        }
        [void](Write-TextAtomic $path $text.ToString())
        $written += $path
    }
    if ($formats -contains 'Markdown') {
        $path = Join-Path $OutDir 'report.md'
        $md = New-Object Text.StringBuilder
        [void]$md.AppendLine('```text'); [void]$md.AppendLine((Get-BannerText))
        [void]$md.AppendLine('```'); [void]$md.AppendLine('')
        [void]$md.AppendLine("# XRAVM13 - $(ConvertTo-MarkdownSafe ($Meta.usernames -join ', '))")
        [void]$md.AppendLine('')
        [void]$md.AppendLine("- **Gerado:** $($Meta.generatedAt)")
        [void]$md.AppendLine("- **Caso:** $(ConvertTo-MarkdownSafe $Meta.caseId) | **Finalidade:** $(ConvertTo-MarkdownSafe $Meta.purpose)")
        [void]$md.AppendLine("- **Resumo:** Found $($Meta.counts.Found) | Possible $($Meta.counts.Possible) | Blocked $($Meta.counts.Blocked) | Inconclusive $($Meta.counts.Inconclusive) | NotFound $($Meta.counts.NotFound) | Error $($Meta.counts.Error)")
        [void]$md.AppendLine('')
        [void]$md.AppendLine('> Match não prova identidade. Corrobore antes de concluir.')
        [void]$md.AppendLine('')
        [void]$md.AppendLine('| Username | Site | Categoria | Status | Conf. | URL |')
        [void]$md.AppendLine('|---|---|---|---|---:|---|')
        foreach ($r in $relevant) {
            [void]$md.AppendLine("| $(ConvertTo-MarkdownSafe $r.username) | $(ConvertTo-MarkdownSafe $r.site) | $(ConvertTo-MarkdownSafe $r.category) | $($r.status) | $($r.confidence)% | $(ConvertTo-MarkdownSafe $r.url) |")
        }
        [void](Write-TextAtomic $path $md.ToString())
        $written += $path
    }
    if ($formats -contains 'Graph') {
        $written += @(Write-GraphReports $sorted $Meta $OutDir)
    }
    if ($formats -contains 'Html') {
        $path = Join-Path $OutDir 'report.html'
        $rows = New-Object Text.StringBuilder
        $cardIndex = 0
        # Perfil inexistente não vira card: NotFound/PossibleNotFound ficam
        # só na contagem do resumo e nos arquivos de auditoria.
        foreach ($r in $relevant) {
            $cls = $r.status.ToLowerInvariant()
            $safeUrl = Get-SafeReportUrl $r.url
            $img = ''
            if ($r.image -match '^https?://') {
                $img = "<img class='avatar' src='$(ConvertTo-HtmlSafe $r.image)' alt='' loading='lazy' referrerpolicy='no-referrer'>"
            }
            $linked = ''
            if (@($r.linkedHandles).Count -gt 0) {
                $linked = "<div class='linked'>⎇ pivots: $(ConvertTo-HtmlSafe (@($r.linkedHandles) -join ', '))</div>"
            }
            $searchText = ConvertTo-HtmlSafe ("$($r.site) $($r.category) $($r.status) $($r.url) $($r.username) $($r.title) $($r.description)".ToLowerInvariant())
            $delay = [Math]::Min($cardIndex * 40, 600)
            $cardIndex++
            $heroMedia = if ($img) { "<span class='hero-media'>$img<span class='hero-logo'>$(Get-SiteLogoHtml $safeUrl)</span></span>" } else { Get-SiteLogoHtml $safeUrl }
            [void]$rows.Append("<article class='card $cls' data-status='$cls' data-avatar='$(if ($img) { 1 } else { 0 })' data-search='$searchText' data-card-id='$(ConvertTo-HtmlSafe "$($r.site)|$($r.username)")' data-site='$(ConvertTo-HtmlSafe $r.site)' data-conf='$($r.confidence)' data-category='$(ConvertTo-HtmlSafe $r.category)' data-username='$(ConvertTo-HtmlSafe $r.username)' data-url='$(ConvertTo-HtmlSafe $safeUrl)' style='animation-delay:${delay}ms'>")
            [void]$rows.Append("<header class='card-hero'>$heroMedia<div class='hero-main'><a class='platform' href='$(ConvertTo-HtmlSafe $safeUrl)' target='_blank' rel='noopener noreferrer'>$(ConvertTo-HtmlSafe $r.site) <svg class='ext' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round' aria-hidden='true'><path d='M14 4h6v6'/><path d='M20 4 10 14'/><path d='M20 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h5'/></svg></a><div class='handle'>@$(ConvertTo-HtmlSafe $r.username) &middot; $(ConvertTo-HtmlSafe $r.category)</div></div>")
            [void]$rows.Append("<span class='badge'>$(ConvertTo-HtmlSafe $r.status) $($r.confidence)%</span></header>")
            [void]$rows.Append("<div class='card-body body'>")
            if ($r.title) {
                [void]$rows.Append("<div class='display'>$(ConvertTo-HtmlSafe $r.title)</div>")
            }
            if ($r.description) {
                [void]$rows.Append("<p>$(ConvertTo-HtmlSafe $r.description)</p>")
            }
            [void]$rows.Append($linked)
            [void]$rows.Append("<div class='conf' role='img' aria-label='Confiança $($r.confidence)%'><i style='--w:$($r.confidence)%'></i></div>")
            [void]$rows.Append("<div class='cardstats'><div><b>$($r.confidence)%</b> <span>confiança</span></div><div><b>HTTP $($r.httpStatus)</b> <span>resposta</span></div><div><b>$(ConvertTo-HtmlSafe $r.status)</b> <span>status</span></div></div>")
            [void]$rows.Append('</div>')
            [void]$rows.Append("<footer class='card-footer'><div class='urlrow'><span class='urlbox'><svg class='url-ico' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' aria-hidden='true'><path d='M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71'/><path d='M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71'/></svg><a href='$(ConvertTo-HtmlSafe $safeUrl)' target='_blank' rel='noopener noreferrer' title='$(ConvertTo-HtmlSafe $r.url)'>$(ConvertTo-HtmlSafe $r.url)</a></span><button class='copy-btn' data-url='$(ConvertTo-HtmlSafe $r.url)' aria-label='Copiar URL'><svg viewBox='0 0 24 24' width='14' height='14' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' aria-hidden='true'><rect x='9' y='9' width='12' height='12' rx='2'/><path d='M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1'/></svg><span>copiar</span></button></div></footer>")
            [void]$rows.Append('</article>')
        }
        $dorkHtml = ''
        if (@($DorkList).Count -gt 0) {
            $items = New-Object Text.StringBuilder
            foreach ($d in $DorkList) {
                [void]$items.Append("<li><a href='$(ConvertTo-HtmlSafe (Get-SafeReportUrl $d.url))' target='_blank' rel='noopener noreferrer'>⌕ [$(ConvertTo-HtmlSafe $d.engine)] $(ConvertTo-HtmlSafe $d.query)</a></li>")
            }
            $dorkHtml = "<section><h2>DORKS DE PIVOT</h2><ul class='dorks'>$items</ul></section>"
        }
        $stats = @(
            "<div class='stat' data-stat='found' data-base='$($Meta.counts.Found)'><b>$($Meta.counts.Found)</b><span>Found</span></div>"
            "<div class='stat possible' data-stat='possible' data-base='$($Meta.counts.Possible)'><b>$($Meta.counts.Possible)</b><span>Possible</span></div>"
            "<div class='stat blocked' data-stat='blocked' data-base='$($Meta.counts.Blocked)'><b>$($Meta.counts.Blocked)</b><span>Blocked</span></div>"
            "<div class='stat' data-stat='inconclusive' data-base='$($Meta.counts.Inconclusive)'><b>$($Meta.counts.Inconclusive)</b><span>Inconclusive</span></div>"
            "<div class='stat'><b>$($Meta.counts.NotFound)</b><span>NotFound</span></div>"
            "<div class='stat'><b>$($Meta.sitesChecked)</b><span>Sites</span></div>"
        ) -join ''
        $icon = { param($Name) "<svg class='ico' aria-hidden='true'><use href='#i-$Name'/></svg>" }
        $hits = $Meta.counts.Found + $Meta.counts.Possible
        $chips = @(
            "<span class='chip'>$(& $icon 'user') @$(ConvertTo-HtmlSafe ($Meta.usernames -join ', @'))</span>"
            "<span class='chip'>$(& $icon 'radar') scan $(ConvertTo-HtmlSafe ([string]$Meta.parameters.scan))</span>"
            "<span class='chip'>$(& $icon 'globe') $($Meta.sitesChecked) sites</span>"
            "<span class='chip'>$(& $icon 'check') <span data-hits>$hits</span> achados</span>"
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
        $html = $html.Replace('__BANNER__', (Get-BannerCanvas))
        $html = $html.Replace('__FINGERPRINT__', (Get-FingerprintSvg))
        $html = $html.Replace('__CARDS__', $rows.ToString())
        $html = $html.Replace('__DORKS__', $dorkHtml)
        $html = $html.Replace('__FOOTER__', "Gerado localmente pelo XRAVM13 $script:ToolVersion · https://github.com/ravenastar-js/XRAVM13 · Hashes e cadeia de custódia: manifest.json · Bases legais: LEGAL.md")
        if ($html -match '__[A-Z]+__') {
            throw "Modelo do relatório com marcador não substituído: $($Matches[0])"
        }
        [void](Write-TextAtomic $path $html)
        $written += $path
    }

    $auditPath = Join-Path $OutDir 'audit.jsonl'
    $writer = New-Object IO.StreamWriter($auditPath, $false,
        (New-Object Text.UTF8Encoding($false)))
    try {
        foreach ($r in $sorted) {
            $writer.WriteLine(([ordered]@{
                checkedAt = $r.checkedAt; username = $r.username; site = $r.site
                url = $r.url; probeUrl = $r.probeUrl; httpStatus = $r.httpStatus
                status = $r.status; confidence = $r.confidence
                blockReason = $r.blockReason; errorKind = $r.errorKind
                attempts = [int](Get-Prop $r 'attempts' 1)
                bodySha256 = $r.bodySha256
            } | ConvertTo-Json -Compress))
        }
    } finally { $writer.Dispose() }
    $written += $auditPath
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
    Write-C ("  $(Get-Symbol 'status' 'blocked') Blocked .......... {0}  (login/captcha/anti-bot firme)" -f (& $count 'Blocked')) 'Magenta'
    Write-C ("  $(Get-Symbol 'status' 'inconclusive') Inconclusive ..... {0}" -f (& $count 'Inconclusive')) 'DarkYellow'
    Write-C ("  $(Get-Symbol 'status' 'notFound') NotFound ......... {0}" -f (& $count 'NotFound')) 'DarkGray'
    if ((& $count 'PossibleNotFound') -gt 0) {
        Write-C ("  $(Get-Symbol 'status' 'inconclusive') PossibleNotFound . {0}" -f (& $count 'PossibleNotFound')) 'DarkGray'
    }
    Write-C ("  $(Get-Symbol 'status' 'error') Error ............ {0}" -f (& $count 'Error')) 'Red'
    Write-C ("  $(Get-Symbol 'status' 'invalid') Invalid .......... {0}" -f (& $count 'Invalid')) 'Red'
    $pivots = @($Results | Where-Object { $_.status -in @('Found', 'Possible') } |
        ForEach-Object { @($_.pivotDetails) } | Where-Object { $_ } |
        ForEach-Object { "$($_.platform):$($_.handle)" } | Sort-Object -Unique)
    if ($pivots.Count -gt 0) {
        Write-C "  $(Get-Symbol 'actions' 'pivot') Pivots: $($pivots -join ', ')" 'Cyan'
    }
    Write-Link "  $(Get-Symbol 'ui' 'folder') Relatórios: $OutDir" ('file:///' + ($OutDir -replace '\\', '/')) 'Cyan'
    Write-C "  $(Get-Symbol 'actions' 'warning') Lembrete: match != identidade. Corrobore antes de concluir." 'DarkGray'
    Write-Host ''
}
