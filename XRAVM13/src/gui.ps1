<#
.SYNOPSIS
  ◎ gui.ps1 — GUI nativa HTA/WScript, central de abertura do relatório.
#>

<#
.SYNOPSIS
  ▤ New-ReportGui — Gera gui.hta na pasta do relatório com os dados do scan.
#>
function New-ReportGui {
    param($Results, $Meta, [string]$OutDir, $Written)
    # HTA é exclusivo do Windows; fora dele, não gera gui.hta.
    if ($env:OS -ne 'Windows_NT') { return $null }
    $hits = @(Get-SortedResults $Results | Where-Object {
        $_.status -in @('Found', 'Possible', 'Blocked', 'Inconclusive', 'Error', 'Invalid') } |
        Select-Object -First 2000)
    $pivots = @($Results | Where-Object { $_.status -in @('Found', 'Possible') } |
        ForEach-Object { @($_.pivotDetails) } | Where-Object { $_ } |
        ForEach-Object { "$($_.platform):$($_.handle)" } | Sort-Object -Unique)
    $data = [ordered]@{
        usernames = @($Meta.usernames)
        scan = [string]$Meta.parameters.scan
        sitesChecked = $Meta.sitesChecked
        generatedAt = $Meta.generatedAt
        caseId = $Meta.caseId
        folder = $OutDir
        counts = $Meta.counts
        pivots = $pivots
        files = @($Written | ForEach-Object { Split-Path -Leaf $_ })
        results = @($hits | ForEach-Object {
            [ordered]@{
                username = $_.username; site = $_.site; category = $_.category
                status = $_.status; confidence = $_.confidence; url = $_.url
            }
        })
    }
    $json = ($data | ConvertTo-Json -Depth 6 -Compress).
        Replace('&', '\u0026').Replace('<', '\u003c').Replace('>', '\u003e').
        Replace([string][char]0x2028, '\u2028').Replace([string][char]0x2029, '\u2029')
    $html = Get-GuiTemplate
    $html = $html.Replace('__FINGERPRINT__', (Get-FingerprintSvg))
    foreach ($name in @('search', 'folder', 'markdown', 'code', 'table', 'copy', 'close')) {
        $html = $html.Replace("__ICO_${name}__", (Get-Glyph $name))
    }
    $html = $html.Replace('__XRAVM13_DATA__', $json)
    $path = Join-Path $OutDir 'gui.hta'
    [void](Write-TextAtomic $path $html)
    return $path
}

<#
.SYNOPSIS
  ➜ Open-ReportGui — Abre a GUI no Windows via mshta.exe.
#>
function Open-ReportGui {
    param([string]$GuiPath)
    if (-not $GuiPath -or $env:OS -ne 'Windows_NT') { return }
    Start-Process 'mshta.exe' -ArgumentList "`"$GuiPath`""
}
