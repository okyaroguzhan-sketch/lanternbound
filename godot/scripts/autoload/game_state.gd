extends Node

signal difficulty_changed(mode: String)
signal input_device_changed(device: String)

const SAVE_PATH := "user://lanternbound_save.json"

const SEAL_CATALOG := [
	{"id": "sharp_dawn", "cost": 0},
	{"id": "poyraz_guard", "cost": 0},
	{"id": "steady_flame", "cost": 5},
	{"id": "last_ember", "cost": 6},
	{"id": "keeper_resolve", "cost": 7},
	{"id": "echo_ward", "cost": 7},
	{"id": "amber_greed", "cost": 6},
	{"id": "thermal_spark", "cost": 6},
]

var current_chapter: int = 0
var completed_chapters: Array[int] = []
var discovered_moments: Dictionary = {}
var kind_choices: Dictionary = {}
var vibration: bool = true
var large_text: bool = false
var stages_enabled: bool = true
var stage_progress: Dictionary = {}
var relics_found: Dictionary = {}
var duel_tutorial_seen: bool = false
var collected_lights: Dictionary = {}
var full_unlocked: bool = false
var muted: bool = false
var lang: String = "tr"
var prologue_seen: bool = false
var tutorial_seen: bool = false
var difficulty: String = "story"
var chapter_stars: Dictionary = {}
var amber_sparks: int = 0
var upgrades: Dictionary = {"flame": 0, "poyraz": 0, "shield": 0}
var unlocked_seals: Array[String] = ["sharp_dawn", "poyraz_guard"]
var equipped_seals: Array[String] = []
var storm_mode: bool = false
var last_input_device: String = "keyboard"

func _ready() -> void:
	load_data()

func set_last_input_device(device: String) -> void:
	var norm := device if device in ["keyboard", "gamepad", "touch"] else "keyboard"
	if last_input_device == norm:
		return
	last_input_device = norm
	emit_signal("input_device_changed", norm)

func detect_input_device(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		set_last_input_device("gamepad")
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > 0.25:
			set_last_input_device("gamepad")
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		set_last_input_device("touch")
	elif event is InputEventKey:
		set_last_input_device("keyboard")
	return last_input_device

func _default_locale() -> String:
	var sys_lang := OS.get_locale_language().to_lower()
	return "tr" if sys_lang == "tr" else "en"

func _reset_defaults() -> void:
	current_chapter = 0
	completed_chapters.clear()
	discovered_moments = {}
	kind_choices = {}
	vibration = true
	large_text = false
	stages_enabled = true
	stage_progress = {}
	relics_found = {}
	duel_tutorial_seen = false
	collected_lights = {}
	full_unlocked = false
	muted = false
	lang = _default_locale()
	last_input_device = "keyboard"
	prologue_seen = false
	tutorial_seen = false
	difficulty = "story"
	chapter_stars = {}
	amber_sparks = 0
	upgrades = {"flame": 0, "poyraz": 0, "shield": 0}
	unlocked_seals = ["sharp_dawn", "poyraz_guard"]
	equipped_seals = []
	storm_mode = false

func _sanitize_string_array_dict(raw_val: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw_val) != TYPE_DICTIONARY:
		return out
	var raw_dict := raw_val as Dictionary
	for k in raw_dict.keys():
		if typeof(k) != TYPE_STRING:
			continue
		var key_str := String(k)
		var val = raw_dict[k]
		var clean_arr: Array = []
		if val is Array:
			for elem in val:
				if typeof(elem) == TYPE_STRING:
					var s := String(elem)
					if s != "" and not clean_arr.has(s):
						clean_arr.append(s)
		out[key_str] = clean_arr
	return out

func _sanitize_chapter_stars_dict(raw_val: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw_val) != TYPE_DICTIONARY:
		return out
	var raw_dict := raw_val as Dictionary
	for k in raw_dict.keys():
		if typeof(k) != TYPE_STRING:
			continue
		var key_str := String(k)
		if key_str == "":
			continue
		var val = raw_dict[k]
		if typeof(val) == TYPE_INT or typeof(val) == TYPE_FLOAT:
			var fval := float(val)
			if is_nan(fval) or is_inf(fval):
				continue
			out[key_str] = clampi(int(fval), 0, 3)
	return out

func _sanitize_upgrades_dict(raw_val: Variant) -> Dictionary:
	var out := {"flame": 0, "poyraz": 0, "shield": 0}
	if typeof(raw_val) != TYPE_DICTIONARY:
		return out
	var raw_dict := raw_val as Dictionary
	for k in out.keys():
		var val = raw_dict.get(k, 0)
		if typeof(val) == TYPE_INT or typeof(val) == TYPE_FLOAT:
			var fval := float(val)
			if not is_nan(fval) and not is_inf(fval):
				out[k] = clampi(int(fval), 0, 3)
	return out

func load_data() -> void:
	_reset_defaults()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw := f.get_as_text()
	f.close()
	if raw.strip_edges() == "":
		return
	var json := JSON.new()
	if json.parse(raw) != OK:
		return
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var cc = parsed.get("current_chapter", 0)
	if typeof(cc) == TYPE_INT or typeof(cc) == TYPE_FLOAT:
		current_chapter = clampi(int(cc), 0, 5)
	completed_chapters.clear()
	var cc_val = parsed.get("completed_chapters", [])
	if cc_val is Array:
		for v in cc_val:
			if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
				var ci := int(v)
				if ci >= 0 and ci <= 5 and not completed_chapters.has(ci):
					completed_chapters.append(ci)
		completed_chapters.sort()
	discovered_moments = _sanitize_string_array_dict(parsed.get("discovered_moments", {}))
	kind_choices = {}
	var kc_val = parsed.get("kind_choices", {})
	if kc_val is Dictionary:
		for k in kc_val:
			var v = kc_val[k]
			if typeof(v) == TYPE_STRING and (String(v) == "a" or String(v) == "b"):
				kind_choices[String(k)] = String(v)
	collected_lights = _sanitize_string_array_dict(parsed.get("collected_lights", {}))
	var vib_val = parsed.get("vibration", true)
	vibration = vib_val if typeof(vib_val) == TYPE_BOOL else true
	var lt_val = parsed.get("large_text", false)
	large_text = lt_val if typeof(lt_val) == TYPE_BOOL else false
	var se_val = parsed.get("stages_enabled", true)
	stages_enabled = se_val if typeof(se_val) == TYPE_BOOL else true
	stage_progress = {}
	var sp_val = parsed.get("stage_progress", {})
	if sp_val is Dictionary:
		for k in sp_val:
			var v = sp_val[k]
			if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
				stage_progress[String(k)] = clampi(int(v), 0, 3)
	relics_found = _sanitize_string_array_dict(parsed.get("relics_found", {}))
	duel_tutorial_seen = parsed.get("duel_tutorial_seen", false) == true
	var fu_val = parsed.get("full_unlocked", false)
	full_unlocked = fu_val if typeof(fu_val) == TYPE_BOOL else false
	var mu_val = parsed.get("muted", false)
	muted = mu_val if typeof(mu_val) == TYPE_BOOL else false
	var lang_val = parsed.get("lang", _default_locale())
	var saved_lang := String(lang_val) if typeof(lang_val) == TYPE_STRING else _default_locale()
	lang = saved_lang if saved_lang in ["tr", "en"] else _default_locale()
	var ps_val = parsed.get("prologue_seen", false)
	prologue_seen = ps_val if typeof(ps_val) == TYPE_BOOL else false
	var ts_val = parsed.get("tutorial_seen", false)
	tutorial_seen = ts_val if typeof(ts_val) == TYPE_BOOL else false
	var diff_val = parsed.get("difficulty", "story")
	var saved_diff := String(diff_val) if typeof(diff_val) == TYPE_STRING else "story"
	difficulty = saved_diff if saved_diff in ["challenge", "story"] else "story"
	chapter_stars = _sanitize_chapter_stars_dict(parsed.get("chapter_stars", {}))
	var as_val = parsed.get("amber_sparks", 0)
	amber_sparks = maxi(0, int(as_val)) if (typeof(as_val) == TYPE_INT or typeof(as_val) == TYPE_FLOAT) else 0
	upgrades = _sanitize_upgrades_dict(parsed.get("upgrades", {}))
	unlocked_seals = _sanitize_seal_array(parsed.get("unlocked_seals", ["sharp_dawn", "poyraz_guard"]), true)
	equipped_seals = _sanitize_seal_array(parsed.get("equipped_seals", []), false)
	var sm_val = parsed.get("storm_mode", false)
	storm_mode = sm_val if typeof(sm_val) == TYPE_BOOL else false

func _sanitize_seal_array(raw_val: Variant, ensure_starter: bool) -> Array[String]:
	var valid_ids: Array[String] = []
	for s in SEAL_CATALOG:
		valid_ids.append(String(s["id"]))
	var out: Array[String] = []
	if ensure_starter:
		out.append("sharp_dawn")
		out.append("poyraz_guard")
	if raw_val is Array:
		for v in raw_val:
			if typeof(v) == TYPE_STRING:
				var sid := String(v)
				if valid_ids.has(sid) and not out.has(sid):
					out.append(sid)
	if not ensure_starter:
		var filtered: Array[String] = []
		var max_slots := get_seal_slot_count()
		for sid in out:
			if unlocked_seals.has(sid) and filtered.size() < max_slots:
				filtered.append(sid)
		return filtered
	return out

func save_data() -> void:
	var payload := {
		"current_chapter": current_chapter,
		"completed_chapters": completed_chapters,
		"discovered_moments": discovered_moments,
		"kind_choices": kind_choices,
		"vibration": vibration,
		"large_text": large_text,
		"stages_enabled": stages_enabled,
		"stage_progress": stage_progress,
		"relics_found": relics_found,
		"duel_tutorial_seen": duel_tutorial_seen,
		"collected_lights": collected_lights,
		"full_unlocked": full_unlocked,
		"muted": muted,
		"lang": lang,
		"prologue_seen": prologue_seen,
		"tutorial_seen": tutorial_seen,
		"difficulty": difficulty,
		"chapter_stars": chapter_stars,
		"amber_sparks": amber_sparks,
		"upgrades": upgrades,
		"unlocked_seals": unlocked_seals,
		"equipped_seals": equipped_seals,
		"storm_mode": storm_mode,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))
		f.close()

func is_chapter_unlocked(idx: int) -> bool:
	if idx == 0:
		return true
	if completed_chapters.has(idx) or completed_chapters.has(idx - 1):
		return true
	return idx <= current_chapter

func is_chapter_playable(idx: int, is_free: bool) -> bool:
	if not is_chapter_unlocked(idx):
		return false
	return is_free or full_unlocked

func mark_chapter_completed(idx: int) -> void:
	if not completed_chapters.has(idx):
		completed_chapters.append(idx)
	if idx + 1 < 6 and current_chapter < idx + 1:
		current_chapter = idx + 1
	save_data()

func mark_moment(chapter_id: String, moment_id: String) -> bool:
	var raw = discovered_moments.get(chapter_id, [])
	var list: Array = raw if raw is Array else []
	if list.has(moment_id):
		return false
	list.append(moment_id)
	discovered_moments[chapter_id] = list
	save_data()
	return true

func has_moment(chapter_id: String, moment_id: String) -> bool:
	var raw = discovered_moments.get(chapter_id, [])
	if not (raw is Array):
		return false
	return (raw as Array).has(moment_id)

func mark_light(chapter_id: String, light_id: String) -> bool:
	var raw = collected_lights.get(chapter_id, [])
	var list: Array = raw if raw is Array else []
	if list.has(light_id):
		return false
	list.append(light_id)
	collected_lights[chapter_id] = list
	save_data()
	return true

func has_light(chapter_id: String, light_id: String) -> bool:
	var raw = collected_lights.get(chapter_id, [])
	if not (raw is Array):
		return false
	return (raw as Array).has(light_id)

func set_difficulty(mode: String) -> void:
	var normalized := "story" if mode.strip_edges().to_lower() == "story" else "challenge"
	var changed := difficulty != normalized
	difficulty = normalized
	save_data()
	if changed:
		emit_signal("difficulty_changed", difficulty)

func is_story_mode() -> bool:
	return difficulty == "story"

func get_chapter_stars(chapter_id: String) -> int:
	if chapter_id == "" or not (chapter_stars is Dictionary):
		return 0
	var raw = chapter_stars.get(chapter_id, 0)
	if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
		var fval := float(raw)
		if is_nan(fval) or is_inf(fval):
			return 0
		return clampi(int(fval), 0, 3)
	return 0

func record_chapter_stars(chapter_id: String, stars: int) -> int:
	if chapter_id == "":
		return 0
	if not (chapter_stars is Dictionary):
		chapter_stars = {}
	var clamped := clampi(stars, 0, 3)
	var existing := get_chapter_stars(chapter_id)
	var best := maxi(existing, clamped)
	chapter_stars[chapter_id] = best
	save_data()
	return best

func add_amber_sparks(amount: int) -> int:
	if amount > 0:
		amber_sparks += amount
		save_data()
	return amber_sparks

func get_upgrade_level(upgrade_id: String) -> int:
	if not (upgrades is Dictionary):
		upgrades = {"flame": 0, "poyraz": 0, "shield": 0}
	return clampi(int(upgrades.get(upgrade_id, 0)), 0, 3)

func get_upgrade_cost(upgrade_id: String) -> int:
	var lvl := get_upgrade_level(upgrade_id)
	var costs := [4, 8, 14]
	if lvl >= costs.size():
		return -1
	return int(costs[lvl])

func buy_upgrade(upgrade_id: String) -> bool:
	if not upgrade_id in ["flame", "poyraz", "shield"]:
		return false
	var lvl := get_upgrade_level(upgrade_id)
	var cost := get_upgrade_cost(upgrade_id)
	if cost <= 0 or amber_sparks < cost:
		return false
	amber_sparks -= cost
	upgrades[upgrade_id] = lvl + 1
	save_data()
	return true

func get_seal_slot_count() -> int:
	return 3 if completed_chapters.has(2) else 2

func has_unlocked_seal(seal_id: String) -> bool:
	return unlocked_seals.has(seal_id)

func has_equipped_seal(seal_id: String) -> bool:
	return equipped_seals.has(seal_id)

func unlock_seal(seal_id: String) -> bool:
	var found := false
	for s in SEAL_CATALOG:
		if String(s["id"]) == seal_id:
			found = true
			break
	if not found or unlocked_seals.has(seal_id):
		return false
	unlocked_seals.append(seal_id)
	save_data()
	return true

func buy_seal(seal_id: String) -> bool:
	var cost := -1
	for s in SEAL_CATALOG:
		if String(s["id"]) == seal_id:
			cost = int(s["cost"])
			break
	if cost < 0 or unlocked_seals.has(seal_id) or amber_sparks < cost:
		return false
	amber_sparks -= cost
	unlocked_seals.append(seal_id)
	save_data()
	return true

func toggle_equip_seal(seal_id: String) -> bool:
	if not unlocked_seals.has(seal_id):
		return false
	if equipped_seals.has(seal_id):
		equipped_seals.erase(seal_id)
		save_data()
		return true
	if equipped_seals.size() >= get_seal_slot_count():
		return false
	equipped_seals.append(seal_id)
	save_data()
	return true

func set_storm_mode(enabled: bool) -> void:
	storm_mode = enabled
	save_data()


func record_choice(choice_id: String, option: String) -> void:
	if choice_id == "" or (option != "a" and option != "b"):
		return
	kind_choices[choice_id] = option
	save_data()

func kindness_count() -> int:
	var n := 0
	for k in kind_choices:
		if String(kind_choices[k]) == "a":
			n += 1
	return n


# All haptics go through here so the Settings toggle can silence them.
func haptic(ms: int) -> void:
	if vibration:
		Input.vibrate_handheld(ms)


# --- Sub-stages (X-1 / X-2 / X-3) ---
func stage_count_for(idx: int) -> int:
	if not stages_enabled:
		return 1
	var all := ChaptersData.get_all()
	if idx < 0 or idx >= all.size():
		return 1
	return StagesData.stage_count(String(all[idx]["id"]))

func stages_done(idx: int) -> int:
	var all := ChaptersData.get_all()
	if idx < 0 or idx >= all.size():
		return 0
	return int(stage_progress.get(String(all[idx]["id"]), 0))

# Next stage to play for a chapter (replays from stage 1 once the chapter is complete).
func next_stage_for(idx: int) -> int:
	var cnt := stage_count_for(idx)
	var done := stages_done(idx)
	if done >= cnt:
		return 1
	return clampi(done + 1, 1, cnt)

func mark_stage_completed(idx: int, stage: int) -> void:
	var all := ChaptersData.get_all()
	if idx < 0 or idx >= all.size():
		return
	var cid := String(all[idx]["id"])
	stage_progress[cid] = maxi(int(stage_progress.get(cid, 0)), stage)
	save_data()

# Grandpa's belongings, per stage key "<chapter_id>_<stage>".
func mark_relic(stage_key: String, relic_id: String) -> bool:
	var raw = relics_found.get(stage_key, [])
	var list: Array = raw if raw is Array else []
	if list.has(relic_id):
		return false
	list.append(relic_id)
	relics_found[stage_key] = list
	save_data()
	return true

func has_relic(stage_key: String, relic_id: String) -> bool:
	var raw = relics_found.get(stage_key, [])
	return raw is Array and (raw as Array).has(relic_id)

func relic_count(stage_key: String) -> int:
	var raw = relics_found.get(stage_key, [])
	return (raw as Array).size() if raw is Array else 0
