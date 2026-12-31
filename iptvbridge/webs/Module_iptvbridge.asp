<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="images/favicon.png" />
<link rel="icon" href="images/favicon.png" />
<title>软件中心 - IPTV 单线桥</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="/res/softcenter.css" />
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/res/softcenter.js"></script>
<script type="text/javascript" src="/help.js"></script>
<style type="text/css">
/* ==================== Theme Variables ==================== */
#app {
	--ib-radius: 8px; --ib-radius-sm: 5px; --ib-radius-pill: 999px; --ib-panel-bg: transparent;
	--ib-accent: #4cb5ff; --ib-accent-soft: rgba(37,128,232,.18); --ib-accent-border: rgba(76,181,255,.45);
	--ib-link: #86d0ff; --ib-btn-bg: #1b6f8a; --ib-btn-border: #2992b3; --ib-btn-hover: #2383a1; --ib-btn-text: #fff;
	--ib-surface: rgba(0,0,0,.22); --ib-surface-alt: rgba(0,0,0,.28); --ib-border: rgba(255,255,255,.14);
	--ib-text: #f0f4f8; --ib-muted: #c5d3da; --ib-subtext: #b7c6cf;
	--ib-input-bg: rgba(15,22,26,.68); --ib-input-border: rgba(255,255,255,.2); --ib-input-text: #f8fafc;
	--ib-ok: #77e7a9; --ib-ok-soft: rgba(34,197,94,.16); --ib-warn: #ffd38a; --ib-warn-soft: rgba(240,173,78,.15); --ib-err: #ef4444; --ib-err-soft: rgba(239,68,68,.16);
	--ib-shadow: 0 2px 10px rgba(0,0,0,.18); --ib-modal-bg: #263238; --ib-code-bg: #14191d; --ib-code-text: #d6e4ee; --ib-hero-bg: #20333f; --ib-halo: 77,189,255; --ib-switch-on: #1f8ab0;
}
#app[skin="ROG"] {
	--ib-radius: 0px; --ib-radius-sm: 2px; --ib-radius-pill: 2px; --ib-panel-bg: rgba(18,18,22,.90);
	--ib-accent: #ff3535; --ib-accent-soft: rgba(255,53,53,.12); --ib-accent-border: rgba(255,53,53,.48);
	--ib-link: #ff959f; --ib-btn-bg: #9e1b24; --ib-btn-border: #cf2a36; --ib-btn-hover: #b9202b; --ib-switch-on: #cf0a2c;
	--ib-surface: rgba(255,255,255,.06); --ib-surface-alt: rgba(0,0,0,.36); --ib-border: rgba(255,255,255,.12);
	--ib-text: #f2f2f2; --ib-muted: #c1c1c9; --ib-subtext: #a1a2ae; --ib-input-bg: rgba(12,12,15,.85); --ib-input-border: rgba(255,255,255,.18);
	--ib-ok: #52dfae; --ib-ok-soft: rgba(0,214,143,.15); --ib-shadow: 0 2px 12px rgba(0,0,0,.35);
	--ib-modal-bg: #18181c; --ib-code-bg: #111114; --ib-code-text: #ebebeb; --ib-hero-bg: #19181e; --ib-halo: 255,62,78;
}
#app[skin="TS"], #app[skin="TX"] {
	--ib-radius: 4px; --ib-radius-sm: 3px; --ib-panel-bg: rgba(11,17,20,.91);
	--ib-accent: #2ed9c3; --ib-accent-soft: rgba(46,217,195,.14); --ib-accent-border: rgba(46,217,195,.45);
	--ib-link: #62e4d5; --ib-btn-bg: #158f80; --ib-btn-border: #2ed9c3; --ib-btn-hover: #1ba897; --ib-switch-on: #2ed9c3;
	--ib-surface: rgba(0,0,0,.32); --ib-surface-alt: rgba(0,0,0,.44); --ib-border: rgba(46,217,195,.24);
	--ib-text: #eef6f7; --ib-muted: #b0c7ca; --ib-subtext: #9aafaf; --ib-input-bg: rgba(10,14,18,.82); --ib-input-border: rgba(46,217,195,.30);
	--ib-ok: #56e4b4; --ib-ok-soft: rgba(46,217,195,.16); --ib-shadow: 0 2px 12px rgba(0,0,0,.30);
	--ib-modal-bg: #131a20; --ib-code-bg: #0c1115; --ib-code-text: #e0f5f2; --ib-hero-bg: #0f2022; --ib-halo: 48,219,198;
}
#app[skin="TUF"] {
	--ib-radius: 0px; --ib-radius-sm: 2px; --ib-radius-pill: 2px; --ib-panel-bg: rgba(22,22,24,.92);
	--ib-accent: #ff9e1b; --ib-accent-soft: rgba(255,158,27,.14); --ib-accent-border: rgba(255,158,27,.50);
	--ib-link: #ffbf64; --ib-btn-bg: #a87616; --ib-btn-border: #ff9e1b; --ib-btn-hover: #be861b; --ib-switch-on: #ff9e1b;
	--ib-surface: rgba(84,86,90,.22); --ib-surface-alt: rgba(28,28,29,.86); --ib-border: rgba(255,255,255,.12);
	--ib-text: #ebebeb; --ib-muted: #c6c6cb; --ib-subtext: #aaa9ad; --ib-input-bg: rgba(18,18,20,.90); --ib-input-border: rgba(255,255,255,.18);
	--ib-ok: #6edfc2; --ib-ok-soft: rgba(0,213,255,.14); --ib-shadow: 0 2px 12px rgba(0,0,0,.36);
	--ib-modal-bg: #1c1c1d; --ib-code-bg: #141416; --ib-code-text: #ebebeb; --ib-hero-bg: #1a1918; --ib-halo: 255,165,58;
}
#app.ib-ui-light {
	--ib-accent: #006ce1; --ib-accent-soft: rgba(0,108,225,.10); --ib-accent-border: rgba(0,108,225,.36);
	--ib-link: #0757a6; --ib-btn-bg: #006ce1; --ib-btn-border: #0058b8; --ib-btn-hover: #0058b8; --ib-switch-on: #006ce1;
	--ib-surface: rgba(255,255,255,.96); --ib-surface-alt: #f5f7fa; --ib-border: #dcdcdc;
	--ib-text: #1e293b; --ib-muted: #526273; --ib-subtext: #526273; --ib-input-bg: #fff; --ib-input-border: #cbd5e1; --ib-input-text: #0f172a;
	--ib-ok: #137344; --ib-ok-soft: rgba(22,163,74,.12); --ib-shadow: 0 2px 10px rgba(15,23,42,.06);
	--ib-modal-bg: #fff; --ib-code-bg: #f8fafc; --ib-code-text: #0f172a; --ib-hero-bg: #fbfdff; --ib-halo: 0,108,225;
}
#app[skin="ROG"] { background-color: #0b070e; }
#app[skin="TUF"] { background-color: #0e0e10; }
#app[skin="TS"], #app[skin="TX"] { background-color: #060c10; }
#app[skin="ROG"] #FormTitle > tbody > tr > td, #app[skin="ROG"] #FormTitle > tr > td { background: var(--ib-panel-bg) !important; border: 1px solid rgba(255,255,255,.08); }
#app[skin="TUF"] #FormTitle > tbody > tr > td, #app[skin="TUF"] #FormTitle > tr > td { background: var(--ib-panel-bg) !important; border: 1px solid rgba(255,158,27,.22); }
#app[skin="TS"] #FormTitle > tbody > tr > td, #app[skin="TS"] #FormTitle > tr > td, #app[skin="TX"] #FormTitle > tbody > tr > td, #app[skin="TX"] #FormTitle > tr > td { background: var(--ib-panel-bg) !important; border: 1px solid rgba(46,217,195,.24); }

/* ==================== Base / Header ==================== */
.ib-wrap, .ib-wrap * { box-sizing: border-box; }
.ib-wrap { padding: 14px 16px 18px; color: var(--ib-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; font-size: 13px; line-height: 1.5; text-align: left; }
.ib-wrap a { color: var(--ib-link); text-decoration: none; }
.ib-wrap a:hover { text-decoration: underline; }
.ib-wrap a.ib-btn:hover { text-decoration: none; }
.ib-wrap em { color: var(--ib-accent); font-style: normal; }
.ib-hidden { display: none !important; }
.ib-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-bottom: 12px; }
.ib-title-group { display: flex; flex-direction: column; align-items: flex-start; gap: 7px; }
.ib-title { font-size: 19px; font-weight: 700; letter-spacing: .2px; line-height: 1.2; color: var(--ib-text); }
.ib-meta-row { display: flex; align-items: center; flex-wrap: wrap; gap: 0; }
.ib-badge { display: inline-flex; align-items: center; padding: 2px 8px; border-radius: var(--ib-radius-pill); font-size: 11px; font-weight: 600; border: 1px solid var(--ib-accent-border); background: var(--ib-accent-soft) !important; color: var(--ib-accent) !important; white-space: nowrap; }
.ib-meta-row .ib-badge { background: transparent !important; color: var(--ib-subtext) !important; border: none; border-radius: 0; padding: 0; font-size: 11.5px; font-weight: 500; line-height: 14px; }
.ib-meta-row .ib-badge + .ib-badge { margin-left: 9px; padding-left: 9px; border-left: 1px solid var(--ib-border); }
.ib-badge-neutral { border-color: var(--ib-border); background: var(--ib-surface-alt) !important; color: var(--ib-muted) !important; }
.ib-meta-row .ib-badge-link { color: var(--ib-link) !important; }

/* ==================== Cards / Hero ==================== */
.ib-card { background: var(--ib-surface); border: 1px solid var(--ib-border); border-radius: var(--ib-radius); padding: 14px 16px; margin-bottom: 12px; box-shadow: var(--ib-shadow); }
#app[skin="ROG"] .ib-card { border-color: rgba(255,53,53,.20); }
#app[skin="TUF"] .ib-card { border-color: rgba(255,158,27,.24); }
#app[skin="TS"] .ib-card-hero, #app[skin="TX"] .ib-card-hero { border-color: rgba(46,217,195,.42); box-shadow: inset 0 2px 0 0 #2ed9c3,var(--ib-shadow); }
.ib-card-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; border-bottom: 1px solid var(--ib-border); margin: -4px 0 11px; }
.ib-card-title { display: inline-flex; align-items: center; gap: 7px; padding: 6px 5px 11px; margin: 0 0 -1px; border-bottom: 2px solid var(--ib-accent); color: var(--ib-text); font-size: 14px; font-weight: 700; line-height: 20px; }
.ib-card-title .ib-icon { width: 16px; height: 16px; color: var(--ib-link); }
.ib-card-hero { position: relative; isolation: isolate; padding: 17px 18px 14px; }
.ib-card-hero:before { content: ""; position: absolute; inset: 1px; z-index: -1; border-radius: inherit; pointer-events: none; background: radial-gradient(ellipse at 29% -14%,rgba(var(--ib-halo),.14),transparent 65%),linear-gradient(115deg,rgba(var(--ib-halo),.035),transparent 70%),var(--ib-hero-bg); }
.ib-icon { width: 14px; height: 14px; flex: none; vertical-align: middle; pointer-events: none; }
.ib-status-top { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
.ib-status-pill { display: inline-flex; align-items: center; gap: 6px; line-height: 1.4; padding: 3px 9px; border-radius: 999px; background: var(--ib-surface-alt); border: 1px solid var(--ib-border); font-size: 12px; font-weight: 600; color: var(--ib-muted); white-space: nowrap; }
.ib-status-pill.is-running { background: var(--ib-ok-soft); border-color: rgba(34,197,94,.24); color: var(--ib-ok); }
.ib-status-pill.is-warn { background: var(--ib-warn-soft); border-color: rgba(245,158,11,.28); color: var(--ib-warn); }
.ib-status-pill.is-error { background: var(--ib-err-soft); border-color: rgba(239,68,68,.28); color: var(--ib-err); }
.ib-status-pill.is-pending { color: var(--ib-link); }
.ib-dot { width: 7px; height: 7px; border-radius: 50%; background: #64748b !important; flex-shrink: 0; }
.ib-dot.running { background: var(--ib-ok) !important; } .ib-dot.warn { background: var(--ib-warn) !important; } .ib-dot.error { background: var(--ib-err) !important; } .ib-dot.pending { background: var(--ib-link) !important; }
.ib-quick-actions { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; }

/* WAN - VLAN bridge - LAN animation */
.ib-bridge-anim { display: none; position: absolute; z-index: -1; top: 1px; left: 45%; width: 33%; height: 91px; pointer-events: none; color: var(--ib-accent); opacity: .85; }
.ib-bridge-halo { opacity: .10; transform-origin: 125px 48px; }
.ib-bridge-path { stroke-dasharray: 3 5; }
.ib-bridge-packet { opacity: 0; }
.ib-port-led { opacity: .45; }
@media (min-width: 760px) { .ib-card-hero.is-running .ib-bridge-anim { display: block; } }
@media (min-width: 760px) and (prefers-reduced-motion: no-preference) {
	.ib-bridge-halo { animation: ib-bridge-halo 3.4s ease-in-out infinite; }
	.ib-bridge-path { animation: ib-bridge-flow 3s linear infinite; }
	.ib-bridge-packet.forward { animation: ib-bridge-forward 4.6s ease-in-out infinite; }
	.ib-bridge-packet.reverse { animation: ib-bridge-reverse 4.6s ease-in-out infinite; animation-delay: -2.3s; }
	.ib-port-led { animation: ib-port-led 2.6s ease-in-out infinite; }
	.ib-port-led.l2 { animation-delay: -.85s; } .ib-port-led.l3 { animation-delay: -1.7s; }
}
@keyframes ib-bridge-halo { 0%,100% { opacity:.07; transform:scale(.88); } 50% { opacity:.22; transform:scale(1.14); } }
@keyframes ib-bridge-flow { to { stroke-dashoffset:-32; } }
@keyframes ib-port-led { 0%,100% { opacity:.35; } 50% { opacity:1; } }
@keyframes ib-bridge-forward { 0% { opacity:0; transform:translate(63px,39px); } 12% { opacity:1; } 42% { opacity:1; transform:translate(99px,39px); } 60% { opacity:1; transform:translate(151px,39px); } 88% { opacity:1; } 100% { opacity:0; transform:translate(187px,39px); } }
@keyframes ib-bridge-reverse { 0% { opacity:0; transform:translate(187px,58px); } 12% { opacity:1; } 42% { opacity:1; transform:translate(151px,58px); } 60% { opacity:1; transform:translate(99px,58px); } 88% { opacity:1; } 100% { opacity:0; transform:translate(63px,58px); } }

/* ==================== Buttons / Switches ==================== */
.ib-btn { display: inline-flex; align-items: center; justify-content: center; gap: 5px; padding: 6px 12px; border-radius: var(--ib-radius-sm); border: 1px solid var(--ib-border); background: rgba(255,255,255,.07); color: var(--ib-text) !important; font-family: inherit; font-size: 12px; font-weight: 500; cursor: pointer; text-decoration: none; transition: all .18s ease; line-height: 1.3; white-space: nowrap; height: auto; }
#app.ib-ui-light .ib-btn { background: rgba(15,23,42,.05); }
.ib-btn:hover { border-color: var(--ib-accent-border); background: var(--ib-accent-soft); color: var(--ib-link) !important; text-decoration: none; }
.ib-btn-primary { border: 1px solid var(--ib-btn-border); background: var(--ib-btn-bg); color: var(--ib-btn-text) !important; font-weight: 600; padding: 6px 14px; font-size: 12.5px; }
.ib-btn-primary:hover { border-color: var(--ib-accent); background: var(--ib-btn-hover); color: var(--ib-btn-text) !important; }
.ib-btn-back { height: 32px; padding: 3px 8px; gap: 7px; background: transparent; color: var(--ib-muted) !important; }
.ib-back-icon { width: 16px; height: 16px; color: var(--ib-link); flex-shrink: 0; transition: transform .18s ease; }
.ib-btn-back:hover .ib-back-icon { transform: translateX(-2px); }
.ib-btn-sm { padding: 4px 10px; font-size: 12px; min-height: 29px; }
.ib-quick-actions .ib-btn-tool { gap: 8px; min-height: 36px; padding: 7px 15px; font-size: 13px; font-weight: 600; line-height: 18px; border-color: rgba(var(--ib-halo),.56); background: rgba(var(--ib-halo),.10); }
.ib-btn-tool .ib-icon { width: 17px; height: 17px; color: var(--ib-link); }
.ib-btn-quiet { border-color: transparent; background: transparent; min-height: 30px; padding: 4px 6px; color: var(--ib-muted) !important; }
.ib-btn-quiet:hover { background: var(--ib-accent-soft); border-color: var(--ib-border); color: var(--ib-text) !important; }
.ib-master-switch { display: inline-flex; align-items: center; gap: 10px; padding: 5px 0 5px 8px; cursor: pointer; user-select: none; }
.ib-master-switch-label { font-size: 13px; font-weight: 600; color: var(--ib-text); }
.ib-switch { position: relative; display: inline-block; width: 42px; height: 22px; flex-shrink: 0; }
.ib-switch input { opacity: 0; width: 0; height: 0; position: absolute; }
.ib-slider { position: absolute; cursor: pointer; inset: 0; background: rgba(148,163,184,.38) !important; border: 1px solid rgba(148,163,184,.45); border-radius: 999px; transition: .2s ease; }
.ib-slider:before { position: absolute; content: ""; height: 16px; width: 16px; left: 2px; bottom: 2px; background: #fff; border-radius: 50%; transition: .2s ease; box-shadow: 0 1px 3px rgba(0,0,0,.35); }
.ib-switch input:checked + .ib-slider { background: var(--ib-switch-on) !important; border-color: var(--ib-accent); }
.ib-switch input:checked + .ib-slider:before { transform: translateX(20px); }
.ib-switch-sm { width: 36px; height: 20px; }
.ib-switch-sm .ib-slider:before { width: 14px; height: 14px; }
.ib-switch-sm input:checked + .ib-slider:before { transform: translateX(16px); }
.ib-wrap button:focus-visible, .ib-wrap a:focus-visible, .ib-switch input:focus-visible + .ib-slider { outline: 2px solid var(--ib-link); outline-offset: 3px; }

/* ==================== Settings ==================== */
.ib-settings-table { width: 100%; border: 0; border-collapse: collapse; display: block; }
.ib-settings-table tbody { display: block; }
.ib-settings-table tr { display: flex; align-items: center; justify-content: space-between; gap: 16px; min-height: 54px; padding: 7px 0; border-bottom: 1px solid var(--ib-border); }
.ib-settings-table tr:last-child { border-bottom: 0; }
.ib-settings-table th { flex: 1; width: auto; padding: 0; border: 0; background: transparent; color: var(--ib-text); font-size: 14px; font-weight: 600; text-align: left; }
.ib-settings-table th a { color: var(--ib-text); }
.ib-settings-table td { display: flex; align-items: center; justify-content: flex-end; gap: 8px; flex-shrink: 0; max-width: 65%; padding: 0; border: 0; background: transparent; }
.ib-input, .ib-settings-table select { min-height: 32px; padding: 5px 9px; border: 1px solid var(--ib-input-border) !important; border-radius: var(--ib-radius-sm); background: var(--ib-input-bg) !important; color: var(--ib-input-text) !important; font-family: Consolas,"Microsoft YaHei",monospace; font-size: 12px; outline: none; }
.ib-settings-table select { min-width: 150px; color-scheme: dark; }
#app.ib-ui-light .ib-settings-table select { color-scheme: light; }
.ib-input::placeholder { color: var(--ib-subtext); opacity: .7; }
#iptvbridge_vid { width: 80px; text-align: right; }
.ib-unit { color: var(--ib-muted); font-size: 12px; white-space: nowrap; }
.ib-toolbar { display: flex; align-items: center; gap: 8px; padding-bottom: 6px; }
.ib-toolbar-msg { color: var(--ib-ok); font-size: 12px; }
.ib-note { padding: 10px 14px; border-radius: var(--ib-radius-sm); background: var(--ib-accent-soft); border: 1px solid var(--ib-accent-border); color: var(--ib-muted); font-size: 12px; line-height: 1.7; }

/* ==================== Log Modal ==================== */
.ib-modal-mask { position: fixed; inset: 0; z-index: 9999; background: rgba(5,10,14,.72); display: flex; align-items: center; justify-content: center; padding: 16px; }
.ib-modal, .ib-modal * { box-sizing: border-box; }
.ib-modal { width: 720px; max-width: 96vw; max-height: 88vh; display: flex; flex-direction: column; background: var(--ib-modal-bg); border: 1px solid var(--ib-accent-border); border-radius: var(--ib-radius); box-shadow: 0 18px 48px rgba(0,0,0,.55); color: var(--ib-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; overflow: hidden; }
#app[skin="ROG"] .ib-modal { border-image: linear-gradient(88.88deg,#0a5edb 20%,#db0a2c 86%) 1; }
#app[skin="TUF"] .ib-modal { border-color: #ff9e1b; }
#app[skin="TS"] .ib-modal, #app[skin="TX"] .ib-modal { border-color: #2ed9c3; }
.ib-modal-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 12px 16px; border-bottom: 1px solid var(--ib-border); background: var(--ib-surface-alt); }
.ib-modal-title { font-size: 14px; font-weight: 700; display: flex; align-items: center; gap: 8px; }
.ib-modal-close { width: 28px; height: 28px; border-radius: 6px; border: 1px solid var(--ib-border); background: transparent; color: var(--ib-muted); font-size: 16px; line-height: 1; cursor: pointer; }
.ib-modal-close:hover { color: var(--ib-text); border-color: var(--ib-accent-border); }
.ib-modal-body { padding: 14px 16px; display: flex; flex-direction: column; gap: 8px; flex: 1; min-height: 0; }
.ib-modal-note { font-size: 12px; color: var(--ib-muted); }
.ib-modal-textarea { width: 100%; height: 360px; max-height: 58vh; padding: 10px 12px; border-radius: var(--ib-radius-sm); border: 1px solid var(--ib-input-border); background: var(--ib-code-bg); color: var(--ib-code-text); font-family: "JetBrains Mono",Consolas,"Lucida Console",monospace; font-size: 11.5px; line-height: 1.5; resize: none; outline: none; white-space: pre-wrap; word-break: break-word; overflow: auto; }
.ib-modal-foot { display: flex; align-items: center; justify-content: flex-end; gap: 8px; padding: 10px 16px; border-top: 1px solid var(--ib-border); background: var(--ib-surface-alt); flex-wrap: wrap; }
.FormTitle em { color: var(--ib-accent); font-style: normal; }
@media (max-width: 780px) {
	.ib-card { padding: 12px; } .ib-header { flex-direction: column; align-items: flex-start; }
	.ib-settings-table td { max-width: 70%; flex-wrap: wrap; }
	.ib-card-head { align-items: flex-end; flex-wrap: wrap; }
}
</style>
<script type="text/javascript">
var dbus = {};
var count_down = -1, refresh_flag = 0;
var IFACE_CUSTOM = "__custom__";
helpcontent[99] = new Array("",
	"选择接光猫的物理 WAN 接口，接口名取自固件，可能是 eth0 或 eth1。",
	"选择接 IPTV 设备或下游路由器的物理 LAN 接口，共享交换芯片的机型只显示 CPU 侧父口；下游交换机也须放行运营商 VLAN。",
	"IPTV 使用的 VLAN ID。各地运营商不同，请向你的宽带运营商确认（常见为 43）。留空按 43 处理；插件会自动创建 brv<VID> 和对应的 VLAN 子接口。",
	"组播 snooping：默认关闭。当前桥只有两个端口，作为透明 IPTV 二层桥时不需要开启。",
	"组播 querier：默认关闭。桥本身没有 IP，不应主动成为组播查询器。",
	"选择 IPTV 设备或下游交换机实际连接的 LAN 物理口。共享交换芯片的机型会按本机型号自动列出 LAN1/LAN2/LAN3；插件把该口以 tagged 方式加入 IPTV VLAN，同时保留它在普通 LAN VLAN1 中的 untagged 流量。"
);
function E(id){ return document.getElementById(id); }
function init(){ show_menu(menu_hook); build_hint_links(); register_event(); get_dbus_data(); check_status(); setTimeout(applyThemeContrast,60); }
function menu_hook(title,tab){ tabtitle[tabtitle.length-1]=new Array("","IPTV 单线桥"); tablink[tablink.length-1]=new Array("","Module_iptvbridge.asp"); }
function build_hint_links(){
	var hint_map=[["th_wan",1],["th_lan",2],["th_vid",3],["th_snooping",4],["th_querier",5],["th_swport",6]];
	for(var i=0;i<hint_map.length;i++){var el=E(hint_map[i][0]);if(el) el.innerHTML='<a class="hintstyle" href="javascript:void(0);" onClick="openHint(99,'+hint_map[i][1]+');">'+el.innerHTML+'</a>';}
}
function parseRgb(str){if(!str)return null;var m=str.match(/rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*([\d.]+))?\s*\)/i);if(!m)return null;var a=typeof m[4]==="undefined"?1:parseFloat(m[4]);if(a===0)return null;return[parseInt(m[1],10),parseInt(m[2],10),parseInt(m[3],10)];}
function applyThemeContrast(){try{var app=E("app");if(!app)return;if(window.parent&&window.parent.webWrapper){app.classList.add("ib-ui-light");return;}var target=document.querySelector("#FormTitle td")||document.body;var rgb=parseRgb(window.getComputedStyle(target).backgroundColor)||parseRgb(window.getComputedStyle(document.body).backgroundColor);if(rgb){var lum=.299*rgb[0]+.587*rgb[1]+.114*rgb[2];if(lum>155)app.classList.add("ib-ui-light");else app.classList.remove("ib-ui-light");}}catch(e){}}
function updateStatusVisual(state){
	var pill=E("ib_status_pill"),dot=E("ib_status_dot");pill.classList.remove("is-running","is-warn","is-error","is-pending");dot.classList.remove("running","warn","error","pending");
	if(state.indexOf("运行中")==0&&state.indexOf("成员不完整")==-1){pill.classList.add("is-running");dot.classList.add("running");E("ib_hero").classList.add("is-running");}
	else if(state=="已关闭"||state=="未运行"){pill.classList.add("is-warn");dot.classList.add("warn");E("ib_hero").classList.remove("is-running");}
	else if(state.indexOf("异常")!=-1||state.indexOf("成员不完整")!=-1||state=="查询失败"){pill.classList.add("is-error");dot.classList.add("error");E("ib_hero").classList.remove("is-running");}
	else{pill.classList.add("is-pending");dot.classList.add("pending");E("ib_hero").classList.remove("is-running");}
}
function register_event(){$(document).on("change","#iptvbridge_master_enable",function(){save(this.checked?1:0);});$("#LoadingBar").on("click",function(e){if(e.target===this)count_down=-1;});}

function get_dbus_data(){$.ajax({type:"GET",url:"/_api/iptvbridge_",dataType:"json",async:false,success:function(data){dbus=data.result[0]||{};conf2obj();show_hide_element();fill_iface_selects();}});}
function build_iface_select(sid,list,def){
	var sel=E(sid),inp=E(sid+"_custom");if(!sel)return;var saved=dbus[sid]||"",seen={},items=String(list||"").split(/\s+/);sel.options.length=0;
	for(var i=0;i<items.length;i++){if(!items[i]||seen[items[i]])continue;seen[items[i]]=1;sel.options[sel.options.length]=new Option(items[i],items[i]);}
	sel.options[sel.options.length]=new Option("其它（手动输入）",IFACE_CUSTOM);
	if(saved&&!seen[saved]){var base=String(saved).replace(/\..*$/,"");if(base&&seen[base])saved=base;}
	if(saved&&!seen[saved]){sel.value=IFACE_CUSTOM;if(inp)inp.value=saved;}else if(saved){sel.value=saved;}else if(seen[def]){sel.value=def;}else if(sel.options.length){sel.selectedIndex=0;}
	toggle_iface_custom(sid);
}
function build_swport_select(list){
	var row=E("row_swport"),sel=E("iptvbridge_swport");if(!row||!sel)return;
	var items=String(list||"").split(/\s+/),seen={},shown=[];sel.options.length=0;
	for(var i=0;i<items.length;i++){if(!items[i]||seen[items[i]])continue;seen[items[i]]=1;shown.push(items[i]);}
	if(!shown.length){row.style.display="none";sel.value="";return;}
	row.style.display="";
	sel.options[sel.options.length]=new Option("请选择 IPTV 所接的 LAN 口","");
	for(var j=0;j<shown.length;j++){sel.options[sel.options.length]=new Option(shown[j]+" 口",shown[j]);}
	var saved=dbus["iptvbridge_swport"]||"";
	if(saved&&!seen[saved]){sel.options[sel.options.length]=new Option(saved,saved);}
	sel.value=saved;
}
function toggle_iface_custom(sid){var sel=E(sid),inp=E(sid+"_custom");if(sel&&inp)inp.style.display=sel.value==IFACE_CUSTOM?"":"none";}
function iface_value(sid){var sel=E(sid);if(!sel)return"";if(sel.value==IFACE_CUSTOM){var inp=E(sid+"_custom");return inp?String(inp.value).replace(/^\s+|\s+$/g,""):"";}return sel.value;}
function fill_iface_selects(callback){
	var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvbridge_config.sh","params":["ifaces"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",async:true,success:function(response){var p=String(response.result).split("|");build_iface_select("iptvbridge_wan",p[0],"");build_iface_select("iptvbridge_lan",p[1],"lan4");build_swport_select(p[2]);if(callback)callback(true);},error:function(){if(callback)callback(false);}});
}
function refresh_ifaces(){
	var msg=E("iface_refresh_msg"),swsel=E("iptvbridge_swport"),cur_wan=iface_value("iptvbridge_wan"),cur_lan=iface_value("iptvbridge_lan"),cur_sw=swsel?swsel.value:"",old_wan=dbus["iptvbridge_wan"],old_lan=dbus["iptvbridge_lan"],old_sw=dbus["iptvbridge_swport"];
	if(msg)msg.innerHTML="刷新中...";dbus["iptvbridge_wan"]=cur_wan;dbus["iptvbridge_lan"]=cur_lan;dbus["iptvbridge_swport"]=cur_sw;
	fill_iface_selects(function(ok){dbus["iptvbridge_wan"]=old_wan;dbus["iptvbridge_lan"]=old_lan;dbus["iptvbridge_swport"]=old_sw;if(msg){msg.innerHTML=ok?"接口列表已刷新":"刷新失败";setTimeout(function(){if(msg)msg.innerHTML="";},2500);}});
}
function conf2obj(){
	if(E("iptvbridge_vid")&&dbus["iptvbridge_vid"])E("iptvbridge_vid").value=dbus["iptvbridge_vid"];
	if(E("iptvbridge_snooping"))E("iptvbridge_snooping").checked=dbus["iptvbridge_snooping"]=="1";
	if(E("iptvbridge_querier"))E("iptvbridge_querier").checked=dbus["iptvbridge_querier"]=="1";
	if(dbus["iptvbridge_version"]&&E("iptvbridge_version"))E("iptvbridge_version").innerHTML="&nbsp;v"+dbus["iptvbridge_version"];
}
function show_hide_element(){var enabled=dbus["iptvbridge_enable"]=="1";E("iptvbridge_master_enable").checked=enabled;E("iptvbridge_apply_2").style.display=enabled?"":"none";if(E("iptvbridge_enable"))E("iptvbridge_enable").value=enabled?"1":"0";}
function check_status(){
	var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvbridge_config.sh","params":["status"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){
		var p=String(response.result).split("|"),state=p[0]||"未知";E("iptvbridge_status").innerHTML=state;updateStatusVisual(state);
		var running=state.indexOf("运行中")==0?"1":"0";if(state=="已关闭"||state=="未运行"||state.indexOf("成员不完整")!=-1)running="0";
		if(running=="1"&&dbus["iptvbridge_enable"]!="1"){dbus["iptvbridge_enable"]="1";show_hide_element();}
	},error:function(){E("iptvbridge_status").innerHTML="查询失败";updateStatusVisual("查询失败");}});
	setTimeout(check_status,10000);
}
function save(flag){
	var db_iptvbridge={};db_iptvbridge["iptvbridge_enable"]=flag?String(flag):"0";
	db_iptvbridge["iptvbridge_wan"]=iface_value("iptvbridge_wan");db_iptvbridge["iptvbridge_lan"]=iface_value("iptvbridge_lan");
	var _swsel=E("iptvbridge_swport");db_iptvbridge["iptvbridge_swport"]=_swsel?String(_swsel.value||""):"";
	db_iptvbridge["iptvbridge_vid"]=String(E("iptvbridge_vid").value||"").replace(/^\s+|\s+$/g,"");
	db_iptvbridge["iptvbridge_snooping"]=E("iptvbridge_snooping").checked?"1":"0";db_iptvbridge["iptvbridge_querier"]=E("iptvbridge_querier").checked?"1":"0";
	if(flag&&(!db_iptvbridge["iptvbridge_wan"]||!db_iptvbridge["iptvbridge_lan"]||db_iptvbridge["iptvbridge_wan"]==db_iptvbridge["iptvbridge_lan"])){alert("请选择两个不同的接口。");return;}
	if(flag&&E("row_swport")&&E("row_swport").style.display!="none"&&!db_iptvbridge["iptvbridge_swport"]){alert("请选择 IPTV 所接的 LAN 物理口。");return;}
	var _vid=db_iptvbridge["iptvbridge_vid"];if(_vid!=""){var _v=parseInt(_vid,10);if(isNaN(_v)||_v<2||_v>4094){alert("VLAN ID 必须是 2-4094 之间的数字（留空按 43 处理）");return;}}
	var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvbridge_config.sh","params":["web_submit"],"fields":db_iptvbridge};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){if(response.result=="busy"){alert("已有配置操作正在执行。");return;}if(response.result==id)get_log(2);}});
}
function do_log(){var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvbridge_config.sh","params":["log"],"fields":""};$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),success:function(){get_log(1);},error:function(){get_log(1);}});}
function get_log(flag){
	showALLoadingBar();
	$.ajax({url:flag==1?"/_temp/iptvbridge_diag.txt":"/_temp/iptvbridge_log.txt",type:"GET",cache:false,dataType:"text",success:function(response){
		var area=E("log_content"),text=""+response;
		if(text.search("IPTVBRIDGEDONE")!=-1){area.value=text.replace("IPTVBRIDGEDONE"," ");area.scrollTop=area.scrollHeight;if(flag==1){count_down=-1;refresh_flag=0;}else{count_down=6;refresh_flag=1;}count_down_close();return false;}
		area.value=text.replace("IPTVBRIDGEDONE"," ");area.scrollTop=area.scrollHeight;setTimeout(function(){get_log(flag);},500);
	},error:function(){E("loading_block_title").innerHTML="暂无日志信息 ...";E("log_content").value="日志文件为空，请关闭本窗口！";refresh_flag=0;count_down=-1;count_down_close();return false;}});
}
function showALLoadingBar(){document.scrollingElement.scrollTop=0;E("loading_block_title").innerHTML="IPTV 单线桥日志信息";E("LoadingBar").classList.remove("ib-hidden");}
function hideALLoadingBar(){E("LoadingBar").classList.add("ib-hidden");if(refresh_flag=="1"){if(typeof refreshpage=="function")refreshpage();else location.reload();}}
function copyTextarea(id){var el=E(id);if(!el)return;if(navigator.clipboard&&navigator.clipboard.writeText)navigator.clipboard.writeText(el.value);else{el.select();document.execCommand("copy");}}
function count_down_close(){if(count_down=="0"){hideALLoadingBar();return;}if(count_down<0){E("ok_button1").innerHTML="关闭";return false;}E("ok_button1").innerHTML="自动关闭（"+count_down+"）";--count_down;setTimeout(function(){count_down_close();},1000);}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
	<div id="TopBanner"></div><div id="Loading" class="popup_bg"></div>
	<div id="LoadingBar" class="ib-modal-mask ib-hidden"><div class="ib-modal" role="dialog" aria-modal="true" aria-labelledby="loading_block_title"><div class="ib-modal-head"><div class="ib-modal-title"><span id="loading_block_title">IPTV 单线桥日志信息</span><span class="ib-badge ib-badge-neutral">查看中</span></div><button type="button" class="ib-modal-close" onclick="hideALLoadingBar();" title="关闭">&times;</button></div><div class="ib-modal-body"><div class="ib-modal-note">请等待日志显示完毕，在此期间请不要刷新本页面。</div><textarea id="log_content" class="ib-modal-textarea" readonly="readonly" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea></div><div class="ib-modal-foot"><button type="button" class="ib-btn ib-btn-sm" onclick="do_log();">刷新日志</button><button type="button" class="ib-btn ib-btn-sm" onclick="copyTextarea('log_content');">复制日志</button><button type="button" id="ok_button1" class="ib-btn ib-btn-primary ib-btn-sm" onclick="hideALLoadingBar();">关闭</button></div></div></div>
	<table class="content" align="center" cellpadding="0" cellspacing="0"><tr><td width="17">&nbsp;</td><td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td><td valign="top"><div id="tabMenu" class="submenuBlock"></div><table width="98%" border="0" align="left" cellpadding="0" cellspacing="0"><tr><td align="left" valign="top"><table width="760px" border="0" cellpadding="0" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle"><tr><td bgcolor="#4D595D" colspan="3" valign="top">
		<div class="ib-wrap">
			<div class="ib-header"><div class="ib-title-group"><span class="ib-title">IPTV 单线桥</span><div class="ib-meta-row"><span class="ib-badge">插件版本<span id="iptvbridge_version"></span></span><a class="ib-badge ib-badge-link" href="https://github.com/2TimesMeta/koolcenter_iptvbridge/blob/main/Changelog.txt" target="_blank" rel="noopener noreferrer">更新日志 ↗</a></div><div class="ib-meta-row"><span class="ib-badge ib-badge-neutral">VLAN 透明二层桥 / IPTV 与普通 LAN 共用网口</span></div></div><button type="button" id="return_btn" class="ib-btn ib-btn-back" onclick="reload_Soft_Center();"><svg class="ib-back-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 14 4 9 9 4"></polyline><path d="M20 20v-7a4 4 0 0 0-4-4H4"></path></svg><span>返回软件中心</span></button></div>
			<div id="ib_hero" class="ib-card ib-card-hero">
				<svg class="ib-bridge-anim" viewBox="0 0 250 96" fill="none" aria-hidden="true" focusable="false">
					<circle class="ib-bridge-halo" cx="125" cy="48" r="32" fill="currentColor"/>
					<g stroke="currentColor" stroke-width="1.1" stroke-linecap="round" stroke-linejoin="round">
						<rect x="15" y="27" width="48" height="42" rx="5" fill="var(--ib-hero-bg)" fill-opacity=".88"/><path d="M23 35h12M23 42h12M23 49h12M23 56h12"/>
						<rect x="187" y="27" width="48" height="42" rx="5" fill="var(--ib-hero-bg)" fill-opacity=".88"/><path d="M215 35h12M215 42h12M215 49h12M215 56h12"/>
						<path class="ib-bridge-path" d="M63 39h124M63 58h124" stroke-opacity=".45"/>
						<path d="M99 39v19M151 39v19M99 48h52"/>
						<circle cx="99" cy="39" r="3" fill="var(--ib-hero-bg)"/><circle cx="151" cy="39" r="3" fill="var(--ib-hero-bg)"/><circle cx="99" cy="58" r="3" fill="var(--ib-hero-bg)"/><circle cx="151" cy="58" r="3" fill="var(--ib-hero-bg)"/>
					</g>
					<g fill="currentColor"><circle class="ib-port-led" cx="49" cy="35" r="1.8"/><circle class="ib-port-led l2" cx="54" cy="35" r="1.8"/><circle class="ib-port-led l3" cx="59" cy="35" r="1.8"/><circle class="ib-port-led" cx="193" cy="35" r="1.8"/><circle class="ib-port-led l2" cx="198" cy="35" r="1.8"/><circle class="ib-port-led l3" cx="203" cy="35" r="1.8"/></g>
					<g class="ib-bridge-packet forward" fill="currentColor"><circle r="5" opacity=".16"/><circle r="2.2"/></g><g class="ib-bridge-packet reverse" fill="var(--ib-ok)"><circle r="5" opacity=".16"/><circle r="2.2"/></g>
					<g fill="currentColor" font-family="inherit" text-anchor="middle"><text x="39" y="82" font-size="9" font-weight="600">WAN</text><text x="211" y="82" font-size="9" font-weight="600">LAN</text><text x="125" y="32" font-size="8" font-weight="600">VLAN 43</text><text x="125" y="78" font-size="8" opacity=".55">Bridge</text></g>
				</svg>
				<div class="ib-status-top"><span id="ib_status_pill" class="ib-status-pill is-pending" role="status" aria-live="polite"><span id="ib_status_dot" class="ib-dot pending"></span><span id="iptvbridge_status">查询中...</span></span><label class="ib-master-switch" for="iptvbridge_master_enable"><span class="ib-master-switch-label">启用 IPTV 单线桥</span><span class="ib-switch"><input id="iptvbridge_master_enable" type="checkbox" aria-label="启用 IPTV 单线桥插件总开关"/><span class="ib-slider"></span></span></label></div>
				<div class="ib-status-top" style="margin-top:12px;padding-top:10px;border-top:1px solid var(--ib-border);"><div class="ib-quick-actions"><button type="button" class="ib-btn ib-btn-sm" onclick="do_log();"><span>诊断日志</span></button><a class="ib-btn ib-btn-sm ib-btn-quiet" href="https://github.com/2TimesMeta/koolcenter_iptvbridge" target="_blank" rel="noopener noreferrer">项目地址 ↗</a></div><div class="ib-quick-actions"><button type="button" id="iptvbridge_apply_2" class="ib-btn ib-btn-sm ib-btn-tool ib-btn-primary" style="display:none;" onclick="save(2);"><svg class="ib-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6v5h-5M4 18v-5h5M6.1 9a7 7 0 0 1 11.5-2.6L20 9M4 15l2.4 2.6A7 7 0 0 0 17.9 15"/></svg><span>重启</span></button></div></div>
			</div>
			<div id="iptvbridge_settings" class="ib-card">
				<div class="ib-card-head"><div class="ib-card-title"><svg class="ib-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 6h3m5 0h10M3 18h10m5 0h3M3 12h8m5 0h5"/><circle cx="8.5" cy="6" r="2.5"/><circle cx="13.5" cy="12" r="2.5"/><circle cx="15.5" cy="18" r="2.5"/></svg><span>桥接设置</span></div><div class="ib-toolbar"><span id="iface_refresh_msg" class="ib-toolbar-msg"></span><button type="button" class="ib-btn ib-btn-sm" onclick="refresh_ifaces();" title="重新扫描路由器当前可用的网络接口">刷新接口</button></div></div>
				<table class="ib-settings-table"><tbody>
					<tr><th id="th_wan">WAN 接口</th><td><select id="iptvbridge_wan" onchange="toggle_iface_custom('iptvbridge_wan')"></select><input type="text" id="iptvbridge_wan_custom" class="ib-input" style="display:none" placeholder="例：eth1"/></td></tr>
					<tr><th id="th_lan">LAN 接口</th><td><select id="iptvbridge_lan" onchange="toggle_iface_custom('iptvbridge_lan')"></select><input type="text" id="iptvbridge_lan_custom" class="ib-input" style="display:none" placeholder="例：lan4"/></td></tr>
					<tr id="row_swport" style="display:none"><th id="th_swport">LAN 物理口</th><td><select id="iptvbridge_swport"></select></td></tr>
					<tr><th id="th_vid">VLAN ID</th><td><input type="text" id="iptvbridge_vid" class="ib-input" placeholder="43" inputmode="numeric"/><span class="ib-unit">留空按 43 处理，范围为 2–4094</span></td></tr>
					<tr><th id="th_snooping">组播 snooping</th><td><label class="ib-switch ib-switch-sm" for="iptvbridge_snooping"><input id="iptvbridge_snooping" type="checkbox"/><span class="ib-slider"></span></label></td></tr>
					<tr><th id="th_querier">组播 querier</th><td><label class="ib-switch ib-switch-sm" for="iptvbridge_querier"><input id="iptvbridge_querier" type="checkbox"/><span class="ib-slider"></span></label></td></tr>
				</tbody></table>
			</div>
			<input type="hidden" id="iptvbridge_enable" value="" />
			<div class="ib-note">点击设置项标签可查看详细说明。WAN、LAN 必须选择不同接口；LAN 物理口由固件机型自动识别，IPTV 与普通 LAN 共用该口的下游交换机也需要放行运营商 IPTV VLAN。</div>
		</div>
	</td></tr></table></td></tr></table></td></tr></table>
	<div id="footer"></div>
</body>
</html>
