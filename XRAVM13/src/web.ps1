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
<title>XRAVM13 · OSINT por username</title><style>
*{box-sizing:border-box}body{background:#04140a;color:#c8ffd8;font-family:Consolas,'Cascadia Mono',monospace;margin:0;padding:20px;}
.wrap{max-width:900px;margin:24px auto}
.term{border:1px solid #1f7a45;border-radius:18px;background:#04140acc;box-shadow:0 0 40px #6effa822;overflow:hidden}
.bar-top{display:flex;gap:8px;align-items:center;padding:12px 16px;border-bottom:1px solid #1f7a4555;background:#061f10}
.dot{width:12px;height:12px;border-radius:50%}.r{background:#ff6e6e}.y{background:#ffd76e}.g{background:#6effa8}
.bar-top span{color:#8fe6ae;font-size:13px;margin-left:8px}
.body{padding:26px}
h1{color:#6effa8;margin:0;font-size:34px;letter-spacing:2px;text-shadow:0 0 18px #6effa866}
.sub{color:#8fe6ae;margin:6px 0 18px}
.chips{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:20px}
.chip{border:1px solid #1f7a45;border-radius:999px;padding:5px 12px;font-size:13px;color:#c8ffd8;background:#061f10}
.chip b{color:#6effa8}.chip[data-mode]{cursor:pointer}.chip.sel{background:#6effa8;color:#04140a}.chip.sel b{color:#04140a}
label{display:block;margin:16px 0 6px;color:#8fe6ae}
input,select{width:100%;padding:13px;border-radius:10px;border:1px solid #1f7a45;background:#020a05;color:#c8ffd8;font:inherit}
input:focus,select:focus{outline:2px solid #6effa8}
.check{display:flex;align-items:center;gap:10px}.check input{width:auto}
button{width:100%;margin-top:20px;padding:15px;border:0;border-radius:10px;background:#6effa8;color:#04140a;font:inherit;font-weight:bold;cursor:pointer}
button svg{vertical-align:-3px;margin-right:8px}
#stop{background:#ff6e6e;display:none}
#status{margin-top:16px;color:#8fe6ae;min-height:1.2em;display:flex;align-items:center;gap:10px}
.spinner{width:18px;height:18px;border:3px solid #1f7a45;border-top-color:#6effa8;border-radius:50%;animation:spin .8s linear infinite;display:none;flex:none}
@keyframes spin{to{transform:rotate(360deg)}}
.bar{height:6px;border-radius:3px;background:#0a2e18;margin-top:12px;overflow:hidden;display:none}
.bar i{display:block;height:100%;width:40%;background:#6effa8;border-radius:3px;animation:slide 1.2s ease-in-out infinite alternate}
@keyframes slide{from{margin-left:0}to{margin-left:60%}}
.foot{text-align:center;color:#4d7a5c;font-size:12px;margin-top:16px}
.nav{display:flex;flex-wrap:wrap;gap:8px;align-items:center;justify-content:space-between;max-width:900px;margin:0 auto 18px}
.nav .brand{color:#6effa8;font-weight:bold;font-size:20px}
.nav button{width:auto;margin:0;padding:9px 14px;background:#061f10;color:#c8ffd8;border:1px solid #1f7a45;font-weight:normal}
textarea{width:100%;min-height:96px;padding:13px;border-radius:10px;border:1px solid #1f7a45;background:#020a05;color:#c8ffd8;font:inherit;resize:vertical}
textarea:focus{outline:2px solid #6effa8}
.seg{display:flex;gap:0;margin-top:14px}.seg button{width:auto;margin:0;border-radius:0;background:#061f10;color:#c8ffd8;border:1px solid #1f7a45;font-weight:normal}
.seg button:first-child{border-radius:10px 0 0 10px}.seg button:last-child{border-radius:0 10px 10px 0}
.seg button.sel{background:#6effa8;color:#04140a;font-weight:bold}
.panel{display:none;margin-top:16px;border:1px solid #1f7a45;border-radius:12px;padding:16px;background:#061f10}
.panel a{color:#6effa8}.panel li{margin:8px 0}
body.light{background:#eef7f0;color:#0b2e18}body.light .term{background:#ffffffcc}body.light input,body.light select,body.light textarea{background:#fff;color:#0b2e18}
body.light .chip,body.light .nav button,body.light .seg button,body.light .panel{background:#fff;color:#0b2e18}
body.light .seg button.sel{background:#6effa8;color:#04140a}
</style></head><body><div class="nav"><span class="brand">⌕ XRAVM13 Web</span><span>
<button id="navNew">Nova busca</button> <button id="navHist">Histórico</button>
<button id="navTheme">Tema claro/escuro</button> <button id="navCfg">⚙ Configurações</button></span></div>
<div class="wrap"><div class="term">
<div class="bar-top"><i class="dot r"></i><i class="dot y"></i><i class="dot g"></i><span>xravm13 · web local</span></div>
<div class="body">
<h1>⌕ XRAVM13</h1>
<div class="chips"><span class="chip" data-mode="Fast">Fast <b>113</b></span><span class="chip sel" data-mode="Caçada">Caçada <b>1.098</b></span><span class="chip" data-mode="M13">M13 <b>29.597</b></span><span class="chip">versão <b>1.0.0</b></span></div>
<label>Usernames para buscar (um por linha ou separados por vírgula)</label>
<textarea id="u" placeholder="ravenastar"></textarea>
<div class="seg" id="seg"><button data-mode="Fast">Fast (113 sites)</button><button data-mode="Caçada" class="sel">Caçada (1.098 sites)</button><button data-mode="M13">M13 (29.597 sites)</button></div>
<select id="scan" style="display:none"><option>Fast</option><option selected>Caçada</option><option>M13</option></select>
<div class="panel" id="cfg"><b>Configurações</b>
<label class="check"><input type="checkbox" id="nsfw"> Incluir NSFW</label>
<label>Top (limite de sites, opcional)</label><input id="top" type="number" min="1" placeholder="sem limite">
<label>Categoria (opcional)</label><input id="cat" placeholder="social">
</div>
<div class="panel" id="hist"><b>Histórico de relatórios</b><ul id="histList"></ul></div>
<button id="go"><svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M9.5 3a6.5 6.5 0 0 1 5.13 10.53l4.87 4.87-1.41 1.41-4.87-4.87A6.5 6.5 0 1 1 9.5 3m0 2a4.5 4.5 0 1 0 0 9 4.5 4.5 0 0 0 0-9"/></svg>Buscar</button>
<button id="stop"><svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M6 6h12v12H6z"/></svg>Cancelar</button>
<div class="bar" id="bar"><i></i></div>
<div id="status"><span class="spinner" id="spin"></span><span id="msg"></span></div>
</div></div><div class="foot">127.0.0.1 · nada exposto na rede · Ctrl+C no terminal encerra</div></div>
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
  body:JSON.stringify({username:u,scan:document.getElementById('scan').value,nsfw:document.getElementById('nsfw').checked,top:document.getElementById('top').value,category:document.getElementById('cat').value})});
 if(!r.ok){idle();st.textContent='Erro: '+(await r.text());return;}
 poll=setInterval(async()=>{
  const s=await (await fetch('/status')).json();
  if(s.state==='running'){st.textContent='Escaneando '+u+' · '+document.getElementById('scan').value+' · '+(s.done||0)+'/'+(s.total||'?')+' · '+s.elapsed+'s';}
  else if(s.state==='done'){clearInterval(poll);location.href='/report';}
  else if(s.state==='error'){clearInterval(poll);idle();st.textContent='Erro no scan: '+s.error;}
  else if(s.state==='cancelled'){clearInterval(poll);idle();st.textContent='Scan cancelado.';}
 },1000);
};
const sel=document.getElementById('scan');
function syncChips(){document.querySelectorAll('.chip[data-mode]').forEach(c=>c.classList.toggle('sel',c.dataset.mode===sel.value));}
document.querySelectorAll('.chip[data-mode]').forEach(c=>c.onclick=()=>{sel.value=c.dataset.mode;syncChips();});
sel.onchange=syncChips;syncChips();
document.querySelectorAll('#seg button').forEach(b=>b.onclick=()=>{sel.value=b.dataset.mode;document.querySelectorAll('#seg button').forEach(x=>x.classList.toggle('sel',x===b));syncChips();});
document.getElementById('navNew').onclick=()=>{document.getElementById('u').value='';document.getElementById('u').focus();};
document.getElementById('navTheme').onclick=()=>document.body.classList.toggle('light');
document.getElementById('navCfg').onclick=()=>{const c=document.getElementById('cfg');c.style.display=c.style.display==='block'?'none':'block';};
document.getElementById('navHist').onclick=async()=>{const h=document.getElementById('hist');h.style.display=h.style.display==='block'?'none':'block';
 const items=await (await fetch('/history')).json();
 document.getElementById('histList').innerHTML=items.length?items.map(i=>'<li><a href="/report?dir='+encodeURIComponent(i)+'">'+i+'</a></li>').join(''):'<li>Nenhum relatório ainda.</li>';};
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
                    $users = @(([string]$payload.username) -split '[,\r\n]+' |
                        ForEach-Object { $_.Trim() } | Where-Object { $_ })
                    if (-not $users -or @($users | Where-Object { $_ -notmatch '^[A-Za-z0-9._-]{1,64}$' }).Count) {
                        & $send 'Username inválido.' 'text/plain' 400; break
                    }
                    $user = $users[0]
                    $scan = switch ([string]$payload.scan) {
                        'Fast' { 'Rapido' } 'M13' { 'Completo' } default { 'Medio' } }
                    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                    $outDir = Join-Path $script:ScriptDir "reports\web-$user-$stamp"
                    $exe = (Get-Process -Id $PID).Path
                    if (-not $exe -or -not (Test-Path -LiteralPath $exe)) {
                        $exe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
                    }
                    $argsList = @('-NoLogo', '-NoProfile', '-File',
                        (Join-Path $script:ScriptDir 'XRAVM13.ps1'), ($users -join ','),
                        '-Scan', $scan, '-NonInteractive', '-NoGui', '-NoColor',
                        '-OutputDir', $outDir)
                    if ($payload.nsfw) { $argsList += '-IncludeNsfw' }
                    if ($payload.top -and [int]$payload.top -gt 0) { $argsList += @('-Top', [string][int]$payload.top) }
                    if ($payload.category) { $argsList += @('-Category', [string]$payload.category) }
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
                    if ($payload.top -and [int]$payload.top -lt $total) { $total = [int]$payload.top }
                    $script:WebJob = @{ Process = $proc; OutDir = $outDir; Start = Get-Date; Log = $logPath; Total = ($total * $users.Count) }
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
                '/history' {
                    $reportsDir = Join-Path $script:ScriptDir 'reports'
                    $items = @()
                    if (Test-Path -LiteralPath $reportsDir) {
                        $items = @(Get-ChildItem -LiteralPath $reportsDir -Directory -ErrorAction SilentlyContinue |
                            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'report.html') } |
                            Sort-Object LastWriteTime -Descending | Select-Object -First 30 |
                            ForEach-Object { $_.Name })
                    }
                    & $send (ConvertTo-Json -InputObject @($items) -Compress) 'application/json'
                }
                '/report' {
                    $dirParam = $req.QueryString['dir']
                    $reportPath = if ($dirParam -and $dirParam -match '^[A-Za-z0-9._-]+$') {
                        Join-Path (Join-Path (Join-Path $script:ScriptDir 'reports') $dirParam) 'report.html'
                    } elseif ($script:WebJob) {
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
