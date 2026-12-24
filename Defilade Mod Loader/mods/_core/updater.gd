extends Node
## The UPDATES tab: looks in the mod loader's own GitHub repository for newer versions of the
## installed mods and of the loader, downloads them and puts them in place; and shows what
## changed in each mod. updates.json there lists each file with its version and SHA-256, and a
## download that doesn't match is thrown away. Nothing about the player is sent.
## It looks only when asked, or at each start if "Update automatically" is on
## (it is on a fresh install; the player can switch it off).
## Mods released since the player's copy are fetched too, and switched on. One the player
## has had and deleted is only offered, never put back by itself.

const HOME := "https://raw.githubusercontent.com/ProjectDouglo/Defilade-Mod-Loader-UI-Overhaul/main/"
const LIST := "updates.json"
const LOADER := "loader"
const MAX_SIZE := 64 * 1024 * 1024
const GOLD := Color("d6b46a")
const TEXT := Color(0.93, 0.92, 0.89)
const DIM := Color(0.63, 0.62, 0.59)
const BAD := Color(0.92, 0.48, 0.42)

var loader                    # mods/mod_loader.gd
var found := []               # [{id, name, version, had, file, sha256, notes}]
var busy := false
var restart := false          # the loader itself was updated: takes effect at the next start
var _asking: CanvasLayer      # the "restart now?" box, while it's up
var _what := ""               # what was updated, for that box
var _waiting := []            # downloaded, put in at the next start
var _set := {}                # the release in the list: {"release": "v9", "files": {id: version}}
var _list_note := ""          # how the list arrived, for the log
var _said := "Not checked yet."
var _bad := false
var _status: Label
var _items: VBoxContainer
var _log: RichTextLabel
var _check: Button
var _all: Button


func auto() -> bool:
	return bool(loader._cfg.get_value("updates", "auto", false))


func set_auto(on: bool) -> void:
	loader._cfg.set_value("updates", "auto", on)
	loader._cfg.save(loader._cfg_path)
	if on and not busy:   # no need to wait for the next start
		await check()
		if _wanted().size():
			await _update_all()


## Remembers every mod that has been here, to tell a new one from one the player deleted.
func _remember() -> void:
	var known: Array = loader._cfg.get_value("updates", "known", [])
	var more: Array = loader.mods.keys().filter(func(id): return not known.has(id))
	if more.size():
		loader._cfg.set_value("updates", "known", known + more)
		loader._cfg.save(loader._cfg_path)


## What "update all" and the automatic update take: newer versions and new mods.
func _wanted() -> Array:
	return found.filter(func(u): return u["had"] != "" or u["fresh"])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	loader.add_tab("updates", "UPDATES", "", _build, _refresh)
	_remember()
	if auto():
		_at_start()


func _at_start() -> void:
	# Once the main menu is up: a mod is only replaced there, never while the game starts.
	while not loader._at_main_menu():
		await get_tree().create_timer(1.0, true, false, true).timeout
	await get_tree().create_timer(2.0, true, false, true).timeout
	await check()
	var mine := _wanted()
	if mine.is_empty():
		return
	var got := await _fetch_all(mine)
	var say := PackedStringArray()
	if got[0].size():
		say.append("Updated: %s." % ", ".join(got[0]))
	if got[1].size():
		say.append("New: %s." % ", ".join(got[1]))
	if say.size():
		var line := " ".join(say)
		if not restart:   # otherwise the box below says it
			loader.notices.append(line + " No restart needed.")
		_what = line
	_ask_restart()


## Mods are swapped while the main menu is up. The loader itself (and anything fetched during
## a match) only starts working at the next start, so say so and offer to do it now.
func _ask_restart() -> void:
	if not restart or is_instance_valid(_asking):
		return
	_asking = CanvasLayer.new()
	_asking.layer = 125
	_asking.visible = false
	add_child(_asking)
	while not loader._at_main_menu():   # never over a match
		await get_tree().create_timer(1.0, true, false, true).timeout
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_asking.add_child(dim)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_asking.add_child(mid)
	var m = loader.manager
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", m._box(Color(0.045, 0.05, 0.055, 0.98), Color(GOLD, 0.6), 1, 28, 24))
	mid.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	box.add_child(col)
	col.add_child(m.make_label("RESTART TO FINISH THE UPDATE", 20, TEXT))
	var l: Label = m.make_label((_what if _what != "" else "An update has been downloaded.") + " It starts working once the game has restarted.", 14, DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(420, 0)
	col.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	row.add_child(m.make_button("RESTART NOW", _restart))
	row.add_child(m.make_button("LATER", _asking.queue_free))
	_asking.visible = true


func _restart() -> void:
	OS.set_restart_on_exit(true, OS.get_cmdline_args())
	get_tree().quit()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and is_instance_valid(_asking) and _asking.visible:
		get_viewport().set_input_as_handled()
		_asking.queue_free()


## Fetches several, then switches the new mods on: one may need another from the same lot.
## Returns [updated, new, what went wrong], as text. One that fails doesn't hold up the rest.
func _fetch_all(list: Array) -> Array:
	var out := [PackedStringArray(), PackedStringArray(), PackedStringArray()]
	var new_ones := []
	for u in list:
		if not await fetch(u):
			out[2].append(_said)
		elif u["had"] != "":
			out[0].append("%s %s" % [u["name"], u["version"]])
		else:
			out[1].append("%s %s" % [u["name"], u["version"]])
			new_ones.append(u)
	_switch_on(new_ones)
	return out


func _switch_on(list: Array) -> void:
	for u in list:
		if u.get("later", false):   # not unpacked yet: it comes on at the next start
			loader._cfg.set_value("enabled", u["id"], true)
			loader._cfg.save(loader._cfg_path)
		else:
			loader.set_enabled(u["id"], true)
			if loader.mods[u["id"]]["error"] != "":
				loader.log_error("updates", "%s couldn't start: %s." % [u["name"], loader.mods[u["id"]]["error"]])
	_remember()
	if list.size():
		loader.manager.tabs_changed()


func _get_one(u: Dictionary) -> void:
	if not await fetch(u) or u["had"] != "":
		_ask_restart()
		return
	_switch_on([u])
	var err := "" if u.get("later", false) else str(loader.mods[u["id"]]["error"])
	if err != "":
		_busy(false, "%s is installed, but couldn't start: %s." % [u["name"], err], true)
	else:
		_busy(false, "%s is installed%s." % [u["name"], ". Restart the game to use it" if u.get("later", false) else " and switched on"])
	_ask_restart()


# ------------------------------------------------------------------ looking and fetching

## Reads the list and works out what is newer than what's here.
func check() -> void:
	if busy:
		return
	_busy(true, "Looking for updates...")
	var r: Array = await _download(LIST)
	found = []
	_list_note = r[2]
	if r[0] != "":
		_busy(false, "Couldn't check for updates: %s." % r[0], true)
		loader.log_warn("updates", _said, r[2])   # often only no internet, so not an error
		return
	var data = JSON.parse_string(r[1].get_string_from_utf8())
	if not (data is Dictionary) or not (data.get("files") is Array):
		_busy(false, "Couldn't check for updates: the list can't be read.", true)
		loader.log_error("updates", _said, "%s\nIt starts with: %s" % [r[2], r[1].slice(0, 120).get_string_from_utf8().replace("\n", " ")])
		return
	_remember()
	_set = {"release": str(data.get("release", "")), "files": {}}
	var known: Array = loader._cfg.get_value("updates", "known", [])
	for f in data["files"]:
		if not (f is Dictionary) or not f.has_all(["id", "version", "file", "sha256"]):
			continue
		var id := str(f["id"])
		if not loader._valid_id(id):
			continue
		_set["files"][id] = str(f["version"])
		var had := ""
		if id == LOADER:
			had = loader.VERSION
		elif loader.mods.has(id):
			had = str(loader.mods[id]["version"])
		if had == "" or loader._version_cmp(str(f["version"]), had) > 0:
			found.append({"id": id, "name": str(f.get("name", id)), "version": str(f["version"]), "had": had, "fresh": had == "" and not known.has(id),
				"file": str(f["file"]), "sha256": str(f["sha256"]).to_lower(), "notes": str(f.get("notes", ""))})
	found = found.filter(func(u): return not _waiting.has(u["id"] + u["version"]))
	_match_release()
	var newer := found.filter(func(u): return u["had"] != "").size()
	var fresh := found.filter(func(u): return u["fresh"]).size()
	var say := PackedStringArray()
	if newer:
		say.append("%d update%s" % [newer, "" if newer == 1 else "s"])
	if fresh:
		say.append("%d new mod%s" % [fresh, "" if fresh == 1 else "s"])
	_busy(false, " and ".join(say) + " ready." if say.size() else "Everything is up to date.")
	var what := PackedStringArray([_list_note])
	for u in found:
		what.append("%s %s, here: %s" % [u["name"], u["version"], u["had"] if u["had"] != "" else "not installed"])
	loader.log_info("updates", _said, "\n".join(what))


## Downloads one, checks it and puts it in place. True if it worked.
func fetch(u: Dictionary) -> bool:
	if busy:
		return false
	_busy(true, "Downloading %s %s..." % [u["name"], u["version"]])
	_put_note = ""
	var r: Array = await _download(u["file"])
	var why: String = r[0]
	var got := _sha(r[1]) if r[1].size() else "empty"
	if why == "" and got != u["sha256"]:
		why = "the download doesn't match the list. If it was only just released, try again in a few minutes"
	if why == "":
		why = _put(u, r[1])
	if why != "":
		_busy(false, "%s wasn't updated: %s." % [u["name"], why], true)
		loader.log_error("updates", _said, "\n".join(PackedStringArray([
			"Going from %s to %s" % [u["had"] if u["had"] != "" else "not installed", u["version"]],
			"Download: " + r[2], "List: " + _list_note,
			"Checksum: the list says %s, the download is %s" % [u["sha256"].left(12), got.left(12)], _put_note])).strip_edges())
		return false
	found.erase(u)
	var later: bool = u["id"] == LOADER or u.get("later", false)
	restart = restart or later
	if later:
		_waiting.append(u["id"] + u["version"])
	_match_release()
	_busy(false, ("%s %s is ready. Restart the game to finish." if later else "%s is now %s.") % [u["name"], u["version"]])
	loader.log_info("updates", _said)
	return true


## The set is on the list's release once every part that's here is at the version listed.
func _match_release() -> void:
	for id in _set.get("files", {}):
		var want: String = _set["files"][id]
		var have := ""
		if id == LOADER:
			have = loader.VERSION
		elif loader.mods.has(id):
			have = str(loader.mods[id]["version"])
		else:
			continue
		if have != want and not _waiting.has(id + want):
			return
	loader.set_release(_set.get("release", ""))


var _put_note := ""           # more about why putting it in place failed, for the log


func _put(u: Dictionary, bytes: PackedByteArray) -> String:
	var tmp: String = loader.mods_dir.path_join("_download.zip")
	if not _write(tmp, bytes):
		return "couldn't write to the mods folder"
	var why := _put_loader(tmp) if u["id"] == LOADER else _put_mod(u, tmp, bytes)
	DirAccess.remove_absolute(tmp)
	return why


## The zip replaces the one in the mods folder, so it is also there for the next start.
func _put_mod(u: Dictionary, tmp: String, bytes: PackedByteArray) -> String:
	var id: String = u["id"]
	var z := ZIPReader.new()
	if z.open(tmp) != OK:
		return "the download isn't a zip"
	var data = JSON.parse_string(z.read_file(id + "/mod.json").get_string_from_utf8()) if z.file_exists(id + "/mod.json") else null
	z.close()
	if not (data is Dictionary) or str(data.get("id", "")) != id:
		return "the download isn't this mod"
	if not _write(loader.mods_dir.path_join(id + ".zip"), bytes):
		return "couldn't write to the mods folder"
	if not loader._at_main_menu():
		u["later"] = true   # in a match: it goes in at the next start
		return ""
	var r: Dictionary = loader.install_zip(tmp)
	return "" if r["ok"] else str(r["message"]).trim_suffix(".")


func _put_loader(tmp: String) -> String:
	var z := ZIPReader.new()
	if z.open(tmp) != OK:
		return "the download isn't a zip"
	var files := {}
	var names := z.get_files()
	for f in names:
		if f == "mod_loader.gd" or (f.begins_with("_core/") and f.count("/") == 1 and not f.contains("..") and f.get_extension() in ["gd", "md"]):
			files[f] = z.read_file(f)
	z.close()
	if not files.has("mod_loader.gd") or not files.has("_core/mod_manager.gd"):
		_put_note = "In the zip: " + ", ".join(names.slice(0, 12))
		return "the download isn't the mod loader"
	for f in files:   # all written beside the old ones first, then swapped
		if not _write(loader.mods_dir.path_join(f + ".new"), files[f]):
			return "couldn't write to the mods folder"
	for f in files:
		var to: String = loader.mods_dir.path_join(f)
		if FileAccess.file_exists(to):
			DirAccess.remove_absolute(to)
		DirAccess.rename_absolute(to + ".new", to)
	return ""


func _write(path: String, bytes: PackedByteArray) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_put_note = "Writing %s: %s" % [path.get_file(), error_string(FileAccess.get_open_error())]
		return false
	f.store_buffer(bytes)
	var ok := f.get_error() == OK
	f.close()
	return ok


func _sha(bytes: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	return h.finish().hex_encode()


## [why it failed or "", the bytes, how it went (for the log)]. (Not called _get: Godot calls that for any property.)
func _download(file: String) -> Array:
	var home := str(loader._cfg.get_value("updates", "source", HOME))   # for testing a release before it's out
	var req := HTTPRequest.new()
	req.timeout = 60.0 if file != LIST else 15.0
	req.body_size_limit = MAX_SIZE
	add_child(req)
	var parts := PackedStringArray()
	for p in file.split("/"):
		parts.append(p.uri_encode())
	if req.request(home + "/".join(parts), ["User-Agent: DefiladeModLoader"]) != OK:
		req.queue_free()
		return ["the request couldn't be made", PackedByteArray(), "%s from %s" % [file, home]]
	var t0 := Time.get_ticks_msec()
	var r: Array = await req.request_completed
	req.queue_free()
	var how := "%s, answer %d, %d bytes in %.1f s" % [file, r[1], r[3].size(), (Time.get_ticks_msec() - t0) / 1000.0]
	if home != HOME:
		how += ", from " + home
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		how += ", connection problem %d (%s)" % [r[0], ["ok", "size mismatch", "can't connect", "can't find the site", "connection error", "secure connection failed",
			"no response", "too big", "can't unpack", "request failed", "can't open file", "can't write file", "too many redirects", "timed out"][clampi(r[0], 0, 13)]]
	for h in r[2]:   # GitHub hands out a saved copy for some minutes: how old this one is
		if h.to_lower().begins_with("source-age:"):
			how += ", GitHub's copy is %s s old" % h.get_slice(":", 1).strip_edges()
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return ["it took too long" if r[0] == HTTPRequest.RESULT_TIMEOUT else "GitHub couldn't be reached. Check your internet connection", PackedByteArray(), how]
	if r[1] != 200:
		return ["nothing has been released there yet" if r[1] == 404 else "GitHub answered with error %d" % r[1], PackedByteArray(), how]
	return ["", r[3], how]


# ------------------------------------------------------------------ the tab

func _build(view: Control) -> void:
	var m = loader.manager
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.add_theme_constant_override("separation", 12)
	view.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	col.add_child(top)
	_status = m.make_label("", 14, TEXT)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_status)
	_all = m.make_button("UPDATE ALL", _update_all)
	top.add_child(_all)
	_check = m.make_button("CHECK FOR UPDATES", check)
	top.add_child(_check)
	for b in [_all, _check]:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	col.add_child(row)
	row.add_child(m.make_switch(auto(), set_auto))
	var l: Label = m.make_label("Update automatically, and add new mods", 13, DIM)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	_items = VBoxContainer.new()
	_items.add_theme_constant_override("separation", 6)
	col.add_child(_items)
	col.add_child(m.make_label("WHAT'S CHANGED", 13, GOLD))
	_log = m.make_log()
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_log)
	_refresh()


func _update_all() -> void:
	var got := await _fetch_all(_wanted())
	if got[2].size():
		_busy(false, " ".join(got[2]), true)
	else:
		_busy(false, "Everything is up to date." + (" New: %s." % ", ".join(got[1]) if got[1].size() else "") + (" Restart the game to finish." if restart else ""))
	_ask_restart()


func _busy(on: bool, say: String, bad := false) -> void:
	busy = on
	_said = say
	_bad = bad
	_refresh()


func _refresh() -> void:
	if not is_instance_valid(_status):
		return
	_status.text = _said
	_status.add_theme_color_override("font_color", BAD if _bad else TEXT)
	_check.disabled = busy
	_all.disabled = busy
	_all.visible = _wanted().size() > 0
	for c in _items.get_children():
		c.queue_free()
	for u in found:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var l: Label = loader.manager.make_label("%s   %s" % [u["name"], "%s → %s" % [u["had"], u["version"]] if u["had"] != "" else "%s, %s" % ["new" if u["fresh"] else "not installed", u["version"]]], 14, TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
		var b: Button = loader.manager.make_button("UPDATE" if u["had"] != "" else "INSTALL", _get_one.bind(u))
		b.disabled = busy
		row.add_child(b)
		_items.add_child(row)
	_log.text = _changes()


## What's waiting first, then every installed mod's own CHANGELOG.md, then the loader's.
func _changes() -> String:
	var out := PackedStringArray()
	for u in found:
		if u["notes"] != "":
			out.append(_head("%s %s (not installed yet)" % [u["name"], u["version"]]) + markdown(u["notes"]))
	for id in loader.order:
		var t := FileAccess.get_file_as_string(str(loader.mods[id]["path"]).path_join("CHANGELOG.md"))
		if t.strip_edges() != "":
			out.append(_head(str(loader.mods[id]["name"])) + markdown(t))
	var t := FileAccess.get_file_as_string(loader.mods_dir.path_join("_core/CHANGELOG.md"))
	if t.strip_edges() != "":
		out.append(_head("Mod loader") + markdown(t))
	return "\n\n".join(out) if out.size() else "No changelogs yet."


func _head(s: String) -> String:
	return "[font_size=21][color=#%s]%s[/color][/font_size]\n" % [TEXT.to_html(false), s.replace("[", "[lb]")]


## The little markdown our changelogs use: ## version, - point, **bold**, wrapped lines.
func markdown(md: String) -> String:
	var out := PackedStringArray()
	for raw in md.replace("\r", "").split("\n"):
		var line := raw.strip_edges().replace("[", "[lb]")
		if line.begins_with("# ") or line == "":
			continue
		if line.begins_with("#"):
			out.append("[font_size=17][color=#%s]%s[/color][/font_size]" % [GOLD.to_html(false), line.lstrip("# ")])
		elif line.begins_with("- "):
			out.append("  •  " + line.substr(2))
		elif out.size():
			out[-1] += " " + line
		else:
			out.append(line)
	for i in out.size():   # a point's second line starts under its first
		if out[i].begins_with("  •  "):
			out[i] = "[indent]•  %s[/indent]" % out[i].substr(5)
	var text := "\n".join(out).replace("[/indent]\n", "[/indent]")
	# the version after a point needs a line of its own, with a little room above it
	text = text.replace("[/indent][font_size=17]", "[/indent]\n[font_size=17]")
	var bits := text.split("**")
	for i in range(1, bits.size(), 2):
		bits[i] = "[color=#%s]%s[/color]" % [TEXT.to_html(false), bits[i]]
	return "".join(bits)
