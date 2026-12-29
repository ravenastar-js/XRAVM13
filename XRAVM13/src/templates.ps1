<#
.SYNOPSIS
  ▤ templates.ps1 — Modelos do relatório HTML e da GUI, embutidos no código.
  Sem pasta de templates: o report.html gerado é o único HTML do pacote.
#>

<#
.SYNOPSIS
  ▤ Get-ReportTemplate — Modelo do report.html com marcadores __ALGO__.
#>
function Get-ReportTemplate {
    return @'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="color-scheme" content="dark">
<meta name="theme-color" content="#04100c">
<meta name="referrer" content="no-referrer">
<title>⌕ XRAVM13 · __TITLE__</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%2304100c'/%3E%3Cpath d='M16 6a10 10 0 0 0-10 10M16 10a6 6 0 0 0-6 6c0 3 1 5 2 7M16 14a2 2 0 0 0-2 2c0 3 1 6 3 9M20 16c0 3-1 6-2 8M24 16c0 3-.5 6-2 9' fill='none' stroke='%232ee6a6' stroke-width='2' stroke-linecap='round'/%3E%3C/svg%3E">
<style>
:root{
  --bg:#04100c;--bg2:#061a13;--panel:#071912;--panel2:#0a2218;
  --line:#123a2c;--line2:#1d5441;--text:#e0f7ed;--mut:#80b39c;--soft:#9ff2cf;
  --acc:#2ee6a6;--acc2:#12b57e;--ink:#03140d;--cyan:#5fd0ff;--lilac:#b79cff;
  --magenta:#ff7ab8;--amber:#f5c451;--red:#ff6b6b;--r:10px;
  --mono:ui-monospace,"JetBrains Mono","Cascadia Mono",Consolas,Menlo,monospace;
}
*,*::before,*::after{box-sizing:border-box}
html{scroll-behavior:smooth;-webkit-text-size-adjust:100%}
body{margin:0;min-height:100vh;background:var(--bg);color:var(--text);
  font:13.5px/1.6 var(--mono);overflow-x:hidden;
  background-image:
    radial-gradient(900px 500px at 15% -10%,rgba(46,230,166,.12),transparent 60%),
    radial-gradient(700px 400px at 100% 100%,rgba(18,181,126,.08),transparent 60%),
    linear-gradient(rgba(46,230,166,.03) 1px,transparent 1px),
    linear-gradient(90deg,rgba(46,230,166,.03) 1px,transparent 1px);
  background-size:auto,auto,32px 32px,32px 32px;background-attachment:fixed}
body::after{content:"";position:fixed;inset:0;pointer-events:none;z-index:90;
  background:repeating-linear-gradient(0deg,rgba(0,0,0,.18) 0,rgba(0,0,0,.18) 1px,transparent 1px,transparent 3px);opacity:.35}
::selection{background:var(--acc);color:var(--ink)}
::-webkit-scrollbar{width:8px;height:8px}
::-webkit-scrollbar-track{background:var(--bg2)}
::-webkit-scrollbar-thumb{background:var(--line2);border-radius:4px}
a{color:var(--acc)}button,input{font:inherit;color:inherit}button{cursor:pointer}
.wrap{width:100%;max-width:1240px;margin:0 auto;
  padding-inline:max(16px,env(safe-area-inset-left),env(safe-area-inset-right))}
.topbar{position:sticky;top:0;z-index:30;background:rgba(4,16,12,.88);
  backdrop-filter:blur(14px);-webkit-backdrop-filter:blur(14px);
  border-bottom:1px solid var(--line2);padding-top:env(safe-area-inset-top)}
.topbar-inner{display:flex;align-items:center;gap:12px;height:56px}
.brand{display:flex;align-items:center;gap:12px;flex:1;min-width:0}
.brand-mark{width:30px;height:30px;border-radius:6px;display:grid;place-items:center;
  background:#06241a;border:1px solid var(--acc2);color:var(--acc);flex:none;
  box-shadow:0 0 16px rgba(46,230,166,.25)}
.brand-title{margin:0;font-size:15px;font-weight:700;color:var(--soft);
  letter-spacing:.02em;text-shadow:0 0 12px rgba(46,230,166,.35);white-space:nowrap;
  overflow:hidden;text-overflow:ellipsis}
.cr{display:inline-block;width:8px;height:14px;margin-left:6px;background:var(--acc);
  box-shadow:0 0 10px rgba(46,230,166,.6);vertical-align:-2px;
  animation:blink 1.1s steps(1) infinite}
@keyframes blink{50%{opacity:0}}
.top-meta{color:var(--mut);font-size:12px;white-space:nowrap}
@media(max-width:640px){.top-meta{display:none}}
.hero{padding:32px 0 24px}
.terminal{position:relative;background:linear-gradient(180deg,var(--panel2),var(--panel));
  border:1px solid var(--line2);border-radius:14px;overflow:hidden;
  box-shadow:0 24px 60px rgba(0,0,0,.45),0 0 40px rgba(46,230,166,.06)}
.terminal-bar{display:flex;align-items:center;gap:8px;padding:10px 14px;
  border-bottom:1px solid var(--line);background:rgba(4,16,12,.6)}
.dot{width:11px;height:11px;border-radius:50%;transition:transform .2s}
.dot.red{background:linear-gradient(180deg,#ff7a73,#e04840)}
.dot.yellow{background:linear-gradient(180deg,#ffcb4d,#e0a019)}
.dot.green{background:linear-gradient(180deg,#46f0b3,#1cb882)}
.terminal:hover .dot{transform:scale(1.15)}
.terminal-title{flex:1;text-align:center;font-size:11.5px;color:var(--mut);margin-left:-60px}
.terminal-body{padding:24px;display:flex;flex-direction:column;gap:12px;position:relative;z-index:1}
.terminal-body::after{content:"";position:absolute;left:0;right:0;height:2px;top:-4px;
  background:linear-gradient(90deg,transparent,rgba(46,230,166,.22),transparent);
  animation:scan 7s ease-in-out infinite;pointer-events:none}
@keyframes scan{0%{top:-4px;opacity:0}10%{opacity:1}90%{opacity:1}100%{top:100%;opacity:0}}
.trace{filter:drop-shadow(0 0 14px rgba(46,230,166,.35))}
.trace .ridge{opacity:0;transform-origin:center;animation:ridgeIn 1.4s ease forwards}
@keyframes ridgeIn{from{opacity:0}to{opacity:.85}}
@keyframes draw{to{stroke-dashoffset:0}}

.banner-canvas{display:block;width:100%;max-width:620px;height:auto}
.banner{margin:0 0 6px;font-family:ui-monospace,"Roboto Mono","Noto Sans Mono","DejaVu Sans Mono",Consolas,Menlo,monospace;font-size:clamp(5px,1.55vw,13px);line-height:1.15;letter-spacing:0;white-space:pre;
  background:linear-gradient(180deg,#5ff2bb,var(--acc) 55%,var(--acc2));
  -webkit-background-clip:text;background-clip:text;color:transparent;
  filter:drop-shadow(0 0 12px rgba(46,230,166,.35));overflow:hidden;white-space:pre}
.t-line{margin:0;display:flex;flex-wrap:wrap;gap:6px;font-size:12.5px}
.t-prompt{color:var(--acc);font-weight:700;text-shadow:0 0 8px rgba(46,230,166,.5)}
.t-out{color:var(--mut)}
.hero-title{margin:8px 0 0;font-size:clamp(1.75rem,1.2rem + 2.6vw,2.75rem);line-height:1.05;
  letter-spacing:-.02em;text-shadow:0 0 30px rgba(46,230,166,.28);word-break:break-word}
.hero-title .accent{color:var(--acc);text-shadow:0 0 24px rgba(46,230,166,.7),0 0 48px rgba(46,230,166,.35)}
.underline{display:block;width:100%;max-width:440px;height:8px;margin-top:8px;overflow:visible}
.underline path{stroke-dasharray:600;stroke-dashoffset:600;animation:draw 1.6s .4s ease forwards}
.hero-desc{margin:12px 0 0;font-size:14px;line-height:1.65;color:var(--mut);max-width:60ch}
.chips{display:flex;flex-wrap:wrap;gap:8px;margin-top:8px}
.chip{border:1px solid var(--line2);background:rgba(46,230,166,.06);color:var(--soft);
  border-radius:999px;padding:4px 12px;font-size:12px}
.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,150px),1fr));
  gap:12px;margin:24px 0}
.stat{position:relative;background:var(--panel);border:1px solid var(--line);
  border-radius:var(--r);padding:16px;overflow:hidden;transition:transform .2s,border-color .2s}
.stat::before{content:"";position:absolute;inset:0 0 auto;height:2px;
  background:linear-gradient(90deg,transparent,var(--acc),transparent);opacity:0;transition:opacity .2s}
.stat:hover{transform:translateY(-3px);border-color:var(--line2)}
.stat:hover::before{opacity:1}
.stat b{display:block;font-size:28px;line-height:1.1;color:var(--acc);
  text-shadow:0 0 14px rgba(46,230,166,.45)}
.stat span{color:var(--mut);font-size:11px;letter-spacing:1.5px;text-transform:uppercase}
.stat.possible b{color:var(--amber);text-shadow:0 0 14px rgba(245,196,81,.4)}
.stat.blocked b{color:var(--magenta);text-shadow:0 0 14px rgba(255,122,184,.4)}
.warn{border:1px solid rgba(245,196,81,.35);background:rgba(245,196,81,.06);
  border-radius:var(--r);padding:14px 16px;color:#fde9b8;margin:0 0 24px}
.toolbar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:0 0 16px}
.filter{background:var(--panel);color:var(--soft);border:1px solid var(--line2);
  border-radius:999px;padding:7px 16px;transition:all .2s}
.filter:hover{border-color:var(--acc2);color:var(--acc)}
.board-bar{display:flex;gap:8px;margin-top:12px;padding-top:12px;border-top:1px solid var(--line)}
.board-btn{flex:1;padding:8px;background:transparent;color:var(--soft);border:1px solid var(--line2);border-radius:8px;cursor:pointer;font:inherit;font-size:12px}
.board-btn:hover{border-color:var(--acc2);color:var(--acc)}
.board-btn.danger:hover{border-color:#ff6e6e;color:#ff6e6e}
.card.pinned{outline:2px solid var(--acc2);outline-offset:-2px}
.card{content-visibility:auto;contain-intrinsic-size:auto 220px}
:focus-visible{outline:2px solid var(--acc);outline-offset:2px}
.filter,.board-btn{min-height:40px;cursor:pointer}
html{scrollbar-color:var(--acc2) transparent;color-scheme:dark}
h1,h2{text-wrap:balance}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
.filter.on{background:var(--acc);color:var(--ink);font-weight:700;border-color:var(--acc);
  box-shadow:0 0 18px rgba(46,230,166,.35)}
.search{flex:1;min-width:min(100%,240px);background:#020a07;color:var(--text);
  border:1px solid var(--line2);border-radius:999px;padding:8px 16px;outline:none}
.search:focus{border-color:var(--acc);box-shadow:0 0 0 3px rgba(46,230,166,.15)}
.shown{color:var(--mut);font-size:12px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,320px),1fr));gap:14px;align-items:start}
.card{break-inside:avoid;margin:0 0 16px;width:100%;padding:18px}
.cardstats{display:flex;gap:18px;margin:10px 0 4px;font-size:13px}
.cardstats b{color:var(--soft)}
.cardstats span{color:var(--mut)}
.platform{color:var(--acc);font-size:15px;font-weight:800;display:inline-flex;align-items:center;gap:6px;text-decoration:none;transition:.15s}
.ext{width:16px;height:16px;flex:none;transition:.15s}
.platform:hover .ext{transform:translate(1px,-1px)}
.platform:hover{color:#7dffd4;text-decoration:underline;text-underline-offset:3px}
.platform{font-weight:700;letter-spacing:.12em;text-transform:uppercase}
.display{color:var(--soft);font-size:16px;font-weight:700;margin-top:2px;word-break:break-word}
.handle{color:var(--mut);font-size:13px}
.urlbox{display:flex;align-items:center;gap:8px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:8px;padding:8px 10px;min-width:0;flex:1 1 auto}
.urlscroll{overflow-x:auto;white-space:nowrap;scrollbar-width:thin;min-width:0;flex:1;padding-bottom:8px;margin-bottom:-4px;line-height:1.5}
.urlbox .copy-btn{flex:none}
.urlbox a{font-family:ui-monospace,Consolas,monospace;font-size:12px;white-space:nowrap;color:#7dffd4 !important;text-decoration:none}
.urlbox a:hover{color:#ffffff !important;text-decoration:underline}
.field.urlfield{grid-template-columns:1fr}
.urlrow{display:flex;align-items:stretch;gap:8px;min-width:0;width:100%}
.urlrow .urlbox{flex:1;min-width:0}
.urlrow .copy-btn{flex:none;align-self:center}
.field{display:grid;grid-template-columns:92px 1fr;gap:10px;padding:7px 0;border-top:1px solid var(--line);font-size:12.5px}
.field .k{color:var(--mut);text-transform:uppercase;letter-spacing:.08em;font-size:10px;padding-top:2px}
.field .v{min-width:0;word-break:break-word;color:#dff7ea}
.card{position:relative;display:flex;gap:14px;background:var(--panel);
  border:1px solid var(--line);border-radius:14px;padding:16px;overflow:hidden;
  transition:transform .2s,border-color .2s,box-shadow .2s;
  animation:rise .5s ease both}
@keyframes rise{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}
.card::before{content:"";position:absolute;inset:0 0 auto;height:2px;opacity:0;transition:opacity .2s;
  background:linear-gradient(90deg,transparent,var(--acc),transparent)}
.card:hover{transform:translateY(-3px);border-color:var(--line2);
  box-shadow:0 14px 34px rgba(0,0,0,.4)}
.card:hover::before{opacity:1}
.card.possible::before{background:linear-gradient(90deg,transparent,var(--amber),transparent)}
.card.blocked::before{background:linear-gradient(90deg,transparent,var(--magenta),transparent)}
.card.inconclusive{opacity:.78}
.avatar{width:48px;height:48px;border-radius:50%;object-fit:cover;flex:none;
  border:2px solid var(--line2)}
.sitehead{display:flex;align-items:center;gap:10px;min-width:0}
.hk-logo{flex:0 0 44px;width:44px;height:44px;display:grid;place-items:center;
  background:#fff;border-radius:8px;overflow:hidden;font-size:20px;color:#0a2e1f}
.card .hk-logo img{width:100%;height:100%;object-fit:contain;padding:2px;
  background:#fff;border:0;filter:none}
.body{min-width:0;flex:1;display:flex;flex-direction:column}
.body .extra{margin-top:auto}
.signals{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0}
.signals span{border:1px solid var(--line2);border-radius:999px;padding:2px 9px;font-size:11px;color:var(--mut);background:rgba(46,230,166,.04)}
.card p{display:-webkit-box;-webkit-line-clamp:6;-webkit-box-orient:vertical;overflow:hidden}
@media print{.card p{display:block;overflow:visible}
body.print-board .card:not(.pinned),body.print-board .toolbar,body.print-board .board-bar{display:none!important}}
.top{display:flex;justify-content:space-between;gap:8px;align-items:flex-start}
.top strong{color:var(--soft);word-break:break-word}
.badge{flex:none;color:var(--ink);background:var(--acc);border-radius:999px;
  padding:2px 10px;font-size:11px;font-weight:700}
.possible .badge{background:var(--amber)}.blocked .badge{background:var(--magenta)}
.inconclusive .badge{background:#8aa79a}
.notfound .badge,.possiblenotfound .badge{background:#5b6b63;color:#dff7ea}
.error .badge,.invalid .badge{background:#ff6b6b}
.meta,.signals{color:var(--mut);font-size:12px;margin:5px 0;word-break:break-word}
.extra{margin-top:10px;padding:10px 12px;border:1px solid rgba(46,230,166,.18);border-radius:12px;background:rgba(46,230,166,.05);display:grid;gap:6px}
.extra .row{display:flex;justify-content:space-between;gap:14px;font-size:12px}
.extra .k{color:var(--mut);letter-spacing:.08em;text-transform:uppercase;font-size:10px;padding-top:2px;white-space:nowrap}
.extra .v{color:#dff7ea;text-align:right;word-break:break-word}
.extra .hash{font-family:ui-monospace,Consolas,monospace;font-size:11px;word-break:break-all;line-height:1.5}

.conf{height:5px;border-radius:99px;background:var(--line);overflow:hidden;margin:8px 0}
.conf i{display:block;height:100%;width:0;border-radius:99px;
  background:linear-gradient(90deg,var(--acc2),var(--acc));
  box-shadow:0 0 10px rgba(46,230,166,.6);animation:fill 1.1s .2s ease forwards}
.possible .conf i{background:linear-gradient(90deg,#b45309,var(--amber))}
.blocked .conf i{background:linear-gradient(90deg,#be185d,var(--magenta))}
@keyframes fill{to{width:var(--w)}}
.card a{word-break:break-all;text-decoration:none}
.card a:hover{text-decoration:underline}
.title{margin-top:8px;color:var(--soft)}
.card p{color:#c4e6d5;font-size:13px;margin:6px 0}
.linked{color:var(--amber);font-size:12px;word-break:break-word}
h2{color:var(--soft);letter-spacing:2px;font-size:15px;margin:36px 0 14px;
  border-bottom:1px dashed var(--line2);padding-bottom:8px}
h2::before{content:"> ";color:var(--acc)}
.dorks{list-style:none;padding:0;margin:0;display:grid;
  grid-template-columns:repeat(auto-fill,minmax(min(100%,320px),1fr));gap:10px}
.dorks a{display:block;background:var(--panel);border:1px solid var(--line);
  border-radius:var(--r);padding:12px 14px;text-decoration:none;word-break:break-word;
  transition:all .2s}
.dorks a:hover{border-color:var(--acc2);transform:translateY(-2px)}
footer{color:var(--mut);margin:36px 0 28px;font-size:12px;border-top:1px solid var(--line);
  padding-top:16px}

.ico{width:14px;height:14px;flex:none;vertical-align:-2px;fill:none;stroke:currentColor;
  stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.toolbar{position:sticky;top:56px;z-index:20;background:rgba(4,16,12,.9);
  backdrop-filter:blur(12px);padding:12px;border:1px solid var(--line);
  border-radius:14px}
.sort{background:var(--panel);color:var(--soft);border:1px solid var(--line2);
  border-radius:999px;padding:7px 12px}
.copy-btn{background:none;border:1px solid var(--line2);color:var(--mut);
  border-radius:999px;padding:2px 10px;font-size:11px;margin-left:8px;transition:all .2s}
.copy-btn:hover{color:var(--acc);border-color:var(--acc2)}
.empty{display:none;text-align:center;color:var(--mut);padding:48px 16px;
  border:1px dashed var(--line2);border-radius:14px}
.empty .ico{width:34px;height:34px;color:var(--line2)}
.to-top{position:fixed;right:18px;bottom:18px;z-index:40;width:44px;height:44px;
  border-radius:50%;background:var(--panel2);color:var(--acc);
  border:1px solid var(--line2);display:none;place-items:center;
  box-shadow:0 10px 26px rgba(0,0,0,.45)}
.to-top:hover{border-color:var(--acc)}
.print-btn{margin-left:auto}
.live{display:inline-flex;align-items:center;gap:7px;border:1px solid var(--line2);
  background:rgba(46,230,166,.08);color:var(--soft);border-radius:999px;
  padding:3px 12px;font-size:11px;white-space:nowrap}
.live i{width:8px;height:8px;border-radius:50%;background:var(--acc);
  box-shadow:0 0 0 0 rgba(46,230,166,.6);animation:pulse 2.2s ease-out infinite}
@keyframes pulse{70%{box-shadow:0 0 0 9px rgba(46,230,166,0)}100%{box-shadow:0 0 0 0 rgba(46,230,166,0)}}
.hero-grid{display:grid;grid-template-columns:minmax(0,1fr) 230px;gap:24px;align-items:center}
.hero-side{display:flex;flex-direction:column;align-items:center;gap:14px;
  border:1px solid var(--line);border-radius:14px;padding:18px 14px;
  background:rgba(4,16,12,.45)}
.hero-side .trace{position:static;transform:none;height:170px;opacity:1}
.ring-wrap{position:relative;width:104px;height:104px}
.ring{transform:rotate(-90deg)}
.ring .track{stroke:var(--line)}
.ring .value{stroke:var(--acc);stroke-linecap:round;
  stroke-dasharray:289;stroke-dashoffset:289;
  filter:drop-shadow(0 0 6px rgba(46,230,166,.6));
  animation:ringFill 1.6s .3s ease forwards}
@keyframes ringFill{to{stroke-dashoffset:var(--off)}}
.ring-num{position:absolute;inset:0;display:grid;place-content:center;text-align:center}
.ring-num b{font-size:22px;color:var(--acc);line-height:1}
.ring-num span{font-size:10px;color:var(--mut);letter-spacing:1px;text-transform:uppercase}
.side-label{color:var(--mut);font-size:11px;letter-spacing:1.5px;text-transform:uppercase;text-align:center}
.chip{display:inline-flex;align-items:center;gap:7px}
.chip .ico{color:var(--acc)}
.chip.amber{border-color:rgba(245,196,81,.4);background:rgba(245,196,81,.07);color:#fde9b8}
.chip.amber .ico{color:var(--amber)}
.meta-tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,200px),1fr));
  gap:10px;margin-top:18px}
.tile{display:flex;gap:11px;align-items:flex-start;background:rgba(4,16,12,.45);
  border:1px solid var(--line);border-radius:var(--r);padding:12px 14px;min-width:0}
.tile .ico{width:17px;height:17px;color:var(--acc);margin-top:2px}
.tile small{display:block;color:var(--mut);font-size:10px;letter-spacing:1.5px;text-transform:uppercase}
.tile strong{color:var(--soft);font-size:12.5px;word-break:break-word}
@media(max-width:899px){
  .hero-grid{grid-template-columns:minmax(0,1fr)}
  .hero-main,.hero-side{min-width:0;max-width:100%}
  .hero-side{flex-direction:row;justify-content:center;flex-wrap:wrap}
  .hero-side .trace{height:120px}
}
@media(max-width:640px){
  .wrap{padding-inline:12px}
  .hero{padding:18px 0 14px}
  .terminal-body{padding:16px 14px;gap:10px}
  .terminal-title{margin-left:0;text-align:right;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .terminal-body{container-type:inline-size}
  .banner{display:block;width:100%;max-width:100%;overflow:hidden;letter-spacing:0;font-size:min(13px,calc((100vw - 52px)/44));font-size:min(13px,2.25cqw)}
  .hero-title{font-size:clamp(1.45rem,7vw,2rem);overflow-wrap:anywhere}
  .hero-desc{font-size:13px;line-height:1.55}
  .chips{gap:6px}.chip{font-size:11px;padding:3px 10px}
  .hero-side{display:grid;grid-template-columns:auto auto;justify-content:center;align-items:center;gap:8px 16px;padding:12px}
  .hero-side .trace{height:92px}
  .ring-wrap{width:88px;height:88px}.ring{width:88px;height:88px}
  .side-label{grid-column:1/-1}
  .stats{grid-template-columns:repeat(2,minmax(0,1fr));gap:8px;margin:16px 0}
  .stat{padding:12px}.stat b{font-size:22px}
  .meta-tiles{grid-template-columns:1fr;gap:8px;margin-top:12px}
  .toolbar{padding:10px;gap:6px}
  .filter{padding:6px 12px;font-size:12px}
  .search{flex:1 1 100%;order:10;padding:8px 14px}
  .sort{padding:6px 10px;font-size:12px}
  .card{padding:14px}.avatar{width:44px;height:44px}
  .cardstats{flex-wrap:wrap;gap:8px 14px}
  .top{flex-wrap:wrap}
}
@media(max-width:560px){.live{display:none}}
@media(prefers-reduced-motion:reduce){
  *,*::before,*::after{animation-duration:.01ms!important;animation-iteration-count:1!important;
    transition-duration:.01ms!important}
}
@media print{
  @page{size:A4;margin:14mm 12mm}
  *{-webkit-print-color-adjust:exact;print-color-adjust:exact}
  html,body{background:#04100c !important}
  body::after,.topbar,.toolbar,#toTop,.copy-btn,.empty{display:none !important}
  .wrap{max-width:none;padding:0}
  .card{display:flex !important;box-shadow:none;break-inside:avoid;page-break-inside:avoid}
  .stat,.terminal,.tile,.hero{box-shadow:none;break-inside:avoid;page-break-inside:avoid}
  h2{break-after:avoid;page-break-after:avoid}
  .card a,.card p,.card .title{white-space:normal !important;overflow:visible !important;text-overflow:clip !important;word-break:break-all}
  .grid{grid-template-columns:1fr 1fr}
}

/* modern-web-guidance + ui-ux-pro-max: camada cirúrgica */
.card{position:relative}
.card::after{content:"";position:absolute;top:-1px;right:-1px;width:16px;height:16px;
border-top:2px solid var(--acc2);border-right:2px solid var(--acc2);border-top-right-radius:14px;pointer-events:none}
.badge{letter-spacing:.06em;text-transform:uppercase}
.toolbar{position:sticky;top:10px;z-index:20;backdrop-filter:blur(14px);-webkit-backdrop-filter:blur(14px);
background:color-mix(in srgb,var(--panel) 82%,transparent);border:1px solid var(--line);border-radius:14px;padding:10px}
.grid{container-type:inline-size}
@container (max-width:520px){.card{flex-direction:column}.cardstats{flex-wrap:wrap;gap:10px}}
.card{transition:transform .18s ease,border-color .18s ease,box-shadow .18s ease}
.card:hover{transform:translateY(-3px);border-color:var(--acc2);box-shadow:0 14px 34px rgba(0,0,0,.38),0 0 0 1px var(--line)}
.filter{transition:background .15s,color .15s,border-color .15s,transform .15s}
.filter:active{transform:scale(.97)}
.search,.sort{min-height:40px}
.search:focus-visible,.sort:focus-visible{outline:2px solid var(--acc);outline-offset:1px}
::selection{background:var(--acc);color:var(--ink)}
.stats>*{text-wrap:balance}
@media (max-width:640px){.toolbar{top:6px}.filter{flex:1 1 auto;text-align:center}}

/* dossiê HUD (inspiração do anexo): preto profundo, verde vivo, dourado de selo */
:root{--gold:#eec17c}
body{background-image:linear-gradient(rgba(87,242,135,.045) 1px,transparent 1px),
linear-gradient(90deg,rgba(87,242,135,.045) 1px,transparent 1px);background-size:44px 44px}
.card,.toolbar{border-radius:4px}
.card{background:linear-gradient(180deg,rgba(255,255,255,.025),transparent 42%),#070d0a}
.card .badge{color:var(--gold);border:1px solid color-mix(in srgb,var(--gold) 45%,transparent);
background:color-mix(in srgb,var(--gold) 8%,transparent);border-radius:2px;padding:2px 8px;font-size:11px}
.cardstats span,.handle,.shown{text-transform:uppercase;letter-spacing:.08em;font-size:11px}
.platform{letter-spacing:.02em}
.filter{border-radius:3px;text-transform:uppercase;letter-spacing:.06em;font-size:12px}
.filter.on{box-shadow:0 0 18px color-mix(in srgb,var(--acc) 45%,transparent)}
.warn{border-left:3px solid var(--gold)}

/* design único: links (vidro, verde #2ee6a6, ciano/lilás) + networking (dossiê, dourado, HUD) */
.card{backdrop-filter:blur(10px);-webkit-backdrop-filter:blur(10px);
background:linear-gradient(160deg,rgba(46,230,166,.07),transparent 45%),linear-gradient(20deg,rgba(95,208,255,.05),transparent 40%),#070d0ae8}
.card.found{border-color:color-mix(in srgb,var(--acc) 55%,var(--line))}
.card.possible{border-color:color-mix(in srgb,var(--lilac) 45%,var(--line))}
.card.blocked{border-color:color-mix(in srgb,var(--gold) 40%,var(--line))}
.toolbar{background:linear-gradient(90deg,rgba(46,230,166,.08),rgba(95,208,255,.05),transparent),color-mix(in srgb,var(--panel) 85%,transparent)}
.stats>*{background:linear-gradient(180deg,rgba(46,230,166,.06),transparent),#070d0a;border:1px solid var(--line);border-radius:4px}

.filter[data-filter="found"]:hover,.filter[data-filter="achados"]:hover{border-color:var(--acc);color:var(--acc);box-shadow:0 0 14px color-mix(in srgb,var(--acc) 40%,transparent)}
.filter[data-filter="possible"]:hover{border-color:var(--lilac);color:var(--lilac);box-shadow:0 0 14px color-mix(in srgb,var(--lilac) 40%,transparent)}
.filter[data-filter="blocked"]:hover{border-color:var(--gold);color:var(--gold);box-shadow:0 0 14px color-mix(in srgb,var(--gold) 40%,transparent)}
.filter[data-filter="avatar"]:hover{border-color:var(--cyan);color:var(--cyan);box-shadow:0 0 14px color-mix(in srgb,var(--cyan) 40%,transparent)}
.filter[data-filter="quadro"]:hover{border-color:#ff7ab8;color:#ff7ab8;box-shadow:0 0 14px rgba(255,122,184,.4)}

.filter:hover{box-shadow:none}
.filter[data-filter="found"].on,.filter[data-filter="achados"].on{background:var(--acc);border-color:var(--acc);color:var(--ink)}
.filter[data-filter="possible"].on{background:var(--lilac);border-color:var(--lilac);color:#160b2e}
.filter[data-filter="blocked"].on{background:var(--gold);border-color:var(--gold);color:#2a1d05}
.filter[data-filter="avatar"].on{background:var(--cyan);border-color:var(--cyan);color:#04222e}
.filter[data-filter="quadro"].on{background:#ff7ab8;border-color:#ff7ab8;color:#2e0a1c}
.card{box-shadow:inset 0 1px 0 rgba(255,255,255,.05),0 10px 26px rgba(0,0,0,.35)}
.card .top{border-bottom:1px dashed color-mix(in srgb,var(--line2) 70%,transparent);padding-bottom:10px;margin-bottom:2px}
.card .display{font-size:17px;font-weight:700;letter-spacing:.01em}
.card .handle{color:var(--mut)}
.conf{height:5px;border-radius:3px;background:rgba(255,255,255,.06);overflow:hidden}
.conf i{display:block;height:100%;background:linear-gradient(90deg,var(--acc2),var(--acc))}

/* networking ao vivo: dossiê HUD */
body{background-image:radial-gradient(rgba(74,222,128,.07) 1px,transparent 1.4px);background-size:28px 28px}
.card{--status:var(--acc);border-radius:3px;background:#0c100e}
.card.found{--status:#22c55e}.card.possible{--status:#a78bfa}.card.blocked{--status:#eec17c}
.card.notfound,.card.possiblenotfound{--status:#6b7280}.card.error,.card.invalid{--status:#f87171}.card.inconclusive{--status:#5fd0ff}
.card{border:1px solid rgba(255,255,255,.08);border-top:2px solid var(--status)}
.card:hover{border-color:var(--status);transform:translateY(-4px);
box-shadow:0 0 28px color-mix(in srgb,var(--status) 35%,transparent),inset 0 0 40px color-mix(in srgb,var(--status) 8%,transparent)}
.card::before,.card::after{content:"";position:absolute;width:18px;height:18px;pointer-events:none;opacity:1;background:none}
.card::before{top:-1px;left:-1px;border-top:2px solid var(--status);border-left:2px solid var(--status)}
.card::after{bottom:-1px;right:-1px;border-bottom:2px solid var(--status);border-right:2px solid var(--status);border-radius:0}
.card .badge{background:var(--status);color:#04120a;border:0;font-weight:800}
.card img{filter:grayscale(1) contrast(1.05);border:1px solid color-mix(in srgb,var(--status) 55%,transparent)}
.filter{border-radius:999px}
.search{border-radius:999px}
.board-btn{border-radius:2px;text-transform:uppercase;letter-spacing:.06em;font-size:11px}
.board-btn:hover{background:var(--status);color:#04120a;border-color:var(--status)}

.filter{background:rgba(255,255,255,.03);border:1px solid rgba(255,255,255,.14);color:#d1d5db;
padding:8px 18px;border-radius:999px;font-size:12px;letter-spacing:.08em}
.filter:hover{border-color:rgba(74,222,128,.6);color:#fff;background:rgba(74,222,128,.08)}
.filter.on{background:#22c55e;border-color:#22c55e;color:#04120a;font-weight:800;
box-shadow:0 0 18px rgba(34,197,94,.45)}
.filter[data-filter="possible"].on{background:#a78bfa;border-color:#a78bfa;box-shadow:0 0 18px rgba(167,139,250,.45)}
.filter[data-filter="blocked"].on{background:#eec17c;border-color:#eec17c;box-shadow:0 0 18px rgba(238,193,124,.45)}
.filter[data-filter="avatar"].on{background:#5fd0ff;border-color:#5fd0ff;box-shadow:0 0 18px rgba(95,208,255,.45)}
.filter[data-filter="quadro"].on{background:#ff7ab8;border-color:#ff7ab8;box-shadow:0 0 18px rgba(255,122,184,.45)}

/* análise integral do zip: cat-btn + dossier fiéis aos tokens dela */
.filter{position:relative;overflow:hidden;border-radius:2px;padding:.55rem 1rem;
font-weight:500;font-size:.78rem;letter-spacing:.08em;text-transform:uppercase;
color:#a8b3c4;background:rgba(8,12,9,.85);border:1px solid rgba(71,85,105,.7);
transition:color .2s,border-color .2s,background-color .2s}
.filter::before{content:"";position:absolute;inset:0;
background:linear-gradient(90deg,rgba(69,190,108,.2),transparent);
transform:translateX(-101%);transition:transform .35s cubic-bezier(.16,1,.3,1)}
.filter:hover::before,.filter.on::before{transform:translateX(0)}
.filter:hover{color:#57f287;border-color:rgba(69,190,108,.6);box-shadow:none;background:rgba(8,12,9,.85)}
.filter.on{background:rgba(69,190,108,.2);border-color:rgba(69,190,108,.55);color:#57f287;box-shadow:none}
.filter[data-filter="possible"].on{background:rgba(167,139,250,.18);border-color:rgba(167,139,250,.55);color:#c4b5fd}
.filter[data-filter="blocked"].on{background:rgba(238,193,124,.16);border-color:rgba(238,193,124,.55);color:#eec17c}
.filter[data-filter="avatar"].on{background:rgba(95,208,255,.15);border-color:rgba(95,208,255,.55);color:#5fd0ff}
.filter[data-filter="quadro"].on{background:rgba(255,122,184,.15);border-color:rgba(255,122,184,.55);color:#ff7ab8}
.card{border-radius:2px;border:1px solid color-mix(in srgb,var(--status) 28%,transparent)}
.card::before{top:-1px;left:-1px;width:14px;height:14px}
.card::after{bottom:-1px;right:-1px;width:14px;height:14px}
.card .top{border-bottom:1px dashed rgba(148,163,184,.2)}
.card img{padding:4px;background:#000}
.search:focus{box-shadow:0 0 0 3px rgba(69,190,108,.3);outline:none}

.card img{filter:none}
.filter{display:inline-flex;align-items:center;gap:.5rem}
.filter .idx{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:.58rem;color:#45be6c;opacity:.75}
.filter .cnt{padding:.05rem .35rem;font-family:ui-monospace,Menlo,Consolas,monospace;font-size:.6rem;
border:1px solid currentColor;border-radius:2px;opacity:.75}
.filter svg{width:14px;height:14px;flex:none}

.filter{transition:color .2s,border-color .2s,background-color .2s,transform .2s,box-shadow .2s}
.filter:hover{transform:translateY(-2px);color:#57f287;border-color:rgba(69,190,108,.75);
box-shadow:0 6px 18px rgba(0,0,0,.45),0 0 16px rgba(69,190,108,.28)}
.filter:active{transform:translateY(0)}

.filter:hover{background:#57f287;color:#04120a;border-color:#57f287}
.filter:hover .idx{color:#04120a}
.filter.on{box-shadow:0 0 0 1px #57f287,0 0 18px rgba(87,242,135,.28)}
.toolbar{position:relative}
.cat-selector{position:absolute;z-index:2;opacity:0;pointer-events:none;
box-shadow:0 0 18px rgba(87,242,135,.18);
transition:left .35s cubic-bezier(.16,1,.3,1),top .35s cubic-bezier(.16,1,.3,1),width .35s,height .35s,opacity .2s}
.cat-selector i{position:absolute;width:8px;height:8px;border:2px solid #57f287}
.cat-selector i:nth-child(1){top:-4px;left:-4px;border-right:0;border-bottom:0}
.cat-selector i:nth-child(2){top:-4px;right:-4px;border-left:0;border-bottom:0}
.cat-selector i:nth-child(3){bottom:-4px;left:-4px;border-right:0;border-top:0}
.cat-selector i:nth-child(4){bottom:-4px;right:-4px;border-left:0;border-top:0}

.filter{--c:#57f287}
.filter[data-filter="possible"]{--c:#a78bfa}.filter[data-filter="blocked"]{--c:#eec17c}
.filter[data-filter="avatar"]{--c:#5fd0ff}.filter[data-filter="quadro"]{--c:#ff7ab8}
.filter:hover{background:var(--c);border-color:var(--c);color:#04120a}
.filter.on{background:#050a07;color:var(--c);border-color:var(--c);
box-shadow:0 0 0 1px var(--c),0 0 18px color-mix(in srgb,var(--c) 35%,transparent)}
.filter.on .idx{color:var(--c)}

/* padrão networking exato: ativo translúcido, hover varredura */
.filter:hover{background:rgba(8,12,9,.85);color:var(--c);border-color:color-mix(in srgb,var(--c) 60%,transparent);
transform:translateY(-2px);box-shadow:0 6px 18px rgba(0,0,0,.45)}
.filter:hover .idx{color:var(--c)}
.filter.on{background:color-mix(in srgb,var(--c) 18%,transparent);color:var(--c);
border-color:color-mix(in srgb,var(--c) 55%,transparent);
box-shadow:0 0 18px color-mix(in srgb,var(--c) 22%,transparent)}

.filter:hover{border-color:var(--c);color:var(--c);
background:color-mix(in srgb,var(--c) 14%,#050a07);
box-shadow:0 0 0 1px var(--c),0 0 22px color-mix(in srgb,var(--c) 45%,transparent)}
.cat-selector{box-shadow:0 0 18px color-mix(in srgb,var(--sel,#57f287) 30%,transparent)}
.cat-selector i{border-color:var(--sel,#57f287)}

.filter::before{background:linear-gradient(90deg,color-mix(in srgb,var(--c) 22%,transparent),transparent)}
.filter.on{background:#050a07}

.sort{background:rgba(8,12,9,.9);color:#a8b3c4;border:1px solid rgba(71,85,105,.7);border-radius:2px;
padding:.55rem .8rem;font:inherit;font-size:.78rem;letter-spacing:.05em;text-transform:uppercase;cursor:pointer}
.sort:hover,.sort:focus{border-color:rgba(69,190,108,.65);color:#57f287;outline:none}
#boardPdf,#boardExport{--c:#ff7ab8}

.toolbar{background:linear-gradient(180deg,rgba(87,242,135,.05),transparent 55%),rgba(6,10,7,.92);
border:1px solid rgba(69,190,108,.28);border-radius:3px;
box-shadow:0 18px 40px rgba(0,0,0,.5),inset 0 1px 0 rgba(255,255,255,.05)}

.card:hover{transform:translateY(-4px) scale(1.015)}
.pin{position:absolute;top:-5px;left:50%;width:9px;height:9px;margin-left:-4.5px;border-radius:50%;
background:var(--status);box-shadow:0 0 0 3px #070707,0 0 10px var(--status);z-index:6}
.card{flex-wrap:wrap}
.dossier-head{flex:1 1 100%;display:flex;justify-content:space-between;gap:.5rem;padding:.55rem .85rem;
font-family:ui-monospace,Menlo,Consolas,monospace;font-size:.66rem;letter-spacing:.06em;color:#94a3b8;
border-bottom:1px dashed rgba(148,163,184,.2)}
.dossier-case{color:var(--status)}
.card .body{position:relative}

/* links.html: legal-card */
.card{background:#061a13;border:1px solid #123a2c;border-left:3px solid var(--status);border-radius:8px;padding:14px 16px}
.card .badge{background:color-mix(in srgb,var(--status) 12%,transparent);color:var(--status);
border:1px solid color-mix(in srgb,var(--status) 35%,transparent);border-radius:4px;
font-family:ui-monospace,Menlo,Consolas,monospace;font-size:10.5px;letter-spacing:.03em}
.card .platform{font-family:"Chakra Petch",ui-monospace,Menlo,monospace}

.toolbar{background:#061a13;border:1px solid #123a2c;border-left:3px solid #2ee6a6;border-radius:10px;padding:16px}
.search{background:#04100c;border:1px solid #1d5441;border-radius:8px;color:#e0f7ed}

.filter{background:#071912;border-color:#1d5441;color:#80b39c}
.filter:hover{background:color-mix(in srgb,var(--c) 14%,#071912)}
.filter.on{background:#0a2218}
#pdfBtn{--c:#ff6b6b}

.filter[data-filter="achados"],.filter[data-filter="found"]{--c:#2ee6a6}
.filter:hover{box-shadow:0 0 0 1px var(--c),0 0 14px color-mix(in srgb,var(--c) 30%,transparent)}
.board-bar{margin-top:8px}
.board-btn{padding:4px 10px;font-size:10px;min-height:28px}

.sort{appearance:none;background:#071912;border:1px solid #1d5441;color:#80b39c;border-radius:8px;
padding:.55rem 2rem .55rem .8rem;
background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%232ee6a6' stroke-width='2'%3E%3Cpath d='m6 9 6 6 6-6'/%3E%3C/svg%3E");
background-repeat:no-repeat;background-position:right .7rem center}
.sort:hover,.sort:focus{border-color:#2a7057;color:#9ff2cf}
.sort option{background:#061a13;color:#e0f7ed}

.filter .idx{background:#04100c;padding:1px 4px;border-radius:2px;opacity:1}
.filter:hover .idx,.filter.on .idx{color:var(--c);background:#03140d}

body{padding:max(16px,env(safe-area-inset-top)) max(16px,env(safe-area-inset-right)) max(24px,env(safe-area-inset-bottom)) max(16px,env(safe-area-inset-left))}
.grid{grid-template-columns:repeat(auto-fill,minmax(min(100%,340px),1fr));gap:clamp(12px,2vw,20px)}
.filter,.board-btn,.sort{touch-action:manipulation;-webkit-tap-highlight-color:transparent}
@media(max-width:640px){.toolbar{position:sticky;top:8px;z-index:20}
.filter{padding:.5rem .7rem;font-size:.72rem}.filter .idx{display:none}
.card{padding:12px 14px}.grid{gap:12px}}
@media(hover:none){.card:hover{transform:none}}


/* cards com hero, body e footer: 2 colunas no desktop, 1 no mobile */
.grid{grid-template-columns:repeat(2,minmax(0,1fr));gap:14px;align-items:start}
@media(max-width:900px){.grid{grid-template-columns:1fr}}
.card{margin:0;padding:0;display:flex;flex-direction:column;height:100%;overflow:hidden;contain-intrinsic-size:auto 190px}
.card:hover{transform:none;border-color:color-mix(in srgb,var(--status) 55%,transparent)}
.card-hero{display:flex;align-items:center;gap:12px;padding:12px 16px;
background:linear-gradient(90deg,color-mix(in srgb,var(--status) 10%,transparent),transparent 55%);
border-bottom:1px dashed rgba(148,163,184,.22)}
.hero-media{position:relative;flex:none;line-height:0}
.card .avatar{width:48px;height:48px}
.hero-logo{position:absolute;right:-6px;bottom:-6px;line-height:0}
.hero-logo .hk-logo{flex-basis:24px;width:24px;height:24px;border-radius:6px;font-size:12px;
box-shadow:0 2px 8px rgba(0,0,0,.5)}
.card-hero>.hk-logo{flex-basis:44px;width:44px;height:44px}
.hero-main{min-width:0;flex:1}
.hero-main .platform{font-size:16px}
.hero-main .handle{margin-top:1px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.card-hero .badge{margin-left:auto;font-size:12px;padding:4px 12px;white-space:nowrap}
.card-body{padding:12px 16px 4px;flex:1}
.card-body .display{font-size:16px;margin:0 0 2px}
.card-body p{-webkit-line-clamp:3;margin:4px 0 8px;line-height:1.55}
.card-body .linked{margin:2px 0 8px}
.card-body .conf{margin:8px 0 10px;height:6px}
.cardstats{gap:8px;flex-wrap:wrap;margin:0 0 10px}
.cardstats>div{background:rgba(255,255,255,.03);border:1px solid var(--line);
border-radius:8px;padding:5px 12px}
.card-footer{display:flex;flex-wrap:wrap;align-items:center;gap:10px;
padding:12px 16px;border-top:1px solid var(--line);background:rgba(0,0,0,.22)}
.card-footer .urlrow{flex:1 1 220px;min-width:0}
.card-footer .copy-btn{min-height:36px;padding:6px 14px;border-radius:8px}
.card .board-bar{margin:0;padding:0;border:0;gap:8px;flex:none}
.card .board-btn{display:inline-flex;align-items:center;gap:7px;flex:none;
min-height:40px;padding:9px 18px;border-radius:8px;font-size:12.5px;font-weight:700;
letter-spacing:.02em;text-transform:none;color:#ff7ab8;
border:1px solid rgba(255,122,184,.55);background:rgba(255,122,184,.10);
transition:background .15s,color .15s,transform .15s,box-shadow .15s}
.card .board-btn:hover{background:#ff7ab8;color:#2e0a1c;transform:translateY(-1px);
box-shadow:0 6px 18px rgba(255,122,184,.35)}
.card .board-btn:active{transform:none}
.card.pinned .board-btn{background:#ff7ab8;color:#2e0a1c}
.card .board-btn.danger{color:#ff8f8f;border-color:rgba(255,107,107,.5);background:rgba(255,107,107,.08)}
.card .board-btn.danger:hover{background:#ff6b6b;color:#2a0a0a;box-shadow:0 6px 18px rgba(255,107,107,.3)}
@media(max-width:640px){.card-footer .urlrow{flex-basis:100%}
.card .board-bar{width:100%}.card .board-btn{flex:1;justify-content:center}}
@media print{.grid{grid-template-columns:1fr}.card .board-bar{display:none!important}}

/* refinamento UX/UI do card (referências Uiverse/CodePen) */
.card{border-radius:14px;box-shadow:0 10px 30px rgba(0,0,0,.38),inset 0 1px 0 rgba(255,255,255,.05);
transition:transform .18s ease,border-color .18s ease,box-shadow .18s ease}
.card:hover{transform:translateY(-2px);box-shadow:0 16px 38px rgba(0,0,0,.48),inset 0 1px 0 rgba(255,255,255,.06)}
.card-hero{padding:16px 18px;gap:14px;align-items:center}
.hero-media{padding:2px;border-radius:50%;
background:conic-gradient(from 210deg,var(--status),transparent 55%,var(--status))}
.card .avatar{width:56px;height:56px;display:block;border:2px solid #061a13}
.hero-logo{right:-4px;bottom:-4px}
.hero-logo .hk-logo{flex-basis:26px;width:26px;height:26px;border-radius:50%;padding:3px;
border:2px solid #061a13;box-shadow:0 3px 10px rgba(0,0,0,.55)}
.card-hero>.hk-logo{flex-basis:56px;width:56px;height:56px;border-radius:16px;font-size:24px;
box-shadow:0 6px 18px rgba(0,0,0,.4)}
.hero-main .platform{font-size:17px;line-height:1.25}
.hero-main .handle{font-size:13px;margin-top:3px}
.card-hero .badge{display:inline-flex;align-items:center;gap:7px;border-radius:999px;
padding:5px 13px;font-size:12px}
.card-hero .badge::before{content:"";width:7px;height:7px;border-radius:50%;
background:var(--status);box-shadow:0 0 8px var(--status)}
.card-body{padding:14px 18px 6px}
.card-body .display{font-size:17px;line-height:1.35}
.card-body p{font-size:13.5px;color:#b9d9c7}
.cardstats{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}
.cardstats>div{display:flex;flex-direction:column;gap:1px;padding:8px 12px;border-radius:10px;
background:linear-gradient(180deg,rgba(255,255,255,.045),rgba(255,255,255,.015))}
.cardstats b{font-size:15px;color:#eafff3}
.cardstats span{font-size:10px;letter-spacing:.09em;text-transform:uppercase}
.card-footer{flex-direction:column;align-items:stretch;gap:10px;padding:14px 18px 16px}
.card-footer .urlrow{display:flex;align-items:stretch;gap:8px;width:100%;flex:none}
.card-footer .urlbox{flex:1 1 auto;min-width:0;display:flex;align-items:center;gap:9px;
padding:0 14px;min-height:44px;border-radius:10px;background:#03130d;
border:1px solid rgba(69,190,108,.28)}
.card-footer .url-ico{width:15px;height:15px;flex:none;color:#57f287;opacity:.85}
.card-footer .urlbox a{flex:1;min-width:0;white-space:nowrap;overflow:hidden;
text-overflow:ellipsis;font-size:12.5px;line-height:44px}
.card-footer .copy-btn{flex:none;display:inline-flex;align-items:center;gap:7px;
min-height:44px;padding:0 16px;border-radius:10px;font-size:12.5px;font-weight:700;
color:#9ff2cf;border:1px solid rgba(69,190,108,.45);background:rgba(69,190,108,.08);
cursor:pointer;transition:background .15s,color .15s,transform .15s}
.card-footer .copy-btn:hover{background:#2ee6a6;color:#04120a;transform:translateY(-1px)}
.card .board-bar{width:100%}
.card .board-btn{flex:1;justify-content:center;min-height:44px;font-size:13px;border-radius:10px}
@media(max-width:640px){.card-hero{padding:14px}.card-body{padding:12px 14px 4px}
.card-footer{padding:12px 14px 14px}.cardstats>div{padding:7px 9px}}


/* menu inteligente de ícones e card compacto */
.card-hero{padding:12px 14px;gap:11px}
.card .avatar{width:48px;height:48px}
.card-hero>.hk-logo{flex-basis:48px;width:48px;height:48px;border-radius:13px}
.card-body{padding:10px 14px 2px}
.card-body .display{font-size:15.5px}
.card-body .conf{margin:6px 0 8px}
.cardstats>div{padding:6px 10px}
.cardstats b{font-size:13.5px}
.card-footer{padding:10px 14px 12px;gap:0}
.card-footer .urlbox{min-height:40px;padding:0 12px}
.card-footer .urlbox a{line-height:40px}
.card-footer .copy-btn{min-height:40px;padding:0 12px}
.card .board-bar.card-actions{width:auto;flex:none;display:flex;gap:6px;margin:0}
.card .icon-btn{flex:none;width:40px;height:40px;min-height:40px;padding:0;border-radius:10px;
display:inline-flex;align-items:center;justify-content:center;cursor:pointer;
border:1px solid var(--line2);background:rgba(255,255,255,.03);color:var(--soft);
transition:background .15s,color .15s,transform .15s,border-color .15s}
.card .icon-btn:hover{transform:translateY(-1px);color:#eafff3;border-color:var(--acc2)}
.card .pin-btn{position:relative;color:#ff7ab8;border-color:rgba(255,122,184,.55);
background:rgba(255,122,184,.10)}
.card .pin-btn:hover{background:#ff7ab8;color:#2e0a1c}
.card.pinned .pin-btn{background:#ff7ab8;color:#2e0a1c}
.card .pin-sign{position:absolute;right:-5px;top:-5px;width:16px;height:16px;border-radius:50%;
display:grid;place-items:center;background:#ff7ab8;color:#2e0a1c;border:2px solid #061a13}
.card .pin-sign svg{width:9px;height:9px}
.card.pinned .pin-sign{background:#2ee6a6}
.card .board-btn.danger.icon-btn{color:#ff8f8f;border-color:rgba(255,107,107,.45);
background:rgba(255,107,107,.07)}
.card .board-btn.danger.icon-btn:hover{background:#ff6b6b;color:#2a0a0a}
.card-menu-wrap{position:relative;flex:none}
.card-menu{position:absolute;right:0;bottom:calc(100% + 8px);z-index:30;min-width:300px;
display:flex;flex-direction:column;gap:2px;padding:6px;border-radius:12px;
background:#071d14;border:1px solid rgba(69,190,108,.4);
box-shadow:0 18px 44px rgba(0,0,0,.6)}
.card-menu[hidden]{display:none}
.card-menu-item{display:flex;align-items:center;gap:9px;width:100%;padding:9px 11px;
border:0;border-radius:8px;background:transparent;color:#d9f7e7;font:inherit;
font-size:12.5px;text-align:left;cursor:pointer;white-space:nowrap}
.card-menu-item:hover{background:rgba(69,190,108,.14)}
.card-menu-item.danger{color:#ff9b9b}
.card-menu-item.danger:hover{background:rgba(255,107,107,.14)}
.card{overflow:visible}
.card-hero{border-radius:14px 14px 0 0}
@media(max-width:640px){.card-footer .urlrow{flex-wrap:wrap}
.card-footer .urlbox{flex-basis:calc(100% - 118px)}
.card .board-bar.card-actions{margin-left:auto}}


/* modal de confirmação para apagar card */
.confirm-overlay{position:fixed;inset:0;z-index:200;display:grid;place-items:center;
padding:18px;background:rgba(2,10,7,.72);backdrop-filter:blur(3px)}
.confirm-overlay[hidden]{display:none}
.confirm-box{width:min(420px,100%);padding:22px;border-radius:16px;background:#071d14;
border:1px solid rgba(255,107,107,.45);box-shadow:0 24px 60px rgba(0,0,0,.65);
animation:confirmIn .16s ease}
@keyframes confirmIn{from{opacity:0;transform:translateY(8px) scale(.98)}}
.confirm-ico{width:46px;height:46px;border-radius:50%;display:grid;place-items:center;
color:#ff8f8f;background:rgba(255,107,107,.12);border:1px solid rgba(255,107,107,.45)}
.confirm-box h3{margin:14px 0 6px;font-size:17px;color:#eafff3}
.confirm-box p{margin:0;color:#b9d9c7;font-size:13.5px;line-height:1.55}
.confirm-target{margin:12px 0 0;padding:10px 12px;border-radius:10px;background:#03130d;
border:1px solid rgba(69,190,108,.25);font-size:12.5px;color:#9ff2cf;
white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.confirm-actions{display:flex;gap:10px;margin-top:18px}
.confirm-actions button{flex:1;min-height:44px;border-radius:10px;font:inherit;
font-size:13px;font-weight:700;cursor:pointer;transition:background .15s,transform .15s}
.confirm-cancel{color:#d9f7e7;background:transparent;border:1px solid var(--line2)}
.confirm-cancel:hover{background:rgba(255,255,255,.06)}
.confirm-delete{color:#2a0a0a;background:#ff6b6b;border:1px solid #ff6b6b}
.confirm-delete:hover{background:#ff8585;transform:translateY(-1px)}


/* footer nunca empurra os ícones para fora, mesmo com URL longa */
".card{min-width:0;max-width:100%}
.grid>*{min-width:0}
.card-hero,.card-body,.card-footer{width:100%;max-width:100%;min-width:0}
.card-body{overflow:hidden}
.card-footer{overflow:visible}
.card{position:relative}
.card.menu-open{z-index:60}
.cardstats{width:100%}
.cardstats>div{min-width:0;overflow:hidden}
.card-hero .badge{flex:none}
.card-footer .urlrow{min-width:0;max-width:100%}
.card-footer .urlbox{flex:1 1 0;min-width:0;overflow:hidden}
.card-footer .copy-btn{flex:none;white-space:nowrap}
.card .board-bar.card-actions{flex:none}
@media(max-width:1100px){.card-footer .copy-btn span{display:none}
.card-footer .copy-btn{padding:0 11px}}

/* barra de pesquisa em destaque, linha própria no topo da toolbar */
.search{order:-1;flex:1 1 100%;padding:12px 16px;font-size:15px;min-height:48px}
.shown{margin-left:auto}

/* ===== Quadro investigativo (base INV·BOARD) ===== */
#invBoard{--inv:#ff7ab8;--inv-ink:#2e0a1c;margin:0 0 18px;border:1px solid color-mix(in srgb,var(--inv) 45%,var(--line));
border-radius:10px;background:linear-gradient(180deg,rgba(255,122,184,.05),transparent 180px),#06120d;overflow:hidden}
#invBoard[hidden]{display:none!important}
.inv-head{display:flex;flex-wrap:wrap;align-items:center;gap:8px 14px;padding:12px 14px;border-bottom:1px solid var(--line)}
.inv-head h2{margin:0;padding:0;border:0;font-size:14px;letter-spacing:.14em;color:var(--inv)}
.inv-head h2::before{content:""}
.inv-head .inv-sub{color:var(--mut);font-size:11.5px}
.inv-head .inv-stats{margin-left:auto;color:var(--soft);font-size:11.5px;white-space:nowrap}
.inv-head .inv-stats b{color:var(--inv)}
.inv-example{border:1px solid color-mix(in srgb,var(--inv) 55%,transparent);color:var(--inv);border-radius:999px;
padding:1px 9px;font-size:10px;letter-spacing:.1em;text-transform:uppercase}
.inv-tools{display:flex;flex-wrap:wrap;gap:6px;align-items:center;padding:9px 10px;border-bottom:1px solid var(--line);
background:rgba(4,16,12,.55)}
.inv-group{display:inline-flex;flex-wrap:wrap;gap:4px;align-items:center;padding:3px;border:1px solid var(--line);
border-radius:8px;background:rgba(255,255,255,.02)}
.inv-group .inv-gl{font-size:9px;letter-spacing:.14em;text-transform:uppercase;color:var(--mut);padding:0 4px}
.inv-btn{display:inline-flex;align-items:center;gap:5px;min-height:32px;padding:4px 9px;border:1px solid transparent;
border-radius:6px;background:transparent;color:#cfe9db;font:inherit;font-size:11.5px;cursor:pointer;white-space:nowrap;
touch-action:manipulation;-webkit-tap-highlight-color:transparent}
.inv-btn svg{width:14px;height:14px;flex:none}
.inv-btn:hover{border-color:color-mix(in srgb,var(--inv) 55%,transparent);color:#fff;background:rgba(255,122,184,.1)}
.inv-btn[aria-pressed="true"]{background:var(--inv);color:var(--inv-ink);font-weight:700;border-color:var(--inv)}
.inv-btn:disabled{opacity:.35;cursor:default}
.inv-btn:disabled:hover{background:transparent;color:#cfe9db;border-color:transparent}
.inv-btn.danger:hover{border-color:#ff6e6e;color:#ff9b9b;background:rgba(255,110,110,.08)}
.inv-zoom{min-width:44px;text-align:center;color:var(--soft);font-size:11.5px}
.inv-select{background:#071912;color:#cfe9db;border:1px solid var(--line2);border-radius:6px;min-height:32px;
padding:3px 6px;font:inherit;font-size:11.5px;cursor:pointer}
.inv-dot{width:18px;height:18px;border-radius:50%;border:2px solid rgba(255,255,255,.25);cursor:pointer;padding:0;flex:none}
.inv-dot[aria-pressed="true"]{border-color:#fff;box-shadow:0 0 0 2px var(--inv)}
.inv-stage{position:relative;height:min(72vh,780px);min-height:440px;overflow:hidden;cursor:grab;touch-action:none;
background:
 radial-gradient(rgba(255,122,184,.14) 1.2px,transparent 1.6px),
 radial-gradient(700px 420px at 85% -10%,rgba(255,122,184,.08),transparent 60%),
 #050d09;
background-size:24px 24px,auto,auto;background-position:var(--gx,0) var(--gy,0),0 0,0 0}
.inv-stage.panning{cursor:grabbing}
.inv-stage.connecting{cursor:crosshair}
.inv-world{position:absolute;left:0;top:0;width:1px;height:1px;transform-origin:0 0}
.inv-links{position:absolute;left:0;top:0;width:1px;height:1px;overflow:visible;pointer-events:none}
.inv-links path.hit{pointer-events:stroke;cursor:pointer}
.inv-item{position:absolute;box-sizing:border-box;user-select:none;-webkit-user-select:none;touch-action:none}
.inv-item:focus-visible{outline:2px solid var(--inv);outline-offset:2px}
.inv-item.sel{outline:2px solid var(--inv);outline-offset:2px;box-shadow:0 0 0 4px rgba(255,122,184,.18),0 16px 36px rgba(0,0,0,.5)}
.inv-item.link-src{outline:2px dashed var(--inv);outline-offset:3px}
.inv-item.dim{opacity:.22}
.inv-item .inv-rz{position:absolute;right:-7px;bottom:-7px;width:16px;height:16px;border-radius:4px;cursor:nwse-resize;
background:#0a1a12;border:2px solid var(--inv);display:none;z-index:5;touch-action:none}
.inv-item.sel .inv-rz{display:block}
.inv-profile{width:262px;background:linear-gradient(160deg,rgba(46,230,166,.07),transparent 45%),#071912;
border:1px solid var(--line2);border-left:3px solid var(--status,#2ee6a6);border-radius:8px;padding:12px 13px;
box-shadow:0 12px 30px rgba(0,0,0,.45)}
.inv-profile::before,.inv-profile::after{content:"";position:absolute;width:14px;height:14px;pointer-events:none}
.inv-profile::before{top:-1px;left:-1px;border-top:2px solid var(--status,#2ee6a6);border-left:2px solid var(--status,#2ee6a6)}
.inv-profile::after{bottom:-1px;right:-1px;border-bottom:2px solid var(--status,#2ee6a6);border-right:2px solid var(--status,#2ee6a6)}
.inv-profile .inv-pin{position:absolute;top:-6px;left:50%;width:10px;height:10px;margin-left:-5px;border-radius:50%;
background:var(--inv);box-shadow:0 0 0 3px #050d09,0 0 12px var(--inv);z-index:4}
.inv-p-head{display:flex;align-items:center;gap:9px;border-bottom:1px dashed rgba(148,163,184,.22);padding-bottom:9px}
.inv-ava{width:38px;height:38px;border-radius:50%;flex:none;display:grid;place-items:center;overflow:hidden;
background:color-mix(in srgb,var(--status,#2ee6a6) 22%,#04100c);border:2px solid color-mix(in srgb,var(--status,#2ee6a6) 60%,transparent);
color:var(--soft);font-weight:800;font-size:15px}
.inv-ava img{width:100%;height:100%;object-fit:cover}
.inv-p-site{font-weight:800;letter-spacing:.1em;text-transform:uppercase;font-size:12.5px;color:var(--acc);min-width:0;
overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.inv-p-badge{margin-left:auto;flex:none;font-size:10px;font-weight:800;letter-spacing:.05em;text-transform:uppercase;
color:var(--status,#2ee6a6);border:1px solid color-mix(in srgb,var(--status,#2ee6a6) 45%,transparent);
background:color-mix(in srgb,var(--status,#2ee6a6) 12%,transparent);border-radius:4px;padding:2px 7px}
.inv-p-name{margin-top:9px;font-size:15px;font-weight:700;color:var(--soft);overflow-wrap:anywhere}
.inv-p-handle{color:var(--mut);font-size:12px;overflow-wrap:anywhere}
.inv-p-conf{height:5px;border-radius:3px;background:rgba(255,255,255,.08);overflow:hidden;margin:9px 0 7px}
.inv-p-conf i{display:block;height:100%;background:linear-gradient(90deg,var(--acc2),var(--acc))}
.inv-p-meta{display:flex;gap:14px;font-size:11px;color:var(--mut);text-transform:uppercase;letter-spacing:.06em}
.inv-p-meta b{color:var(--soft)}
.inv-p-url{display:block;margin-top:9px;font-size:11px;color:#7dffd4;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.inv-p-url:hover{text-decoration:underline}
.inv-p-obs{margin-top:9px;padding:8px 10px;border:1px dashed color-mix(in srgb,var(--inv) 45%,transparent);border-radius:6px;
background:rgba(255,122,184,.06);color:#ffd7ea;font-size:12px;white-space:pre-wrap;overflow-wrap:anywhere}
.inv-p-obs::before{content:"OBS · ";font-size:9px;letter-spacing:.14em;color:var(--inv)}
.inv-note{width:190px;min-height:120px;border-radius:4px 4px 14px 4px;padding:13px 14px;color:#1f1f26;
box-shadow:0 12px 28px rgba(0,0,0,.45);font-size:13px;line-height:1.5}
.inv-note::before{content:"";position:absolute;top:-6px;left:50%;width:10px;height:10px;margin-left:-5px;border-radius:50%;
background:#e04840;box-shadow:0 0 0 3px #050d09,0 2px 8px rgba(0,0,0,.5)}
.inv-node{width:170px;border-radius:999px;padding:10px 18px;text-align:center;color:#1f1f26;font-weight:700;font-size:13px;
box-shadow:0 10px 24px rgba(0,0,0,.45);overflow-wrap:anywhere}
.inv-frame{width:440px;height:300px;border:1.5px dashed color-mix(in srgb,var(--inv) 65%,transparent);border-radius:10px;
background:rgba(255,122,184,.045)}
.inv-frame .inv-frame-label{position:absolute;top:-13px;left:14px;padding:2px 10px;border-radius:999px;background:#0a1a12;
border:1px solid color-mix(in srgb,var(--inv) 65%,transparent);color:var(--inv);font-size:10.5px;font-weight:700;
letter-spacing:.12em;text-transform:uppercase;max-width:85%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.inv-edit{width:100%;min-height:70px;resize:vertical;border:1px solid rgba(0,0,0,.35);border-radius:6px;background:rgba(255,255,255,.55);
color:#1f1f26;font:inherit;font-size:13px;padding:7px}
.inv-node .inv-edit{min-height:34px;text-align:center}
.inv-frame .inv-edit{position:absolute;top:8px;left:14px;width:220px;min-height:30px;background:#0a1a12;color:var(--inv);border-color:var(--inv)}
.inv-empty{position:absolute;inset:0;display:grid;place-content:center;justify-items:center;gap:10px;text-align:center;
padding:24px;color:var(--mut);pointer-events:none;z-index:3}
.inv-empty[hidden]{display:none!important}
.inv-empty svg{width:44px;height:44px;color:color-mix(in srgb,var(--inv) 70%,transparent)}
.inv-empty p{margin:0;max-width:42ch;font-size:13px}
.inv-empty button{pointer-events:auto}
.inv-hint{position:absolute;top:10px;left:8px;right:8px;width:fit-content;margin-inline:auto;z-index:6;display:none;align-items:center;gap:8px;
padding:6px 8px 6px 14px;border-radius:999px;background:rgba(6,18,13,.94);border:1px solid var(--inv);color:#ffd7ea;
font-size:12px;box-shadow:0 10px 26px rgba(0,0,0,.5);max-width:calc(100% - 20px);white-space:nowrap;overflow:hidden}
.inv-hint.on{display:flex}
.inv-hint button{border:1px solid var(--inv);background:transparent;color:var(--inv);border-radius:999px;padding:2px 10px;cursor:pointer;font:inherit;font-size:11px}
.inv-find{position:absolute;top:10px;right:10px;z-index:6;display:none;align-items:center;gap:7px;padding:6px 8px;
border-radius:8px;background:rgba(6,18,13,.95);border:1px solid var(--line2)}
.inv-find.on{display:flex}
.inv-find input{background:#020a07;border:1px solid var(--line2);border-radius:6px;color:var(--text);padding:6px 9px;font:inherit;font-size:12px;width:170px}
.inv-find span{color:var(--mut);font-size:11px;white-space:nowrap}
.inv-selbar{position:absolute;left:8px;right:8px;bottom:12px;width:fit-content;margin-inline:auto;z-index:6;display:none;flex-wrap:wrap;
justify-content:center;gap:4px;max-width:calc(100% - 16px);padding:5px;border-radius:10px;background:rgba(6,18,13,.95);
border:1px solid color-mix(in srgb,var(--inv) 55%,transparent);box-shadow:0 14px 34px rgba(0,0,0,.55)}
.inv-selbar.on{display:flex}
.inv-mini{position:absolute;right:10px;bottom:10px;z-index:5;width:150px;height:104px;border:1px solid var(--line2);
border-radius:8px;background:rgba(4,16,12,.88);overflow:hidden;cursor:pointer}
.inv-mini svg{width:100%;height:100%;display:block}
.inv-mini .vp{fill:none;stroke:var(--inv);stroke-width:2}
.inv-toast{position:absolute;left:12px;bottom:12px;z-index:7;max-width:min(360px,calc(100% - 24px));padding:8px 12px;
border-radius:8px;background:rgba(6,18,13,.95);border:1px solid var(--line2);color:var(--soft);font-size:12px;
opacity:0;transform:translateY(6px);transition:opacity .2s,transform .2s;pointer-events:none}
.inv-toast.on{opacity:1;transform:none}
.inv-marquee{position:absolute;z-index:8;border:1.5px solid var(--inv);background:rgba(255,122,184,.1);pointer-events:none}
.inv-link-label{position:absolute;transform:translate(-50%,-50%);z-index:2;padding:1px 8px;border-radius:999px;
background:#06120d;border:1px solid var(--line2);color:var(--soft);font-size:11px;white-space:nowrap;cursor:pointer;max-width:220px;
overflow:hidden;text-overflow:ellipsis}
.inv-link-label.sel{border-color:var(--inv);color:#ffd7ea}
.inv-foot{display:flex;flex-wrap:wrap;gap:6px 16px;padding:9px 14px;border-top:1px solid var(--line);color:var(--mut);font-size:11px}
.inv-foot b{color:var(--soft);font-weight:600}
@media(max-width:640px){
 body.inv-mode .toolbar{position:relative;top:auto}
 .inv-tools{flex-wrap:nowrap;overflow-x:auto;padding-bottom:8px;scrollbar-width:thin}
 .inv-group{flex:none;flex-wrap:nowrap}
 .inv-stage{height:68dvh;min-height:420px}
 .inv-mini{width:104px;height:76px}
 .inv-head .inv-stats{margin-left:0}
 .inv-find{left:10px;right:10px}
 .inv-find input{flex:1;width:auto;min-width:0}
 .inv-selbar{bottom:8px}
 .inv-toast{bottom:96px}
}
@media print{
 body.print-inv .topbar,body.print-inv .hero,body.print-inv .stats,body.print-inv .warn,body.print-inv .toolbar,
 body.print-inv .grid,body.print-inv .empty,body.print-inv footer,body.print-inv .to-top,
 body.print-inv .inv-tools,body.print-inv .inv-mini,body.print-inv .inv-selbar,body.print-inv .inv-toast,
 body.print-inv .inv-hint,body.print-inv .inv-find{display:none!important}
 body.print-inv #invBoard{display:block!important;border:0}
 body.print-inv .inv-stage{height:175mm;min-height:0}
}

</style>
</head>
<body>
__GLYPHS__

<header class="topbar"><div class="wrap topbar-inner">
  <div class="brand">
    <span class="brand-mark">
      <svg width="18" height="18" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M16 6a10 10 0 0 0-10 10M16 10a6 6 0 0 0-6 6c0 3 1 5 2 7M16 14a2 2 0 0 0-2 2c0 3 1 6 3 9M20 16c0 3-1 6-2 8M24 16c0 3-.5 6-2 9"/></svg>
    </span>
    <p class="brand-title">⌕ XRAVM13<span class="cr"></span></p>
  </div>
  <span class="top-meta">__TOPMETA__</span>
  <button class="filter print-btn" onclick="window.print()"><svg class="ico"><use href="#i-print"/></svg> PDF</button>
</div></header>

<main class="wrap">
  <section class="hero">
    <div class="terminal">
      <div class="terminal-bar">
        <span class="dot red"></span><span class="dot yellow"></span><span class="dot green"></span>
        <span class="terminal-title">⌕ __TITLE__ — relatório</span>
        <span class="live"><i></i>scan concluído</span>
      </div>
      <div class="terminal-body">
        <div class="hero-grid">
          <div class="hero-main">
            <div class="banner" aria-hidden="true">__BANNER__</div>
            <p class="t-line"><span class="t-prompt">xravm13@recon:~$</span><span>scan __USERNAMES__</span></p>
            <h1 class="hero-title">Rastro de <span class="accent">__TITLE__</span></h1>
            <svg class="underline" viewBox="0 0 440 8" preserveAspectRatio="none" aria-hidden="true">
              <path d="M2 6 C 120 1, 300 8, 438 3" fill="none" stroke="#2ee6a6" stroke-width="2.5" stroke-linecap="round"/>
            </svg>
            <p class="hero-desc">__DESC__</p>
            <div class="chips">__CHIPS__</div>
          </div>
          <aside class="hero-side">
            __FINGERPRINT__
            <div class="ring-wrap">
              <svg class="ring" width="104" height="104" viewBox="0 0 104 104" aria-hidden="true">
                <circle class="track" cx="52" cy="52" r="46" fill="none" stroke-width="8"/>
                <circle class="value" cx="52" cy="52" r="46" fill="none" stroke-width="8" style="--off:__RING_OFF__"/>
              </svg>
              <div class="ring-num"><b data-hits>__HITS__</b><span>achados</span></div>
            </div>
            <span class="side-label">Encontrados + Possíveis<br>de __SITES__ sites</span>
          </aside>
        </div>
        <div class="meta-tiles">__TILES__</div>
      </div>
    </div>
  </section>

  <div class="stats">__STATS__</div>

  <p class="warn"><strong>⚠︎ Match não prova identidade.</strong> Contas com o mesmo username podem ser de pessoas diferentes. Corrobore nome, foto, bio, links cruzados e histórico antes de concluir.</p>

  <div class="toolbar">
    <button class="filter" data-filter="all">Todos</button>
    <button class="filter on" data-filter="achados">Achados</button>
    <button class="filter" data-filter="found">Encontrados</button>
    <button class="filter" data-filter="possible">Possíveis</button>
    <button class="filter" data-filter="blocked">Bloqueados</button>
    <button class="filter" data-filter="avatar">Com avatar</button>
    <button class="filter" data-filter="quadro">Quadro investigativo</button>
    <button class="filter" id="boardPdf" style="display:none">PDF do quadro</button>
    <button class="filter" id="boardExport" style="display:none">Exportar quadro</button>
    <select class="sort" id="sort" aria-label="Ordenar resultados"><option value="conf">maior confiança</option><option value="site">site A-Z</option><option value="status">status</option></select>
    <input class="search" id="search" type="search" placeholder="Buscar nos cards: site, username, categoria, status ou URL...  ( / )" aria-label="Buscar nos cards">
    <span class="shown" id="shown"></span>
  </div>

  <section id="invBoard" hidden aria-label="Quadro investigativo">
    <div class="inv-head">
      <h2>QUADRO INVESTIGATIVO</h2>
      <span class="inv-sub">arraste os cards, conecte evidências e anote hipóteses · salvo neste navegador</span>
      <span class="inv-stats" id="invStats"></span>
    </div>
    <div class="inv-tools" role="toolbar" aria-label="Ferramentas do quadro">
      <span class="inv-group"><span class="inv-gl">Inserir</span>
        <button class="inv-btn" id="invAddNote" type="button"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M5 3h11l3 3v15H5z"/><path d="M16 3v3h3"/></svg>Nota</button>
        <button class="inv-btn" id="invAddNode" type="button"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="5" cy="12" r="2.5"/><circle cx="19" cy="6" r="2.5"/><circle cx="19" cy="18" r="2.5"/><path d="M7.3 10.8 16.7 7.2M7.3 13.2l9.4 3.6"/></svg>Nó</button>
        <button class="inv-btn" id="invAddFrame" type="button"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-dasharray="4 3"><rect x="3" y="5" width="18" height="14" rx="2"/></svg>Zona</button>
      </span>
      <span class="inv-group"><span class="inv-gl">Ferramenta</span>
        <button class="inv-btn" id="invToolSelect" type="button" aria-pressed="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M5 3l14 7-6 2-2 6z"/></svg>Selecionar</button>
        <button class="inv-btn" id="invToolLink" type="button" aria-pressed="false"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="5" cy="19" r="2.5"/><circle cx="19" cy="5" r="2.5"/><path d="M7 17 17 7"/></svg>Conectar</button>
        <button class="inv-btn" id="invSnap" type="button" aria-pressed="false" title="Alinhar à grade de 24px"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16v16H4zM4 12h16M12 4v16"/></svg>Grade</button>
      </span>
      <span class="inv-group"><span class="inv-gl">Conexão</span>
        <select class="inv-select" id="invLinkMode" aria-label="Tipo de conexão">
          <option value="curve">Curva</option><option value="straight">Reta</option><option value="elbow">Ortogonal</option>
        </select>
        <span id="invLinkColors" role="group" aria-label="Cor da conexão"></span>
        <button class="inv-btn" id="invLinkDash" type="button" aria-pressed="false" title="Linha tracejada">Tracejada</button>
        <button class="inv-btn" id="invLinkArrow" type="button" aria-pressed="true" title="Seta na ponta">Seta</button>
      </span>
      <span class="inv-group"><span class="inv-gl">Visão</span>
        <button class="inv-btn" id="invZoomOut" type="button" aria-label="Reduzir zoom">−</button>
        <span class="inv-zoom" id="invZoomLabel">100%</span>
        <button class="inv-btn" id="invZoomIn" type="button" aria-label="Aumentar zoom">+</button>
        <button class="inv-btn" id="invFit" type="button">Ajustar</button>
        <button class="inv-btn" id="invResetView" type="button">Resetar</button>
      </span>
      <span class="inv-group"><span class="inv-gl">Quadro</span>
        <button class="inv-btn" id="invUndo" type="button" title="Desfazer (Ctrl+Z)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 5 4 9l4 4"/><path d="M4 9h10a6 6 0 0 1 0 12h-3"/></svg>Desfazer</button>
        <button class="inv-btn" id="invRedo" type="button" title="Refazer (Ctrl+Shift+Z)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m16 5 4 4-4 4"/><path d="M20 9H10a6 6 0 0 0 0 12h3"/></svg>Refazer</button>
        <button class="inv-btn" id="invOrganize" type="button">Organizar</button>
        <button class="inv-btn" id="invFindBtn" type="button" aria-pressed="false">Buscar</button>
      </span>
      <span class="inv-group"><span class="inv-gl">Exportar</span>
        <button class="inv-btn" id="invPdf" type="button">PDF do quadro</button>
        <button class="inv-btn" id="invExport" type="button">Exportar quadro</button>
        <button class="inv-btn" id="invImport" type="button">Importar</button>
        <button class="inv-btn danger" id="invClear" type="button">Limpar</button>
        <input type="file" id="invImportFile" accept="application/json,.json" hidden>
      </span>
    </div>
    <div class="inv-stage" id="invStage" tabindex="0" aria-label="Área do quadro: arraste para mover a visão, use a roda do mouse ou pinça para zoom">
      <div class="inv-world" id="invWorld">
        <svg class="inv-links" id="invLinks" aria-label="Conexões"></svg>
        <div id="invItems"></div>
        <div id="invLabels"></div>
      </div>
      <div class="inv-empty" id="invEmpty" hidden>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M12 17v5"/><path d="M9 3h6l1 7 3 3H5l3-3z"/></svg>
        <p><b>Quadro vazio.</b><br>Adicione cards com “Adicionar ao quadro”, ou traga os achados de uma vez e conecte as evidências.</p>
        <button class="inv-btn" id="invAddHits" type="button" style="border-color:var(--inv);color:var(--inv)">Adicionar achados ao quadro</button>
      </div>
      <div class="inv-hint" id="invHint"><span id="invHintText"></span><button type="button" id="invHintExit">Sair</button></div>
      <div class="inv-find" id="invFind">
        <input id="invFindInput" type="search" placeholder="Buscar no quadro..." aria-label="Buscar no quadro">
        <span id="invFindCount"></span>
        <button class="inv-btn" id="invFindNext" type="button">Próximo</button>
      </div>
      <div class="inv-selbar" id="invSelbar" role="toolbar" aria-label="Ações da seleção"></div>
      <div class="inv-mini" id="invMini" title="Minimapa: clique para navegar" aria-label="Minimapa"><svg aria-hidden="true"></svg></div>
      <div class="inv-toast" id="invToast" role="status" aria-live="polite"></div>
    </div>
    <div class="inv-foot">
      <span><b>Arrastar</b> card ou fundo · <b>Ctrl+roda/pinça</b> zoom · <b>Shift+clique</b> seleção múltipla · <b>Shift+arrastar</b> no fundo seleciona área</span>
      <span><b>2 cliques</b> edita nota/nó/zona · <b>Del</b> remove seleção do quadro · <b>Shift+Del</b> remove card de todas as abas · <b>Ctrl+Z</b> desfaz · <b>Ctrl+D</b> duplica · <b>Ctrl+arrastar zona</b> move os itens dentro dela</span>
      <span>JSON exportado abre também no <b>INV·BOARD</b> (ravenastar.com/inv)</span>
    </div>
  </section>

  <div class="grid" id="grid">__CARDS__</div>
  <div class="empty" id="empty"><svg class="ico"><use href="#i-search"/></svg><p>nenhum resultado neste filtro</p></div>

  __DORKS__

  <footer>__FOOTER__</footer>
</main>
<button class="to-top" id="toTop" aria-label="Voltar ao topo"><svg class="ico"><use href="#i-top"/></svg></button>

<script>
/**
 * ⌕ Filtro de resultados por status e texto, sem recarregar a página.
 */
(function () {
  var current = "achados";
  var cards = Array.prototype.slice.call(document.querySelectorAll(".card"));
  var shown = document.getElementById("shown");
  var search = document.getElementById("search");
  function foldText(s) {
    return (s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
  }
  function updateCounts() {
    var active = cards.filter(function (c) { return !c.classList.contains("removed"); });
    document.querySelectorAll(".filter[data-filter]").forEach(function (btn) {
      var f = btn.getAttribute("data-filter");
      var cnt = btn.querySelector(".cnt"); if (!cnt) { return; }
      var n = active.filter(function (c) {
        var st = c.getAttribute("data-status");
        return f === "all" || (f === "achados" && (st === "found" || st === "possible")) ||
          (f === "avatar" && c.getAttribute("data-avatar") === "1") || f === st ||
          (f === "quadro" && c.classList.contains("pinned"));
      }).length;
      cnt.textContent = String(n).padStart(2, "0");
    });
    var removedByStatus = {};
    cards.forEach(function (c) {
      if (c.classList.contains("removed")) {
        var st = c.getAttribute("data-status");
        removedByStatus[st] = (removedByStatus[st] || 0) + 1;
      }
    });
    document.querySelectorAll("[data-stat]").forEach(function (el) {
      var base = Number(el.getAttribute("data-base") || 0);
      var removed = removedByStatus[el.getAttribute("data-stat")] || 0;
      var b = el.querySelector("b"); if (b) { b.textContent = String(Math.max(0, base - removed)); }
    });
    var hitsBase = 0;
    document.querySelectorAll("[data-stat='found'],[data-stat='possible']").forEach(function (el) {
      hitsBase += Number(el.getAttribute("data-base") || 0);
    });
    var hits = Math.max(0, hitsBase - (removedByStatus.found || 0) - (removedByStatus.possible || 0));
    document.querySelectorAll("[data-hits]").forEach(function (el) { el.textContent = String(hits); });
    var ringValue = document.querySelector(".ring .value");
    var sitesEl = document.querySelector(".side-label");
    if (ringValue && sitesEl) {
      var sites = Number((sitesEl.textContent.match(/de\s+([\d.]+)\s+sites/) || [])[1] || 0);
      if (sites > 0) {
        ringValue.style.setProperty("--off", String(Math.round(289 * (1 - Math.min(1, hits / sites)) * 10) / 10));
      }
    }
  }
  function apply() {
    var terms = foldText(search.value).split(/\s+/).filter(Boolean);
    var count = 0;
    cards.forEach(function (card) {
      var status = card.getAttribute("data-status");
      if (current === "avatar" && card.getAttribute("data-avatar") !== "1") { card.style.display = "none"; return; }
      if (card.classList.contains("removed")) { card.style.display = "none"; return; }
      var okStatus = current === "all" || current === "avatar" ||
        (current === "quadro" && card.classList.contains("pinned")) ||
        (current === "achados" && (status === "found" || status === "possible")) ||
        current === status;
      var hay = foldText(card.getAttribute("data-search"));
      var okText = terms.every(function (term) { return hay.indexOf(term) >= 0; });
      var show = okStatus && okText;
      card.style.display = show ? "" : "none";
      if (show) { count++; }
    });
    document.getElementById("boardPdf").style.display = current === "quadro" ? "" : "none";
    document.getElementById("boardExport").style.display = current === "quadro" ? "" : "none";
    shown.textContent = current === "quadro" ? count + " no quadro" : count + " resultado(s)";
    updateCounts();
    document.getElementById("empty").style.display = count ? "none" : "block";
    if (window.__invSync) { window.__invSync(current); }
  }
  Array.prototype.forEach.call(document.querySelectorAll(".filter[data-filter]"), function (btn) {
    btn.addEventListener("click", function () {
      Array.prototype.forEach.call(document.querySelectorAll(".filter"), function (b) {
        b.classList.remove("on");
      });
      btn.classList.add("on");
      current = btn.getAttribute("data-filter");
      if (document.startViewTransition) { document.startViewTransition(apply); } else { apply(); }
    });
  });
  search.addEventListener("input", apply);
  document.addEventListener("keydown", function (e) {
    var tag = (e.target.tagName || "").toLowerCase();
    if (e.key === "/" && tag !== "input" && tag !== "textarea" && tag !== "select" && !e.target.isContentEditable) {
      e.preventDefault(); search.focus(); search.select();
    } else if (e.key === "Escape" && document.activeElement === search && search.value) {
      search.value = ""; apply();
    }
  });
  document.getElementById("sort").addEventListener("change", function (event) {
    var grid = document.getElementById("grid");
    var mode = event.target.value;
    cards.sort(function (a, b) {
      if (mode === "site") { return a.getAttribute("data-site").localeCompare(b.getAttribute("data-site")); }
      if (mode === "status") { return a.getAttribute("data-status").localeCompare(b.getAttribute("data-status")); }
      return Number(b.getAttribute("data-conf")) - Number(a.getAttribute("data-conf"));
    });
    cards.forEach(function (card) { grid.appendChild(card); });
  });
  Array.prototype.forEach.call(document.querySelectorAll(".copy-btn"), function (btn) {
    btn.addEventListener("click", function () {
      var url = btn.getAttribute("data-url");
      if (navigator.clipboard) { navigator.clipboard.writeText(url); }
      btn.textContent = "copiado ✓";
      setTimeout(function () { btn.innerHTML = "copiar"; }, 1400);
    });
  });
  var toTop = document.getElementById("toTop");
  window.addEventListener("scroll", function () {
    toTop.style.display = window.scrollY > 600 ? "grid" : "none";
  });
  toTop.addEventListener("click", function () { window.scrollTo({ top: 0, behavior: "smooth" }); });
  document.addEventListener("keydown", function (event) {
    if (event.key === "/" && document.activeElement !== search) {
      event.preventDefault(); search.focus();
    }
  });
  document.querySelectorAll(".filter[data-filter]").forEach(function (btn, i) {
    var f = btn.getAttribute("data-filter");
    var n = cards.filter(function (c) {
      var st = c.getAttribute("data-status");
      return f === "all" || (f === "achados" && (st === "found" || st === "possible")) ||
        (f === "avatar" && c.getAttribute("data-avatar") === "1") || f === st || (f === "quadro" && c.classList.contains("pinned"));
    }).length;
    var icons = {achados:'<path d="M20 6 9 17l-5-5"/>',found:'<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
      possible:'<circle cx="12" cy="12" r="9"/><path d="M9.5 9a2.5 2.5 0 1 1 3.4 2.3c-.8.3-.9 1-.9 1.7"/><circle cx="12" cy="17" r=".5"/>',
      blocked:'<rect x="5" y="11" width="14" height="9"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
      avatar:'<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6 8-6s8 2 8 6"/>',
      all:'<rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/>',
      quadro:'<path d="M12 17v5"/><path d="M9 3h6l1 7 3 3H5l3-3z"/>'};
    var ico = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + (icons[f] || icons.all) + '</svg>';
    btn.innerHTML = '<span class="idx">0' + (i + 1) + '</span> ' + ico + ' ' + btn.textContent.trim() +
      ' <span class="cnt">' + String(n).padStart(2, "0") + '</span>';
  });
  var toolbar = document.querySelector(".toolbar");
  var selector = document.createElement("div"); selector.className = "cat-selector";
  selector.innerHTML = "<i></i><i></i><i></i><i></i>"; toolbar.appendChild(selector);
  function moveSelector() {
    var active = toolbar.querySelector(".filter.on"); if (!active) { return; }
    selector.style.left = active.offsetLeft + "px"; selector.style.top = active.offsetTop + "px";
    selector.style.width = active.offsetWidth + "px"; selector.style.height = active.offsetHeight + "px";
    selector.style.opacity = "1";
    selector.style.setProperty("--sel", getComputedStyle(active).getPropertyValue("--c") || "#57f287");
  }
  toolbar.addEventListener("click", function () { setTimeout(moveSelector, 30); });
  window.addEventListener("resize", moveSelector); setTimeout(moveSelector, 60);
  var key = "xravm13-quadro:" + location.pathname;
  var state = {};
  try { state = JSON.parse(localStorage.getItem(key) || "{}"); } catch (e) { state = {}; }
  function save() { try { localStorage.setItem(key, JSON.stringify(state)); } catch (e) {} }
  var pinSvg = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 17v5"/><path d="M9 3h6l1 7 3 3H5l3-3z"/></svg>';
  var trashSvg = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 6h18"/><path d="M8 6V4h8v2"/><path d="M6 6l1 14h10l1-14"/></svg>';
  document.addEventListener("click", function () {
    document.querySelectorAll(".card-menu").forEach(function (m) { m.hidden = true; });
    document.querySelectorAll(".card.menu-open").forEach(function (c) { c.classList.remove("menu-open"); });
  });
  var confirmOverlay = document.createElement("div");
  confirmOverlay.className = "confirm-overlay"; confirmOverlay.hidden = true;
  confirmOverlay.setAttribute("role", "alertdialog"); confirmOverlay.setAttribute("aria-modal", "true");
  confirmOverlay.innerHTML =
    '<div class="confirm-box">' +
    '<span class="confirm-ico">' + trashSvg + "</span>" +
    "<h3>Apagar este card?</h3>" +
    "<p>O card sai de todos os relatórios e do quadro investigativo. Os dados do scan continuam nos arquivos JSON, CSV e de auditoria.</p>" +
    '<div class="confirm-target"></div>' +
    '<div class="confirm-actions">' +
    '<button type="button" class="confirm-cancel">Cancelar</button>' +
    '<button type="button" class="confirm-delete">Sim, apagar card</button>' +
    "</div></div>";
  document.body.appendChild(confirmOverlay);
  var confirmTarget = confirmOverlay.querySelector(".confirm-target");
  var confirmCancel = confirmOverlay.querySelector(".confirm-cancel");
  var confirmDelete = confirmOverlay.querySelector(".confirm-delete");
  var confirmAction = null;
  function closeConfirm() { confirmOverlay.hidden = true; confirmAction = null; }
  confirmCancel.addEventListener("click", closeConfirm);
  confirmDelete.addEventListener("click", function () {
    var action = confirmAction; closeConfirm(); if (action) { action(); }
  });
  confirmOverlay.addEventListener("click", function (event) {
    if (event.target === confirmOverlay) { closeConfirm(); }
  });
  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && !confirmOverlay.hidden) { closeConfirm(); }
  });
  function confirmRemoveCard(card, action) {
    confirmTarget.textContent = (card.getAttribute("data-site") || "Card") +
      " · @" + (card.getAttribute("data-username") || "");
    confirmTarget.title = card.getAttribute("data-url") || "";
    confirmAction = action; confirmOverlay.hidden = false; confirmCancel.focus();
  }
  cards.forEach(function (card, i) {
    var id = card.getAttribute("data-card-id") || card.getAttribute("data-search") || String(i);
    if (!state[id] && state[card.getAttribute("data-search")]) { state[id] = state[card.getAttribute("data-search")]; }
    if (state[id] === "pinned") { card.classList.add("pinned"); }
    if (state[id] === "removed") { card.classList.add("removed"); }
    var pinDot = document.createElement("span"); pinDot.className = "pin"; card.appendChild(pinDot);
    var bar = document.createElement("div"); bar.className = "board-bar card-actions";
    var pin = document.createElement("button"); pin.className = "board-btn icon-btn pin-btn";
    var del = document.createElement("button"); del.className = "board-btn danger icon-btn";
    var menuWrap = document.createElement("span"); menuWrap.className = "card-menu-wrap";
    var menuBtn = document.createElement("button"); menuBtn.className = "icon-btn menu-btn";
    var menu = document.createElement("span"); menu.className = "card-menu"; menu.hidden = true;
    var plusSvg = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>';
    var checkSvg = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>';
    var dotsSvg = '<svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><circle cx="12" cy="5" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="12" cy="19" r="1.8"/></svg>';
    function label() {
      var on = card.classList.contains("pinned");
      pin.innerHTML = pinSvg + '<span class="pin-sign">' + (on ? checkSvg : plusSvg) + "</span>";
      pin.title = on ? "Remover do quadro investigativo" : "Adicionar ao quadro investigativo";
      pin.setAttribute("aria-label", pin.title); pin.setAttribute("aria-pressed", String(on));
      menu.innerHTML = "";
      var itemPin = document.createElement("button"); itemPin.className = "card-menu-item";
      itemPin.innerHTML = pinSvg + (on ? " Remover do quadro investigativo" : " Adicionar ao quadro investigativo");
      itemPin.addEventListener("click", function () { menu.hidden = true; pin.click(); });
      var itemCopy = document.createElement("button"); itemCopy.className = "card-menu-item";
      itemCopy.innerHTML = '<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="12" height="12" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg> Copiar URL';
      itemCopy.addEventListener("click", function () {
        menu.hidden = true;
        var copyBtn = card.querySelector(".copy-btn"); if (copyBtn) { copyBtn.click(); }
      });
      var itemDel = document.createElement("button"); itemDel.className = "card-menu-item danger";
      itemDel.innerHTML = trashSvg + " Apagar card de todos os relatórios";
      itemDel.addEventListener("click", function (event) {
        menu.hidden = true;
        del.dispatchEvent(new MouseEvent("click", { bubbles: true, shiftKey: Boolean(event.shiftKey) }));
      });
      menu.appendChild(itemPin); menu.appendChild(itemCopy); menu.appendChild(itemDel);
    }
    card._pinLabel = label; label();
    del.innerHTML = trashSvg; del.title = "Apagar card de todos os relatórios (Shift+clique apaga direto, sem perguntar)";
    del.setAttribute("aria-label", del.title);
    menuBtn.innerHTML = dotsSvg; menuBtn.title = "Opções do card";
    menuBtn.setAttribute("aria-label", "Opções do card"); menuBtn.setAttribute("aria-haspopup", "menu");
    menuBtn.addEventListener("click", function (event) {
      event.stopPropagation();
      document.querySelectorAll(".card-menu").forEach(function (m) { if (m !== menu) { m.hidden = true; } });
      document.querySelectorAll(".card.menu-open").forEach(function (c) { if (c !== card) { c.classList.remove("menu-open"); } });
      menu.hidden = !menu.hidden;
      card.classList.toggle("menu-open", !menu.hidden);
    });
    pin.addEventListener("click", function () {
      card.classList.toggle("pinned");
      state[id] = card.classList.contains("pinned") ? "pinned" : "";
      save(); label(); if (window.__invPinChanged) { window.__invPinChanged(card); } apply();
    });
    del.addEventListener("click", function (event) {
      var removeCard = function () {
        card.classList.add("removed"); card.classList.remove("pinned");
        state[id] = "removed"; save(); if (window.__invRemoved) { window.__invRemoved(card); } apply();
      };
      if (event && event.shiftKey) { removeCard(); return; }
      confirmRemoveCard(card, removeCard);
    });
    menuWrap.appendChild(menuBtn); menuWrap.appendChild(menu);
    bar.appendChild(pin); bar.appendChild(del); bar.appendChild(menuWrap);
    var urlRow = card.querySelector(".card-footer .urlrow");
    if (urlRow) { urlRow.appendChild(bar); }
    else { (card.querySelector(".card-footer") || card.querySelector(".body") || card).appendChild(bar); }
  });
  document.getElementById("boardPdf").addEventListener("click", function () {
    if (window.__invPdf) { window.__invPdf(); return; }
    document.body.classList.add("print-board"); window.print();
    setTimeout(function () { document.body.classList.remove("print-board"); }, 500);
  });
  document.getElementById("boardExport").addEventListener("click", function () {
    if (window.__invExport) { window.__invExport(); return; }
    var rows = cards.filter(function (c) { return c.classList.contains("pinned"); }).map(function (c) {
      var a = c.querySelector("a.platform");
      return { site: a ? a.textContent.trim() : "", url: a ? a.href : "", status: c.getAttribute("data-status") };
    });
    var blob = new Blob([JSON.stringify({ quadroInvestigativo: rows }, null, 2)], { type: "application/json" });
    var link = document.createElement("a");
    link.href = URL.createObjectURL(blob); link.download = "inv-" + rows.length + ".json"; link.click();
    URL.revokeObjectURL(link.href);
  });
/* ===== Quadro investigativo (base INV·BOARD) ===== */
  var invBoardEl = document.getElementById("invBoard");
  var invStage = document.getElementById("invStage");
  var invWorld = document.getElementById("invWorld");
  var invItemsEl = document.getElementById("invItems");
  var invLabelsEl = document.getElementById("invLabels");
  var invLinksEl = document.getElementById("invLinks");
  var invPalette = ["#cdb8ff", "#a8e6cf", "#ffc8a2", "#a8d8ff", "#ffb7d1", "#ff9b9b", "#fff0a8"];
  var invLinkPalette = ["#ff7ab8", "#a8d8ff", "#a8e6cf", "#cdb8ff", "#ffc8a2", "#fff0a8"];
  var invStatusColor = { found: "#22c55e", possible: "#a78bfa", blocked: "#eec17c",
    inconclusive: "#5fd0ff", notfound: "#6b7280", possiblenotfound: "#6b7280", error: "#f87171", invalid: "#f87171" };
  var invKey = "xravm13-quadro-board:" + location.pathname;
  var B = { items: [], links: [], view: { x: 36, y: 36, z: 1 } };
  var invHadSaved = false;
  try {
    var invSaved = JSON.parse(localStorage.getItem(invKey) || "null");
    if (invSaved && Array.isArray(invSaved.items) && Array.isArray(invSaved.links)) { B = invSaved; invHadSaved = true; }
  } catch (e) {}
  if (!B.view || typeof B.view.z !== "number") { B.view = { x: 36, y: 36, z: 1 }; }
  var invTool = "select", invLinkFrom = null, invSnapOn = false;
  var invSel = new Set(), invSelLink = null, invEditing = null, invMode = "achados";
  var invStyle = { mode: "curve", color: "#ff7ab8", dash: false, arrow: true, width: 2.5 };
  var invHist = [], invHistI = -1, invToastTimer = null;
  var invNodes = new Map();

  function invUid() { return "i" + Date.now().toString(36) + Math.random().toString(36).slice(2, 8); }
  function invEsc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
    return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function invSafeUrl(u) { return /^https?:\/\//i.test(String(u || "")) ? String(u) : ""; }
  function invItem(id) { return B.items.find(function (i) { return i.id === id; }); }
  function invCardId(card, i) { return card.getAttribute("data-card-id") || card.getAttribute("data-search") || String(i); }
  function invToast(msg) {
    var t = document.getElementById("invToast");
    t.textContent = msg; t.classList.add("on");
    clearTimeout(invToastTimer);
    invToastTimer = setTimeout(function () { t.classList.remove("on"); }, 2600);
  }
  function invSave() {
    try { localStorage.setItem(invKey, JSON.stringify(B)); } catch (e) { invToast("Não foi possível salvar no navegador"); }
  }
  function invSnapshot() { return JSON.stringify([B.items, B.links]); }
  function invTrack() {
    var s = invSnapshot();
    if (invHist[invHistI] === s) { return; }
    invHist = invHist.slice(0, invHistI + 1);
    invHist.push(s);
    if (invHist.length > 80) { invHist.shift(); }
    invHistI = invHist.length - 1;
    invHistButtons();
  }
  function invHistButtons() {
    document.getElementById("invUndo").disabled = invHistI <= 0;
    document.getElementById("invRedo").disabled = invHistI >= invHist.length - 1;
  }
  function invTravel(dir) {
    var i = invHistI + dir;
    if (i < 0 || i >= invHist.length) { invToast(dir < 0 ? "Nada para desfazer" : "Nada para refazer"); return; }
    invHistI = i;
    var pair = JSON.parse(invHist[i]);
    B.items = pair[0]; B.links = pair[1];
    invSel.clear(); invSelLink = null; invEditing = null;
    invSyncPinnedFromBoard();
    invSave(); invRender(); invHistButtons();
    invToast(dir < 0 ? "Desfeito" : "Refeito");
  }
  function invProfileFromCard(card) {
    var a = card.querySelector("a.platform");
    var img = card.querySelector("img.avatar");
    var display = card.querySelector(".display");
    return {
      site: card.getAttribute("data-site") || (a ? a.textContent.trim() : ""),
      status: card.getAttribute("data-status") || "",
      confidence: Number(card.getAttribute("data-conf") || 0),
      category: card.getAttribute("data-category") || "",
      username: card.getAttribute("data-username") || "",
      title: display ? display.textContent.trim() : "",
      url: invSafeUrl(card.getAttribute("data-url") || (a ? a.href : "")),
      photo: img ? invSafeUrl(img.getAttribute("src")) : ""
    };
  }
  function invCols() {
    var w = invStage.getBoundingClientRect().width || 1200;
    return Math.max(1, Math.min(4, Math.floor(w / 310)));
  }
  function invFreeSpot(w, h) {
    for (var row = 0; row < 60; row++) {
      for (var col = 0; col < invCols(); col++) {
        var x = col * 300, y = row * 240;
        var clash = B.items.some(function (i) {
          return i.type !== "frame" && x < i.x + (i.w || 260) + 24 && x + w + 24 > i.x &&
            y < i.y + (i.h || 190) + 24 && y + h + 24 > i.y;
        });
        if (!clash) { return { x: x, y: y }; }
      }
    }
    return { x: B.items.length * 28, y: B.items.length * 28 };
  }
  function invAddProfile(card, at) {
    var cid = invCardId(card, cards.indexOf(card));
    if (B.items.some(function (i) { return i.type === "card" && i.cardId === cid; })) { return null; }
    var p = invProfileFromCard(card);
    var spot = at || invFreeSpot(262, 200);
    var it = { id: invUid(), type: "card", cardId: cid, x: spot.x, y: spot.y, w: 262,
      status: p.status, confidence: p.confidence, category: p.category, url: p.url, obs: "",
      card: { name: p.title, user: p.username, net: p.site.toLowerCase(), netId: "", loc: "", bio: "",
        email: "", photo: p.photo, extras: [], tools: [], obs: "", joined: "", renames: "",
        oldUsers: [], group: p.category } };
    B.items.push(it);
    return it;
  }
  function invRemoveItem(id, silent) {
    B.items = B.items.filter(function (i) { return i.id !== id; });
    B.links = B.links.filter(function (l) { return l.a !== id && l.b !== id; });
    invSel.delete(id);
    if (!silent) { invTrack(); invSave(); invRender(); }
  }
  function invSyncPinnedFromBoard() {
    var pinnedIds = new Set(B.items.filter(function (i) { return i.type === "card"; })
      .map(function (i) { return i.cardId; }));
    cards.forEach(function (card, i) {
      var cid = invCardId(card, i);
      if (card.classList.contains("removed")) { return; }
      var on = pinnedIds.has(cid);
      card.classList.toggle("pinned", on);
      state[cid] = on ? "pinned" : "";
      if (card._pinLabel) { card._pinLabel(); }
    });
    save();
    invUpdateCount();
  }
  function invDeleteSelected(everywhere) {
    if (invSelLink) {
      B.links = B.links.filter(function (l) { return l.id !== invSelLink; });
      invSelLink = null;
      invTrack(); invSave(); invRender(); invToast("Conexão excluída");
      return;
    }
    var items = B.items.filter(function (i) { return invSel.has(i.id); });
    if (!items.length) { return; }
    var cardItems = items.filter(function (i) { return i.type === "card"; });
    items.slice().forEach(function (i) { invRemoveItem(i.id, true); });
    if (everywhere && cardItems.length) {
      cardItems.forEach(function (one) {
        var card = cards.find(function (c, i) { return invCardId(c, i) === one.cardId; });
        if (card) {
          card.classList.add("removed"); card.classList.remove("pinned");
          state[one.cardId] = "removed";
          if (card._pinLabel) { card._pinLabel(); }
        }
      });
      save(); apply();
    } else {
      invSyncPinnedFromBoard();
    }
    invSel.clear();
    invTrack(); invSave(); invRender();
    invToast(everywhere && cardItems.length
      ? "Card removido de todas as abas"
      : items.length > 1 ? items.length + " itens removidos do quadro"
      : cardItems.length ? "Card removido do quadro" : "Item excluído");
  }
  function invUpdateCount() {
    var n = cards.filter(function (c) { return c.classList.contains("pinned") && !c.classList.contains("removed"); }).length;
    var btn = document.querySelector('.filter[data-filter="quadro"] .cnt');
    if (btn) { btn.textContent = String(n).padStart(2, "0"); }
    var notes = B.items.filter(function (i) { return i.type !== "card"; }).length;
    document.getElementById("invStats").innerHTML =
      "<b>" + n + "</b> card(s) · <b>" + notes + "</b> elemento(s) · <b>" + B.links.length + "</b> conexão(ões)";
  }
  window.__invPinChanged = function (card) {
    if (card.classList.contains("pinned")) {
      var it = invAddProfile(card);
      if (it) { invToast("Card adicionado ao quadro"); }
    } else {
      var cid = invCardId(card, cards.indexOf(card));
      var found = B.items.find(function (i) { return i.type === "card" && i.cardId === cid; });
      if (found) { invRemoveItem(found.id, true); }
      invToast("Card removido do quadro");
    }
    invTrack(); invSave(); invRender();
  };
  window.__invRemoved = function (card) {
    var cid = invCardId(card, cards.indexOf(card));
    var found = B.items.find(function (i) { return i.type === "card" && i.cardId === cid; });
    if (found) { invRemoveItem(found.id, true); }
    invTrack(); invSave(); invRender();
  };
  window.__invSync = function (current) {
    invMode = current;
    var on = current === "quadro";
    document.body.classList.toggle("inv-mode", on);
    invBoardEl.hidden = !on;
    document.getElementById("grid").style.display = on ? "none" : "";
    if (on) {
      document.getElementById("empty").style.display = "none";
      invRender();
      if (!invBoardEl._fitted) { invBoardEl._fitted = true; invFit(); }
      else if (B.items.length) {
        var r = invStage.getBoundingClientRect(), v = B.view;
        var anyVisible = B.items.some(function (it) {
          var b = invRect(it);
          var x = b.x * v.z + v.x, y = b.y * v.z + v.y;
          return x + b.w * v.z > 0 && y + b.h * v.z > 0 && x < r.width && y < r.height;
        });
        if (!anyVisible) { invFit(); }
      }
    }
    invUpdateCount();
  };

  function invRect(it) {
    var n = invNodes.get(it.id);
    return { x: it.x, y: it.y, w: n ? n.offsetWidth : (it.w || 260), h: n ? n.offsetHeight : (it.h || 180) };
  }
  function invEdge(r, tx, ty) {
    var cx = r.x + r.w / 2, cy = r.y + r.h / 2, dx = tx - cx, dy = ty - cy;
    var s = Math.min(dx ? r.w / 2 / Math.abs(dx) : Infinity, dy ? r.h / 2 / Math.abs(dy) : Infinity);
    return [cx + dx * Math.min(s, 1), cy + dy * Math.min(s, 1)];
  }
  function invAnchors(a, b, mode) {
    var ax = a.x + a.w / 2, ay = a.y + a.h / 2, bx = b.x + b.w / 2, by = b.y + b.h / 2;
    if (mode !== "curve" && mode !== "elbow") { return { p1: invEdge(a, bx, by), p2: invEdge(b, ax, ay) }; }
    var h = Math.abs(bx - ax) >= Math.abs(by - ay);
    if (h) { return { h: h, p1: [bx >= ax ? a.x + a.w : a.x, ay], p2: [bx >= ax ? b.x : b.x + b.w, by] }; }
    return { h: h, p1: [ax, by >= ay ? a.y + a.h : a.y], p2: [bx, by >= ay ? b.y : b.y + b.h] };
  }
  function invLinkPath(a, b, mode) {
    var an = invAnchors(a, b, mode), p1 = an.p1, p2 = an.p2;
    var dx = p2[0] - p1[0], dy = p2[1] - p1[1];
    var d = "M" + p1[0] + " " + p1[1] + "L" + p2[0] + " " + p2[1];
    if (mode === "curve") {
      d = an.h ? "M" + p1[0] + " " + p1[1] + "C" + (p1[0] + dx / 2) + " " + p1[1] + " " +
          (p2[0] - dx / 2) + " " + p2[1] + " " + p2[0] + " " + p2[1]
        : "M" + p1[0] + " " + p1[1] + "C" + p1[0] + " " + (p1[1] + dy / 2) + " " +
          p2[0] + " " + (p2[1] - dy / 2) + " " + p2[0] + " " + p2[1];
    }
    if (mode === "elbow") {
      d = an.h ? "M" + p1[0] + " " + p1[1] + "H" + (p1[0] + dx / 2) + "V" + p2[1] + "H" + p2[0]
        : "M" + p1[0] + " " + p1[1] + "V" + (p1[1] + dy / 2) + "H" + p2[0] + "V" + p2[1];
    }
    return { d: d, mid: [(p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2] };
  }
  function invDrawLinks() {
    var defs = "", paths = "", labels = "";
    B.links.forEach(function (l, idx) {
      var ia = invItem(l.a), ib = invItem(l.b);
      if (!ia || !ib) { return; }
      var geo = invLinkPath(invRect(ia), invRect(ib), l.mode || "curve");
      var color = /^#[0-9a-f]{6}$/i.test(l.color || "") ? l.color : "#ff7ab8";
      var marker = "";
      if (l.arrow !== false) {
        defs += '<marker id="invArr' + idx + '" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="' + color + '"/></marker>';
        marker = ' marker-end="url(#invArr' + idx + ')"';
      }
      var sel = invSelLink === l.id;
      paths += '<path class="hit" data-link="' + invEsc(l.id) + '" d="' + geo.d + '" fill="none" stroke="transparent" stroke-width="16"/>' +
        '<path d="' + geo.d + '" fill="none" stroke="' + color + '" stroke-width="' + (sel ? 4 : (l.width || 2.5)) +
        '" stroke-linecap="round"' + (l.dash ? ' stroke-dasharray="7 6"' : "") + marker +
        (sel ? ' style="filter:drop-shadow(0 0 6px ' + color + ')"' : "") + "/>";
      if (l.label) {
        labels += '<div class="inv-link-label' + (sel ? " sel" : "") + '" data-link="' + invEsc(l.id) +
          '" style="left:' + geo.mid[0] + "px;top:" + geo.mid[1] + 'px" title="Clique para selecionar a conexão">' +
          invEsc(l.label) + "</div>";
      }
    });
    invLinksEl.innerHTML = "<defs>" + defs + "</defs>" + paths;
    invLabelsEl.innerHTML = labels;
    invLinksEl.querySelectorAll("path.hit").forEach(function (p) {
      p.addEventListener("pointerdown", function (e) {
        e.stopPropagation();
        invSelectLink(p.getAttribute("data-link"));
      });
    });
    invLabelsEl.querySelectorAll(".inv-link-label").forEach(function (el) {
      el.addEventListener("pointerdown", function (e) {
        e.stopPropagation();
        invSelectLink(el.getAttribute("data-link"));
      });
      el.addEventListener("dblclick", function (e) {
        e.stopPropagation();
        invEditLinkLabel(el.getAttribute("data-link"));
      });
    });
  }
  function invItemHtml(it) {
    var editing = invEditing === it.id;
    if (it.type === "card") {
      var c = it.card || {};
      var st = it.status || "";
      var color = invStatusColor[st] || "#2ee6a6";
      var ava = c.photo && invSafeUrl(c.photo)
        ? '<span class="inv-ava"><img src="' + invEsc(c.photo) + '" alt="" loading="lazy" referrerpolicy="no-referrer"></span>'
        : '<span class="inv-ava">' + invEsc((c.net || "?").slice(0, 1).toUpperCase()) + "</span>";
      return '<span class="inv-pin"></span><div class="inv-p-head">' + ava +
        '<span class="inv-p-site">' + invEsc(c.net || "perfil") + '</span>' +
        '<span class="inv-p-badge">' + invEsc(st) + " " + invEsc(it.confidence || 0) + "%</span></div>" +
        '<div class="inv-p-name">' + invEsc(c.name || c.net || "") + "</div>" +
        '<div class="inv-p-handle">@' + invEsc(c.user || "") + (it.category ? " · " + invEsc(it.category) : "") + "</div>" +
        '<div class="inv-p-conf"><i style="width:' + Math.max(0, Math.min(100, it.confidence || 0)) + '%"></i></div>' +
        '<div class="inv-p-meta"><span><b>' + invEsc(it.confidence || 0) + "%</b> confiança</span><span>" + invEsc(st) + "</span></div>" +
        (it.url ? '<a class="inv-p-url" href="' + invEsc(it.url) + '" target="_blank" rel="noopener noreferrer">' + invEsc(it.url) + "</a>" : "") +
        (editing
          ? '<textarea class="inv-edit" data-edit="' + invEsc(it.id) + '" placeholder="Observação da investigação...">' + invEsc(it.obs || "") + "</textarea>"
          : (it.obs ? '<div class="inv-p-obs">' + invEsc(it.obs) + "</div>" : ""));
    }
    if (it.type === "frame") {
      return editing
        ? '<textarea class="inv-edit" data-edit="' + invEsc(it.id) + '">' + invEsc(it.text || "Zona") + "</textarea>"
        : '<span class="inv-frame-label">' + invEsc(it.text || "Zona") + "</span>";
    }
    return editing
      ? '<textarea class="inv-edit" data-edit="' + invEsc(it.id) + '">' + invEsc(it.text || "") + "</textarea>"
      : invEsc(it.text || "").replace(/\n/g, "<br>");
  }
  function invRender() {
    invItemsEl.innerHTML = "";
    invNodes.clear();
    var ordered = B.items.slice().sort(function (a, b) {
      return (a.type === "frame" ? 0 : 1) - (b.type === "frame" ? 0 : 1);
    });
    ordered.forEach(function (it) {
      var d = document.createElement("div");
      d.className = "inv-item " + (it.type === "card" ? "inv-profile" : it.type === "note" ? "inv-note"
        : it.type === "node" ? "inv-node" : "inv-frame");
      d.dataset.id = it.id;
      d.tabIndex = 0;
      d.style.left = it.x + "px";
      d.style.top = it.y + "px";
      if (it.w) { d.style.width = it.w + "px"; }
      if (it.h && it.type !== "card") { d.style.minHeight = it.h + "px"; if (it.type === "frame") { d.style.height = it.h + "px"; } }
      if (it.type === "card") { d.style.setProperty("--status", invStatusColor[it.status] || "#2ee6a6"); }
      if ((it.type === "note" || it.type === "node") && /^#[0-9a-f]{6}$/i.test(it.color || "")) {
        d.style.background = it.color;
      }
      if (invSel.has(it.id)) { d.classList.add("sel"); }
      if (invLinkFrom === it.id) { d.classList.add("link-src"); }
      d.innerHTML = invItemHtml(it) + '<span class="inv-rz" data-rz="' + invEsc(it.id) + '" title="Redimensionar"></span>';
      invItemsEl.appendChild(d);
      invNodes.set(it.id, d);
      invBindItem(d, it);
    });
    var ed = invItemsEl.querySelector("[data-edit]");
    if (ed) {
      ed.focus();
      ed.setSelectionRange(ed.value.length, ed.value.length);
      ed.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
      ed.addEventListener("input", function () {
        var item = invItem(ed.getAttribute("data-edit"));
        if (!item) { return; }
        if (item.type === "card") { item.obs = ed.value; if (item.card) { item.card.obs = ed.value; } }
        else { item.text = ed.value; }
        invSave();
      });
      ed.addEventListener("blur", function () { invCommitEdit(ed); });
      ed.addEventListener("keydown", function (e) {
        e.stopPropagation();
        if (e.key === "Escape") { invEditing = null; invRender(); }
        if (e.key === "Enter" && (e.ctrlKey || e.metaKey)) { ed.blur(); }
      });
    }
    document.getElementById("invEmpty").hidden = B.items.length > 0;
    invApplyView();
    invDrawLinks();
    invSelbar();
    invUpdateCount();
    invMini();
  }
  function invCommitEdit(ed) {
    var it = invItem(ed.getAttribute("data-edit"));
    if (!it || invEditing !== it.id) { return; }
    var v = ed.value.trim();
    if (it.type === "card") { it.obs = v; if (it.card) { it.card.obs = v; } }
    else { it.text = v || (it.type === "frame" ? "Zona" : it.type === "node" ? "Ideia" : "Nota"); }
    invEditing = null;
    invTrack(); invSave(); invRender();
  }

  function invApplyView() {
    var v = B.view;
    invWorld.style.transform = "translate(" + v.x + "px," + v.y + "px) scale(" + v.z + ")";
    invStage.style.setProperty("--gx", (v.x % 24) + "px");
    invStage.style.setProperty("--gy", (v.y % 24) + "px");
    document.getElementById("invZoomLabel").textContent = Math.round(v.z * 100) + "%";
    invMini();
  }
  function invZoomAt(f, cx, cy) {
    var v = B.view;
    var z = Math.min(2.5, Math.max(0.2, v.z * f));
    v.x = cx - (cx - v.x) * (z / v.z);
    v.y = cy - (cy - v.y) * (z / v.z);
    v.z = z;
    invApplyView(); invSave();
  }
  function invZoomCenter(f) {
    var r = invStage.getBoundingClientRect();
    invZoomAt(f, r.width / 2, r.height / 2);
  }
  function invBounds() {
    if (!B.items.length) { return null; }
    var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9;
    B.items.forEach(function (it) {
      var r = invRect(it);
      x1 = Math.min(x1, r.x); y1 = Math.min(y1, r.y);
      x2 = Math.max(x2, r.x + r.w); y2 = Math.max(y2, r.y + r.h);
    });
    return { x1: x1, y1: y1, x2: x2, y2: y2, w: x2 - x1, h: y2 - y1 };
  }
  function invFit() {
    var b = invBounds();
    if (!b) { B.view = { x: 36, y: 36, z: 1 }; invApplyView(); invSave(); return; }
    var r = invStage.getBoundingClientRect();
    if (!r.width) { return; }
    var z = Math.min(1.25, Math.max(0.2, Math.min((r.width - 72) / b.w, (r.height - 72) / b.h)));
    B.view = { z: z, x: (r.width - b.w * z) / 2 - b.x1 * z, y: (r.height - b.h * z) / 2 - b.y1 * z };
    invApplyView(); invSave();
  }
  function invFocusItem(it) {
    var r = invStage.getBoundingClientRect(), rect = invRect(it);
    B.view.x = r.width / 2 - (rect.x + rect.w / 2) * B.view.z;
    B.view.y = r.height / 2 - (rect.y + rect.h / 2) * B.view.z;
    invApplyView(); invSave();
  }
  function invSelect(id, additive) {
    invSelLink = null;
    if (!additive) { invSel.clear(); }
    if (id) {
      if (additive && invSel.has(id)) { invSel.delete(id); } else { invSel.add(id); }
    }
    invRender();
  }
  function invSelectLink(id) {
    invSel.clear();
    invSelLink = id;
    invRender();
  }
  function invSelBtn(label, fn, danger) {
    var b = document.createElement("button");
    b.type = "button";
    b.className = "inv-btn" + (danger ? " danger" : "");
    b.textContent = label;
    b.addEventListener("click", fn);
    return b;
  }
  function invSelbar() {
    var bar = document.getElementById("invSelbar");
    bar.innerHTML = "";
    var link = B.links.find(function (l) { return l.id === invSelLink; });
    if (link) {
      bar.append(
        invSelBtn("Rótulo", function () { invEditLinkLabel(link.id); }),
        invSelBtn("Tipo: " + ({ straight: "reta", curve: "curva", elbow: "ortogonal" }[link.mode] || "curva"), function () {
          link.mode = link.mode === "curve" ? "straight" : link.mode === "straight" ? "elbow" : "curve";
          invTrack(); invSave(); invRender();
        }),
        invSelBtn(link.dash ? "Linha cheia" : "Tracejada", function () {
          link.dash = !link.dash; invTrack(); invSave(); invRender();
        }),
        invSelBtn(link.arrow === false ? "Com seta" : "Sem seta", function () {
          link.arrow = link.arrow === false; invTrack(); invSave(); invRender();
        }),
        invSelBtn("Excluir conexão", function () {
          B.links = B.links.filter(function (l) { return l.id !== link.id; });
          invSelLink = null; invTrack(); invSave(); invRender(); invToast("Conexão excluída");
        }, true)
      );
      bar.classList.add("on");
      return;
    }
    if (!invSel.size) { bar.classList.remove("on"); return; }
    var items = B.items.filter(function (i) { return invSel.has(i.id); });
    var one = items.length === 1 ? items[0] : null;
    if (one && one.type !== "card") {
      bar.append(invSelBtn("Editar texto", function () { invEditing = one.id; invRender(); }));
      invPalette.forEach(function (color) {
        if (one.type === "frame") { return; }
        var dot = document.createElement("button");
        dot.type = "button"; dot.className = "inv-dot"; dot.style.background = color;
        dot.title = "Cor"; dot.setAttribute("aria-label", "Cor " + color);
        dot.setAttribute("aria-pressed", String(one.color === color));
        dot.addEventListener("click", function () {
          one.color = color; invTrack(); invSave(); invRender();
        });
        bar.append(dot);
      });
    }
    if (one && one.type === "card") {
      bar.append(
        invSelBtn(one.obs ? "Editar observação" : "Adicionar observação", function () {
          invEditing = one.id; invRender();
        }),
        invSelBtn("Remover do quadro", function () {
          var card = cards.find(function (c, i) { return invCardId(c, i) === one.cardId; });
          invRemoveItem(one.id, true);
          if (card) {
            card.classList.remove("pinned"); state[one.cardId] = ""; save();
            if (card._pinLabel) { card._pinLabel(); }
          }
          invTrack(); invSave(); invRender(); invToast("Card removido do quadro");
        }),
        invSelBtn("Remover card", function () {
          var card = cards.find(function (c, i) { return invCardId(c, i) === one.cardId; });
          invRemoveItem(one.id, true);
          if (card) {
            card.classList.add("removed"); card.classList.remove("pinned");
            state[one.cardId] = "removed"; save();
            if (card._pinLabel) { card._pinLabel(); }
          }
          invTrack(); invSave(); invRender(); apply();
          invToast("Card removido de todas as abas");
        }, true)
      );
    }
    if (!(one && one.type === "card")) {
      bar.append(
        invSelBtn("Duplicar", function () { invDuplicate(items); }),
        invSelBtn(items.length > 1 ? "Excluir " + items.length + " itens" : "Excluir", function () {
          items.slice().forEach(function (i) { invRemoveItem(i.id, true); });
          invTrack(); invSave(); invRender(); invToast("Item(ns) excluído(s)");
        }, true)
      );
    }
    bar.append(invSelBtn("Conectar a partir daqui", function () {
      if (one) { invSetTool("link"); invLinkFrom = one.id; invHint("Conectar: toque no elemento de destino"); invRender(); }
      else { invToast("Selecione um único item para conectar"); }
    }));
    bar.classList.add("on");
  }
  function invDuplicate(items) {
    var map = {}, added = [];
    items.forEach(function (it) {
      if (it.type === "card") { return; }
      var copy = JSON.parse(JSON.stringify(it));
      copy.id = invUid(); copy.x += 28; copy.y += 28;
      map[it.id] = copy.id;
      B.items.push(copy); added.push(copy.id);
    });
    B.links.slice().forEach(function (l) {
      if (map[l.a] && map[l.b]) {
        var nl = JSON.parse(JSON.stringify(l));
        nl.id = invUid(); nl.a = map[l.a]; nl.b = map[l.b];
        B.links.push(nl);
      }
    });
    if (!added.length) { invToast("Cards do scan não duplicam: use nota ou nó"); return; }
    invSel = new Set(added);
    invTrack(); invSave(); invRender();
  }
  function invEditLinkLabel(id) {
    var link = B.links.find(function (l) { return l.id === id; });
    if (!link) { return; }
    var bar = document.getElementById("invSelbar");
    bar.innerHTML = "";
    var input = document.createElement("input");
    input.className = "inv-select";
    input.style.minWidth = "210px";
    input.placeholder = "Rótulo da conexão (ex.: mesmo e-mail)";
    input.value = link.label || "";
    input.setAttribute("aria-label", "Rótulo da conexão");
    var ok = invSelBtn("Salvar rótulo", function () {
      link.label = input.value.trim();
      invTrack(); invSave(); invRender();
    });
    input.addEventListener("keydown", function (e) {
      e.stopPropagation();
      if (e.key === "Enter") { ok.click(); }
      if (e.key === "Escape") { invRender(); }
    });
    bar.append(input, ok, invSelBtn("Cancelar", function () { invRender(); }));
    bar.classList.add("on");
    input.focus(); input.select();
  }
  function invHint(text) {
    var h = document.getElementById("invHint");
    if (!text) { h.classList.remove("on"); return; }
    document.getElementById("invHintText").textContent = text;
    h.classList.add("on");
  }
  function invSetTool(tool) {
    invTool = tool;
    invLinkFrom = null;
    document.getElementById("invToolSelect").setAttribute("aria-pressed", String(tool === "select"));
    document.getElementById("invToolLink").setAttribute("aria-pressed", String(tool === "link"));
    invStage.classList.toggle("connecting", tool === "link");
    invHint(tool === "link" ? "Conectar: toque no elemento de origem" : "");
  }
  function invLinkClick(it) {
    if (!invLinkFrom) {
      invLinkFrom = it.id;
      invHint("Conectar: toque no elemento de destino");
      invRender();
      return;
    }
    if (invLinkFrom === it.id) { invToast("Escolha outro elemento como destino"); return; }
    var dup = B.links.some(function (l) {
      return (l.a === invLinkFrom && l.b === it.id) || (l.a === it.id && l.b === invLinkFrom);
    });
    if (dup) { invToast("Esses elementos já estão conectados"); }
    else {
      B.links.push({ id: invUid(), a: invLinkFrom, b: it.id, label: "",
        color: invStyle.color, width: invStyle.width, dash: invStyle.dash,
        arrow: invStyle.arrow, mode: invStyle.mode });
      invToast("Conexão criada: 2 cliques nela para rotular");
      invTrack(); invSave();
    }
    invLinkFrom = null;
    invSetTool("select");
    invRender();
  }

  var invPointers = new Map();
  var invDrag = null, invPan = null, invMarquee = null, invResize = null, invPinch = null;
  function invSnapVal(v) { return invSnapOn ? Math.round(v / 24) * 24 : v; }
  function invBindItem(d, it) {
    d.addEventListener("dblclick", function (e) {
      if (e.target.closest("a,textarea")) { return; }
      e.preventDefault();
      invEditing = it.id;
      invSel = new Set([it.id]); invSelLink = null;
      invRender();
    });
    d.addEventListener("keydown", function (e) {
      if (e.target.closest("textarea,input")) { return; }
      var step = e.shiftKey ? 24 : 4, moved = true;
      if (e.key === "ArrowLeft") { it.x -= step; }
      else if (e.key === "ArrowRight") { it.x += step; }
      else if (e.key === "ArrowUp") { it.y -= step; }
      else if (e.key === "ArrowDown") { it.y += step; }
      else { moved = false; }
      if (moved) {
        e.preventDefault();
        invSel = new Set([it.id]);
        invTrack(); invSave(); invRender();
        var n = invNodes.get(it.id); if (n) { n.focus(); }
      }
      if (e.key === "Enter") { e.preventDefault(); invEditing = it.id; invRender(); }
    });
    d.addEventListener("pointerdown", function (e) {
      if (e.button !== undefined && e.button !== 0) { return; }
      if (e.target.closest("a,textarea,.inv-rz")) { return; }
      e.stopPropagation();
      invStage.focus({ preventScroll: true });
      if (invTool === "link") { invLinkClick(it); return; }
      if (e.shiftKey) { invSelect(it.id, true); return; }
      if (!invSel.has(it.id)) { invSel = new Set([it.id]); invSelLink = null; }
      var starts = {};
      B.items.forEach(function (i) { if (invSel.has(i.id)) { starts[i.id] = { x: i.x, y: i.y }; } });
      // Ctrl+arrastar uma zona move junto tudo que está dentro dela
      // (centro do item dentro do retângulo da zona).
      if (e.ctrlKey && it.type === "frame") {
        var fw = it.w || 440, fh = it.h || 300, inside = 0;
        B.items.forEach(function (i) {
          if (i.id === it.id || starts[i.id]) { return; }
          var cx = i.x + (i.w || 260) / 2, cy = i.y + (i.h || 120) / 2;
          if (cx >= it.x && cx <= it.x + fw && cy >= it.y && cy <= it.y + fh) {
            starts[i.id] = { x: i.x, y: i.y }; inside++;
          }
        });
        if (inside) { invToast("Zona + " + inside + (inside === 1 ? " item" : " itens") + " dentro dela"); }
      }
      invDrag = { id: it.id, sx: e.clientX, sy: e.clientY, starts: starts, moved: false };
      try { d.setPointerCapture(e.pointerId); } catch (err) {}
      invRenderSelectionOnly();
    });
    d.addEventListener("pointermove", function (e) {
      if (!invDrag || invDrag.id !== it.id) { return; }
      var dx = (e.clientX - invDrag.sx) / B.view.z;
      var dy = (e.clientY - invDrag.sy) / B.view.z;
      if (Math.abs(dx) + Math.abs(dy) > 2) { invDrag.moved = true; }
      Object.keys(invDrag.starts).forEach(function (id) {
        var item = invItem(id), node = invNodes.get(id);
        if (!item || !node) { return; }
        item.x = invSnapVal(invDrag.starts[id].x + dx);
        item.y = invSnapVal(invDrag.starts[id].y + dy);
        node.style.left = item.x + "px";
        node.style.top = item.y + "px";
      });
      invDrawLinks();
      invMini();
    });
    function endDrag() {
      if (!invDrag || invDrag.id !== it.id) { return; }
      var moved = invDrag.moved;
      invDrag = null;
      if (moved) { invTrack(); invSave(); }
      invRender();
    }
    d.addEventListener("pointerup", endDrag);
    d.addEventListener("pointercancel", endDrag);
    var rz = d.querySelector(".inv-rz");
    if (rz) {
      rz.addEventListener("pointerdown", function (e) {
        e.stopPropagation(); e.preventDefault();
        invResize = { id: it.id, sx: e.clientX, sy: e.clientY, w: it.w || d.offsetWidth, h: it.h || d.offsetHeight };
        try { rz.setPointerCapture(e.pointerId); } catch (err) {}
      });
      rz.addEventListener("pointermove", function (e) {
        if (!invResize || invResize.id !== it.id) { return; }
        it.w = Math.max(it.type === "frame" ? 220 : 140,
          invSnapVal(invResize.w + (e.clientX - invResize.sx) / B.view.z));
        if (it.type !== "card") {
          it.h = Math.max(it.type === "frame" ? 150 : 64,
            invSnapVal(invResize.h + (e.clientY - invResize.sy) / B.view.z));
        }
        d.style.width = it.w + "px";
        if (it.type === "frame") { d.style.height = it.h + "px"; }
        else if (it.h) { d.style.minHeight = it.h + "px"; }
        invDrawLinks(); invMini();
      });
      function endRz() {
        if (!invResize || invResize.id !== it.id) { return; }
        invResize = null;
        invTrack(); invSave(); invRender();
      }
      rz.addEventListener("pointerup", endRz);
      rz.addEventListener("pointercancel", endRz);
    }
  }
  function invRenderSelectionOnly() {
    invNodes.forEach(function (node, id) {
      node.classList.toggle("sel", invSel.has(id));
      node.classList.toggle("link-src", invLinkFrom === id);
    });
    invSelbar();
  }
  invStage.addEventListener("pointerdown", function (e) {
    if (e.target.closest(".inv-item,.inv-selbar,.inv-find,.inv-hint,.inv-mini,.inv-empty button")) { return; }
    if (e.button !== undefined && e.button !== 0) { return; }
    invPointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    try { invStage.setPointerCapture(e.pointerId); } catch (err) {}
    if (invPointers.size === 2) {
      var pts = Array.from(invPointers.values());
      invPinch = { d: Math.hypot(pts[0].x - pts[1].x, pts[0].y - pts[1].y),
        cx: (pts[0].x + pts[1].x) / 2, cy: (pts[0].y + pts[1].y) / 2, view: Object.assign({}, B.view) };
      invPan = null; invMarquee = null;
      return;
    }
    if (e.shiftKey) {
      var r = invStage.getBoundingClientRect();
      invMarquee = { sx: e.clientX - r.left, sy: e.clientY - r.top, el: document.createElement("div") };
      invMarquee.el.className = "inv-marquee";
      invStage.appendChild(invMarquee.el);
      return;
    }
    invPan = { sx: e.clientX, sy: e.clientY, vx: B.view.x, vy: B.view.y, moved: false };
    invStage.classList.add("panning");
  });
  invStage.addEventListener("pointermove", function (e) {
    if (invPointers.has(e.pointerId)) { invPointers.set(e.pointerId, { x: e.clientX, y: e.clientY }); }
    if (invPinch && invPointers.size === 2) {
      var pts = Array.from(invPointers.values());
      var d = Math.hypot(pts[0].x - pts[1].x, pts[0].y - pts[1].y);
      var r = invStage.getBoundingClientRect();
      var cx = (pts[0].x + pts[1].x) / 2 - r.left, cy = (pts[0].y + pts[1].y) / 2 - r.top;
      var ocx = invPinch.cx - r.left, ocy = invPinch.cy - r.top;
      var z = Math.min(2.5, Math.max(0.2, invPinch.view.z * (d / Math.max(1, invPinch.d))));
      B.view.z = z;
      B.view.x = cx - (ocx - invPinch.view.x) * (z / invPinch.view.z);
      B.view.y = cy - (ocy - invPinch.view.y) * (z / invPinch.view.z);
      invApplyView();
      return;
    }
    if (invMarquee) {
      var rr = invStage.getBoundingClientRect();
      var x = e.clientX - rr.left, y = e.clientY - rr.top;
      var x1 = Math.min(invMarquee.sx, x), y1 = Math.min(invMarquee.sy, y);
      var x2 = Math.max(invMarquee.sx, x), y2 = Math.max(invMarquee.sy, y);
      Object.assign(invMarquee.el.style, { left: x1 + "px", top: y1 + "px",
        width: (x2 - x1) + "px", height: (y2 - y1) + "px" });
      var wx1 = (x1 - B.view.x) / B.view.z, wy1 = (y1 - B.view.y) / B.view.z;
      var wx2 = (x2 - B.view.x) / B.view.z, wy2 = (y2 - B.view.y) / B.view.z;
      invSel = new Set(B.items.filter(function (it) {
        var b = invRect(it);
        return b.x < wx2 && b.x + b.w > wx1 && b.y < wy2 && b.y + b.h > wy1;
      }).map(function (i) { return i.id; }));
      invSelLink = null;
      invRenderSelectionOnly();
      return;
    }
    if (invPan) {
      var dx = e.clientX - invPan.sx, dy = e.clientY - invPan.sy;
      if (Math.abs(dx) + Math.abs(dy) > 3) { invPan.moved = true; }
      B.view.x = invPan.vx + dx;
      B.view.y = invPan.vy + dy;
      invApplyView();
    }
  });
  function invStageEnd(e) {
    invPointers.delete(e.pointerId);
    if (invPinch && invPointers.size < 2) { invPinch = null; invSave(); }
    if (invMarquee) {
      invMarquee.el.remove();
      invMarquee = null;
      invRender();
      if (invSel.size) { invToast(invSel.size + " item(ns) selecionado(s)"); }
    }
    if (invPan) {
      if (!invPan.moved && e.type === "pointerup") {
        invSel.clear(); invSelLink = null;
        if (invTool === "link") { invSetTool("select"); }
        invRender();
      } else { invSave(); }
      invPan = null;
      invStage.classList.remove("panning");
    }
  }
  invStage.addEventListener("pointerup", invStageEnd);
  invStage.addEventListener("pointercancel", invStageEnd);
  invStage.addEventListener("wheel", function (e) {
    if (!e.ctrlKey && !e.metaKey) { return; }
    e.preventDefault();
    var r = invStage.getBoundingClientRect();
    invZoomAt(e.deltaY < 0 ? 1.12 : 1 / 1.12, e.clientX - r.left, e.clientY - r.top);
  }, { passive: false });

  function invCenterSpot(w, h) {
    var r = invStage.getBoundingClientRect();
    var x = (r.width / 2 - B.view.x) / B.view.z - w / 2 + (B.items.length % 5) * 22;
    var y = (r.height / 2 - B.view.y) / B.view.z - h / 2 + (B.items.length % 5) * 22;
    return { x: invSnapVal(x), y: invSnapVal(y) };
  }
  function invAddText(type) {
    var defs = { note: { w: 190, h: 130, text: "Nova nota" },
      node: { w: 170, h: 48, text: B.items.some(function (i) { return i.type === "node"; }) ? "Ideia" : "Ideia central" },
      frame: { w: 440, h: 300, text: "Zona" } }[type];
    var spot = invCenterSpot(defs.w, defs.h);
    var it = { id: invUid(), type: type, x: spot.x, y: spot.y, w: defs.w, h: defs.h,
      text: defs.text, color: invPalette[B.items.length % invPalette.length], created: Date.now() };
    if (type === "frame") { B.items.unshift(it); } else { B.items.push(it); }
    invSel = new Set([it.id]); invSelLink = null; invEditing = it.id;
    invTrack(); invSave(); invRender();
  }
  document.getElementById("invAddNote").addEventListener("click", function () { invAddText("note"); });
  document.getElementById("invAddNode").addEventListener("click", function () { invAddText("node"); });
  document.getElementById("invAddFrame").addEventListener("click", function () { invAddText("frame"); });
  document.getElementById("invToolSelect").addEventListener("click", function () { invSetTool("select"); invRender(); });
  document.getElementById("invToolLink").addEventListener("click", function () {
    invSetTool(invTool === "link" ? "select" : "link"); invRender();
  });
  document.getElementById("invHintExit").addEventListener("click", function () { invSetTool("select"); invRender(); });
  document.getElementById("invSnap").addEventListener("click", function () {
    invSnapOn = !invSnapOn;
    this.setAttribute("aria-pressed", String(invSnapOn));
    invToast(invSnapOn ? "Grade ativada (24px)" : "Grade desativada");
  });
  document.getElementById("invLinkMode").addEventListener("change", function () { invStyle.mode = this.value; });
  document.getElementById("invLinkDash").addEventListener("click", function () {
    invStyle.dash = !invStyle.dash;
    this.setAttribute("aria-pressed", String(invStyle.dash));
  });
  document.getElementById("invLinkArrow").addEventListener("click", function () {
    invStyle.arrow = !invStyle.arrow;
    this.setAttribute("aria-pressed", String(invStyle.arrow));
  });
  invLinkPalette.forEach(function (color) {
    var dot = document.createElement("button");
    dot.type = "button"; dot.className = "inv-dot"; dot.style.background = color;
    dot.title = "Cor da próxima conexão";
    dot.setAttribute("aria-label", "Cor da conexão " + color);
    dot.setAttribute("aria-pressed", String(invStyle.color === color));
    dot.addEventListener("click", function () {
      invStyle.color = color;
      document.querySelectorAll("#invLinkColors .inv-dot").forEach(function (d) {
        d.setAttribute("aria-pressed", String(d === dot));
      });
      var link = B.links.find(function (l) { return l.id === invSelLink; });
      if (link) { link.color = color; invTrack(); invSave(); invRender(); }
    });
    document.getElementById("invLinkColors").appendChild(dot);
  });
  document.getElementById("invZoomIn").addEventListener("click", function () { invZoomCenter(1.2); });
  document.getElementById("invZoomOut").addEventListener("click", function () { invZoomCenter(1 / 1.2); });
  document.getElementById("invFit").addEventListener("click", invFit);
  document.getElementById("invResetView").addEventListener("click", function () {
    B.view = { x: 36, y: 36, z: 1 }; invApplyView(); invSave();
  });
  document.getElementById("invUndo").addEventListener("click", function () { invTravel(-1); });
  document.getElementById("invRedo").addEventListener("click", function () { invTravel(1); });
  document.getElementById("invOrganize").addEventListener("click", function () {
    var movable = B.items.filter(function (i) { return i.type !== "frame"; });
    if (!movable.length) { invToast("Nada para organizar"); return; }
    var cols = Math.max(1, Math.min(invCols(), Math.ceil(Math.sqrt(movable.length))));
    var heights = new Array(cols).fill(0);
    movable.forEach(function (it, idx) {
      var col = idx % cols;
      it.x = col * 310;
      it.y = heights[col];
      heights[col] += (invRect(it).h || 190) + 44;
    });
    invTrack(); invSave(); invRender(); invFit();
    invToast("Quadro organizado em grade (zonas mantidas no lugar)");
  });
  document.getElementById("invAddHits").addEventListener("click", function () {
    var added = 0;
    cards.forEach(function (card) {
      var st = card.getAttribute("data-status");
      if ((st === "found" || st === "possible") && !card.classList.contains("removed")) {
        if (!card.classList.contains("pinned")) {
          card.classList.add("pinned");
          state[invCardId(card, cards.indexOf(card))] = "pinned";
          if (card._pinLabel) { card._pinLabel(); }
        }
        if (invAddProfile(card)) { added++; }
      }
    });
    save(); invTrack(); invSave(); invRender(); invFit();
    invToast(added ? added + " achado(s) adicionado(s) ao quadro" : "Achados já estão no quadro");
  });
  var invFound = [], invFoundAt = -1;
  function invItemText(it) {
    var c = it.card || {};
    return [it.text, it.obs, c.name, c.user, c.net, c.bio, c.obs, it.category, it.status, it.url]
      .filter(Boolean).join(" ").toLowerCase();
  }
  function invRunFind(q) {
    q = q.trim().toLowerCase();
    invFound = q ? B.items.filter(function (i) { return invItemText(i).includes(q); }) : [];
    invNodes.forEach(function (node, id) {
      node.classList.toggle("dim", !!q && !invFound.some(function (i) { return i.id === id; }));
    });
    document.getElementById("invFindCount").textContent = q ? invFound.length + " resultado(s)" : "";
    invFoundAt = -1;
    if (invFound.length) { invFocusFound(1); }
  }
  function invFocusFound(step) {
    if (!invFound.length) { return; }
    invFoundAt = (invFoundAt + step + invFound.length) % invFound.length;
    var it = invFound[invFoundAt];
    invSel = new Set([it.id]); invSelLink = null;
    invRender();
    invNodes.forEach(function (node, id) {
      node.classList.toggle("dim", !invFound.some(function (i) { return i.id === id; }));
    });
    invFocusItem(it);
  }
  document.getElementById("invFindBtn").addEventListener("click", function () {
    var box = document.getElementById("invFind");
    var on = !box.classList.contains("on");
    box.classList.toggle("on", on);
    this.setAttribute("aria-pressed", String(on));
    if (on) { document.getElementById("invFindInput").focus(); }
    else { document.getElementById("invFindInput").value = ""; invRunFind(""); invRender(); }
  });
  document.getElementById("invFindInput").addEventListener("input", function () { invRunFind(this.value); });
  document.getElementById("invFindInput").addEventListener("keydown", function (e) {
    e.stopPropagation();
    if (e.key === "Enter") { invFocusFound(e.shiftKey ? -1 : 1); }
    if (e.key === "Escape") { document.getElementById("invFindBtn").click(); }
  });
  document.getElementById("invFindNext").addEventListener("click", function () { invFocusFound(1); });
  var invMiniQueued = false;
  function invMini() {
    if (invMiniQueued) { return; }
    invMiniQueued = true;
    requestAnimationFrame(function () {
      invMiniQueued = false;
      var svg = document.querySelector("#invMini svg");
      if (!svg || invBoardEl.hidden) { return; }
      var r = invStage.getBoundingClientRect(), v = B.view;
      var vp = { x: -v.x / v.z, y: -v.y / v.z, w: r.width / v.z, h: r.height / v.z };
      var rects = B.items.map(function (it) {
        var b = invRect(it);
        return { x: b.x, y: b.y, w: b.w, h: b.h, type: it.type,
          color: it.type === "card" ? (invStatusColor[it.status] || "#2ee6a6") : (it.color || "#ff7ab8") };
      });
      var all = rects.concat([vp]);
      var x1 = Math.min.apply(null, all.map(function (a) { return a.x; }));
      var y1 = Math.min.apply(null, all.map(function (a) { return a.y; }));
      var x2 = Math.max.apply(null, all.map(function (a) { return a.x + a.w; }));
      var y2 = Math.max.apply(null, all.map(function (a) { return a.y + a.h; }));
      var pad = Math.max(x2 - x1, y2 - y1) * 0.06 + 10;
      svg.setAttribute("viewBox", [x1 - pad, y1 - pad, x2 - x1 + pad * 2, y2 - y1 + pad * 2].join(" "));
      svg.innerHTML = rects.map(function (a) {
        return '<rect x="' + a.x + '" y="' + a.y + '" width="' + a.w + '" height="' + a.h +
          '" rx="8" fill="' + invEsc(a.color) + '" fill-opacity="' + (a.type === "frame" ? 0.16 : 0.85) + '"/>';
      }).join("") + '<rect class="vp" x="' + vp.x + '" y="' + vp.y + '" width="' + vp.w + '" height="' + vp.h + '"/>';
    });
  }
  (function () {
    var mini = document.getElementById("invMini");
    var svg = mini.querySelector("svg");
    var down = false;
    function go(e) {
      var pt = svg.createSVGPoint();
      pt.x = e.clientX; pt.y = e.clientY;
      var ctm = svg.getScreenCTM();
      if (!ctm) { return; }
      var q = pt.matrixTransform(ctm.inverse());
      var r = invStage.getBoundingClientRect();
      B.view.x = r.width / 2 - q.x * B.view.z;
      B.view.y = r.height / 2 - q.y * B.view.z;
      invApplyView(); invSave();
    }
    mini.addEventListener("pointerdown", function (e) {
      down = true; try { mini.setPointerCapture(e.pointerId); } catch (err) {} go(e);
    });
    mini.addEventListener("pointermove", function (e) { if (down) { go(e); } });
    ["pointerup", "pointercancel"].forEach(function (n) {
      mini.addEventListener(n, function () { down = false; });
    });
  })();

  function invRows() {
    return B.items.filter(function (i) { return i.type === "card"; }).map(function (i) {
      return { site: (i.card && i.card.net) || "", username: (i.card && i.card.user) || "",
        url: i.url || "", status: i.status || "", confidence: i.confidence || 0,
        category: i.category || "", observacao: i.obs || "" };
    });
  }
  async function invExport() {
    var rows = invRows();
    var payload = { format: "invboard", version: 1,
      quadroInvestigativo: rows,
      case: { id: invUid(), name: document.title.replace(/^⌕ XRAVM13 · /, "XRAVM13 · "),
        items: B.items, links: B.links, view: B.view } };
    try {
      if (crypto && crypto.subtle) {
        var buf = await crypto.subtle.digest("SHA-256",
          new TextEncoder().encode(JSON.stringify(payload.case)));
        payload.integrity = { algorithm: "SHA-256",
          source: "dados brutos do JSON exportado (campo case)",
          hash: Array.from(new Uint8Array(buf)).map(function (b) {
            return b.toString(16).padStart(2, "0"); }).join("") };
      }
    } catch (e) {}
    var blob = new Blob([JSON.stringify(payload, null, 2)], { type: "application/json" });
    var link = document.createElement("a");
    link.href = URL.createObjectURL(blob);
    link.download = "inv-" + rows.length + ".json";
    link.click();
    setTimeout(function () { URL.revokeObjectURL(link.href); }, 1000);
    invToast("Quadro exportado: inv-" + rows.length + ".json (abre no INV·BOARD)");
  }
  function invImportData(d) {
    var c = d && d.case;
    if (!d || ["invboard", "mindboard"].indexOf(d.format) < 0 || !c ||
        !Array.isArray(c.items) || !Array.isArray(c.links)) {
      invToast("Arquivo inválido: use um JSON do quadro ou do INV·BOARD");
      return;
    }
    var items = [], idMap = {};
    c.items.forEach(function (raw) {
      if (!raw || typeof raw !== "object") { return; }
      var it = JSON.parse(JSON.stringify(raw));
      var oldId = it.id;
      it.id = invUid();
      idMap[oldId] = it.id;
      it.x = Number(it.x) || 0; it.y = Number(it.y) || 0;
      if (it.type === "card") {
        var card = it.card || {};
        var match = cards.find(function (cd, i) {
          return invCardId(cd, i) === it.cardId ||
            (it.url && cd.getAttribute("data-url") === it.url);
        });
        if (match) {
          var p = invProfileFromCard(match);
          it.cardId = invCardId(match, cards.indexOf(match));
          it.status = p.status; it.confidence = p.confidence;
          it.category = p.category; it.url = p.url;
          card.net = card.net || p.site.toLowerCase();
          card.user = card.user || p.username;
          card.name = card.name || p.title;
          match.classList.remove("removed");
          match.classList.add("pinned");
          state[it.cardId] = "pinned";
          if (match._pinLabel) { match._pinLabel(); }
        } else {
          it.status = it.status || "possible";
          it.confidence = Number(it.confidence) || 0;
          it.url = invSafeUrl(it.url || (card.extras && card.extras[0] && card.extras[0][1]) || "");
          it.category = it.category || card.group || "";
        }
        it.obs = it.obs || card.obs || "";
        it.card = Object.assign({ name: "", user: "", net: "", netId: "", loc: "", bio: "",
          email: "", photo: "", extras: [], tools: [], obs: "", joined: "", renames: "",
          oldUsers: [], group: "" }, card);
        it.w = Number(it.w) || 262;
      } else if (["note", "node", "frame", "text"].indexOf(it.type) >= 0) {
        if (it.type === "text") { it.type = "node"; }
        it.text = String(it.text || "");
        it.w = Number(it.w) || 190;
        it.h = Number(it.h) || 120;
        if (!/^#[0-9a-f]{6}$/i.test(it.color || "")) { it.color = invPalette[items.length % invPalette.length]; }
      } else {
        return;
      }
      items.push(it);
    });
    var links = c.links.filter(function (l) { return idMap[l.a] && idMap[l.b]; }).map(function (l) {
      return { id: invUid(), a: idMap[l.a], b: idMap[l.b], label: String(l.label || ""),
        color: /^#[0-9a-f]{6}$/i.test(l.color || "") ? l.color : "#ff7ab8",
        width: Number(l.width) || 2.5, dash: !!l.dash, arrow: l.arrow !== false,
        mode: ["straight", "curve", "elbow"].indexOf(l.mode) >= 0 ? l.mode : "curve" };
    });
    B.items = items; B.links = links;
    if (c.view && typeof c.view.z === "number") { B.view = c.view; }
    invSel.clear(); invSelLink = null; invEditing = null;
    save(); invTrack(); invSave(); invRender(); invFit();
    invToast("Quadro importado: " + items.length + " item(ns), " + links.length + " conexão(ões)");
  }
  document.getElementById("invExport").addEventListener("click", invExport);
  document.getElementById("invImport").addEventListener("click", function () {
    document.getElementById("invImportFile").click();
  });
  document.getElementById("invImportFile").addEventListener("change", function () {
    var file = this.files[0];
    this.value = "";
    if (!file) { return; }
    var fr = new FileReader();
    fr.onload = function () {
      var d = null;
      try { d = JSON.parse(fr.result); } catch (e) {}
      invImportData(d || {});
    };
    fr.readAsText(file);
  });
  function invPdf() {
    var before = Object.assign({}, B.view);
    invFit();
    document.body.classList.add("print-inv");
    setTimeout(function () {
      window.print();
      setTimeout(function () {
        document.body.classList.remove("print-inv");
        B.view = before;
        invApplyView(); invSave();
      }, 400);
    }, 60);
  }
  document.getElementById("invPdf").addEventListener("click", invPdf);
  window.__invPdf = invPdf;
  window.__invExport = invExport;
  document.getElementById("invClear").addEventListener("click", function () {
    if (!B.items.length) { invToast("Quadro já está vazio"); return; }
    if (!window.confirm("Limpar o quadro inteiro? Os cards voltam a ficar só nas abas do relatório. Dá para desfazer com Ctrl+Z.")) { return; }
    B.items = []; B.links = [];
    invSel.clear(); invSelLink = null;
    invSyncPinnedFromBoard();
    invTrack(); invSave(); invRender();
    invToast("Quadro limpo");
  });
  document.addEventListener("keydown", function (e) {
    if (invMode !== "quadro" || invBoardEl.hidden) { return; }
    if (e.target.closest("input,textarea,select,[contenteditable]")) { return; }
    var mod = e.ctrlKey || e.metaKey;
    if (mod && e.key.toLowerCase() === "z") { e.preventDefault(); invTravel(e.shiftKey ? 1 : -1); }
    else if (mod && e.key.toLowerCase() === "y") { e.preventDefault(); invTravel(1); }
    else if (mod && e.key.toLowerCase() === "d") {
      e.preventDefault();
      invDuplicate(B.items.filter(function (i) { return invSel.has(i.id); }));
    }
    else if ((e.key === "Delete" || e.key === "Backspace") && (invSel.size || invSelLink)) {
      e.preventDefault();
      invDeleteSelected(e.shiftKey);
    }
    else if (e.key === "Escape") {
      invSel.clear(); invSelLink = null; invSetTool("select"); invRender();
    }
    else if (e.key === "+" || e.key === "=") { invZoomCenter(1.2); }
    else if (e.key === "-") { invZoomCenter(1 / 1.2); }
    else if (e.key === "0") { invFit(); }
  });
  window.addEventListener("resize", function () { if (!invBoardEl.hidden) { invMini(); } });

  /* migração do quadro antigo: cards fixados viram itens do board */
  (function invInit() {
    cards.forEach(function (card) {
      if (card.classList.contains("pinned") && !card.classList.contains("removed")) {
        invAddProfile(card);
      }
    });
    invTrack();
    invSave();
    invRender();
    invHistButtons();
  })();

  apply();
})();
</script>
</body>
</html>
'@
}

<#
.SYNOPSIS
  ▤ Get-GuiTemplate — Modelo da GUI HTA com marcadores __ICO_*__.
#>
function Get-GuiTemplate {
    return @'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=9">
<title>&#8981; XRAVM13</title>
<HTA:APPLICATION ID="xravm13" APPLICATIONNAME="XRAVM13" BORDER="thin" CAPTION="yes"
  SHOWINTASKBAR="yes" SINGLEINSTANCE="yes" SYSMENU="yes" WINDOWSTATE="normal" />
<style>
  body { margin:0; background:#04100c; color:#e0f7ed;
    font-family:Consolas,"Cascadia Mono",monospace; font-size:13px; }
  .wrap { padding:22px 26px 28px; }
  .head { border-collapse:collapse; }
  .head td { vertical-align:middle; padding:0 16px 0 0; }
  .trace { height:72px; width:48px; }
  .logo { color:#2ee6a6; font-size:38px; line-height:42px; font-weight:bold; margin:0;
    letter-spacing:4px; }
  .logo .cursor { color:#12b57e; }
  .sub { color:#80b39c; margin:2px 0 0; font-size:12px; }
  .rule { border:0; border-top:1px solid #1d5441; margin:16px 0; }
  .cards { border-collapse:separate; border-spacing:8px 0; margin:0 -8px; width:100%; }
  .card { background:#071912; border:1px solid #123a2c; border-radius:10px;
    padding:12px 14px; text-align:center; width:16%; }
  .card b { display:block; font-size:26px; color:#2ee6a6; line-height:1.15; }
  .card span { color:#80b39c; font-size:10px; letter-spacing:2px; }
  .card.amber b { color:#f5c451; } .card.pink b { color:#ff7ab8; }
  .actions { margin:18px 0 6px; }
  button { background:#0a2218; color:#9ff2cf; border:1px solid #1d5441;
    border-radius:999px; padding:9px 18px; font-family:inherit; font-size:13px;
    cursor:pointer; margin:0 8px 8px 0; }
  button:hover { border-color:#2ee6a6; color:#2ee6a6; }
  button.primary { background:#2ee6a6; color:#03140d; font-weight:bold; border-color:#2ee6a6; }
  button.primary:hover { background:#5ff2bb; color:#03140d; }
  .warn { border:1px solid #6b5518; background:#171106; color:#fde9b8;
    border-radius:10px; padding:10px 14px; margin:12px 0; }
  h2 { color:#9ff2cf; font-size:13px; letter-spacing:2px; margin:22px 0 10px; }
  .filter button { padding:5px 14px; font-size:12px; }
  .filter button.on { background:#2ee6a6; color:#03140d; font-weight:bold; }
  table.rows { width:100%; border-collapse:collapse; }
  table.rows th { color:#80b39c; text-align:left; font-size:11px; letter-spacing:1px;
    border-bottom:1px solid #1d5441; padding:7px 8px; }
  table.rows td { border-bottom:1px solid #123a2c; padding:7px 8px; vertical-align:top; }
  .badge { border-radius:999px; padding:1px 9px; font-size:11px; font-weight:bold;
    background:#2ee6a6; color:#03140d; white-space:nowrap; }
  .badge.possible { background:#f5c451; } .badge.blocked { background:#ff7ab8; }
  .badge.inconclusive { background:#8aa79a; }
  a { color:#5fd0ff; text-decoration:none; word-break:break-all; }
  a:hover { text-decoration:underline; }
  .pivot { display:inline-block; border:1px solid #1d5441; border-radius:999px;
    padding:3px 12px; margin:0 6px 6px 0; color:#f5c451; cursor:pointer; background:#071912; }
  .pivot:hover { border-color:#f5c451; }
  .files a { display:block; padding:5px 0; color:#9ff2cf; }
  .muted { color:#80b39c; font-size:12px; }
</style>
<script language="JScript">
/**
 * ◎ GUI do xravm13: central de abertura do relatório e dos arquivos do scan.
 */
var DATA = __XRAVM13_DATA__;
var shell = new ActiveXObject("WScript.Shell");
var fso = new ActiveXObject("Scripting.FileSystemObject");

/**
 * ✕ Escapa texto externo para HTML/HTA.
 * @param {*} value Valor qualquer.
 * @returns {string} Texto seguro para innerHTML.
 */
function esc(value) {
  return String(value == null ? "" : value)
    .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

/**
 * ⚿ Só abre URL HTTP/HTTPS ou caminho local conhecido da GUI.
 * @param {string} target URL ou caminho.
 * @returns {boolean} Se o alvo é aceitável.
 */
function safeTarget(target) {
  return /^https?:\/\//i.test(target) || target === DATA.folder;
}

/**
 * ➜ Abre um caminho local ou URL com o programa padrão do Windows.
 * @param {string} target Caminho ou URL.
 * @returns {void}
 */
function openTarget(target) {
  if (!safeTarget(target)) { return; }
  var quoted = '"' + String(target).replace(/"/g, "") + '"';
  try { shell.Run("explorer.exe " + quoted, 1, false); }
  catch (e) { try { shell.Run(quoted, 1, false); } catch (e2) {} }
}

/**
 * ▤ Abre o resultado pelo índice, sem interpolar URL em onclick.
 * @param {number} index Índice em DATA.results.
 * @returns {void}
 */
function openResult(index) {
  if (DATA.results[index]) { openTarget(DATA.results[index].url); }
}

/**
 * ⎇ Copia pivot pelo índice, sem interpolar handle em onclick.
 * @param {number} index Índice em DATA.pivots.
 * @returns {void}
 */
function copyPivot(index) {
  if (DATA.pivots[index] != null) { copyText(DATA.pivots[index]); }
}

/**
 * ▤ Abre arquivo pelo índice, sem interpolar nome em onclick.
 * @param {number} index Índice em DATA.files.
 * @returns {void}
 */
function openListedFile(index) {
  if (DATA.files[index]) { openFile(DATA.files[index]); }
}
window.onerror = function () { return true; };

/**
 * ▤ Abre um arquivo da pasta do relatório pelo nome.
 * @param {string} name Nome do arquivo.
 * @returns {void}
 */
function openFile(name) {
  if (!/^[A-Za-z0-9._-]+$/.test(name)) { return; }
  var path = fso.BuildPath(DATA.folder, name);
  var quoted = '"' + String(path).replace(/"/g, "") + '"';
  try { shell.Run("explorer.exe " + quoted, 1, false); }
  catch (e) { try { shell.Run(quoted, 1, false); } catch (e2) {} }
}

/**
 * ⎇ Copia texto para a área de transferência.
 * @param {string} text Texto a copiar.
 * @returns {void}
 */
function copyText(text) {
  var clip = new ActiveXObject("htmlfile");
  clip.parentWindow.clipboardData.setData("text", text);
}

/**
 * ✓ Monta a tela com os dados do scan.
 * @returns {void}
 */
function render() {
  window.resizeTo(1220, 860);
  window.moveTo((screen.width - 1220) / 2, (screen.height - 860) / 2);
  document.getElementById("context").innerHTML =
    "@" + esc(DATA.usernames.join(", @")) + " &middot; scan " + esc(DATA.scan) +
    " &middot; " + esc(DATA.sitesChecked) + " sites &middot; " + esc(DATA.generatedAt) +
    " &middot; caso " + esc(DATA.caseId);
  var names = ["Found", "Possible", "Blocked", "Inconclusive", "NotFound", "Error"];
  var classes = ["", "amber", "pink", "", "", ""];
  var cards = "";
  for (var i = 0; i < names.length; i++) {
    cards += "<td class='card " + classes[i] + "'><b>" + esc(DATA.counts[names[i]] || 0) +
      "</b><span>" + names[i].toUpperCase() + "</span></td>";
  }
  document.getElementById("cards").innerHTML = "<table class='cards'><tr>" + cards + "</tr></table>";
  renderRows("achados");
  var pivots = "";
  for (var p = 0; p < DATA.pivots.length; p++) {
    pivots += "<span class='pivot' onclick='copyPivot(" + p + ")'>⎇ " +
      esc(DATA.pivots[p]) + "</span>";
  }
  document.getElementById("pivots").innerHTML =
    pivots || "<span class='muted'>nenhum pivot encontrado</span>";
  var files = "";
  for (var f = 0; f < DATA.files.length; f++) {
    files += "<a href='#' onclick='openListedFile(" + f + "); return false;'>▤ " +
      esc(DATA.files[f]) + "</a>";
  }
  document.getElementById("files").innerHTML = files;
}

/**
 * ◐ Lista os achados filtrados por status.
 * @param {string} filter Filtro ativo.
 * @returns {void}
 */
function renderRows(filter) {
  var buttons = document.getElementById("filters").getElementsByTagName("button");
  for (var b = 0; b < buttons.length; b++) {
    buttons[b].className = buttons[b].getAttribute("data-filter") === filter ? "on" : "";
  }
  var html = "<table class='rows'><tr><th>SITE</th><th>STATUS</th><th>URL</th></tr>";
  var shown = 0;
  for (var i = 0; i < DATA.results.length; i++) {
    var r = DATA.results[i];
    var status = r.status.toLowerCase();
    var ok = filter === "all" ||
      (filter === "achados" && (status === "found" || status === "possible")) ||
      filter === status;
    if (!ok) { continue; }
    shown++;
    html += "<tr><td>" + esc(r.site) + "<br><span class='muted'>@" + esc(r.username) +
      " &middot; " + esc(r.category) + "</span></td>" +
      "<td><span class='badge " + esc(status) + "'>" + esc(r.status) + " " + esc(r.confidence) + "%</span></td>" +
      "<td><a href='#' onclick='openResult(" + i + "); return false;'>" + esc(r.url) + "</a></td></tr>";
  }
  html += "</table>";
  document.getElementById("rows").innerHTML =
    shown ? html : "<p class='muted'>nenhum resultado neste filtro</p>";
}
</script>
</head>
<body onload="render()">
<div class="wrap">
  <table class="head"><tr>
    <td>__FINGERPRINT__</td>
    <td>
      <p class="logo">&#8981; XRAVM13<span class="cursor">&#9612;</span></p>
      <p class="sub" id="context"></p>
    </td>
  </tr></table>
  <hr class="rule">
  <div id="cards"></div>
  <div class="actions">
    <button class="primary" onclick="openFile('report.html')">__ICO_search__ Abrir report.html</button>
    <button onclick="openTarget(DATA.folder)">__ICO_folder__ Abrir pasta</button>
    <button onclick="openFile('report.md')">__ICO_markdown__ report.md</button>
    <button onclick="openFile('report.json')">__ICO_code__ report.json</button>
    <button onclick="openFile('report.csv')">__ICO_table__ report.csv</button>
    <button onclick="copyText(DATA.pivots.join(', '))">__ICO_copy__ Copiar pivots</button>
    <button onclick="window.close()">__ICO_close__ Fechar</button>
  </div>
  <p class="warn">&#9888;&#65038; Match n&atilde;o prova identidade. Corrobore nome, foto, bio, links e hist&oacute;rico antes de concluir.</p>
  <h2>&gt; ACHADOS</h2>
  <div class="filter" id="filters">
    <button data-filter="achados" onclick="renderRows('achados')">Achados</button>
    <button data-filter="found" onclick="renderRows('found')">Encontrados</button>
    <button data-filter="possible" onclick="renderRows('possible')">Possíveis</button>
    <button data-filter="blocked" onclick="renderRows('blocked')">Bloqueados</button>
    <button data-filter="all" onclick="renderRows('all')">Relevantes</button>
  </div>
  <div id="rows"></div>
  <h2>&gt; PIVOTS</h2>
  <div id="pivots"></div>
  <h2>&gt; ARQUIVOS DO RELAT&Oacute;RIO</h2>
  <div class="files" id="files"></div>
  <p class="muted">Gerado localmente pelo XRAVM13. Hashes e cadeia de cust&oacute;dia: manifest.json</p>
</div>
</body>
</html>
'@
}
