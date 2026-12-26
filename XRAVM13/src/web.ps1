<#
.SYNOPSIS
  ◎ web.ps1 — Interface web local (somente 127.0.0.1), sem dependência externa.
#>
function Start-WebInterface {
    param([int]$Port = 17888)
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://127.0.0.1:$Port/")
    try { $listener.Start() } catch {
        Write-C "  ✖ Porta $Port indisponível: $($_.Exception.Message)" 'Red'
        Write-C "    Tente outra: xravm13 -Web -Port 17889" 'Yellow'
        return 1
    }
    $script:WebJob = $null
    Write-C "  ⌕ XRAVM13 web em http://127.0.0.1:$Port/  (Ctrl+C para parar)" 'Green'
    Write-C "    Somente localhost; nada é exposto na rede." 'DarkGray'
    $page = @'
<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>XRAVM13</title><style>
body{background:#04140a;color:#c8ffd8;font-family:Consolas,monospace;margin:0;padding:24px}
.card{max-width:560px;margin:40px auto;border:1px solid #1f7a45;border-radius:16px;padding:28px;background:#061f10}
h1{color:#6effa8;margin:0 0 6px}label{display:block;margin:16px 0 6px;color:#8fe6ae}
input,select{width:100%;box-sizing:border-box;padding:12px;border-radius:10px;border:1px solid #1f7a45;background:#04140a;color:#c8ffd8;font:inherit}
button{width:100%;margin-top:22px;padding:14px;border:0;border-radius:10px;background:#6effa8;color:#04140a;font:inherit;font-weight:bold;cursor:pointer}
#status{margin-top:16px;color:#8fe6ae;min-height:1.2em;display:flex;align-items:center;gap:10px}
.spinner{width:18px;height:18px;border:3px solid #1f7a45;border-top-color:#6effa8;border-radius:50%;animation:spin .8s linear infinite;display:none;flex:none}
@keyframes spin{to{transform:rotate(360deg)}}
.bar{height:6px;border-radius:3px;background:#0a2e18;margin-top:12px;overflow:hidden;display:none}
.bar i{display:block;height:100%;width:40%;background:#6effa8;border-radius:3px;animation:slide 1.2s ease-in-out infinite alternate}
@keyframes slide{from{margin-left:0}to{margin-left:60%}}
button svg{vertical-align:-3px;margin-right:8px}
</style></head><body><div class="card">
<h1>⌕ XRAVM13</h1><div>OSINT por username · somente localhost</div>
<label>Username</label><input id="u" placeholder="ravenastar" autocomplete="off">
<label>Modo</label><select id="scan"><option>Fast</option><option selected>Caçada</option><option>M13</option></select>
<label><input type="checkbox" id="nsfw" style="width:auto"> Incluir NSFW</label>
<button id="go"><svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M9.5 3a6.5 6.5 0 0 1 5.13 10.53l4.87 4.87-1.41 1.41-4.87-4.87A6.5 6.5 0 1 1 9.5 3m0 2a4.5 4.5 0 1 0 0 9 4.5 4.5 0 0 0 0-9"/></svg>Buscar</button><button id="stop" style="display:none;background:#ff6e6e"><svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M6 6h12v12H6z"/></svg>Cancelar</button><div class="bar" id="bar"><i></i></div><div id="status"><span class="spinner" id="spin"></span><span id="msg"></span></div></div>
<script>
const st=document.getElementById('msg'),spin=document.getElementById('spin'),bar=document.getElementById('bar');
const go=document.getElementById('go'),stop=document.getElementById('stop');
let poll=null;
function idle(){go.disabled=false;go.style.opacity=1;stop.style.display='none';spin.style.display='none';bar.style.display='none';}
stop.onclick=async()=>{await fetch('/cancel',{method:'POST',body:''});};
go.onclick=async()=>{
 const u=document.getElementById('u').value.trim();
 if(!u){st.textContent='Informe um username.';return;}
 go.disabled=true;go.style.opacity=.5;stop.style.display='block';spin.style.display='block';bar.style.display='block';st.textContent='Iniciando scan...';
 const r=await fetch('/scan',{method:'POST',headers:{'Content-Type':'application/json'},
  body:JSON.stringify({username:u,scan:document.getElementById('scan').value,
   nsfw:document.getElementById('nsfw').checked})});
 if(!r.ok){idle();st.textContent='Erro: '+(await r.text());return;}
 poll=setInterval(async()=>{
  const s=await (await fetch('/status')).json();
  if(s.state==='running'){st.textContent='Escaneando '+document.getElementById('u').value.trim()+' · '+document.getElementById('scan').value+' · '+(s.done||0)+'/'+(s.total||'?')+' · '+s.elapsed+'s';}
  else if(s.state==='done'){clearInterval(poll);location.href='/report';}
  else if(s.state==='error'){clearInterval(poll);idle();st.textContent='Erro no scan: '+s.error;}
  else if(s.state==='cancelled'){clearInterval(poll);idle();st.textContent='Scan cancelado.';}
 },1000);
};
</script></body></html>
'@
    try {
        try { [Console]::TreatControlCAsInput = $true } catch {}
        while ($listener.IsListening) {
            $async = $listener.BeginGetContext($null, $null)
            while (-not $async.AsyncWaitHandle.WaitOne(300)) {
                if (-not [Console]::IsInputRedirected -and [Console]::KeyAvailable) {
                    $key = [Console]::ReadKey($true)
                    if ($key.Key -eq 'C' -and ($key.Modifiers -band [ConsoleModifiers]::Control)) {
                        Write-C '  ⌕ Modo web encerrado.' 'Green'
                        return 0
                    }
                }
            }
            $ctx = $listener.EndGetContext($async)
            $req = $ctx.Request; $res = $ctx.Response
            $send = {
                param([string]$Body, [string]$Type = 'text/html; charset=utf-8', [int]$Code = 200)
                $bytes = [Text.Encoding]::UTF8.GetBytes($Body)
                $res.StatusCode = $Code; $res.ContentType = $Type
                $res.ContentLength64 = $bytes.Length
                $res.OutputStream.Write($bytes, 0, $bytes.Length)
                $res.OutputStream.Close()
            }
            switch ($req.Url.AbsolutePath) {
                '/' { & $send $page }
                '/scan' {
                    if ($req.HttpMethod -ne 'POST') { & $send 'Método inválido' 'text/plain' 405; break }
                    if ($script:WebJob -and -not $script:WebJob.Process.HasExited) {
                        & $send 'Já existe um scan em andamento.' 'text/plain' 409; break
                    }
                    $reader = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)
                    $payload = $reader.ReadToEnd() | ConvertFrom-Json
                    $user = ([string]$payload.username).Trim()
                    if ($user -notmatch '^[A-Za-z0-9._-]{1,64}$') {
                        & $send 'Username inválido.' 'text/plain' 400; break
                    }
                    $scan = switch ([string]$payload.scan) {
                        'Fast' { 'Rapido' } 'M13' { 'Completo' } default { 'Medio' } }
                    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                    $outDir = Join-Path $script:ScriptDir "reports\web-$user-$stamp"
                    $exe = (Get-Process -Id $PID).Path
                    if (-not $exe -or -not (Test-Path -LiteralPath $exe)) {
                        $exe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
                    }
                    $argsList = @('-NoLogo', '-NoProfile', '-File',
                        (Join-Path $script:ScriptDir 'XRAVM13.ps1'), $user,
                        '-Scan', $scan, '-NonInteractive', '-NoGui', '-NoColor',
                        '-OutputDir', $outDir)
                    if ($payload.nsfw) { $argsList += '-IncludeNsfw' }
                    $logPath = Join-Path $script:ScriptDir 'reports\web-scan.log'
                    New-Item -ItemType Directory -Path (Split-Path $logPath) -Force | Out-Null
                    $startParams = @{ FilePath = $exe; ArgumentList = $argsList; PassThru = $true
                        RedirectStandardOutput = $logPath
                        RedirectStandardError = "$logPath.err" }
                    if ($env:OS -eq 'Windows_NT') { $startParams.WindowStyle = 'Hidden' }
                    try { $proc = Start-Process @startParams } catch {
                        & $send "Falha ao iniciar o scan: $($_.Exception.Message)" 'text/plain' 500; break
                    }
                    $total = switch ($scan) { 'Rapido' { if ($payload.nsfw) { 117 } else { 113 } }
                        'Completo' { if ($payload.nsfw) { 30025 } else { 29597 } }
                        default { if ($payload.nsfw) { 1172 } else { 1098 } } }
                    $script:WebJob = @{ Process = $proc; OutDir = $outDir; Start = Get-Date; Log = $logPath; Total = $total }
                    & $send '{"state":"running"}' 'application/json'
                }
                '/cancel' {
                    if ($script:WebJob -and -not $script:WebJob.Process.HasExited) {
                        try { $script:WebJob.Process.Kill($true) } catch {
                            try { $script:WebJob.Process.Kill() } catch {} }
                        $script:WebJob.Cancelled = $true
                    }
                    & $send '{"state":"cancelled"}' 'application/json'
                }
                '/status' {
                    if (-not $script:WebJob) { & $send '{"state":"idle"}' 'application/json'; break }
                    $elapsed = [int]((Get-Date) - $script:WebJob.Start).TotalSeconds
                    if ($script:WebJob.Cancelled) {
                        & $send '{"state":"cancelled"}' 'application/json'
                    } elseif (-not $script:WebJob.Process.HasExited) {
                        $journal = Join-Path $script:WebJob.OutDir 'results.ndjson'
                        $done = 0
                        if (Test-Path -LiteralPath $journal) {
                            $done = @(Get-Content -LiteralPath $journal -ErrorAction SilentlyContinue).Count
                        }
                        & $send (@{ state = 'running'; elapsed = $elapsed; done = $done
                            total = $script:WebJob.Total } | ConvertTo-Json -Compress) 'application/json'
                    } elseif (Test-Path -LiteralPath (Join-Path $script:WebJob.OutDir 'report.html')) {
                        & $send '{"state":"done"}' 'application/json'
                    } else {
                        $detail = ''
                        foreach ($logFile in @("$($script:WebJob.Log).err", $script:WebJob.Log)) {
                            if (Test-Path -LiteralPath $logFile) {
                                $detail = (Get-Content -LiteralPath $logFile -Tail 3 -ErrorAction SilentlyContinue) -join ' '
                                if ($detail) { break }
                            }
                        }
                        $msg = if ($detail) { $detail } else { 'report.html não foi gerado' }
                        & $send (@{ state = 'error'; error = $msg } | ConvertTo-Json -Compress) 'application/json'
                    }
                }
                '/report' {
                    $reportPath = if ($script:WebJob) {
                        Join-Path $script:WebJob.OutDir 'report.html' } else { $null }
                    if ($reportPath -and (Test-Path -LiteralPath $reportPath)) {
                        & $send (Get-Content -LiteralPath $reportPath -Raw -Encoding UTF8)
                    } else { & $send 'Nenhum relatório ainda.' 'text/plain' 404 }
                }
                default { & $send 'Não encontrado.' 'text/plain' 404 }
            }
        }
    } finally {
        try { $listener.Stop(); $listener.Close() } catch {}
    }
    return 0
}
