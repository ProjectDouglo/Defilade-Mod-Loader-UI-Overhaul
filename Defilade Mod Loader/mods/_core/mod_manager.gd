extends CanvasLayer
## Mod manager panel for the Defilade mod loader: lists mods with their version
## and description, switches them on and off with animated switches, filters them
## with a fuzzy search, and installs mods from a .zip.

const GOLD := Color("d6b46a")
const TEXT := Color(0.93, 0.92, 0.89)
const DIM := Color(0.63, 0.62, 0.59)
const BAD := Color(0.92, 0.48, 0.42)
const EDGE_OFF := Color(1, 1, 1, 0.12)
const ANIM := 0.22   # seconds for switch and card-edge animations

var loader   # mods/mod_loader.gd
var _font: Font
var _built := false
var _root: Control
var _list: VBoxContainer
var _count: Label
var _status: Label
var _copy: Button             # COPY LOGS
var _copies := 0              # to put its words back after the last press only
var _search: LineEdit
var _dialog: FileDialog
var _paused: Node
var _paused_mode := Node.PROCESS_MODE_INHERIT
var _rows := {}           # id -> {"edge": StyleBoxFlat, "state": Label, "switch": ToggleSwitch, "error": Label}
var _tab := "mods"        # "mods", "logs", or the key of a tab a mod added
var _tab_bar: HBoxContainer
var _extra := {}          # tab key -> {"button": Button, "view": Control}
var _tools := {}          # mod id -> its own tab (a mod whose mod.json has "tab"): see _sync_tools
var _tab_mods: Button
var _tab_logs: Button
var _mods_view: ScrollContainer
var _logs_view: RichTextLabel
var _mods_actions: Array[Control] = []
var _logs_actions: Array[Control] = []
var _detail := ""         # id of the mod whose details are open
var _detail_view: VBoxContainer
var _detail_row = null    # that mod's card in the list, put back in _rows afterwards


func _ready() -> void:
	layer = 120
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func set_font(f: Font) -> void:
	_font = f
	if _built and _font:
		_root.theme.default_font = _font


func _input(event: InputEvent) -> void:
	if visible:
		# Other keys go to the search box; the game's menu is paused while this is open.
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			if _detail != "":
				_close_detail()
			elif _search.has_focus() and _search.text != "":
				_search.clear()
				_on_search()
			else:
				close()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and loader:
		loader.on_escape()   # the game may be opening its Esc menu: let the loader look for it
	if event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER) \
			and loader and loader.is_mods_lit():
		get_viewport().set_input_as_handled()   # MODS is the selected item: Enter opens it
		open()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if loader and loader.is_mouse_over_mods_button():
			get_viewport().set_input_as_handled()
			open()


func open() -> void:
	if visible:
		return
	if not _built:
		_build()
	_search.text = ""
	_show_tab("mods")
	_set_status("", true)
	_update_tab_titles()
	visible = true
	_search.grab_focus.call_deferred()
	_paused = _menu_layer()
	if _paused:
		_paused_mode = _paused.process_mode
		_paused.process_mode = Node.PROCESS_MODE_DISABLED


func close() -> void:
	visible = false
	if _search:
		_search.release_focus()
	if is_instance_valid(_paused):
		_paused.process_mode = _paused_mode
	_paused = null


func refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	for k in _rows.keys():   # keep the switch cards in tools' own tabs
		if not _tools.has(k):
			_rows.erase(k)
	var q := _search.text.strip_edges().to_lower()
	var ids: Array = []
	if q == "":
		ids = _listed()
	else:
		var scored := []
		for id in _listed():
			var s := _fuzzy_score(q, _haystack(loader.mods[id]))
			if s > 0.0:
				scored.append([s, id])
		scored.sort_custom(func(a, b): return a[0] > b[0])
		for e in scored:
			ids.append(e[1])
	for id in ids:
		_list.add_child(_row(id, loader.mods[id]))
	if _listed().is_empty():
		var empty := _label("No mods installed yet.\nUse INSTALL FROM ZIP, or put a mod folder in the mods folder and press RELOAD.", 14, DIM)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(empty)
	elif ids.is_empty():
		_list.add_child(_label("No mods match \"%s\"." % _search.text.strip_edges(), 14, DIM))
	_update_count(ids.size())


## The mods shown in the list: every mod except tools that have a tab of their own.
func _listed() -> Array:
	var out := []
	for id in loader.order:
		if str(loader.mods[id].get("tab", "")) == "":
			out.append(id)
	return out


func _update_count(shown: int = -1) -> void:
	var on := 0
	var listed := _listed()
	for id in listed:
		var m: Dictionary = loader.mods[id]
		if m["enabled"] and is_instance_valid(m["node"]):
			on += 1
	var text := "%d installed  ·  %d on" % [listed.size(), on]
	if shown >= 0 and _search.text.strip_edges() != "":
		text += "  ·  %d shown" % shown
	_count.text = text


# ---------------------------------------------------------------- fuzzy search

func _haystack(m: Dictionary) -> String:
	return ("%s %s %s %s" % [m["name"], m["description"], m["author"], m["id"]]).to_lower()


## Every word typed must match. A word scores highest as a plain substring (more
## at the start of a word), lower as letters in order with small gaps ("clmnu"
## finds "Clear Menu"). Returns 0 when something doesn't match.
func _fuzzy_score(query: String, hay: String) -> float:
	var total := 0.0
	for token in query.split(" ", false):
		var s := _token_score(token, hay)
		if s <= 0.0:
			return 0.0
		total += s
	return total


func _token_score(t: String, hay: String) -> float:
	var at := hay.find(t)
	if at >= 0:
		var exact := 100.0 + t.length() * 4.0 - at * 0.05
		if at == 0 or not _is_word_char(hay[at - 1]):
			exact += 40.0
		return exact
	var score := 0.0
	var pos := -1
	var first := -1
	var run := 0
	for ch in t:
		var nxt := hay.find(ch, pos + 1)
		if nxt < 0:
			return 0.0
		if first < 0:
			first = nxt
		if nxt == pos + 1:
			run += 1
			score += 6.0 + run * 2.0
		else:
			run = 0
			score += 3.0 - minf((nxt - pos - 1) * 0.15, 2.5)
		if nxt == 0 or not _is_word_char(hay[nxt - 1]):
			score += 4.0
		pos = nxt
	if pos - first > t.length() * 6:   # letters too scattered to be a real match
		return 0.0
	return maxf(score, 0.5)


func _is_word_char(c: String) -> bool:
	return (c >= "a" and c <= "z") or (c >= "0" and c <= "9")


# ---------------------------------------------------------------- actions

func _toggle(id: String, on: bool) -> void:
	var others: Array = loader.set_enabled(id, on)
	var m: Dictionary = loader.mods[id]
	if on and m["error"] != "":
		var err: String = m["error"]
		loader.set_enabled(id, false)
		m["error"] = err
		_rows[id]["switch"].set_on(false)   # slide back off
		_apply_row_state(id, false)
		_set_status("%s couldn't start: %s." % [m["name"], err], false)
	else:
		_apply_row_state(id, on)
		var also := ""
		for other in others:
			if _rows.has(other):
				_rows[other]["switch"].set_on(on)
				_apply_row_state(other, on)
			also += ", and so is %s, %s" % [loader.mods[other]["name"], "which it needs" if on else "which needs it"]
		_set_status("%s is %s%s." % [m["name"], "on" if on else "off", also], true)
	_update_count()


func _apply_row_state(id: String, on: bool) -> void:
	if not _rows.has(id):
		return
	var r: Dictionary = _rows[id]
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(r["edge"], "border_color", GOLD if on else EDGE_OFF, ANIM)
	r["state"].text = "ON" if on else "OFF"
	r["state"].add_theme_color_override("font_color", GOLD if on else DIM)
	var err: String = loader.mods[id]["error"]
	r["error"].text = "Problem: " + err
	r["error"].visible = err != ""


func _pick_zip() -> void:
	_dialog.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	_dialog.popup_centered_ratio(0.6)


func _install(path: String) -> void:
	var r: Dictionary = loader.install_zip(path)
	refresh()
	_set_status(r["message"], r["ok"])


func _reload() -> void:
	loader.scan()
	refresh()
	_set_status("Mods folder re-read.", true)


func _open_folder() -> void:
	OS.shell_open(loader.mods_dir)


func _set_status(text: String, ok: bool) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", DIM if ok else BAD)


# ---------------------------------------------------------------- one mod's details

## What a mod does, point by point ("details" in its mod.json), and its own CHANGELOG.md.
func _open_detail(id: String) -> void:
	_drop_detail()
	_detail = id
	_detail_row = _rows.get(id)
	_detail_view = VBoxContainer.new()
	_detail_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_view.add_theme_constant_override("separation", 12)
	_logs_view.get_parent().add_child(_detail_view)
	_logs_view.get_parent().move_child(_detail_view, _logs_view.get_index() + 1)
	var m: Dictionary = loader.mods[id]
	var back := _button("‹  BACK", _close_detail)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail_view.add_child(back)
	_detail_view.add_child(_row(id, m, false))
	var text := make_log()
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text.text = _detail_text(m)
	_detail_view.add_child(text)
	_set_status("", true)
	_detail_only()


func _detail_text(m: Dictionary) -> String:
	var head := "[font_size=16][color=#%s]%%s[/color][/font_size]\n" % TEXT.to_html(false)
	var out := head % "WHAT IT DOES"
	var points: Array = m["details"] if not m["details"].is_empty() else [m["description"] if m["description"] != "" else "No description."]
	out += loader.updater.markdown("\n".join(points.map(func(d): return "- " + str(d))))
	var log := FileAccess.get_file_as_string(str(m["path"]).path_join("CHANGELOG.md")).strip_edges()
	out += "\n\n" + head % "CHANGELOG"
	return out + (loader.updater.markdown(log) if log != "" else "This mod has no changelog.")


## Hides everything but the open details.
func _detail_only() -> void:
	for v in [_mods_view, _logs_view, _search, _count] + _mods_actions + _logs_actions:
		v.visible = false
	for k in _extra:
		_extra[k]["view"].visible = false


func _close_detail() -> void:
	_show_tab(_tab)


func _drop_detail() -> void:
	if _detail == "":
		return
	if _detail_row != null and is_instance_valid(_detail_row["switch"]):
		_rows[_detail] = _detail_row
		_detail_row["switch"].set_on(loader.mods[_detail]["enabled"], false)
		_apply_row_state(_detail, loader.mods[_detail]["enabled"])
	_detail_row = null
	_detail = ""
	_detail_view.queue_free()


# ---------------------------------------------------------------- tabs and logs

func _show_tab(key: String, keep_detail := false) -> void:
	if not keep_detail:
		_drop_detail()
	_tab = key
	var logs := key == "logs"
	var mods_tab := key == "mods"
	_mods_view.visible = mods_tab
	_logs_view.visible = logs
	_search.visible = mods_tab or logs
	_count.visible = mods_tab or logs
	for b in _mods_actions:
		b.visible = mods_tab
	for b in _logs_actions:
		b.visible = logs
	for st in ["normal", "hover", "pressed"]:
		_tab_mods.add_theme_stylebox_override(st, _tab_style(mods_tab))
		_tab_logs.add_theme_stylebox_override(st, _tab_style(logs))
	_tab_mods.add_theme_color_override("font_color", TEXT if mods_tab else DIM)
	_tab_logs.add_theme_color_override("font_color", TEXT if logs else DIM)
	for k in _extra:
		var e: Dictionary = _extra[k]
		var on: bool = k == key
		e["view"].visible = on
		for st in ["normal", "hover", "pressed"]:
			e["button"].add_theme_stylebox_override(st, _tab_style(on))
		e["button"].add_theme_color_override("font_color", TEXT if on else DIM)
	_search.placeholder_text = "Search logs" if logs else "Search mods"
	_set_status("", true)
	if _detail != "":   # a mod's details take the place of the tab
		_detail_only()
	elif mods_tab or logs:
		_on_search()
	else:
		for tab in loader.tabs:
			if (tab["key"] == key or "tool:" + str(tab["mod"]) == key) and tab["refresh"].is_valid():
				tab["refresh"].call()


## Called by the loader when a mod adds or removes a tab.
func tabs_changed() -> void:
	if not _built:
		return
	_sync_tools()
	var keys := []
	for k in _extra:
		if str(k).begins_with("tool:"):
			keys.append(k)
	for tab in loader.tabs:
		if _tools.has(tab["mod"]):
			continue   # drawn inside that tool's own tab
		keys.append(tab["key"])
		if _extra.has(tab["key"]):
			continue
		var view := Control.new()
		view.size_flags_vertical = Control.SIZE_EXPAND_FILL
		view.visible = false
		_logs_view.get_parent().add_child(view)
		_logs_view.get_parent().move_child(view, _logs_view.get_index() + 1)
		var b := _tab_button(tab["title"], tab["key"])
		_tab_bar.add_child(b)
		_extra[tab["key"]] = {"button": b, "view": view}
		if tab["build"].is_valid():
			tab["build"].call(view)
	for k in _extra.keys():
		if not keys.has(k):
			_extra[k]["button"].queue_free()
			_extra[k]["view"].queue_free()
			_extra.erase(k)
			if _tab == k:
				_show_tab("mods")
	_show_tab(_tab, true)


## A mod whose mod.json has "tab" gets its own tab, there even while it's off: a card
## with its name, what it does and its on/off switch, and under it whatever the mod
## draws into the tab (loader.add_tab) while it's on.
func _sync_tools() -> void:
	for id in loader.order:
		var m: Dictionary = loader.mods[id]
		var title: String = str(m.get("tab", ""))
		if title == "" or _tools.has(id):
			continue
		var view := VBoxContainer.new()
		view.add_theme_constant_override("separation", 14)
		view.size_flags_vertical = Control.SIZE_EXPAND_FILL
		view.visible = false
		_logs_view.get_parent().add_child(view)
		_logs_view.get_parent().move_child(view, _logs_view.get_index() + 1)
		var head := _row(id, m)
		view.add_child(head)
		var body := Control.new()
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		view.add_child(body)
		var off := _label("Switch it on to use it.", 14, DIM)
		view.add_child(off)
		var key: String = "tool:" + str(id)
		var b := _tab_button(title, key)
		_tab_bar.add_child(b)
		_extra[key] = {"button": b, "view": view}
		_tools[id] = {"card": head, "body": body, "off": off, "built": false}
	for id in _tools.keys():
		var t: Dictionary = _tools[id]
		var reg = null
		for tab in loader.tabs:
			if tab["mod"] == id:
				reg = tab
		if reg != null and not t["built"]:
			if reg["build"].is_valid():
				reg["build"].call(t["body"])
			t["built"] = true
		elif reg == null and t["built"]:
			for c in t["body"].get_children():
				c.queue_free()
			t["built"] = false
		t["body"].visible = t["built"]
		t["off"].visible = not t["built"]


## Building blocks for mods that add a tab, so it matches this screen.
func make_label(text: String, size: int, color: Color) -> Label:
	return _label(text, size, color)


func make_button(text: String, cb: Callable) -> Button:
	return _button(text, cb)


func make_switch(on: bool, cb: Callable) -> Control:
	var sw := ToggleSwitch.new(on)
	sw.toggled.connect(cb)
	return sw


## A scrolling, selectable text box like the LOGS one.
func make_log() -> RichTextLabel:
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.selection_enabled = true
	t.focus_mode = Control.FOCUS_NONE
	t.add_theme_font_size_override("normal_font_size", 13)
	t.add_theme_constant_override("line_separation", 5)
	t.add_theme_color_override("default_color", DIM)
	t.add_theme_color_override("selection_color", Color(GOLD, 0.35))
	t.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0.25), Color(1, 1, 1, 0.08), 1, 14, 12))
	return t


func _on_search() -> void:
	if _tab == "logs":
		_render_logs()
		_update_count()
	else:
		refresh()


func _update_tab_titles() -> void:
	var errors: int = loader.error_count()
	_tab_logs.text = "LOGS  ·  %d error%s" % [errors, "" if errors == 1 else "s"] if errors > 0 else "LOGS"
	_tab_logs.add_theme_color_override("font_color", TEXT if _tab == "logs" else (BAD if errors > 0 else DIM))


func _on_log_added() -> void:
	if not _built:
		return
	_update_tab_titles()
	if visible and _tab == "logs":
		_render_logs()


func _render_logs() -> void:
	var q := _search.text.strip_edges().to_lower()
	var lines := PackedStringArray()
	for e in loader.log_entries:
		var plain := _plain_line(e)
		if q != "" and not plain.to_lower().contains(q):
			continue
		var col := DIM
		var tag := "INFO "
		if e["level"] == "error":
			col = BAD
			tag = "ERROR"
		elif e["level"] == "warn":
			col = GOLD
			tag = "WARN "
		lines.append("[color=#%s]%s   [color=#%s]%s[/color]   %s   %s[/color]" % [
			DIM.to_html(false), e["time"], col.to_html(false), tag,
			_bb(e["source"]), "[color=#%s]%s[/color]" % [(TEXT if e["level"] == "info" else col).to_html(false), _bb(str(e["text"]) + _again(e))]])
		var more := str(e.get("more", ""))
		if more != "":
			lines.append("[indent][indent][color=#%s]%s[/color][/indent][/indent]" % [DIM.to_html(false), _bb(more)])
	if lines.is_empty():
		var why: String = "No log entries match \"%s\"." % _search.text.strip_edges() if q != "" else "Nothing logged yet."
		_logs_view.text = "[color=#%s]%s[/color]" % [DIM.to_html(false), _bb(why)]
	else:
		_logs_view.text = "\n".join(lines)


func _plain_line(e: Dictionary) -> String:
	var out := "%s  %s  %s: %s%s" % [e["time"], str(e["level"]).to_upper(), e["source"], e["text"], _again(e)]
	for line in str(e.get("more", "")).split("\n", false):
		out += "\n              " + line
	return out


func _again(e: Dictionary) -> String:
	return "  (%d times, last at %s)" % [e["times"], e["last"]] if int(e.get("times", 1)) > 1 else ""


func _bb(s) -> String:
	return str(s).replace("[", "[lb]")


func _copy_logs() -> void:
	var out := PackedStringArray()
	for e in loader.log_entries:
		out.append(_plain_line(e))
	var top: PackedStringArray = loader.about()   # so a pasted log says what it came from
	var n: int = loader.error_count()
	top.append("Errors: %d" % n)
	DisplayServer.clipboard_set("\n".join(top) + "\n\n" + "\n".join(out))
	_set_status("Copied, with your game, mod and PC details. Paste it (Ctrl+V) in a message to whoever is helping you.", true)
	_copies += 1
	var mine := _copies
	_copy.custom_minimum_size.x = _copy.size.x   # keeps its width, so CLEAR stays put
	_copy.text = "COPIED"
	await get_tree().create_timer(2.0, true, false, true).timeout
	if mine == _copies:
		_copy.text = "COPY LOGS"


func _clear_logs() -> void:
	loader.clear_log()
	_render_logs()
	_set_status("Logs cleared.", true)


func _menu_layer() -> Node:
	var n: Node = loader.active_menu_container() if loader else null
	while n and not (n is CanvasLayer):
		n = n.get_parent()
	return n


# ---------------------------------------------------------------- layout

func _build() -> void:
	_built = true
	var th := Theme.new()
	if _font:
		th.default_font = _font
	th.default_font_size = 15

	_root = Control.new()
	_root.theme = th
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 600)
	panel.add_theme_stylebox_override("panel", _box(Color(0.07, 0.07, 0.065, 0.97), Color(1, 1, 1, 0.09), 1, 32, 26))
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	col.add_child(head)
	head.add_child(_label("MODS", 30, TEXT))
	head.add_child(_spacer())
	_count = _label("", 13, DIM)
	_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_count)
	_search = _search_box()
	head.add_child(_search)

	var rule := ColorRect.new()
	rule.color = Color(1, 1, 1, 0.12)
	rule.custom_minimum_size = Vector2(0, 1)
	col.add_child(rule)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	col.add_child(tabs)
	_tab_bar = tabs
	_tab_mods = _tab_button("MODS", "mods")
	_tab_logs = _tab_button("LOGS", "logs")
	tabs.add_child(_tab_mods)
	tabs.add_child(_tab_logs)

	_mods_view = ScrollContainer.new()
	_mods_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mods_view.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_mods_view)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	_mods_view.add_child(_list)

	_logs_view = RichTextLabel.new()
	_logs_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_logs_view.bbcode_enabled = true
	_logs_view.selection_enabled = true
	_logs_view.scroll_following = true
	_logs_view.focus_mode = Control.FOCUS_NONE
	_logs_view.add_theme_font_size_override("normal_font_size", 13)
	_logs_view.add_theme_constant_override("line_separation", 6)
	_logs_view.add_theme_color_override("selection_color", Color(GOLD, 0.35))
	var lsb := _box(Color(0, 0, 0, 0.25), Color(1, 1, 1, 0.08), 1, 14, 12)
	_logs_view.add_theme_stylebox_override("normal", lsb)
	_logs_view.visible = false
	col.add_child(_logs_view)

	_status = _label("", 13, DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_status)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	col.add_child(foot)
	_mods_actions = [_button("INSTALL FROM ZIP", _pick_zip), _button("OPEN MODS FOLDER", _open_folder), _button("RELOAD", _reload)]
	_copy = _button("COPY LOGS", _copy_logs)   # gold: it's what to press to get help
	_copy.add_theme_stylebox_override("normal", _box(GOLD, GOLD, 1, 16, 8))
	_copy.add_theme_stylebox_override("hover", _box(GOLD.lightened(0.15), GOLD.lightened(0.15), 1, 16, 8))
	_copy.add_theme_stylebox_override("pressed", _box(GOLD.darkened(0.15), GOLD, 1, 16, 8))
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		_copy.add_theme_color_override(c, Color(0.08, 0.08, 0.07))
	_logs_actions = [_copy, _button("CLEAR", _clear_logs)]
	for b in _mods_actions + _logs_actions:
		foot.add_child(b)
	foot.add_child(_spacer())
	foot.add_child(_button("CLOSE", close))

	loader.log_added.connect(_on_log_added)
	tabs_changed()

	_dialog = FileDialog.new()
	_dialog.title = "Install a mod"
	_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.filters = PackedStringArray(["*.zip ; Mod archives"])
	_dialog.use_native_dialog = true
	_dialog.file_selected.connect(_install)
	add_child(_dialog)


## A mod's card. In the list, a click anywhere but the switch opens its details.
func _row(id: String, m: Dictionary, opens := true) -> Control:
	var on: bool = m["enabled"]
	var card := PanelContainer.new()
	var edge := _box(Color(1, 1, 1, 0.035), Color(0, 0, 0, 0), 0, 16, 12)
	edge.border_width_left = 3
	edge.border_color = GOLD if on else EDGE_OFF
	card.add_theme_stylebox_override("panel", edge)
	if opens:
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.mouse_entered.connect(func(): edge.bg_color = Color(1, 1, 1, 0.075))
		card.mouse_exited.connect(func(): edge.bg_color = Color(1, 1, 1, 0.035))
		card.gui_input.connect(func(e):
			if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Rect2(Vector2.ZERO, card.size).has_point(e.position):
				card.accept_event()
				_open_detail(id))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 6)
	row.add_child(info)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	info.add_child(top)
	top.add_child(_label(m["name"], 18, TEXT))
	var pill := _pill("v" + str(m["version"]))
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(pill)
	if m["author"] != "":
		var a := _label("by " + str(m["author"]), 12, DIM)
		a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(a)
	if opens:
		var more := _label("DETAILS  ›", 11, GOLD)
		more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(more)

	var desc := _label(m["description"] if m["description"] != "" else "No description.", 13, DIM)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc)

	var needs := PackedStringArray()
	for other in m.get("requires", {}):
		needs.append(str(loader.mods[other]["name"]) if loader.mods.has(other) else loader._nice(str(other)))
	if needs.size():
		info.add_child(_label("Needs " + " and ".join(needs), 12, GOLD))

	var err := _label("Problem: " + str(m["error"]), 12, BAD)
	err.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	err.visible = m["error"] != ""
	info.add_child(err)

	# Right column: fixed width so every card's switch lines up.
	var side := HBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	side.custom_minimum_size = Vector2(96, 0)
	side.alignment = BoxContainer.ALIGNMENT_END
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(side)
	var state := _label("ON" if on else "OFF", 12, GOLD if on else DIM)
	state.custom_minimum_size = Vector2(30, 0)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	state.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_child(state)
	var sw := ToggleSwitch.new(on)
	sw.disabled = m["broken"]
	sw.toggled.connect(func(v: bool): _toggle(id, v))
	side.add_child(sw)

	_rows[id] = {"edge": edge, "state": state, "switch": sw, "error": err}
	return card


func _search_box() -> LineEdit:
	var s := LineEdit.new()
	s.placeholder_text = "Search mods"
	s.clear_button_enabled = true
	s.custom_minimum_size = Vector2(240, 0)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.add_theme_font_size_override("font_size", 13)
	s.add_theme_stylebox_override("normal", _box(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.14), 1, 12, 7))
	s.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0), GOLD, 1, 12, 7))
	s.add_theme_color_override("font_color", TEXT)
	s.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.35))
	s.add_theme_color_override("caret_color", GOLD)
	s.add_theme_color_override("selection_color", Color(GOLD, 0.35))
	s.add_theme_color_override("clear_button_color", DIM)
	s.add_theme_color_override("clear_button_color_pressed", GOLD)
	s.text_changed.connect(func(_t: String): _on_search())
	return s


func _tab_button(text: String, key: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, _tab_style(false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", TEXT)
	b.add_theme_color_override("font_pressed_color", TEXT)
	b.pressed.connect(func(): _show_tab(key))
	return b


func _tab_style(active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.05) if active else Color(0, 0, 0, 0)
	sb.border_color = GOLD
	sb.border_width_bottom = 2 if active else 0
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _pill(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := _box(Color(0, 0, 0, 0), GOLD, 1, 8, 1)
	sb.set_corner_radius_all(9)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(_label(text, 11, GOLD))
	return p


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_stylebox_override("normal", _box(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.14), 1, 16, 8))
	b.add_theme_stylebox_override("hover", _box(Color(1, 1, 1, 0.09), GOLD, 1, 16, 8))
	b.add_theme_stylebox_override("pressed", _box(Color(1, 1, 1, 0.13), GOLD, 1, 16, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.pressed.connect(cb)
	return b


func _spacer() -> Control:
	var s := Control.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


func _box(bg: Color, border: Color, width: int, mx: float, my: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = mx
	sb.content_margin_right = mx
	sb.content_margin_top = my
	sb.content_margin_bottom = my
	return sb


# ---------------------------------------------------------------- switch

## Pill-shaped on/off switch. The knob slides and the track fades from grey to
## gold over ANIM seconds; a hover brightens it. Emits toggled(on) when clicked.
class ToggleSwitch extends Control:
	signal toggled(on: bool)

	const W := 44.0
	const H := 24.0
	const KNOB := 18.0

	var on := false
	var disabled := false
	var _t := 0.0          # 0 = off, 1 = on; animated
	var _hover := false
	var _tween: Tween

	func _init(start_on: bool) -> void:
		on = start_on
		_t = 1.0 if on else 0.0
		custom_minimum_size = Vector2(W, H)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func set_on(v: bool, animate: bool = true) -> void:
		if v == on:
			return
		on = v
		if _tween and _tween.is_valid():
			_tween.kill()
		var target := 1.0 if on else 0.0
		if animate and is_inside_tree():
			_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_tween.tween_method(_set_t, _t, target, ANIM)
		else:
			_set_t(target)

	func _set_t(v: float) -> void:
		_t = v
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER:
			_hover = true
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			_hover = false
			queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if disabled:
			return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			set_on(not on)
			toggled.emit(on)
			accept_event()

	func _draw() -> void:
		var r := Rect2(Vector2(0, (size.y - H) / 2.0), Vector2(W, H))
		var lift := 0.06 if _hover and not disabled else 0.0
		var track := StyleBoxFlat.new()
		track.bg_color = Color(1, 1, 1, 0.10 + lift).lerp(GOLD.lightened(lift), _t)
		track.border_color = Color(1, 1, 1, 0.18 + lift).lerp(GOLD.lightened(0.25), _t)
		track.set_border_width_all(1)
		track.set_corner_radius_all(int(H / 2.0))
		track.anti_aliasing = true
		draw_style_box(track, r)
		var pad := (H - KNOB) / 2.0
		var cx := r.position.x + pad + KNOB / 2.0 + (W - KNOB - pad * 2.0) * _t
		var knob := Color(0.70, 0.69, 0.66).lerp(Color(0.99, 0.98, 0.95), _t)
		if disabled:
			knob.a = 0.4
		draw_circle(Vector2(cx, r.position.y + H / 2.0), KNOB / 2.0, Color(0, 0, 0, 0.25), true, -1.0, true)
		draw_circle(Vector2(cx, r.position.y + H / 2.0 - 0.5), KNOB / 2.0 - 0.5, knob, true, -1.0, true)
