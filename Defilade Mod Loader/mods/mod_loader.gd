extends Node
## Defilade mod loader. Loaded at startup by the mod hook DLL.
## Finds mods in <game>/mods/<id>/mod.json, runs the ones switched on, keeps a log
## (shown in the manager's LOGS tab), and adds a MODS entry to the main menu and to
## the in-game Esc menu, both opening the mod manager (_core/mod_manager.gd).
##
## A mod is a folder with:
##   mod.json  {"id", "name", "version", "author", "description", "entry": "main.gd",
##              "tab": "TITLE" (optional: a tool shown as its own MODS-screen tab with its
##              on/off switch there, instead of in the mod list),
##              "requires": {"other_mod_id": "1.2.0"} (optional: mods this one can't work
##              without, with the oldest version that will do; they are switched on with
##              it, and it is switched off with them)}
## Every mod starts switched off. The player's on/off choice for each mod is saved in
## mods.cfg and used on every later launch, also after the mod updates.
##   main.gd   a script that extends Node. Optional hooks it can define:
##               mod_init(loader)                 called once when the mod starts
##               on_scene_changed(scene)          the game switched scene (menu, match...)
##               on_menu_ready(container)         the main menu's button list appeared
##               on_pause_menu_ready(container)   the in-game Esc menu's button list appeared
##               mod_disable()                    called just before the mod is switched off
##             Its node has metas "mod_id" and "mod_dir" (its folder).
## Mod zips in mods/ (dropped in by the player) or mods/_bundled are installed at launch
## when the mod isn't installed yet or the zip is newer than the installed copy.
##             Mods can write to the LOGS tab with loader.log_info/log_warn/log_error(id, text, details).
##             An error also records by itself where it happened (main menu, match...) and when.

signal log_added

const VERSION := "0.5.4"
const MENU_MARKERS := ["SINGLE PLAYER", "MULTIPLAYER", "OPTIONS", "QUIT"]
# Words that identify the in-game Esc menu's buttons.
const PAUSE_SETTINGS := ["OPTIONS", "SETTINGS"]
const PAUSE_BACK := ["RESUME", "CONTINUE", "RETURN", "BACK"]
const PAUSE_EXIT := ["QUIT", "MAIN MENU", "LEAVE", "SURRENDER", "EXIT", "DISCONNECT", "ABANDON", "FORFEIT"]
const HIGHLIGHT_EDGE := Color("c9a464")
const MAX_LOG := 500
const SAME_WITHIN := 8             # an error that keeps coming back is counted, not listed again

var mods_dir := ""
var release := ""                 # the whole set's release, such as "v9"
var mods := {}                    # id -> info Dictionary (see read_manifest)
var order: Array[String] = []     # ids sorted by name
var menu_container: Control       # main menu list
var menu_button: Button           # MODS in the main menu
var pause_container: Control      # in-game Esc menu list
var pause_button: Button          # MODS in the Esc menu
var manager                       # _core/mod_manager.gd (CanvasLayer)
var updater                       # _core/updater.gd (the UPDATES tab)
var log_entries: Array = []       # {"time", "level": info|warn|error, "source", "text", "more": details or "", "times": how often}
var notices: Array = []           # lines for the main menu, besides mods that failed to start
var tabs: Array = []              # extra MODS-screen tabs added by mods (see add_tab)

var _cfg := ConfigFile.new()
var _cfg_path := ""
var _check_left := 0.0
var _id_re := RegEx.create_from_string("^[A-Za-z0-9_-]+$")
var _capture                      # _core/log_capture.gd (engine Logger), if available
var _hover := {}                  # MODS Button -> hovered?
var _base_font := {}              # MODS Button -> its font_color override, or null
var _muted := {}                  # game Button -> its own "normal" style, while hidden
var _muted_copy := {}             # game Button -> the plain style shown in its place
var _scene: Node                  # last current_scene seen, for on_scene_changed
var _pause_scan_left := 0.0
var _pause_tick := 0.0
var _pause_was_open := false
var _pause_diags := 3             # temporary: times to record the Esc menu layout if not found
var _note: CanvasLayer            # the message on the main menu
var _note_shut := ""              # the message the player closed
var _about_logged := false        # the game and PC lines, once per start
var _hl_logs := 3                 # temporary: times to record how the game highlights its items


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mods_dir = OS.get_executable_path().get_base_dir().path_join("mods")
	_cfg_path = mods_dir.path_join("mods.cfg")
	if not FileAccess.file_exists(_cfg_path):   # a fresh install: updates come by themselves
		_cfg.set_value("updates", "auto", true)
		_cfg.save(_cfg_path)
	_cfg.load(_cfg_path)
	release = _release_in(FileAccess.get_file_as_string(mods_dir.path_join("_core/release.md")))
	_start_capture()
	log_info("loader", "Mod loader %s started. Mods folder: %s" % [VERSION, mods_dir])

	var ms = ResourceLoader.load(mods_dir.path_join("_core/mod_manager.gd"), "", ResourceLoader.CACHE_MODE_IGNORE)
	if ms and ms.can_instantiate():
		manager = ms.new()
		manager.name = "ModManager"
		manager.loader = self
		get_tree().root.add_child.call_deferred(manager)
	else:
		log_error("loader", "Couldn't load the mod manager (_core/mod_manager.gd).")

	scan()
	_install_bundled()
	for id in order:
		if mods[id]["enabled"]:
			for other in _switch_on_needs(id):
				notices.append("%s was switched on, because %s needs it." % [mods[other]["name"], mods[id]["name"]])
			start_mod(id)

	var us = ResourceLoader.load(mods_dir.path_join("_core/updater.gd"), "", ResourceLoader.CACHE_MODE_IGNORE)
	if us and us.can_instantiate() and manager:
		updater = us.new()
		updater.name = "Updater"
		updater.loader = self
		add_child(updater)
	else:
		log_error("loader", "Couldn't load the updater (_core/updater.gd).")


# Mod zips: dropped into mods/ by the player, or shipped in mods/_bundled. Each is
# unpacked at launch if its mod isn't installed yet, or if the zip's version is newer.
func _install_bundled() -> void:
	for dir in [mods_dir, mods_dir.path_join("_bundled")]:
		_install_zips_in(dir)
	scan()


func _install_zips_in(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		if f.get_extension().to_lower() != "zip":
			continue
		var zp := dir.path_join(f)
		var z := ZIPReader.new()
		if z.open(zp) != OK:
			log_error("loader", "Couldn't open %s." % f)
			continue
		var data = null
		for e in z.get_files():
			if e.get_file() == "mod.json":
				data = JSON.parse_string(z.read_file(e).get_string_from_utf8())
				break
		z.close()
		if typeof(data) != TYPE_DICTIONARY or not data.has("id"):
			log_error("loader", "%s has no usable mod.json, so it isn't a mod." % f)
			continue
		var id := str(data["id"])
		var newer := str(data.get("version", "0"))
		if mods.has(id) and not mods[id]["broken"] and _version_cmp(newer, str(mods[id]["version"])) <= 0:
			continue
		install_zip(zp)


func _version_cmp(a: String, b: String) -> int:
	var pa := a.split(".")
	var pb := b.split(".")
	for i in maxi(pa.size(), pb.size()):
		var x := pa[i].to_int() if i < pa.size() else 0
		var y := pb[i].to_int() if i < pb.size() else 0
		if x != y:
			return 1 if x > y else -1
	return 0


# Calls a hook (e.g. on_scene_changed) on every running mod that defines it.
func _call_mods(method: String, arg) -> void:
	for id in order:
		var node = mods[id]["node"]
		if is_instance_valid(node) and node.has_method(method):
			node.call(method, arg)


func _exit_tree() -> void:
	if _capture:
		OS.call("remove_logger", _capture)


func _process(delta: float) -> void:
	_drain_capture()
	var scene := get_tree().current_scene
	if scene != _scene:
		_scene = scene
		if scene:
			_call_mods("on_scene_changed", scene)
	_check_left -= delta
	if _check_left <= 0.0:
		_check_left = 1.0
		_keep_manager_on_top()
		if not _menu_ok():
			_find_menu()
		_show_notices()
	_watch_pause()
	if _pause_scan_left > 0.0:
		_pause_scan_left -= delta
		_pause_tick -= delta
		if _pause_tick <= 0.0:
			_pause_tick = 0.25
			if not _pause_ok():
				_find_pause_menu()
		if _pause_scan_left <= 0.0 and not _pause_ok():
			_pause_diag()
	_update_hover()


# ---------------------------------------------------------------- log

## For mods: add a tab to the MODS screen. build(view: Control) fills it once;
## refresh() (optional) runs each time the tab is shown. Removed when the mod stops.
func add_tab(key: String, title: String, mod_id: String, build: Callable, refresh: Callable = Callable()) -> void:
	remove_tab(key)
	tabs.append({"key": key, "title": title, "mod": mod_id, "build": build, "refresh": refresh})
	if manager and manager.has_method("tabs_changed"):
		manager.tabs_changed()


func remove_tab(key: String) -> void:
	for i in range(tabs.size() - 1, -1, -1):
		if tabs[i]["key"] == key:
			tabs.remove_at(i)
	if manager and manager.has_method("tabs_changed"):
		manager.tabs_changed()


func log_info(source: String, text: String, more := "") -> void:
	_add_log("info", source, text, more)


func log_warn(source: String, text: String, more := "") -> void:
	_add_log("warn", source, text, more)


func log_error(source: String, text: String, more := "") -> void:
	_add_log("error", source, text, more)


func error_count() -> int:
	var n := 0
	for e in log_entries:
		if e["level"] == "error":
			n += 1
	return n


func clear_log() -> void:
	log_entries.clear()
	log_added.emit()


func _add_log(level: String, source: String, text: String, more := "") -> void:
	text = _private(text)
	more = _private(more)
	if level != "info":
		for i in range(log_entries.size() - 1, maxi(-1, log_entries.size() - 1 - SAME_WITHIN), -1):
			var e: Dictionary = log_entries[i]
			if e["level"] == level and e["source"] == source and e["text"] == text:
				e["times"] += 1
				e["last"] = Time.get_time_string_from_system()
				if e["times"] in [2, 10, 100, 1000]:   # now and then: it can be every frame
					print("[modloader] %s %s: again (%d times): %s" % [level.to_upper(), source, e["times"], text])
					log_added.emit()
				return
	if level == "error":
		more = "\n".join(PackedStringArray([more, "Happened %s, %s after the game started." % [_where_now(), _long(Time.get_ticks_msec() / 1000)]])).strip_edges()
	log_entries.append({"time": Time.get_time_string_from_system(), "level": level, "source": source, "text": text, "more": more, "times": 1, "last": ""})
	if log_entries.size() > MAX_LOG:
		log_entries.pop_front()
	var tag := "" if level == "info" else level.to_upper() + " "
	print("[modloader] %s%s: %s" % [tag, source, text])
	for line in more.split("\n", false):
		print("[modloader]     " + line)
	log_added.emit()


## Logs get shared, and a folder can hold the player's Windows name: C:/Users/<name> becomes ~.
func _private(s: String) -> String:
	var home := OS.get_environment("USERPROFILE")
	if home.length() < 4:
		return s
	return s.replacen(home.replace("\\", "/"), "~").replacen(home, "~")


func _long(s: int) -> String:
	return "%d s" % s if s < 60 else "%d min %d s" % [s / 60, s % 60]


func _where_now() -> String:
	if _at_main_menu():
		return "at the main menu"
	var g = get_tree().root.get_node_or_null("Main") if is_inside_tree() else null
	if g == null:
		return "while the game was starting" if not _about_logged else "between screens"
	if not is_instance_valid(menu_container) and not _about_logged:
		return "while the game was starting"
	var net = g.get("net_game")
	return "in an online match" if net is Object and is_instance_valid(net) and net.get("live") == true else "in a match or while loading one"


## The game's own version: from its settings, or as its main menu shows it.
## "v9", or "" for anything that isn't a release number.
func _release_in(s: String) -> String:
	s = s.strip_edges()
	return s if s.begins_with("v") and s.substr(1).is_valid_int() else ""


## Everything here matches release s of the set.
func set_release(s: String) -> void:
	s = _release_in(s)
	if s == "" or s == release:
		return
	release = s
	var f := FileAccess.open(mods_dir.path_join("_core/release.md"), FileAccess.WRITE)
	if f:
		f.store_string(s + "\n")


func _game_version() -> String:
	var v := str(ProjectSettings.get_setting("application/config/version", ""))
	if v != "":
		return v
	var top: Node = menu_container if is_instance_valid(menu_container) else null
	while top and not (top is CanvasLayer):
		top = top.get_parent()
	var re := RegEx.create_from_string("v?(\\d+\\.\\d+\\.\\d+)")
	for l in (top.find_children("*", "Label", true, false) if top else []):
		var hit := re.search(l.text)
		if hit:
			return hit.get_string(1)
	return "unknown"


## What is needed to look into a problem: versions, PC and mods. Nothing that says who it is.
func about() -> PackedStringArray:
	var out := PackedStringArray()
	if release != "":
		out.append("Release %s of the whole set" % release)
	out.append("Defilade %s, mod loader %s, Godot %s" % [_game_version(), VERSION, Engine.get_version_info()["string"]])
	var size := DisplayServer.window_get_size()
	out.append("%s %s, %s, %d GB memory, window %d x %d" % [OS.get_name(), OS.get_version(), RenderingServer.get_video_adapter_name(),
		roundi(float(OS.get_memory_info().get("physical", 0)) / 1073741824.0), size.x, size.y])
	var list := PackedStringArray()
	for id in order:
		var m: Dictionary = mods[id]
		var state := "" if m["enabled"] else " (off)"
		if m["enabled"] and not is_instance_valid(m["node"]):
			state = " (NOT RUNNING: %s)" % (m["error"] if m["error"] != "" else "unknown")
		list.append("%s %s%s" % [id, m["version"], state])
	out.append("Mods: " + (", ".join(list) if list.size() else "none"))
	out.append("Automatic updates: " + ("on" if bool(_cfg.get_value("updates", "auto", false)) else "off"))
	return out


func _log(s: String) -> void:
	log_info("loader", s)


func _start_capture() -> void:
	if not OS.has_method("add_logger"):
		log_warn("loader", "This engine build can't pass script errors to LOGS; only loader messages will show.")
		return
	var cs = ResourceLoader.load(mods_dir.path_join("_core/log_capture.gd"), "", ResourceLoader.CACHE_MODE_IGNORE)
	if cs == null or not cs.can_instantiate():
		log_warn("loader", "Script-error capture couldn't load; only loader messages will show.")
		return
	_capture = cs.new()
	_capture.mods_dir = mods_dir.to_lower()
	OS.call("add_logger", _capture)


func _drain_capture() -> void:
	if _capture == null:
		return
	for e in _capture.take():
		var file: String = e["file"]
		var rel := file.substr(mods_dir.length() + 1) if file.to_lower().begins_with(mods_dir.to_lower()) else file
		var source := rel.get_slice("/", 0) if rel.contains("/") else "loader"
		var where := "%s line %d: " % [rel.get_file(), e["line"]] if rel != "" else ""
		_add_log(e["level"], source, where + str(e["text"]), str(e.get("more", "")))


# ---------------------------------------------------------------- mods

func scan() -> void:
	var found := {}
	var d := DirAccess.open(mods_dir)
	if d:
		for sub in d.get_directories():
			if sub.begins_with("_") or sub.begins_with("."):
				continue
			var mp := mods_dir.path_join(sub).path_join("mod.json")
			if not FileAccess.file_exists(mp):
				continue
			var info := read_manifest(mp)
			if found.has(info["id"]):
				log_warn(sub, "Skipped: another mod already uses the id \"%s\"." % info["id"])
				continue
			found[info["id"]] = info
	for id in mods:
		if not found.has(id) and is_instance_valid(mods[id]["node"]):
			stop_mod(id)
	for id in found:
		var info: Dictionary = found[id]
		var old: Dictionary = mods.get(id, {})
		info["node"] = old.get("node")
		info["enabled"] = bool(_cfg.get_value("enabled", id, false))
		if info["error"] == "" and is_instance_valid(info["node"]) == false:
			info["error"] = old.get("error", "") if info["enabled"] else ""
	mods = found
	order.assign(found.keys())
	order.sort_custom(func(a, b): return str(mods[a]["name"]).to_lower() < str(mods[b]["name"]).to_lower())


func read_manifest(path: String) -> Dictionary:
	var folder := path.get_base_dir().get_file()
	var info := {"id": folder, "name": folder, "version": "?", "author": "", "description": "",
		"entry": "main.gd", "tab": "", "path": path.get_base_dir(), "error": "", "broken": false, "node": null, "enabled": false, "requires": {}, "details": []}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		info["error"] = "mod.json isn't valid JSON"
		info["broken"] = true
		log_error(folder, "mod.json isn't valid JSON, so this mod can't be used.")
		return info
	for k in ["id", "name", "version", "author", "description", "entry", "tab"]:
		if data.has(k):
			info[k] = str(data[k])
	if data.get("requires") is Dictionary:
		info["requires"] = data["requires"]
	if data.get("details") is Array:
		info["details"] = data["details"]   # points for its page in MODS
	if not _valid_id(info["id"]):
		log_error(folder, "Its id \"%s\" may only use letters, numbers, - and _." % info["id"])
		info["error"] = "its id may only use letters, numbers, - and _"
		info["broken"] = true
		info["id"] = folder
	return info


## Switches a mod on or off, and with it the mods it needs or that need it.
## Returns the ids of the others that were switched.
func set_enabled(id: String, on: bool) -> Array:
	var others := []
	if not mods.has(id):
		return others
	if on:
		if missing_need(id) == "":
			others = _switch_on_needs(id)
		_set_flag(id, true)
		start_mod(id)
	else:
		for other in order:
			if other != id and mods[other]["enabled"] and _needs(other).has(id):
				_switch_off(other)
				others.append(other)
				log_info("loader", "%s was switched off, because it needs %s." % [mods[other]["name"], mods[id]["name"]])
		_switch_off(id)
	return others


func _switch_off(id: String) -> void:
	_set_flag(id, false)
	stop_mod(id)
	if not mods[id]["broken"]:
		mods[id]["error"] = ""


func _set_flag(id: String, on: bool) -> void:
	mods[id]["enabled"] = on
	_cfg.set_value("enabled", id, on)
	_cfg.save(_cfg_path)


## Every mod this one can't work without, those they need included, first things first.
func _needs(id: String, seen: Array = []) -> Array:
	var out := []
	for other in mods[id]["requires"] if mods.has(id) else {}:
		if other == id or seen.has(other):
			continue
		seen.append(other)
		out.append_array(_needs(other, seen))
		out.append(str(other))
	return out


## Why a mod can't have what it needs ("it needs X, which isn't installed"), or "".
func missing_need(id: String) -> String:
	for who in [id] + _needs(id):
		if not mods.has(who):
			continue   # said below, by the mod that asks for it
		for other in mods[who]["requires"]:
			var oldest := str(mods[who]["requires"][other])
			if not mods.has(other):
				return "it needs %s, which isn't installed" % _nice(other)
			if mods[other]["broken"]:
				return "it needs %s, which has a problem of its own" % mods[other]["name"]
			if _version_cmp(str(mods[other]["version"]), oldest) < 0:
				return "it needs %s %s or newer (yours is %s)" % [mods[other]["name"], oldest, mods[other]["version"]]
	return ""


## "dougs_menu_ui" as a name, for a mod that isn't there to give its own.
func _nice(id: String) -> String:
	return id.replace("_", " ").capitalize().replace("Dougs ", "Doug's ").replace(" Ui", " UI")


func _switch_on_needs(id: String) -> Array:
	var out := []
	if missing_need(id) != "":
		return out
	for other in _needs(id):
		if not mods[other]["enabled"]:
			_set_flag(other, true)
			out.append(other)
			log_info("loader", "%s was switched on, because %s needs it." % [mods[other]["name"], mods[id]["name"]])
		start_mod(other)
	return out


func start_mod(id: String) -> bool:
	var m: Dictionary = mods[id]
	if is_instance_valid(m["node"]):
		return true
	if m["broken"]:
		return false
	var lacks := missing_need(id)
	for other in _needs(id):
		if lacks == "" and not is_instance_valid(mods[other]["node"]) and not start_mod(other):
			lacks = "it needs %s, which couldn't start" % mods[other]["name"]
	if lacks != "":
		m["error"] = lacks
		log_error(id, "Couldn't start: %s." % lacks)
		return false
	var sp: String = str(m["path"]).path_join(m["entry"])
	if not FileAccess.file_exists(sp):
		m["error"] = "its script %s is missing" % m["entry"]
		log_error(id, "Couldn't start: %s is missing from its folder." % m["entry"])
		return false
	var script = ResourceLoader.load(sp, "", ResourceLoader.CACHE_MODE_IGNORE)
	if script == null or not (script is Script) or not script.can_instantiate():
		m["error"] = "its script has an error (see LOGS)"
		log_error(id, "Couldn't start: %s has an error (details above, if captured)." % m["entry"])
		return false
	var node = script.new()
	if not (node is Node):
		m["error"] = "its script must extend Node"
		log_error(id, "Couldn't start: %s must extend Node." % m["entry"])
		return false
	node.name = ("mod_" + id).validate_node_name()
	node.set_meta("mod_id", id)
	node.set_meta("mod_dir", m["path"])
	add_child(node)
	m["node"] = node
	m["error"] = ""
	if node.has_method("mod_init"):
		node.mod_init(self)
	if get_tree().current_scene and node.has_method("on_scene_changed"):
		node.on_scene_changed(get_tree().current_scene)
	if _menu_ok() and node.has_method("on_menu_ready"):
		node.on_menu_ready(menu_container)
	if _pause_ok() and node.has_method("on_pause_menu_ready"):
		node.on_pause_menu_ready(pause_container)
	log_info(id, "Started v%s." % m["version"])
	return true


func stop_mod(id: String) -> void:
	var node = mods[id]["node"]
	if is_instance_valid(node):
		if node.has_method("mod_disable"):
			node.mod_disable()
		remove_child(node)
		node.queue_free()
		log_info(id, "Stopped.")
	for tab in tabs.duplicate():
		if tab["mod"] == id:
			remove_tab(tab["key"])
	mods[id]["node"] = null


func install_zip(zip_path: String) -> Dictionary:
	var r := _install_zip(zip_path)
	if r["ok"]:
		log_info("loader", r["message"])
	else:
		log_error("loader", "Install failed: " + r["message"])
	return r


func _install_zip(zip_path: String) -> Dictionary:
	var z := ZIPReader.new()
	if z.open(zip_path) != OK:
		return {"ok": false, "message": "Couldn't open %s." % zip_path.get_file()}
	var files := z.get_files()
	var manifest := ""
	for f in files:
		if f.get_file() == "mod.json" and (manifest == "" or f.count("/") < manifest.count("/")):
			manifest = f
	if manifest == "":
		z.close()
		return {"ok": false, "message": "%s has no mod.json, so it isn't a mod." % zip_path.get_file()}
	var prefix := manifest.get_base_dir()
	var data = JSON.parse_string(z.read_file(manifest).get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY:
		z.close()
		return {"ok": false, "message": "The mod.json in %s isn't valid JSON." % zip_path.get_file()}
	var fallback := prefix.get_file() if prefix != "" else zip_path.get_file().get_basename()
	var id := str(data.get("id", fallback))
	if not _valid_id(id):
		z.close()
		return {"ok": false, "message": "Mod id \"%s\" may only use letters, numbers, - and _." % id}

	var old_version := ""
	var was_on := false
	if mods.has(id):
		old_version = mods[id]["version"]
		was_on = mods[id]["enabled"]
		stop_mod(id)

	var target := mods_dir.path_join(id)
	var count := 0
	var failed := PackedStringArray()
	for f in files:
		if f.ends_with("/"):
			continue
		if prefix != "" and not f.begins_with(prefix + "/"):
			continue
		var rel: String = f.substr(prefix.length() + 1) if prefix != "" else f
		if rel.contains("..") or rel.begins_with("/") or rel.contains(":"):
			continue
		var out := target.path_join(rel)
		DirAccess.make_dir_recursive_absolute(out.get_base_dir())
		var fa := FileAccess.open(out, FileAccess.WRITE)
		if fa:
			fa.store_buffer(z.read_file(f))
			fa.close()
			count += 1
		else:
			failed.append("%s: %s" % [rel, error_string(FileAccess.get_open_error())])
	z.close()
	if failed.size():
		log_warn(id, "%d of its files couldn't be written." % failed.size(), "\n".join(failed.slice(0, 8)))

	scan()
	if not mods.has(id):
		return {"ok": false, "message": "Copied %d files, but the mod didn't show up. Check its mod.json." % count}
	var m: Dictionary = mods[id]
	if was_on or m["enabled"]:
		start_mod(id)
	if old_version != "":
		return {"ok": true, "message": "Updated %s from v%s to v%s." % [m["name"], old_version, m["version"]]}
	if m["enabled"]:
		return {"ok": true, "message": "Installed %s v%s." % [m["name"], m["version"]]}
	return {"ok": true, "message": "Installed %s v%s. Switch it on below." % [m["name"], m["version"]]}


# ---------------------------------------------------------------- main menu message

## Mods that are on but couldn't start, and mods switched on for another, in a small box at
## the top of the main menu until it's closed.
func _show_notices() -> void:
	var lines := PackedStringArray(notices)
	for id in order:
		var m: Dictionary = mods[id]
		if m["enabled"] and m["error"] != "" and not is_instance_valid(m["node"]):
			lines.append("%s isn't running: %s." % [m["name"], m["error"]])
	var text := "\n".join(lines)
	var here: bool = text != "" and text != _note_shut and _at_main_menu() and not (manager != null and manager.visible)
	if not here:
		if is_instance_valid(_note):
			_note.visible = false
		return
	if not is_instance_valid(_note):
		_note = _build_note()
		add_child(_note)
	var box: Control = _note.get_node("Box")
	var l: Label = _note.get_node("Box/Row/Text")
	if l.text != text:
		l.text = text
	if is_instance_valid(menu_button):
		l.add_theme_font_override("font", menu_button.get_theme_font("font"))
	# As wide as its longest line, up to a limit; longer lines wrap. Centred at the top.
	var wide := 0.0
	for line in text.split("\n"):
		wide = maxf(wide, l.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
	var room := box.get_viewport_rect().size.x
	l.custom_minimum_size.x = minf(ceilf(wide) + 2.0, minf(760.0, room - 300.0))
	box.reset_size()
	box.position = Vector2(roundf((room - box.size.x) * 0.5), 14.0)
	_note.visible = true


func _at_main_menu() -> bool:
	var n: Node = menu_container if is_instance_valid(menu_container) and menu_container.is_inside_tree() else null
	while n and not (n is CanvasLayer):
		n = n.get_parent()
	return n != null and n.visible


func _build_note() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "ModNotice"
	layer.layer = 110
	var box := PanelContainer.new()
	box.name = "Box"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.065, 0.97)
	sb.border_color = HIGHLIGHT_EDGE
	sb.border_width_left = 3
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel", sb)
	layer.add_child(box)
	var row := HBoxContainer.new()
	row.name = "Row"
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var l := Label.new()
	l.name = "Text"
	l.add_theme_font_size_override("font_size", 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(l)
	for what in ["OPEN MODS", "CLOSE"]:
		var press := func():
			_note_shut = l.text
			layer.visible = false
			if what == "OPEN MODS" and manager:
				manager.open()
		var b: Button = manager.make_button(what, press) if manager else Button.new()
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(b)
	return layer


func _valid_id(id: String) -> bool:
	return _id_re.search(id) != null


# ---------------------------------------------------------------- MODS buttons

func is_mouse_over_mods_button() -> bool:
	for b in [menu_button, pause_button]:
		if is_instance_valid(b) and b.is_visible_in_tree() and is_mouse_over(b):
			return true
	return false


## True when the mouse is over a control, compared in screen space so it holds
## whatever scaling or offset the game gives its menu layer. Mods can use this too.
func is_mouse_over(c: Control) -> bool:
	var rect: Rect2 = c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)
	return rect.has_point(c.get_viewport().get_mouse_position())


## The game menu the manager was opened from (Esc menu in a match, else main menu).
func active_menu_container() -> Control:
	if is_instance_valid(pause_button) and pause_button.is_visible_in_tree():
		return pause_container
	return menu_container if is_instance_valid(menu_container) else null


## Called by the manager whenever Esc is pressed while it is closed.
func on_escape() -> void:
	_pause_scan_left = 2.5
	_pause_tick = 0.0


## The Esc menu can also be opened with the MENU button on screen: look for it then too.
func _watch_pause() -> void:
	var scene := get_tree().current_scene
	var pm = scene.get_node_or_null("PauseMenu") if scene else null
	var open := false
	if pm is CanvasLayer and pm.visible:
		for c in pm.get_children():
			if c is Control and not (c is BaseButton) and c.visible:   # the MENU button lives here too
				open = true
				break
	if open and not _pause_was_open and not _pause_ok():
		on_escape()
	_pause_was_open = open


func _make_mods_button(src: Button) -> Button:
	var b: Button = src.duplicate(0)   # look only: no signals, scripts or groups
	for c in b.get_children():
		if c.has_meta("mod_added"):    # don't copy what a mod attached to the source
			c.free()
	b.name = "ModsButton"
	b.text = "MODS"
	b.disabled = false
	b.visible = true
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(_on_mods_pressed)
	if b.flat:
		# Flat buttons draw no background, so draw a highlight like the game's:
		# light fill with a gold left edge, shown on hover.
		var hl := Panel.new()
		hl.name = "ModsHighlight"
		hl.set_meta("loader_added", true)
		var hs := StyleBoxFlat.new()
		hs.bg_color = Color(1, 1, 1, 0.075)
		hs.border_width_left = 3
		hs.border_color = HIGHLIGHT_EDGE
		hs.set_corner_radius_all(3)
		hl.add_theme_stylebox_override("panel", hs)
		hl.set_anchors_preset(Control.PRESET_FULL_RECT)
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hl.show_behind_parent = true
		hl.visible = false
		b.add_child(hl)
	_base_font[b] = b.get_theme_color("font_color") if b.has_theme_color_override("font_color") else null
	_hover[b] = false
	return b


func _on_mods_pressed() -> void:
	if manager and not manager.visible:
		manager.open()


# The game's menu buttons ignore the mouse: the game tracks the selected item itself
# and keeps the last one lit. So MODS behaves the same way (it stays lit until another
# item is chosen), and while it is lit the game's own highlight on its last item is
# hidden by giving that button the plain style the rest of the menu uses.
func is_mods_lit() -> bool:
	for b in _hover.keys():
		if is_instance_valid(b) and _hover[b] and b.is_visible_in_tree():
			return true
	return false


func _update_hover() -> void:
	var nav := _nav_key_pressed()
	for b in _hover.keys():
		if not is_instance_valid(b):
			_hover.erase(b)
			_base_font.erase(b)
			continue
		var manager_open: bool = manager != null and manager.visible
		var lit: bool = _hover[b]
		if not b.is_visible_in_tree():
			lit = false
		elif not manager_open and (is_mouse_over(b) or b.is_hovered()):
			lit = true
		elif lit and (nav or (not manager_open and _mouse_over_other(b))):
			lit = false
		if lit:
			_mute_game_highlight(b)   # every frame, in case the game swaps its styles
		if lit == _hover[b]:
			continue
		_hover[b] = lit
		var hl = b.get_node_or_null("ModsHighlight")
		if hl:
			hl.visible = lit
		if lit:
			b.add_theme_color_override("font_color", Color.WHITE)
			if b == menu_button:
				_log_game_highlight()
		else:
			_unmute_game_highlight()
			if _base_font[b] != null:
				b.add_theme_color_override("font_color", _base_font[b])
			else:
				b.remove_theme_color_override("font_color")


func _nav_key_pressed() -> bool:
	for a in ["ui_up", "ui_down"]:
		if InputMap.has_action(a) and Input.is_action_just_pressed(a):
			return true
	return false


func _mouse_over_other(mods: Button) -> bool:
	var box := mods.get_parent()
	if box == null:
		return false
	for c in box.get_children():
		if c != mods and c is Button and c.is_visible_in_tree() and is_mouse_over(c):
			return true
	return false


func _style_sig(sb) -> String:
	if sb is StyleBoxFlat:
		return "%s|%s|%d|%d" % [sb.bg_color, sb.border_color, sb.border_width_left, sb.border_width_bottom]
	return str(sb)


func _mute_game_highlight(mods: Button) -> void:
	var box := mods.get_parent()
	if box == null:
		return
	# The look most of the buttons share is the resting one; any that differ are lit.
	var buttons := []
	var counts := {}
	var sample := {}
	for c in box.get_children():
		if c == mods or not (c is Button) or not c.has_theme_stylebox_override("normal"):
			continue
		var cur = c.get_theme_stylebox("normal")
		var own = cur
		if _muted.has(c) and _muted_copy.get(c) == cur:
			own = _muted[c]              # judge it by the game's style, not our copy
		var sig := _style_sig(own)
		counts[sig] = int(counts.get(sig, 0)) + 1
		if not sample.has(sig):
			sample[sig] = own
		buttons.append([c, cur, own, sig])
	if buttons.size() < 3:
		return
	var rest_sig := ""
	var best := -1
	for s in counts.keys():
		if int(counts[s]) > best:
			best = int(counts[s])
			rest_sig = s
	for e in buttons:
		var c: Button = e[0]
		var cur = e[1]
		var own = e[2]
		var sig: String = e[3]
		if sig == rest_sig:
			if _muted.has(c) and _muted_copy.get(c) == cur:
				c.add_theme_stylebox_override("normal", own)   # no longer lit: hand it back
				_muted.erase(c)
				_muted_copy.erase(c)
			continue
		if _muted.has(c) and _muted_copy.get(c) == cur:
			continue                     # already showing our plain copy
		var plain = sample[rest_sig].duplicate()
		_muted[c] = own
		_muted_copy[c] = plain
		c.add_theme_stylebox_override("normal", plain)


func _unmute_game_highlight() -> void:
	for c in _muted.keys():
		if is_instance_valid(c) and c.get_theme_stylebox("normal") == _muted_copy.get(c):
			c.add_theme_stylebox_override("normal", _muted[c])
	_muted.clear()
	_muted_copy.clear()


func _keep_manager_on_top() -> void:
	# The manager must be the last child of root so it sees input before the game.
	if manager and manager.is_inside_tree():
		var root := get_tree().root
		if manager.get_index() != root.get_child_count() - 1:
			root.move_child(manager, -1)


# ---------------------------------------------------------------- main menu

func _menu_ok() -> bool:
	return is_instance_valid(menu_container) and menu_container.is_inside_tree() \
		and is_instance_valid(menu_button) and menu_button.get_parent() == menu_container


func _find_menu() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	for layer in scene.get_children():
		if layer is CanvasLayer:
			var box := _search_main(layer, 0)
			if box:
				_inject_main(box)
				return


func _search_main(n: Node, depth: int) -> Control:
	if n is VBoxContainer and _is_main_menu(n):
		return n
	if depth >= 4:
		return null
	for c in n.get_children():
		var r := _search_main(c, depth + 1)
		if r:
			return r
	return null


func _is_main_menu(box: Node) -> bool:
	var seen := 0
	for c in box.get_children():
		if c is Button and c.text.strip_edges().to_upper() in MENU_MARKERS:
			seen += 1
	return seen >= MENU_MARKERS.size()


func _inject_main(box: Control) -> void:
	var old := box.get_node_or_null("ModsButton")
	if old:
		old.free()
	var opt: Button = null
	for c in box.get_children():
		if c is Button and c.text.strip_edges().to_upper() == "OPTIONS":
			opt = c
	if opt == null:
		return
	var b := _make_mods_button(opt)
	box.add_child(b)
	box.move_child(b, opt.get_index() + 1)
	menu_container = box
	menu_button = b
	log_info("loader", "MODS button added to the main menu.")
	if not _about_logged:
		_about_logged = true
		log_info("loader", "About this game and PC:", "\n".join(about()))

	var font := b.get_theme_font("font")
	if manager:
		manager.set_font(font)
	_call_mods("on_menu_ready", box)


# ---------------------------------------------------------------- in-game Esc menu

func _pause_ok() -> bool:
	return is_instance_valid(pause_container) and pause_container.is_visible_in_tree() \
		and is_instance_valid(pause_button) and pause_button.get_parent() == pause_container


func _find_pause_menu() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var roots: Array = scene.find_children("*", "CanvasLayer", true, false)
	for c in scene.get_children():
		if c is Control:
			roots.append(c)
	for r in roots:
		if r is CanvasLayer and not r.visible:
			continue
		var box := _search_pause(r, 0)
		if box:
			_inject_pause(box)
			return


func _search_pause(n, depth: int) -> Control:
	if n is BoxContainer and n != menu_container and n.is_visible_in_tree() and _is_pause_menu(n):
		return n
	if depth >= 8:
		return null
	for c in n.get_children():
		if c is CanvasItem and not c.visible:
			continue
		var r := _search_pause(c, depth + 1)
		if r:
			return r
	return null


func _button_texts(box: Node) -> Array:
	var out := []
	for c in box.get_children():
		if c is Button and c.visible and c.name != "ModsButton":
			out.append(c.text.strip_edges().to_upper())
	return out


func _has_word(texts: Array, words: Array) -> bool:
	for t in texts:
		for w in words:
			if t == w or t.begins_with(w + " ") or t.ends_with(" " + w) or t.contains(" " + w + " "):
				return true
	return false


func _is_pause_menu(box: Node) -> bool:
	var texts := _button_texts(box)
	if texts.size() < 3 or box.get_node_or_null("ModsButton"):
		return false
	var settings := _has_word(texts, PAUSE_SETTINGS)
	var back := _has_word(texts, PAUSE_BACK)
	var leave := _has_word(texts, PAUSE_EXIT)
	return (back or leave) and (settings or (back and leave))


func _inject_pause(box: Control) -> void:
	var anchor: Button = null
	var after := true
	for c in box.get_children():
		if c is Button and c.visible and _has_word([c.text.strip_edges().to_upper()], PAUSE_SETTINGS):
			anchor = c
	if anchor == null:
		for c in box.get_children():
			if c is Button and c.visible and _has_word([c.text.strip_edges().to_upper()], PAUSE_EXIT):
				anchor = c
				after = false
				break
	if anchor == null:
		return
	var b := _make_mods_button(anchor)
	box.add_child(b)
	box.move_child(b, anchor.get_index() + (1 if after else 0))
	pause_container = box
	pause_button = b
	log_info("loader", "MODS button added to the in-game menu (%s)." % ", ".join(PackedStringArray(_button_texts(box))))
	_call_mods("on_pause_menu_ready", box)


func _pause_diag() -> void:
	# Temporary: Esc was pressed but no in-game menu was recognised; record what was on screen.
	if _pause_diags <= 0:
		return
	_pause_diags -= 1
	var scene := get_tree().current_scene
	if scene == null:
		return
	print("[modloader] diag: Esc pressed, no in-game menu recognised. Visible button groups:")
	var shown := 0
	for box in scene.find_children("*", "Container", true, false):
		if shown >= 15:
			break
		if not box.is_visible_in_tree():
			continue
		var texts := _button_texts(box)
		if texts.size() >= 2:
			shown += 1
			print("[modloader]     %s (%s): %s" % [box.get_path(), box.get_class(), ", ".join(PackedStringArray(texts))])
	if shown == 0:
		print("[modloader]     none found")


# ---------------------------------------------------------------- temporary diagnostics

func _log_game_highlight() -> void:
	# Records how the game marks its highlighted main-menu item, so MODS can clear it.
	if _hl_logs <= 0 or not is_instance_valid(menu_container):
		return
	_hl_logs -= 1
	var names := PackedStringArray()
	for c in _muted.keys():
		if is_instance_valid(c):
			names.append(c.text)
	print("[modloader] diag: MODS lit, game highlight hidden on: %s" % ", ".join(names))
