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
*{box-sizing:border-box}
body{background:#04140a;color:#c8ffd8;font-family:Consolas,'Cascadia Mono',ui-monospace,monospace;margin:0;padding:20px;
background-image:
radial-gradient(circle at 50% 0,#6effa814,transparent 55%),
radial-gradient(circle,#6effa855 1.5px,transparent 1.6px),
linear-gradient(#1f7a4540 1px,transparent 1px),
linear-gradient(90deg,#1f7a4540 1px,transparent 1px),
linear-gradient(#1f7a4514 1px,transparent 1px),
linear-gradient(90deg,#1f7a4514 1px,transparent 1px);
background-size:auto,48px 48px,48px 48px,48px 48px,12px 12px,12px 12px}
.wrap{max-width:980px;margin:4vh auto}
.nav{display:flex;flex-wrap:wrap;gap:10px;align-items:center;justify-content:space-between;margin-bottom:20px}
.brand{color:#6effa8;font-weight:bold;font-size:20px;letter-spacing:1px;text-shadow:0 0 14px #6effa866}
.btn{position:relative;cursor:pointer;border:1px solid #1f7a45;background:#04140a;color:#c8ffd8;
padding:10px 16px;font:inherit;transition:.25s;
clip-path:polygon(0 0,calc(100% - 10px) 0,100% 10px,100% 100%,10px 100%,0 calc(100% - 10px));
filter:drop-shadow(0 0 1px #1f7a45)}
.btn:hover{border-color:#6effa8;box-shadow:0 0 18px #6effa855,inset 0 0 12px #6effa822;color:#fff}
.term{background:#061f10;
clip-path:polygon(0 0,calc(100% - 22px) 0,100% 22px,100% 100%,22px 100%,0 calc(100% - 22px));
filter:drop-shadow(0 0 1px #1f7a45)}
.bar-top{display:flex;gap:8px;align-items:center;padding:12px 18px;border-bottom:1px solid #1f7a4555;background:#061f10}
.dot{width:12px;height:12px;border-radius:50%}.r{background:#ff6e6e}.y{background:#ffd76e}.g{background:#6effa8}
.bar-top span{color:#8fe6ae;font-size:13px;margin-left:8px;letter-spacing:1px}
.body{padding:28px}
h1{color:#6effa8;margin:0 0 4px;font-size:clamp(28px,6vw,42px);letter-spacing:3px;text-shadow:0 0 22px #6effa877}
.banner-canvas{display:block;width:100%;max-width:620px;height:auto}
.hero{display:flex;align-items:center;gap:22px;flex-wrap:wrap}
.fp{width:84px;flex:none;opacity:.95}
.fp svg{width:100%;height:auto}
.ridge{opacity:.25;animation:ridge 2.6s ease-in-out infinite alternate}
@keyframes ridge{from{opacity:.18}to{opacity:.95}}
.sub{color:#8fe6ae;margin:0 0 22px;font-size:13px;letter-spacing:1px}
.field{margin-bottom:20px}
.label-row{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:8px}
label{color:#8fe6ae;text-transform:uppercase;letter-spacing:2px;font-size:12px}
.idx{color:#1f7a45;font-size:12px}
.prompt{position:relative}
.prompt::before{content:"➜";position:absolute;left:14px;top:14px;color:#6effa8;font-weight:bold}
input{width:100%;padding:14px 14px 14px 40px;border:1px solid #1f7a45;background:#020a05;color:#c8ffd8;font:inherit;border-radius:4px}
input:focus{outline:none;border-color:#6effa8;box-shadow:0 0 0 2px #6effa833,0 0 18px #6effa833}
.seg{display:flex;flex-wrap:wrap;gap:10px}
.seg .btn{flex:1;min-width:150px;padding:14px}
.seg .btn.sel{background:#6effa8;color:#04140a;font-weight:bold;box-shadow:0 0 22px #6effa866}
.panel{display:none;margin-top:18px;border:1px solid #1f7a45;padding:18px;background:#061f10;border-radius:4px}
.panel a{color:#6effa8}.panel li{margin:8px 0;word-break:break-all}
.check{display:flex;align-items:center;gap:10px;text-transform:none;letter-spacing:0;font-size:14px}
.check input{width:auto;padding:0}
#go{width:100%;margin-top:22px;padding:17px;font-size:17px;font-weight:bold;letter-spacing:2px;
background:#6effa8;color:#04140a;border:0;cursor:pointer;transition:.25s;
clip-path:polygon(0 0,calc(100% - 14px) 0,100% 14px,100% 100%,14px 100%,0 calc(100% - 14px))}
#go:hover{box-shadow:0 0 30px #6effa888;filter:brightness(1.08)}
#stop{width:100%;margin-top:12px;padding:15px;background:#ff6e6e;color:#2a0505;border:0;font:inherit;font-weight:bold;cursor:pointer;display:none;border-radius:4px}
#status{margin-top:16px;color:#8fe6ae;min-height:1.2em;display:flex;align-items:center;gap:10px}
.spinner{width:18px;height:18px;border:3px solid #1f7a45;border-top-color:#6effa8;border-radius:50%;animation:spin .8s linear infinite;display:none;flex:none}
@keyframes spin{to{transform:rotate(360deg)}}
.bar{height:6px;background:#0a2e18;margin-top:12px;overflow:hidden;display:none;border-radius:3px}
.bar i{display:block;height:100%;width:0;background:linear-gradient(90deg,#1f7a45,#6effa8);transition:width .6s ease;box-shadow:0 0 12px #6effa866}
.foot{text-align:center;color:#4d7a5c;font-size:12px;margin-top:18px;letter-spacing:1px}
:focus-visible{outline:2px solid #6effa8;outline-offset:2px}
.btn,#go{min-height:44px;cursor:pointer}
input{accent-color:#6effa8}
html{scrollbar-color:#1f7a45 transparent;color-scheme:dark}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
.term{position:relative}
.term::before,.term::after{content:"";position:absolute;width:22px;height:22px;border:2px solid #6effa8;pointer-events:none;z-index:2}
.term::before{top:-2px;left:-2px;border-right:0;border-bottom:0}
.term::after{bottom:-2px;right:-2px;border-left:0;border-top:0}
.brand::after{content:"";display:inline-block;width:8px;height:8px;border-radius:50%;background:#6effa8;margin-left:10px;animation:pulse 1.6s ease-in-out infinite}
@keyframes pulse{50%{opacity:.25;box-shadow:0 0 0 6px #6effa822}}
@media(max-width:560px){body{padding:12px}.body{padding:18px}.seg .btn{min-width:100%}.nav{justify-content:center}}

body{background:#04100c;background-image:radial-gradient(rgba(46,230,166,.07) 1px,transparent 1.4px);background-size:28px 28px}
.term{background:#061a13;border:1px solid #123a2c;border-left:3px solid #2ee6a6;border-radius:10px}
button,.seg button{background:#071912;border:1px solid #1d5441;color:#80b39c;border-radius:2px;text-transform:uppercase;letter-spacing:.08em}
button:hover,.seg button:hover{border-color:#2ee6a6;color:#2ee6a6;box-shadow:0 0 14px rgba(46,230,166,.3)}
.seg button.on{background:#0a2218;color:#2ee6a6;border-color:#2ee6a6}
input{background:#04100c;border:1px solid #1d5441;color:#e0f7ed;border-radius:8px}
input:focus{border-color:#2a7057;box-shadow:0 0 0 3px rgba(46,230,166,.25);outline:none}
@media(max-width:640px){.term{padding:16px}}

/* CRT verde, sem redundância */
.nav .brand{display:none}
.term{position:relative;overflow:hidden;border-radius:clamp(14px,3.4vw,26px)/clamp(12px,2.8vw,22px);
background:radial-gradient(ellipse at 50% 40%,#06281a 0%,#041a10 60%,#020d08 100%);
box-shadow:inset 0 0 0 2px #050505,inset 0 0 70px rgba(0,0,0,.9),inset 0 0 22px rgba(46,230,166,.2),0 24px 60px rgba(0,0,0,.7)}
.term::before{content:"";position:absolute;inset:0;z-index:3;pointer-events:none;
background:radial-gradient(ellipse at center,transparent 55%,rgba(0,0,0,.55) 100%),
linear-gradient(115deg,rgba(255,255,255,.06),transparent 22%),
repeating-linear-gradient(0deg,rgba(0,0,0,.22) 0 1px,transparent 1px 3px)}
.term::after{content:"";position:absolute;left:0;right:0;top:-20%;height:18%;z-index:3;pointer-events:none;
background:linear-gradient(180deg,transparent,rgba(46,230,166,.07),transparent);animation:crtroll 7s linear infinite}
@keyframes crtroll{to{transform:translateY(700%)}}
@media(prefers-reduced-motion:reduce){.term::after{animation:none}}

.wrap{background:linear-gradient(160deg,#3a3a3f,#232326 45%,#141416);border:1px solid #4a4a50;
border-radius:clamp(18px,4vw,30px);padding:clamp(8px,2.2vw,20px);box-shadow:0 24px 60px rgba(0,0,0,.7),0 0 40px rgba(46,230,166,.18)}
.term{animation:crton .6s cubic-bezier(.2,.8,.2,1) .15s backwards}
@keyframes crton{0%{transform:scale(.02,.004);filter:brightness(6)}35%{transform:scale(1,.006);filter:brightness(5)}
70%{transform:scale(1,1.03);filter:brightness(2)}100%{transform:scale(1,1);filter:brightness(1)}}
.bezel{display:flex;justify-content:space-between;align-items:center;padding:.7rem .4rem .2rem;color:#a8b3c4;font-size:.85rem}
.knob{display:inline-block;width:18px;height:18px;border-radius:50%;margin-left:.7rem;vertical-align:middle;
background:conic-gradient(from 30deg,#55555c,#1c1c1f,#55555c,#1c1c1f,#55555c);box-shadow:0 1px 2px rgba(0,0,0,.8)}
.power{color:#2ee6a6;margin-left:.7rem;filter:drop-shadow(0 0 4px rgba(46,230,166,.8))}
@media(prefers-reduced-motion:reduce){.term{animation:none}}

.wrap{background:transparent;border:0;box-shadow:none;padding:0}
body{background-image:none}
.line-anim{display:block;width:100%;height:2px;margin:14px 0}
.line-anim path{stroke-dasharray:1000;stroke-dashoffset:1000;animation:drawline 2.4s ease forwards}
@keyframes drawline{to{stroke-dashoffset:0}}
@media(prefers-reduced-motion:reduce){.line-anim path{stroke-dashoffset:0;animation:none}}

.term{background:#071912;border:1px solid #1d5441;border-radius:10px;
box-shadow:0 20px 60px -20px rgba(0,0,0,.8),0 0 80px -30px rgba(46,230,166,.3),inset 0 1px 0 rgba(46,230,166,.06)}
.term::before,.term::after{display:none}

.bar-top{display:flex;align-items:center;gap:7px}
.dot{width:11px;height:11px;border-radius:50%;flex:none}
.line-anim{height:8px;margin:6px 0 10px}
.line-anim path{stroke-dasharray:600;stroke-dashoffset:600;animation:drawline 1.8s ease .3s forwards}
@media(max-width:640px){.wrap{max-width:100%}.term{padding:14px}.seg{flex-wrap:wrap}.seg button{flex:1 1 30%}}

.hero{display:flex;align-items:center;gap:18px}
@media(max-width:720px){.hero{flex-direction:column-reverse;text-align:center}
.hero svg{margin:0 auto}.banner-canvas{margin:0 auto}}

.dot{box-shadow:inset 0 1px 2px rgba(255,255,255,.45),0 0 8px currentColor}
.dot.r{background:#ff6b6b;color:#ff6b6b}.dot.y{background:#f5c451;color:#f5c451}.dot.g{background:#2ee6a6;color:#2ee6a6}

.dot{backdrop-filter:blur(2px);border:1px solid currentColor}
.dot.r{background:rgba(255,107,107,.35);box-shadow:0 0 12px rgba(255,107,107,.8),inset 0 0 6px rgba(255,107,107,.6)}
.dot.y{background:rgba(245,196,81,.35);box-shadow:0 0 12px rgba(245,196,81,.8),inset 0 0 6px rgba(245,196,81,.6)}
.dot.g{background:rgba(46,230,166,.35);box-shadow:0 0 12px rgba(46,230,166,.8),inset 0 0 6px rgba(46,230,166,.6)}
.term .line-anim{margin:10px 0}.term .line-anim path{animation-duration:2.6s}
.hero svg{position:relative}
.fp-scan{position:relative;overflow:hidden;display:inline-block}
.fp-scan::after{content:"";position:absolute;left:0;right:0;height:34%;top:-40%;
background:linear-gradient(180deg,transparent,rgba(160,255,215,.45),transparent);
animation:fpscan 3.8s ease-in-out infinite alternate;pointer-events:none}
@keyframes fpscan{to{top:110%}}
@media(prefers-reduced-motion:reduce){.fp-scan::after{animation:none}}

.term{position:relative}
.term::after{display:block;content:"";position:absolute;left:0;right:0;height:2px;top:-4px;z-index:1;pointer-events:none;
background:linear-gradient(90deg,transparent,rgba(46,230,166,.22),transparent);
animation:scan 7s ease-in-out infinite}
@keyframes scan{0%{top:-4px;opacity:0}12%{opacity:1}88%{opacity:1}100%{top:100%;opacity:0}}
.fp-scan::after{display:none}
@media(prefers-reduced-motion:reduce){.term::after{animation:none}}
.term::after{height:3px;background:linear-gradient(90deg,transparent,rgba(46,230,166,.65),rgba(159,242,207,.9),rgba(46,230,166,.65),transparent);box-shadow:0 0 14px rgba(46,230,166,.55)}.term{clip-path:none;overflow:hidden}.term::after{display:none}.term{box-shadow:0 20px 60px -20px rgba(0,0,0,.8)}.term{box-shadow:none;filter:none}.wrap{box-shadow:none}.term{border-radius:2px;clip-path:polygon(0 0,calc(100% - 22px) 0,100% 22px,100% 100%,22px 100%,0 calc(100% - 22px));
background:linear-gradient(180deg,#071912,#061a13);border:1px solid #1d5441}
.term{padding:clamp(18px,3vw,34px)}
label{letter-spacing:.14em;font-size:11px;color:#80b39c}
.seg button{transition:all .2s}
#go{transition:all .2s}#go:hover{filter:brightness(1.08)}

.term{background:#071912;border:1px solid #1d5441;border-radius:10px;clip-path:none;overflow:hidden;position:relative;
box-shadow:0 20px 60px -20px rgba(0,0,0,.8),0 0 80px -30px rgba(46,230,166,.3),inset 0 1px 0 rgba(46,230,166,.06)}
.bar-top{background:#05140e;border-bottom:1px solid #123a2c;padding:11px 14px;margin:-34px -34px 20px}
.dot{width:10px;height:10px}
.dot.r{background:linear-gradient(180deg,#ff7a73,#e04840)}
.dot.y{background:linear-gradient(180deg,#ffcb4d,#e0a019)}
.dot.g{background:linear-gradient(180deg,#46f0b3,#1cb882)}
.bar-top{margin:0 0 20px;border-radius:8px}</style></head><body><div class="wrap">
<div class="nav"><span class="brand">⌕ XRAVM13 Web</span><span>
<button class="btn" id="navNew">Nova busca</button>
<button class="btn" id="navHist">Histórico</button>
<button class="btn" id="navCfg">⚙ Configurações</button></span></div>
<div class="term">
<div class="bar-top"><i class="dot r"></i><i class="dot y"></i><i class="dot g"></i><span>web local · v1.0.0</span></div>
<div class="body">
<div class="hero">__BANNER__<div class="fp"><span class="fp-scan">__FINGERPRINT__</span></div></div>
<p class="sub"><svg class="line-anim" viewBox="0 0 600 8" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="ulGrad" x1="0" x2="1"><stop offset="0" stop-color="#2ee6a6"/><stop offset="1" stop-color="#2ee6a6" stop-opacity="0"/></linearGradient></defs><path d="M2 4 Q 300 0 598 4" fill="none" stroke="url(#ulGrad)" stroke-width="2.5" stroke-linecap="round"/></svg>OSINT POR USERNAME · SOMENTE LOCALHOST · SUPERFÍCIES PÚBLICAS</p>
<div class="field"><div class="label-row"><label>Username para buscar</label><span class="idx">01</span></div>
<div class="prompt"><input id="u" placeholder="ravenastar (separe vários por vírgula)"></div></div>
<div class="field"><div class="label-row"><label>Modo de busca</label><span class="idx">02</span></div>
<div class="seg" id="seg"><button class="btn" data-mode="Fast">Fast · 113 sites</button><button class="btn sel" data-mode="Caçada">Caçada · 1.098 sites</button><button class="btn" data-mode="M13">M13 · 29.597 sites</button></div></div>
<div class="panel" id="cfg"><b>⚙ Configurações</b>
<label class="check" style="margin-top:14px"><input type="checkbox" id="nsfw"> Incluir NSFW</label>
<div class="field" style="margin-top:14px"><div class="label-row"><label>Top (limite de sites)</label><span class="idx">03</span></div>
<div class="prompt"><input id="top" type="number" min="1" placeholder="sem limite"></div></div>
<div class="field"><div class="label-row"><label>Categoria</label><span class="idx">04</span></div>
<div class="prompt"><input id="cat" placeholder="social"></div></div></div>
<div class="panel" id="hist"><b>Histórico de relatórios</b><ul id="histList"></ul></div>
<button id="go">⌕ BUSCAR</button>
<button id="stop">■ Cancelar</button>
<div class="bar" id="bar"><i></i></div>
<div id="status"><span class="spinner" id="spin"></span><span id="msg"></span></div>
</div></div>
<div class="foot">127.0.0.1 · nada exposto na rede · Ctrl+C no terminal encerra</div></div>
<script>
const st=document.getElementById('msg'),spin=document.getElementById('spin'),bar=document.getElementById('bar');
const go=document.getElementById('go'),stop=document.getElementById('stop');
let mode='Caçada',poll=null;
function idle(){go.disabled=false;go.style.opacity=1;stop.style.display='none';spin.style.display='none';bar.style.display='none';}
stop.onclick=async()=>{await fetch('/cancel',{method:'POST',body:''});};
document.querySelectorAll('#seg .btn').forEach(b=>b.onclick=()=>{mode=b.dataset.mode;
 document.querySelectorAll('#seg .btn').forEach(x=>x.classList.toggle('sel',x===b));});
go.onclick=async()=>{
 const u=document.getElementById('u').value.trim();
 if(!u){st.textContent='Informe um username.';return;}
 go.disabled=true;go.style.opacity=.5;stop.style.display='block';spin.style.display='block';bar.style.display='block';st.textContent='Iniciando scan...';
 const r=await fetch('/scan',{method:'POST',headers:{'Content-Type':'application/json'},
  body:JSON.stringify({username:u,scan:mode,nsfw:document.getElementById('nsfw').checked,
   top:document.getElementById('top').value,category:document.getElementById('cat').value})});
 if(!r.ok){idle();st.textContent='Erro: '+(await r.text());return;}
 poll=setInterval(async()=>{
  const s=await (await fetch('/status')).json();
  if(s.state==='running'){const d=s.done||0,t=s.total||0,pct=t?Math.round(d/t*100):0;
   const rate=s.elapsed>0?(d/s.elapsed):0, eta=rate>0?Math.ceil((t-d)/rate):0;
   document.querySelector('#bar i').style.width=pct+'%';
   st.textContent='Escaneando '+u+' · '+mode+' · '+d+'/'+t+' sites ('+pct+'%) · '+s.elapsed+'s decorridos'+(eta?' · ~'+eta+'s restantes':'')+' · '+rate.toFixed(1)+' sites/s';}
  else if(s.state==='done'){clearInterval(poll);location.href='/report';}
  else if(s.state==='error'){clearInterval(poll);idle();st.textContent='Erro no scan: '+s.error;}
  else if(s.state==='cancelled'){clearInterval(poll);idle();st.textContent='Scan cancelado.';}
 },1000);
};
document.getElementById('u').addEventListener('keydown',e=>{if(e.key==='Enter'&&!go.disabled)go.click();});
document.getElementById('navNew').onclick=()=>{document.getElementById('u').value='';document.getElementById('u').focus();};
document.getElementById('navCfg').onclick=()=>{const c=document.getElementById('cfg');c.style.display=c.style.display==='block'?'none':'block';};
document.getElementById('navHist').onclick=async()=>{const h=document.getElementById('hist');h.style.display=h.style.display==='block'?'none':'block';
 const items=await (await fetch('/history')).json();
 document.getElementById('histList').innerHTML=items.length?items.map(i=>'<li><a href="/report?dir='+encodeURIComponent(i)+'">'+i+'</a></li>').join(''):'<li>Nenhum relatório ainda.</li>';};
</script></body></html>

'@
    $page = $page.Replace('__BANNER__', (Get-BannerCanvas)).Replace('__FINGERPRINT__', (Get-FingerprintSvg))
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
