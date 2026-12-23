extends Logger
## Catches engine errors raised by mod scripts (parse errors, runtime errors) so
## the mod manager's LOGS tab can show them. Engine loggers can be called from
## any thread, so this only queues entries; the loader collects them each frame.
## Kept in its own file: if this engine build lacks the Logger API, only error
## capture is lost, not the whole loader.

var mods_dir := ""          # lower-case, forward slashes
var _mutex := Mutex.new()
var _pending: Array = []


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
	var text := rationale if rationale != "" else code
	var where := file
	var at := line
	var related := file.to_lower().begins_with(mods_dir) or text.to_lower().contains(mods_dir)
	if not related:
		for bt in script_backtraces:
			for i in bt.get_frame_count():
				if bt.get_frame_file(i).to_lower().begins_with(mods_dir):
					related = true
					where = bt.get_frame_file(i)
					at = bt.get_frame_line(i)
					break
			if related:
				break
	if not related:
		return
	var more := PackedStringArray()   # how it got there: which function called which
	for bt in script_backtraces:
		for i in mini(bt.get_frame_count(), 8):
			more.append("%s %s line %d" % ["In" if i == 0 else "called from", bt.get_frame_function(i) + "()", bt.get_frame_line(i)]
				+ " of " + "/".join(bt.get_frame_file(i).replace("\\", "/").split("/").slice(-2)))
	if rationale != "" and code != "" and code != rationale:
		more.append("Engine: " + code)
	_queue("warn" if error_type == 1 else "error", where, at, text, "\n".join(more))


func _log_message(message: String, error: bool) -> void:
	if error and message.to_lower().contains(mods_dir):
		_queue("error", "", 0, message.strip_edges())


func _queue(level: String, file: String, line: int, text: String, more := "") -> void:
	_mutex.lock()
	if _pending.size() < 200:
		_pending.append({"level": level, "file": file, "line": line, "text": text, "more": more})
	_mutex.unlock()


func take() -> Array:
	_mutex.lock()
	var out := _pending
	_pending = []
	_mutex.unlock()
	return out
