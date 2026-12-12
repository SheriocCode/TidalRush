extends Node

# Only a version, never an arbitrary download URL, is accepted from the network.
const RELEASES = "https://github.com/SheriocCode/TidalRush-Releases/releases/"
const MANIFEST = RELEASES + "latest/download/update.json"
const PACKAGE = "games.tidalrush.coast"
var local_code = int(ProjectSettings.get_setting("application/config/build_code", 0))
var local_name = str(ProjectSettings.get_setting("application/config/version", ""))
var request = HTTPRequest.new()
var checking = false
var available = false
var version = ""
var apk_bytes = 0
var status = ""
var last_tap = -10000

func _ready():
	add_child(request)
	request.timeout = 10.0
	request.max_redirects = 5
	request.body_size_limit = 16384
	request.request_completed.connect(_completed)
	if OS.has_feature("android") and not OS.has_feature("editor"):
		check()

func check():
	if checking: return
	checking = true
	status = ""
	if request.request(MANIFEST, ["Cache-Control: no-cache"]) != OK:
		checking = false
		status = "检查失败 · 重试"

func _completed(result, response_code, _headers, body):
	checking = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		status = "暂未发布 · 重试" if response_code == 404 else "网络异常 · 重试"
		return
	if not accept_manifest(JSON.parse_string(body.get_string_from_utf8())):
		status = "版本信息异常 · 重试"

func accept_manifest(data) -> bool:
	if not data is Dictionary or data.get("package") != PACKAGE:
		return false
	var code = data.get("code")
	var size = data.get("bytes")
	var tag = data.get("version")
	if typeof(code) not in [TYPE_INT, TYPE_FLOAT] or typeof(size) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	if not (code >= 1 and code <= 2100000000 and floor(code) == code): return false
	if not (size >= 1 and size <= 1073741824 and floor(size) == size): return false
	if typeof(tag) != TYPE_STRING or tag.length() > 16: return false
	var parts = tag.split(".")
	if parts.size() not in [2,3]: return false
	for part in parts:
		if part.is_empty() or not part.is_valid_int() or str(int(part)) != part or int(part) < 0:
			return false
	available = int(code) > local_code
	version = tag
	apk_bytes = int(size)
	status = "" if available else "已是最新版"
	return true

func download_url():
	return RELEASES + "download/v" + version + "/TidalRush.apk"

func caption():
	if checking: return "正在检查更新…"
	if available:
		return "下载 v" + version if status.is_empty() else status
	return "v" + local_name + "   /   " + ("检查更新" if status.is_empty() else status)

func activate():
	var now = Time.get_ticks_msec()
	if checking or now - last_tap < 1500: return
	last_tap = now
	if not available:
		check()
		return
	# The system downloader owns the APK and installer confirmation.
	# The game never needs access to shared storage or install permissions.
	if OS.shell_open(download_url()) == OK:
		status = "重新下载 v" + version
	else:
		status = "打开失败 · 重试"
