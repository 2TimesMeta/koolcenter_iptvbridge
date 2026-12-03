<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="/res/icon-iptvbridge.png" />
<link rel="icon" href="/res/icon-iptvbridge.png" />
<title>软件中心 - IPTV 单线桥</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<link rel="stylesheet" type="text/css" href="usp_style.css">
<link rel="stylesheet" type="text/css" href="css/element.css">
<link rel="stylesheet" type="text/css" href="/res/softcenter.css">
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/res/softcenter.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<style>
a:focus { outline: none; }
.SimpleNote { padding: 5px 5px; }
i { color: #FC0; font-style: normal; }
.loadingBarBlock { width: 740px; }
.popup_bar_bg_ks {
  position: fixed; margin: auto; top: 0; left: 0; width: 100%; height: 100%;
  z-index: 99; filter: alpha(opacity=90); background-repeat: repeat;
  visibility: hidden; overflow: hidden;
  background: rgba(68, 79, 83, 0.85) none repeat scroll 0 0 !important;
  background-position: 0 0; background-size: cover; opacity: .94;
}
.FormTitle em { color: #00ffe4; font-style: normal; }
.FormTable th { width: 30%; }
.formfonttitle { font-family: Roboto-Light, "Microsoft JhengHei"; font-size: 18px; margin-left: 5px; }
.FormTitle, .FormTable, .FormTable th, .FormTable td, .FormTable thead td { font-size: 14px; font-family: Roboto-Light, "Microsoft JhengHei"; }
/* VLAN ID 输入框：未填写时用背景灰字提示常见取值，不占用输入框的值 */
#iptvbridge_vid::-webkit-input-placeholder { color: #8C8C8C; }
#iptvbridge_vid::-moz-placeholder { color: #8C8C8C; }
#iptvbridge_vid:-ms-input-placeholder { color: #8C8C8C; }
#iptvbridge_vid::placeholder { color: #8C8C8C; }
/* 设置表上方的工具条：刷新按钮沿用 ks_btn 原样式，只调整位置与间距 */
.iptvbridge_toolbar { margin: 0 4px 6px 0; text-align: right; }
.iptvbridge_toolbar .iptvbridge_tip { margin-right: 8px; font-size: 12px; color: #99FF00; }
</style>
<script type="text/javascript">
var dbus = {};
var log_timer = null, log_tries = 0, log_active = 0, count_down = 0, refresh_flag = 0;
var IFACE_CUSTOM = "__custom__";

// 设置项说明：沿用固件原生的 helpcontent + openHint 弹窗，与 IGMP Proxy 插件同一逻辑/样式
helpcontent[99] = new Array("",
"选择接光猫的物理 WAN 接口，接口名取自固件，可能是 eth0 或 eth1。",
"选择接 IPTV 设备或下游路由器的物理 LAN 接口，共享交换芯片的机型只显示 CPU 侧父口；下游交换机也须放行运营商 VLAN。",
"IPTV 使用的 VLAN ID。各地运营商不同，请向你的宽带运营商确认（常见为 43）。留空按 43 处理；插件会自动创建 brv<VID> 和对应的 VLAN 子接口。",
"组播 snooping：默认关闭。当前桥只有两个端口，作为透明 IPTV 二层桥时不需要开启。",
"组播 querier：默认关闭。桥本身没有 IP，不应主动成为组播查询器。");

function E(id) { return document.getElementById(id); }

function init() {
show_menu(menu_hook);
build_hint_links();
get_dbus_data();
check_status();
}

function menu_hook(title, tab) {
tabtitle[tabtitle.length - 1] = new Array("", "IPTV 单线桥");
tablink[tablink.length - 1] = new Array("", "Module_iptvbridge.asp");
}

function build_hint_links() {
var hint_map = [
["th_wan", 1],
["th_lan", 2],
["th_vid", 3],
["th_snooping", 4],
["th_querier", 5]
];
for (var i = 0; i < hint_map.length; i++) {
var el = E(hint_map[i][0]);
if (!el) continue;
el.innerHTML = '<a class="hintstyle" href="javascript:void(0);" onClick="openHint(99,' + hint_map[i][1] + ');">' + el.innerHTML + '</a>';
}
}

function get_dbus_data() {
$.ajax({
type: "GET",
url: "/_api/iptvbridge_",
dataType: "json",
async: false,
success: function(data) {
dbus = data.result[0] || {};
conf2obj();
show_hide_element();
fill_iface_selects();
}
});
}

function build_iface_select(sid, list, def) {
var sel = E(sid);
var inp = E(sid + "_custom");
if (!sel) return;
var saved = dbus[sid] || "";
var seen = {};
var items = String(list || '').split(/\s+/);
sel.options.length = 0;
for (var i = 0; i < items.length; i++) {
if (!items[i] || seen[items[i]]) continue;
seen[items[i]] = 1;
sel.options[sel.options.length] = new Option(items[i], items[i]);
}
sel.options[sel.options.length] = new Option('其它（手动输入）', IFACE_CUSTOM);
if (saved && !seen[saved]) {
sel.value = IFACE_CUSTOM;
if (inp) inp.value = saved;
} else if (saved) {
sel.value = saved;
} else if (seen[def]) {
sel.value = def;
} else if (sel.options.length) {
sel.selectedIndex = 0;
}
toggle_iface_custom(sid);
}

function toggle_iface_custom(sid) {
var sel = E(sid);
var inp = E(sid + '_custom');
if (!sel || !inp) return;
inp.style.display = (sel.value == IFACE_CUSTOM) ? "" : "none";
}

function iface_value(sid) {
var sel = E(sid);
if (!sel) return "";
if (sel.value == IFACE_CUSTOM) {
var inp = E(sid + '_custom');
return inp ? String(inp.value).replace(/^\s+|\s+$/g, '') : "";
}
return sel.value;
}

function fill_iface_selects(callback) {
var id = parseInt(Math.random() * 100000000);
var postData = {"id": id, "method": "iptvbridge_config.sh", "params": ["ifaces"], "fields": ""};
$.ajax({
type: "POST",
url: "/_api/",
data: JSON.stringify(postData),
dataType: "json",
async: true,
success: function(response) {
var p = String(response.result).split("|");
build_iface_select('iptvbridge_wan', p[0], '');
build_iface_select('iptvbridge_lan', p[1], 'lan4');
if (callback) callback(true);
},
error: function() {
if (callback) callback(false);
}
});
}

// 刷新时保留用户尚未保存的选择，避免刚手动填写的接口被重置
function refresh_ifaces() {
var msg = E('iface_refresh_msg');
var cur_wan = iface_value('iptvbridge_wan');
var cur_lan = iface_value('iptvbridge_lan');
var old_wan = dbus['iptvbridge_wan'];
var old_lan = dbus['iptvbridge_lan'];
if (msg) msg.innerHTML = '刷新中...';
dbus['iptvbridge_wan'] = cur_wan;
dbus['iptvbridge_lan'] = cur_lan;
fill_iface_selects(function(ok){
dbus['iptvbridge_wan'] = old_wan;
dbus['iptvbridge_lan'] = old_lan;
if (msg) {
msg.innerHTML = ok ? '接口列表已刷新' : '刷新失败';
setTimeout(function(){ if (msg) msg.innerHTML = ''; }, 2500);
}
});
}

function conf2obj() {
if (E('iptvbridge_vid') && dbus['iptvbridge_vid'])
E('iptvbridge_vid').value = dbus['iptvbridge_vid'];
if (E('iptvbridge_snooping')) E('iptvbridge_snooping').checked = (dbus['iptvbridge_snooping'] == '1');
if (E('iptvbridge_querier')) E('iptvbridge_querier').checked = (dbus['iptvbridge_querier'] == '1');
if (dbus['iptvbridge_version'] && E('iptvbridge_version'))
E('iptvbridge_version').innerHTML = ' - ' + dbus['iptvbridge_version'];
}

// 按钮显示规则与 IPTV Proxy 插件保持一致：
//   未开启 → 只显示「开启」；已开启 → 显示「重启」与「关闭」。
// 运行态以 dbus 的 iptvbridge_enable 为准，三个插件用同一套判断。
function show_hide_element(){
	if(dbus['iptvbridge_enable'] == '1'){
		E('iptvbridge_apply_1').style.display = 'none';
		E('iptvbridge_apply_2').style.display = '';
		E('iptvbridge_apply_0').style.display = '';
	}else{
		E('iptvbridge_apply_1').style.display = '';
		E('iptvbridge_apply_2').style.display = 'none';
		E('iptvbridge_apply_0').style.display = 'none';
	}
	if (E('iptvbridge_enable')) {
		E('iptvbridge_enable').value = dbus['iptvbridge_enable'] || '0';
	}
}

function check_status() {
var id = parseInt(Math.random() * 100000000);
var postData = {"id": id, "method": "iptvbridge_config.sh", "params": ['status'], "fields": ""};
$.ajax({
type: "POST",
url: "/_api/",
data: JSON.stringify(postData),
dataType: "json",
success: function(response) {
var p = String(response.result).split("|");
var state = p[0] || '未知';
if (E('iptvbridge_status')) E('iptvbridge_status').innerHTML = state;
// 桥的状态由后端实测得到；如果它与页面记住的开关不一致（例如被开机钩子
// 重建、或在别处改过 dbus），以实测状态为准同步按钮，避免出现「显示关闭
// 但桥其实还在」的错位。
var running = (state.indexOf('运行中') == 0) ? '1' : '0';
if (state == '已关闭' || state == '未运行' || state.indexOf('成员不完整') != -1) { running = '0'; }
if (running == '1' && dbus['iptvbridge_enable'] != '1') {
dbus['iptvbridge_enable'] = '1';
show_hide_element();
}
},
error: function() {
if (E('iptvbridge_status')) E('iptvbridge_status').innerHTML = '查询失败';
}
});
setTimeout(check_status, 10000);
}

// 提交并启停，参数与 IPTV Proxy 插件一致：1=开启，2=重启，其它=关闭。
function save(flag){
	var db_iptvbridge = {};
	if(flag){
		db_iptvbridge['iptvbridge_enable'] = String(flag);
	}else{
		db_iptvbridge['iptvbridge_enable'] = '0';
	}
	// 接口项是「下拉框 + 可选的手动输入」，最终值交给 iface_value 决定
	db_iptvbridge['iptvbridge_wan'] = iface_value('iptvbridge_wan');
	db_iptvbridge['iptvbridge_lan'] = iface_value('iptvbridge_lan');
	db_iptvbridge['iptvbridge_vid'] = String(E('iptvbridge_vid').value || '').replace(/^\s+|\s+$/g, '');
	db_iptvbridge['iptvbridge_snooping'] = E('iptvbridge_snooping').checked ? '1' : '0';
	db_iptvbridge['iptvbridge_querier'] = E('iptvbridge_querier').checked ? '1' : '0';

	// 前端先做一次范围校验，避免把明显错误的配置写进 dbus
	if (flag && (!db_iptvbridge['iptvbridge_wan'] || !db_iptvbridge['iptvbridge_lan'] || db_iptvbridge['iptvbridge_wan'] == db_iptvbridge['iptvbridge_lan'])) {
		alert('请选择两个不同的接口。');
		return;
	}
	var _vid = db_iptvbridge['iptvbridge_vid'];
	if (_vid != '') {
		var _v = parseInt(_vid, 10);
		if (isNaN(_v) || _v < 2 || _v > 4094) {
			alert('VLAN ID 必须是 2-4094 之间的数字（留空按 43 处理）');
			return;
		}
	}

	var id = parseInt(Math.random() * 100000000);
	var postData = {"id": id, "method": "iptvbridge_config.sh", "params": ["web_submit"], "fields": db_iptvbridge};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			if (response.result == 'busy') {
				alert('已有配置操作正在执行。');
				return;
			}
			if(response.result == id){
				get_log(2);
			}
		}
	});
}

function do_log() {
var id = parseInt(Math.random() * 100000000);
var postData = {"id": id, "method": "iptvbridge_config.sh", "params": ["log"], "fields": ""};
$.ajax({
type: "POST",
url: "/_api/",
data: JSON.stringify(postData),
success: function(response) { get_log(1); },
error: function() { get_log(1); }
});
}

function get_log(flag) {
E("ok_button").style.visibility = "hidden";
showALLoadingBar();
$.ajax({
url: flag == 1 ? '/_temp/iptvbridge_diag.txt' : '/_temp/iptvbridge_log.txt',
type: 'GET',
cache: false,
dataType: 'text',
success: function(response) {
var area = E("log_content");
var text = "" + response;
if (text.search("IPTVBRIDGEDONE") != -1) {
area.value = text.replace("IPTVBRIDGEDONE", " ");
E("ok_button").style.visibility = "visible";
area.scrollTop = area.scrollHeight;
if (flag == 1) {
count_down = -1;
refresh_flag = 0;
} else {
count_down = 6;
refresh_flag = 1;
}
count_down_close();
return false;
}
area.value = text.replace("IPTVBRIDGEDONE", " ");
area.scrollTop = area.scrollHeight;
setTimeout(function(){ get_log(flag); }, 500);
},
error: function() {
E("loading_block_title").innerHTML = "&nbsp;&nbsp;暂无日志信息 ...";
E("log_content").value = "日志文件为空，请关闭本窗口！";
E("ok_button").style.visibility = "visible";
refresh_flag = 0;
count_down = -1;
count_down_close();
return false;
}
});
}

function showALLoadingBar() {
document.scrollingElement.scrollTop = 0;
E("loading_block_title").innerHTML = "&nbsp;&nbsp;IPTV 单线桥日志信息";
E("LoadingBar").style.visibility = "visible";
var page_h = window.innerHeight || document.documentElement.clientHeight || document.body.clientHeight;
var page_w = window.innerWidth || document.documentElement.clientWidth || document.body.clientWidth;
var log_h = E("loadingBarBlock").clientHeight;
var log_w = E("loadingBarBlock").clientWidth;
var log_h_offset = (page_h - log_h) / 2;
var log_w_offset = (page_w - log_w) / 2 + 90;
$('#loadingBarBlock').offset({top: log_h_offset, left: log_w_offset});
}

function hideALLoadingBar() {
E("LoadingBar").style.visibility = "hidden";
E("ok_button").style.visibility = "hidden";
if (refresh_flag == "1") {
if (typeof refreshpage == "function") {
refreshpage();
} else {
location.reload();
}
}
}

function count_down_close() {
if (count_down == "0") {
hideALLoadingBar();
}
if (count_down < 0) {
E("ok_button1").value = "手动关闭";
return false;
}
E("ok_button1").value = "自动关闭（" + count_down + "）";
--count_down;
setTimeout(function(){ count_down_close(); }, 1000);
}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<div id="LoadingBar" class="popup_bar_bg_ks" style="z-index:201;">
<table cellpadding="5" cellspacing="0" id="loadingBarBlock" class="loadingBarBlock" align="center">
<tr><td height="100">
<div id="loading_block_title" style="margin:10px 0 10px 10px;font-size:12pt;">IPTV 单线桥 - 诊断日志</div>
<div style="margin-left:15px;margin-right:15px;outline:1px solid #3c3c3c;overflow:hidden">
<textarea cols="50" rows="22" wrap="off" readonly="readonly" id="log_content" style="border:1px solid #000;width:99%;font-family:'Lucida Console';font-size:11px;background:transparent;color:#FFFFFF;outline:none;padding-left:5px;"></textarea>
</div>
<div id="ok_button" class="apply_gen" style="background:#000;visibility:hidden;">
<input id="ok_button1" class="button_gen" type="button" onclick="hideALLoadingBar()" value="确定">
</div>
</td></tr>
</table>
</div>
<table class="content" align="center" cellpadding="0" cellspacing="0">
<tr>
<td width="17">&nbsp;</td>
<td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td>
<td valign="top">
<div id="tabMenu" class="submenuBlock"></div>
<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
<tr><td align="left" valign="top">
<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle">
<tr><td bgcolor="#4D595D" colspan="3" valign="top">
<div>&nbsp;</div>
<div class="formfonttitle">IPTV 单线桥<label id="iptvbridge_version"></label></div>
<div style="float:right;width:15px;height:25px;margin-top:-20px">
<img id="return_btn" alt="" onclick="reload_Soft_Center();" align="right" style="cursor:pointer;position:absolute;margin-left:-30px;margin-top:-25px;" title="返回软件中心" src="/images/backprev.png" onmouseover="this.src='/images/backprevclick.png'" onmouseout="this.src='/images/backprev.png'" />
</div>
<div style="margin:10px 0 10px 5px;" class="splitLine"></div>
<div class="SimpleNote">
IPTV 单线桥：创建 <em>VLAN 透明二层桥</em>，让普通 LAN 和 IPTV VLAN 共用同一个 LAN 口
<span><a type="button" class="ks_btn" href="javascript:void(0);" onclick="do_log()" style="margin-left:5px;">诊断日志</a></span>
</div>
<div id="iptvbridge_status_pannel">
<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
<thead><tr><td colspan="2">IPTV 单线桥 - 状态</td></tr></thead>
<tr><th>运行状态</th><td><span style="margin-left:4px" id="iptvbridge_status">查询中...</span></td></tr>
</table>
</div>
<div id="iptvbridge_settings" style="margin-top:10px">
<div class="iptvbridge_toolbar">
<span id="iface_refresh_msg" class="iptvbridge_tip"></span><a class="ks_btn" href="javascript:void(0);" onclick="refresh_ifaces()" title="重新扫描路由器当前可用的网络接口">刷新接口</a>
</div>
<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable">
<thead><tr><td colspan="2">IPTV 单线桥 - 设置（点击标签文字查看该项说明）</td></tr></thead>
<tr><th id="th_wan">WAN 接口</th><td><select id="iptvbridge_wan" class="input_option" style="margin-left:4px" onchange="toggle_iface_custom('iptvbridge_wan')"></select><input type="text" id="iptvbridge_wan_custom" class="input_15_table" style="margin-left:4px;display:none" placeholder="例：eth1"></td></tr>
<tr><th id="th_lan">LAN 接口</th><td><select id="iptvbridge_lan" class="input_option" style="margin-left:4px" onchange="toggle_iface_custom('iptvbridge_lan')"></select><input type="text" id="iptvbridge_lan_custom" class="input_15_table" style="margin-left:4px;display:none" placeholder="例：lan4"></td></tr>
<tr><th id="th_vid">VLAN ID</th><td><input type="text" id="iptvbridge_vid" class="input_6_table" style="margin-left:4px" placeholder="43"><span style="margin-left:8px;font-size:12px;color:#8C8C8C;">留空按 43 处理，具体请咨询宽带运营商</span></td></tr>
<tr><th id="th_snooping">组播 snooping</th><td><input type="checkbox" id="iptvbridge_snooping" style="vertical-align:middle;"></td></tr>
<tr><th id="th_querier">组播 querier</th><td><input type="checkbox" id="iptvbridge_querier" style="vertical-align:middle;"></td></tr>
</table>
</div>
<div style="margin:10px 0 10px 0; text-align:center;">
<input type="hidden" id="iptvbridge_enable" value="">
<input class="button_gen" id="iptvbridge_apply_1" type="button" style="display:none;margin-left:5px;" onclick="save(1)" value="开启">
<input class="button_gen" id="iptvbridge_apply_2" type="button" style="display:none;margin-left:5px;" onclick="save(2)" value="重启">
<input class="button_gen" id="iptvbridge_apply_0" type="button" style="display:none;margin-left:5px;" onclick="save(0)" value="关闭">
</div>
</td></tr>
</table>
</td></tr>
</table>
</td>
</tr>
</table>
<div id="footer"></div>
</body>
</html>
