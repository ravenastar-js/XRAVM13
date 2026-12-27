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
              <div class="ring-num"><b>__HITS__</b><span>achados</span></div>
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
    <button class="filter on" data-filter="achados">Achados</button>
    <button class="filter" data-filter="found">Encontrados</button>
    <button class="filter" data-filter="possible">Possíveis</button>
    <button class="filter" data-filter="blocked">Bloqueados</button>
    <button class="filter" data-filter="avatar">Com avatar</button>
    <button class="filter" data-filter="all">Todos</button>
    <button class="filter" data-filter="quadro">Quadro investigativo</button>
    <button class="filter" id="boardPdf" style="display:none">PDF do quadro</button>
    <button class="filter" id="boardExport" style="display:none">Exportar quadro</button>
    <select class="sort" id="sort" aria-label="Ordenar resultados"><option value="conf">maior confiança</option><option value="site">site A-Z</option><option value="status">status</option></select>
    <input class="search" id="search" type="search" placeholder="filtrar por site, categoria ou URL..." aria-label="Filtrar resultados">
    <span class="shown" id="shown"></span>
  </div>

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
  function apply() {
    var needle = search.value.toLowerCase();
    var count = 0;
    cards.forEach(function (card) {
      var status = card.getAttribute("data-status");
      if (current === "avatar" && card.getAttribute("data-avatar") !== "1") { card.style.display = "none"; return; }
      if (card.classList.contains("removed")) { card.style.display = "none"; return; }
      var okStatus = current === "all" || current === "avatar" ||
        (current === "quadro" && card.classList.contains("pinned")) ||
        (current === "achados" && (status === "found" || status === "possible")) ||
        current === status;
      var okText = !needle || card.getAttribute("data-search").indexOf(needle) >= 0;
      var show = okStatus && okText;
      card.style.display = show ? "" : "none";
      if (show) { count++; }
      var delBtn = card.querySelector(".board-btn.danger");
      if (delBtn) { delBtn.style.display = current === "quadro" ? "" : "none"; }
    });
    document.getElementById("boardPdf").style.display = current === "quadro" ? "" : "none";
    document.getElementById("boardExport").style.display = current === "quadro" ? "" : "none";
    shown.textContent = count + " resultado(s)";
    document.getElementById("empty").style.display = count ? "none" : "block";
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
        (f === "avatar" && c.getAttribute("data-avatar") === "1") || f === st || f === "quadro";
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
  var pinSvg = '<svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px"><path d="M12 17v5"/><path d="M9 3h6l1 7 3 3H5l3-3z"/></svg>';
  var trashSvg = '<svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px"><path d="M3 6h18"/><path d="M8 6V4h8v2"/><path d="M6 6l1 14h10l1-14"/></svg>';
  cards.forEach(function (card, i) {
    var id = card.getAttribute("data-search") || String(i);
    if (state[id] === "pinned") { card.classList.add("pinned"); }
    if (state[id] === "removed") { card.classList.add("removed"); }
    var pinDot = document.createElement("span"); pinDot.className = "pin"; card.appendChild(pinDot);
    var bar = document.createElement("div"); bar.className = "board-bar";
    var pin = document.createElement("button"); pin.className = "board-btn";
    var del = document.createElement("button"); del.className = "board-btn danger";
    function label() { pin.innerHTML = pinSvg + (card.classList.contains("pinned") ? " Remover do quadro" : " Adicionar ao quadro"); }
    label(); del.innerHTML = trashSvg + " Remover card"; del.style.display = "none";
    pin.addEventListener("click", function () {
      card.classList.toggle("pinned");
      state[id] = card.classList.contains("pinned") ? "pinned" : "";
      save(); label(); apply();
    });
    del.addEventListener("click", function () {
      card.classList.add("removed"); card.classList.remove("pinned");
      state[id] = "removed"; save(); apply();
    });
    bar.appendChild(pin); bar.appendChild(del); (card.querySelector(".body") || card).appendChild(bar);
  });
  document.getElementById("boardPdf").addEventListener("click", function () {
    document.body.classList.add("print-board"); window.print();
    setTimeout(function () { document.body.classList.remove("print-board"); }, 500);
  });
  document.getElementById("boardExport").addEventListener("click", function () {
    var rows = cards.filter(function (c) { return c.classList.contains("pinned"); }).map(function (c) {
      var a = c.querySelector("a.platform");
      return { site: a ? a.textContent.trim() : "", url: a ? a.href : "", status: c.getAttribute("data-status") };
    });
    var blob = new Blob([JSON.stringify({ quadroInvestigativo: rows }, null, 2)], { type: "application/json" });
    var link = document.createElement("a");
    link.href = URL.createObjectURL(blob); link.download = "inv-" + rows.length + ".json"; link.click();
    URL.revokeObjectURL(link.href);
  });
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
    <button data-filter="all" onclick="renderRows('all')">Todos</button>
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
