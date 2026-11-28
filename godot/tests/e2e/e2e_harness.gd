extends RefCounted

# Opaque-box E2E test harness for Lanternbound (Fener Yolu).
# Zero bare autoload or class_name dependencies so `--check-only` succeeds
# on both baseline and post-M1..M4 codebases.

const SAVE_PATH := "user://lanternbound_save.json"
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const CHAPTERS_DATA_PATH := "res://scripts/data/chapters_data.gd"

var tree: SceneTree
var main_node: Node = null

var _backup_save_existed: bool = false
var _backup_save_text: String = ""
var _isolation_active: bool = false

var _current_case_id: String = ""
var _current_case_failures: Array[String] = []
var _results: Array[Dictionary] = []

var _chapters_script: Script = null

func _init(scene_tree: SceneTree) -> void:
	tree = scene_tree

# ---------------------------------------------------------------------------
# Save Isolation (Mandatory)
# ---------------------------------------------------------------------------

func init_save_isolation() -> void:
	if _isolation_active:
		return
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			_backup_save_existed = true
			_backup_save_text = f.get_as_text()
			f.close()
	else:
		_backup_save_existed = false
		_backup_save_text = ""
	_isolation_active = true

func restore_save_isolation() -> void:
	if not _isolation_active:
		return
	if _backup_save_existed:
		var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f != null:
			f.store_string(_backup_save_text)
			f.close()
	else:
		if FileAccess.file_exists(SAVE_PATH):
			var abs_path := ProjectSettings.globalize_path(SAVE_PATH)
			DirAccess.remove_absolute(abs_path)
	var gs := get_game_state()
	if gs != null and gs.has_method("load_data"):
		gs.call("load_data")
	_isolation_active = false

func reset_clean_save(overrides: Dictionary = {}) -> void:
	init_save_isolation()
	var gs := get_game_state()
	var base := {
		"current_chapter": 0,
		"completed_chapters": [],
		"discovered_moments": {},
		"collected_lights": {},
		"full_unlocked": false,
		"muted": false,
		"lang": "tr",
		"prologue_seen": false,
		"tutorial_seen": false,
		"difficulty": "challenge",
		"chapter_stars": {},
	}
	for k in overrides.keys():
		base[k] = overrides[k]
	# Business rule change (2026-11-27): only Chapters I-II are free now. Many Ch III
	# mechanic tests were written when Ch III was free and do not set full_unlocked.
	# Keep their intent (test the balloon chapter, not the paywall) unless a test
	# explicitly asks for an unpaid state.
	if not overrides.has("full_unlocked") and int(base["current_chapter"]) == 2:
		base["full_unlocked"] = true

	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(base))
		f.close()

	if gs != null:
		gs.set("current_chapter", int(base["current_chapter"]))
		var cc_arr = gs.get("completed_chapters")
		if cc_arr is Array:
			cc_arr.clear()
			for v in base["completed_chapters"]:
				cc_arr.append(int(v))
		gs.set("discovered_moments", (base["discovered_moments"] as Dictionary).duplicate(true))
		gs.set("collected_lights", (base["collected_lights"] as Dictionary).duplicate(true))
		gs.set("stages_enabled", bool(base.get("stages_enabled", true)))
		gs.set("stage_progress", (base.get("stage_progress", {}) as Dictionary).duplicate(true))
		gs.set("full_unlocked", bool(base["full_unlocked"]))
		gs.set("muted", bool(base["muted"]))
		gs.set("lang", String(base["lang"]))
		gs.set("prologue_seen", bool(base["prologue_seen"]))
		if gs.get("tutorial_seen") != null:
			gs.set("tutorial_seen", bool(base["tutorial_seen"]))
		if gs.get("difficulty") != null:
			gs.set("difficulty", String(base["difficulty"]))
		if gs.get("chapter_stars") != null:
			gs.set("chapter_stars", (base["chapter_stars"] as Dictionary).duplicate(true))
		if gs.has_method("load_data"):
			gs.call("load_data")

	var store := get_store()
	if store != null and store.has_method("reset_for_test"):
		store.call("reset_for_test")

func write_raw_save(raw_text: String) -> void:
	init_save_isolation()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(raw_text)
		f.close()

func remove_save_file() -> void:
	init_save_isolation()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

# ---------------------------------------------------------------------------
# Scene Lifecycle
# ---------------------------------------------------------------------------

func boot_main() -> Node:
	await teardown_main()
	release_all_actions()
	var packed = load(MAIN_SCENE_PATH)
	if packed == null or not (packed is PackedScene):
		fail_test("Failed to load main scene: %s" % MAIN_SCENE_PATH)
		return null
	main_node = (packed as PackedScene).instantiate()
	tree.root.add_child(main_node)
	await step_frames(3)
	return main_node

func teardown_main() -> void:
	release_all_actions()
	if main_node != null and is_instance_valid(main_node):
		if main_node.get_parent() != null:
			main_node.get_parent().remove_child(main_node)
		main_node.queue_free()
		main_node = null
		await step_frames(3)

func step_frames(n: int = 1) -> void:
	for _i in range(maxi(1, n)):
		await tree.process_frame

func step_physics(sec: float) -> void:
	var frames := maxi(1, int(ceil(sec * 60.0)))
	for _i in range(frames):
		await tree.physics_frame
	await tree.process_frame

func wait_until(pred: Callable, timeout_sec: float = 3.0) -> bool:
	var start_ms := Time.get_ticks_msec()
	var limit_ms := int(timeout_sec * 1000.0)
	while Time.get_ticks_msec() - start_ms < limit_ms:
		if pred.call():
			return true
		await tree.process_frame
	return bool(pred.call())

# ---------------------------------------------------------------------------
# Node / Autoload / Data Accessors
# ---------------------------------------------------------------------------

func get_main() -> Node:
	return main_node

func get_world() -> Node:
	return main_node.get("world") if main_node != null else null

func get_hud() -> Node:
	return main_node.get("hud") if main_node != null else null

func get_battle() -> Node:
	return main_node.get("battle") if main_node != null else null

func get_storybook() -> Node:
	return main_node.get("storybook") if main_node != null else null

func get_defne() -> Node:
	var w := get_world()
	return w.get("defne") if w != null else null

func get_poyraz() -> Node:
	var w := get_world()
	return w.get("poyraz") if w != null else null

func get_game_state() -> Node:
	return tree.root.get_node_or_null("GameState")

func get_i18n() -> Node:
	return tree.root.get_node_or_null("I18n")

func get_audio() -> Node:
	return tree.root.get_node_or_null("Audio")

func get_store() -> Node:
	return tree.root.get_node_or_null("StoreService")

func get_chapters_data() -> Script:
	if _chapters_script == null:
		_chapters_script = load(CHAPTERS_DATA_PATH)
	return _chapters_script

func get_chapters() -> Array:
	var cd := get_chapters_data()
	if cd != null and cd.has_method("get_all"):
		return cd.call("get_all")
	return []

func get_chapter_by_id(cid: String) -> Dictionary:
	for ch in get_chapters():
		if String(ch.get("id", "")) == cid:
			return ch
	return {}

func get_boss_encounter(ch: Dictionary) -> Dictionary:
	var encs: Array = ch.get("encounters", [])
	for enc in encs:
		if enc is Dictionary and bool((enc as Dictionary).get("is_boss", true)):
			return enc as Dictionary
	if not encs.is_empty() and encs[encs.size() - 1] is Dictionary:
		return encs[encs.size() - 1] as Dictionary
	return {}

func get_skirmish_encounter(ch: Dictionary) -> Dictionary:
	for enc in ch.get("encounters", []):
		if enc is Dictionary and not bool((enc as Dictionary).get("is_boss", true)):
			return enc as Dictionary
	return {}

func get_encounter_x(ch: Dictionary, enc_id: String = "") -> float:
	var encs: Array = ch.get("encounters", [])
	if enc_id == "":
		if not encs.is_empty() and encs[0] is Dictionary:
			var first := encs[0] as Dictionary
			return float(first.get("at", first.get("x", 0.0)))
		return 0.0
	for enc in encs:
		if enc is Dictionary and String((enc as Dictionary).get("id", "")) == enc_id:
			return float((enc as Dictionary).get("at", (enc as Dictionary).get("x", 0.0)))
	return 0.0

func get_moment_x(ch: Dictionary, mid: String) -> float:
	for m in ch.get("moments", []):
		if m is Dictionary and String((m as Dictionary).get("id", "")) == mid:
			return float((m as Dictionary).get("at", 0.0))
	return 0.0

func get_collectible(ch: Dictionary, cid: String) -> Dictionary:
	for c in ch.get("collectibles", []):
		if c is Dictionary and String((c as Dictionary).get("id", "")) == cid:
			return c as Dictionary
	return {}

func get_hazard_x(ch: Dictionary, hid: String) -> float:
	for hz in ch.get("hazards", []):
		if hz is Dictionary and String((hz as Dictionary).get("id", "")) == hid:
			return float((hz as Dictionary).get("x", 0.0))
	return 0.0

func get_checkpoint_x(ch: Dictionary, idx: int = 0) -> float:
	var cps: Array = ch.get("checkpoints", [])
	if idx >= 0 and idx < cps.size() and cps[idx] is Dictionary:
		return float((cps[idx] as Dictionary).get("x", 0.0))
	return 0.0

func get_chapter_end_x(ch: Dictionary) -> float:
	return float(ch.get("length", 225.0)) - 0.8

func tr_text(key: String) -> String:
	var i18n := get_i18n()
	if i18n != null and i18n.has_method("tr_text"):
		return String(i18n.call("tr_text", key))
	return key

# ---------------------------------------------------------------------------
# Opaque-Box Input & UI Drivers
# ---------------------------------------------------------------------------

func press_action(action: String) -> void:
	if InputMap.has_action(action):
		Input.action_press(action)

func release_action(action: String) -> void:
	if InputMap.has_action(action):
		Input.action_release(action)

func tap_action(action: String, hold_frames: int = 2) -> void:
	press_action(action)
	await step_frames(hold_frames)
	release_action(action)
	await step_frames(1)

func release_all_actions() -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)

func tap_control(ctrl: Variant) -> bool:
	if ctrl == null or not is_instance_valid(ctrl):
		return false
	if ctrl is BaseButton:
		var b := ctrl as BaseButton
		if b.disabled or not b.visible:
			return false
		b.emit_signal("pressed")
		return true
	if ctrl.has_signal("pressed"):
		ctrl.emit_signal("pressed")
		return true
	return false

func send_touch_event(index: int, pressed: bool, pos: Vector2, already_screen_coords: bool = false) -> void:
	var screen_pos: Vector2 = pos
	if not already_screen_coords and tree != null and tree.root != null:
		screen_pos = tree.root.get_final_transform() * pos
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.pressed = pressed
	ev.position = screen_pos
	Input.parse_input_event(ev)

func send_drag_event(index: int, pos: Vector2, relative: Vector2 = Vector2.ZERO, already_screen_coords: bool = false) -> void:
	var screen_pos: Vector2 = pos
	var screen_rel: Vector2 = relative
	if not already_screen_coords and tree != null and tree.root != null:
		var xform: Transform2D = tree.root.get_final_transform()
		screen_pos = xform * pos
		screen_rel = xform.basis_xform(relative)
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = screen_pos
	ev.relative = screen_rel
	Input.parse_input_event(ev)

func tap_screen_pos(pos: Vector2, already_screen_coords: bool = false) -> void:
	send_touch_event(0, true, pos, already_screen_coords)
	await step_frames(2)
	send_touch_event(0, false, pos, already_screen_coords)
	await step_frames(1)

func send_key_press(keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = true
	Input.parse_input_event(ev)
	await step_frames(1)
	var rel := InputEventKey.new()
	rel.keycode = keycode
	rel.physical_keycode = keycode
	rel.pressed = false
	Input.parse_input_event(rel)
	await step_frames(1)

func enter_chapter_via_ui(idx: int, skip_prologue: bool = true) -> bool:
	var gs := get_game_state()
	if gs != null and skip_prologue:
		gs.set("prologue_seen", true)
	var m := get_main()
	if m == null:
		return false
	if m.has_method("_load_and_play"):
		m.call("_load_and_play", idx)
	await step_frames(3)
	var ch: Variant = m.get("chapter")
	var hud := get_hud()
	var iap: Variant = hud.get("iap_panel") if hud != null else null
	var iap_open := (iap is Node) and bool((iap as Node).get("visible"))
	if ch is Dictionary and int((ch as Dictionary).get("index", -1)) == idx and not iap_open:
		return true
	return false

func move_defne_to_world_x(target_x: float, max_sec: float = 12.0) -> bool:
	var defne := get_defne()
	if defne == null:
		return false
	var target_px := target_x * 64.0
	var start_ms := Time.get_ticks_msec()
	var limit_ms := int(max_sec * 1000.0)
	while Time.get_ticks_msec() - start_ms < limit_ms:
		if not is_instance_valid(defne):
			return false
		var cur_px := float(defne.get("position").x)
		if absf(cur_px - target_px) <= 40.0:
			release_all_actions()
			await step_frames(2)
			return true
		if cur_px < target_px:
			release_action("move_left")
			press_action("move_right")
		else:
			release_action("move_right")
			press_action("move_left")
		await tree.physics_frame
		var battle := get_battle()
		if battle != null and bool(battle.get("visible")):
			release_all_actions()
			return false
		var sb := get_storybook()
		if sb != null and bool(sb.get("visible")):
			release_all_actions()
			return false
	release_all_actions()
	return false

func place_defne_at_world_x(wx: float) -> void:
	var defne := get_defne()
	var w := get_world()
	if defne == null or w == null:
		return
	var ch: Dictionary = w.get("chapter")
	var ch_id := String(ch.get("id", "zeytinlik"))
	var mode := String(ch.get("mode", "walk"))
	var cd := get_chapters_data()
	var py := 530.0
	if mode == "boat":
		py = 530.0
	elif mode == "balloon":
		var alt := float(defne.get("altitude"))
		py = float(cd.call("ground_pixel_y", ch_id, wx)) - (130.0 + alt * 310.0)
	else:
		py = float(cd.call("ground_pixel_y", ch_id, wx)) - 4.0
	defne.set("position", Vector2(wx * 64.0, py))
	defne.set("velocity", Vector2.ZERO)

func show_storybook_slides(raw_slides: Array) -> void:
	var sb := get_storybook()
	if sb == null:
		return
	var typed_slides: Array[Dictionary] = []
	for item in raw_slides:
		if item is Dictionary:
			typed_slides.append(item)
	sb.call("show_slides", typed_slides)

func dismiss_storybook_if_open() -> void:
	var sb := get_storybook()
	if sb == null:
		return
	var safety := 0
	while bool(sb.get("visible")) and safety < 12:
		safety += 1
		var btn_next = sb.get("btn_next")
		tap_control(btn_next)
		await step_frames(2)

func wait_whistle_ready(max_sec: float = 4.2) -> void:
	var m := get_main()
	if m == null:
		return
	var cd_v: Variant = m.get("whistle_cooldown")
	if cd_v == null or float(cd_v) <= 0.0:
		return
	await wait_until(func():
		if not is_instance_valid(m):
			return true
		return float(m.get("whistle_cooldown")) <= 0.0
	, max_sec)
	await step_frames(1)

func wait_and_trigger_parry(timeout_sec: float = 4.0) -> bool:
	var battle := get_battle()
	if battle == null or not bool(battle.get("visible")):
		return false
	var start_ms := Time.get_ticks_msec()
	var limit_ms := int(timeout_sec * 1000.0)
	while Time.get_ticks_msec() - start_ms < limit_ms:
		if not bool(battle.get("visible")):
			return false
		var st := int(battle.get("state"))
		if st == 0 or st == 3:
			return false
		if st == 2 and bool(battle.get("_parry_window_active")) and not bool(battle.get("_parry_attempted")):
			await send_key_press(KEY_SPACE)
			return true
		await tree.process_frame
	return false

func fight_battle_to_win(max_turns: int = 24, auto_parry: bool = false) -> bool:
	var battle := get_battle()
	if battle == null or not bool(battle.get("visible")):
		return false
	var turns := 0
	while bool(battle.get("visible")) and turns < max_turns:
		turns += 1
		var start_ms := Time.get_ticks_msec()
		var ok_choose := false
		while Time.get_ticks_msec() - start_ms < 6000:
			if not bool(battle.get("visible")):
				return true
			var st := int(battle.get("state"))
			if st == 0:
				ok_choose = true
				break
			if st == 3:
				var rbox = battle.get("result_box")
				if rbox != null and bool(rbox.get("visible")):
					ok_choose = true
					break
			if auto_parry and st == 2 and bool(battle.get("_parry_window_active")) and not bool(battle.get("_parry_attempted")):
				await send_key_press(KEY_SPACE)
				continue
			await tree.process_frame
		if not ok_choose:
			return false
		if not bool(battle.get("visible")):
			return true
		if int(battle.get("state")) == 3:
			var btn_cont = battle.get("btn_continue")
			if btn_cont != null and bool(btn_cont.get("visible")):
				tap_control(btn_cont)
				await step_frames(3)
				return true
			var btn_ret = battle.get("btn_retry")
			if btn_ret != null and bool(btn_ret.get("visible")):
				return false
			return false

		var bond := int(battle.get("bond_charges"))
		var php := int(battle.get("player_hp"))
		var sstreak := int(battle.get("shelter_streak"))
		var grid = battle.get("actions_grid")
		var action_idx := 3 if bond >= 3 else (2 if (php <= 42 and sstreak < 2) else 0)
		if grid != null and grid.get_child_count() > action_idx:
			tap_control(grid.get_child(action_idx))
			await step_frames(2)
			if int(battle.get("state")) == 1:
				var ok_mid := await wait_until(func():
					return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.14
				, 2.5)
				if ok_mid and int(battle.get("state")) == 1:
					var tbtn = battle.get("timing_btn")
					tap_control(tbtn)
		await step_frames(4)
	return not bool(battle.get("visible"))

func defeat_all_chapter_encounters(ch: Dictionary, auto_parry: bool = false) -> bool:
	var m := get_main()
	if m == null:
		return false
	for enc in ch.get("encounters", []):
		if not (enc is Dictionary):
			continue
		var ed := enc as Dictionary
		var eid := String(ed.get("id", ""))
		var defeated: Array = m.get("defeated_encounters")
		if defeated.has(eid):
			continue
		var ex := float(ed.get("at", ed.get("x", 0.0)))
		place_defne_at_world_x(ex)
		await step_physics(0.15)
		var battle := get_battle()
		if battle == null or not bool(battle.get("visible")):
			return false
		var won := await fight_battle_to_win(24, auto_parry)
		if not won:
			return false
		await dismiss_storybook_if_open()
	return true

func light_required_moments(ch: Dictionary) -> void:
	var m := get_main()
	if m == null:
		return
	var req: Array = ch.get("required_moments", [])
	for mid_v in req:
		var mid := String(mid_v)
		var lit: Array = m.get("lit_moments")
		if lit.has(mid):
			continue
		var mx := get_moment_x(ch, mid)
		place_defne_at_world_x(mx)
		await step_frames(2)
		await tap_action("interact", 2)
		await step_frames(2)
		await dismiss_storybook_if_open()

# ---------------------------------------------------------------------------
# Case Execution & Assertions
# ---------------------------------------------------------------------------

func run_case(tier: int, id: String, title: String, fn: Callable) -> void:
	_current_case_id = id
	_current_case_failures = []
	var t0 := Time.get_ticks_msec()
	await fn.call(self)
	await teardown_main()
	var dt := Time.get_ticks_msec() - t0
	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var passed := _current_case_failures.is_empty()
	var rec := {
		"tier": tier,
		"id": id,
		"title": title,
		"passed": passed,
		"duration_ms": dt,
		"orphan_nodes": orphans,
		"failures": _current_case_failures.duplicate(),
	}
	_results.append(rec)
	var tag := "PASS" if passed else "FAIL"
	print("[T%d][%s] %s — %s (%d ms, orphans=%d)" % [tier, tag, id, title, dt, orphans])
	if not passed:
		for msg in _current_case_failures:
			print("    -> %s" % msg)

func get_results() -> Array[Dictionary]:
	return _results

func fail_test(msg: String) -> void:
	_current_case_failures.append(msg)

func assert_true(cond: bool, msg: String = "Expected condition to be true") -> bool:
	if not cond:
		fail_test(msg)
		return false
	return true

func assert_false(cond: bool, msg: String = "Expected condition to be false") -> bool:
	if cond:
		fail_test(msg)
		return false
	return true

func assert_eq(actual: Variant, expected: Variant, msg: String = "") -> bool:
	if actual != expected:
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected <%s> but got <%s>" % [prefix, str(expected), str(actual)])
		return false
	return true

func assert_ne(actual: Variant, unexpected: Variant, msg: String = "") -> bool:
	if actual == unexpected:
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected value not equal to <%s>" % [prefix, str(unexpected)])
		return false
	return true

func assert_gt(actual: float, bound: float, msg: String = "") -> bool:
	if not (actual > bound):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected <%s> > <%s>" % [prefix, str(actual), str(bound)])
		return false
	return true

func assert_ge(actual: float, bound: float, msg: String = "") -> bool:
	if not (actual >= bound):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected <%s> >= <%s>" % [prefix, str(actual), str(bound)])
		return false
	return true

func assert_lt(actual: float, bound: float, msg: String = "") -> bool:
	if not (actual < bound):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected <%s> < <%s>" % [prefix, str(actual), str(bound)])
		return false
	return true

func assert_le(actual: float, bound: float, msg: String = "") -> bool:
	if not (actual <= bound):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected <%s> <= <%s>" % [prefix, str(actual), str(bound)])
		return false
	return true

func assert_not_null(val: Variant, msg: String = "Expected non-null value") -> bool:
	if val == null:
		fail_test(msg)
		return false
	return true

func assert_null(val: Variant, msg: String = "Expected null value") -> bool:
	if val != null:
		fail_test("%s (got %s)" % [msg, str(val)])
		return false
	return true

func assert_has_method(obj: Variant, method_name: String, msg: String = "") -> bool:
	if obj == null or not (obj is Object) or not (obj as Object).has_method(method_name):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sMissing method '%s'" % [prefix, method_name])
		return false
	return true

func assert_has_signal(obj: Variant, sig_name: String, msg: String = "") -> bool:
	if obj == null or not (obj is Object) or not (obj as Object).has_signal(sig_name):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sMissing signal '%s'" % [prefix, sig_name])
		return false
	return true

func assert_contains(haystack: String, needle: String, msg: String = "") -> bool:
	if not haystack.contains(needle):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sExpected '%s' to contain '%s'" % [prefix, haystack, needle])
		return false
	return true

func assert_file_exists(res_path: String, msg: String = "") -> bool:
	if not FileAccess.file_exists(res_path):
		var prefix := (msg + ": ") if msg != "" else ""
		fail_test("%sMissing file '%s'" % [prefix, res_path])
		return false
	return true

# ---------------------------------------------------------------------------
# Node Tree Inspection Helpers
# ---------------------------------------------------------------------------

func find_nodes_of_type(root_node: Node, type_name: String) -> Array[Node]:
	var found: Array[Node] = []
	if root_node == null:
		return found
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.is_class(type_name):
			found.append(cur)
		for ch in cur.get_children():
			stack.append(ch)
	return found

func find_controls_with_font_override(root_node: Node) -> Array[Control]:
	var found: Array[Control] = []
	if root_node == null:
		return found
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Control:
			var ctrl := cur as Control
			if ctrl.has_theme_font_size_override("font_size"):
				found.append(ctrl)
		for ch in cur.get_children():
			stack.append(ch)
	return found

# ---------------------------------------------------------------------------
# Resilient UI & Touch Lookup Helpers
# ---------------------------------------------------------------------------

func _node_matches_role(cur: Node, role: String, exclude_buttons: bool) -> bool:
	if exclude_buttons and cur is BaseButton:
		return false
	if role == "button":
		return cur is BaseButton
	if role == "panel":
		if not (cur is Control):
			return false
		if cur is Label or cur is RichTextLabel or cur is BaseButton or cur is TextureRect or cur is ProgressBar or cur is HSeparator or cur is VSeparator:
			return false
		if cur is BoxContainer:
			var lname := cur.name.to_lower()
			for kw in ["panel", "modal", "menu", "card", "dialog", "paywall", "backdrop"]:
				if lname.contains(kw):
					return true
			return false
		return true
	return true

func _panel_priority(cur: Node) -> int:
	if cur is PanelContainer or cur is Panel:
		return 0
	if cur is ColorRect or cur is MarginContainer or cur is CenterContainer or cur.get_class() == "Control":
		return 1
	return 2

func find_ui_node(root_node: Node, prop_names: Array[String], name_substrings: Array[String], exclude_buttons: bool = false, role: String = "any") -> Node:
	if root_node == null or not is_instance_valid(root_node):
		return null
	for prop in prop_names:
		var val: Variant = root_node.get(prop)
		if val != null and is_instance_valid(val) and val is Node:
			if _node_matches_role(val as Node, role, exclude_buttons):
				return val as Node
	var queue: Array[Node] = [root_node]
	var q_idx := 0
	var best_panel: Node = null
	var best_prio := 999
	while q_idx < queue.size():
		var cur: Node = queue[q_idx]
		q_idx += 1
		if cur != root_node and _node_matches_role(cur, role, exclude_buttons):
			var lname := cur.name.to_lower()
			for sub in name_substrings:
				if lname.contains(sub):
					if role != "panel":
						return cur
					var prio := _panel_priority(cur)
					if prio < best_prio:
						best_prio = prio
						best_panel = cur
					break
		for ch in cur.get_children():
			queue.append(ch)
	return best_panel

func _is_lang_button(btn: Node) -> bool:
	if not (btn is BaseButton):
		return false
	if btn.name.to_lower().contains("lang"):
		return true
	var txt_v: Variant = btn.get("text")
	if txt_v == null:
		return false
	var raw := String(txt_v).strip_edges()
	if raw == "":
		return false
	var cleaned := raw
	for sep in ["/", ":", "-", "(", ")", "[", "]", "|", ",", ".", "_", "\n", "\t"]:
		cleaned = cleaned.replace(sep, " ")
	for tok in cleaned.split(" ", false):
		if tok in ["TR", "EN"]:
			return true
		var upper := tok.to_upper()
		if upper in ["TÜRKÇE", "TURKCE", "ENGLISH", "DİL", "DIL", "LANGUAGE"] or tok in ["Türkçe", "türkçe", "Dil", "dil", "DİL"]:
			return true
	return false

func get_iap_panel(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["iap_panel", "iap_modal", "paywall_panel", "store_panel", "unlock_panel"], ["iap", "paywall"], true, "panel")
	if direct != null:
		return direct
	var mb: Variant = h_node.get("modal_backdrop")
	if mb is Node and bool((mb as Node).get("visible")):
		var buy_txt := tr_text("iap.buy")
		var res_txt := tr_text("iap.restore")
		for b in find_nodes_of_type(mb as Node, "BaseButton"):
			var tv: Variant = b.get("text")
			var bt := String(tv) if tv != null else ""
			if (buy_txt != "iap.buy" and bt.contains(buy_txt)) or (res_txt != "iap.restore" and bt.contains(res_txt)):
				return mb as Node
	for cls in ["PanelContainer", "Panel"]:
		for p in find_nodes_of_type(h_node, cls):
			var has_iap_child := false
			var queue: Array[Node] = [p]
			var qi := 0
			while qi < queue.size():
				var cur: Node = queue[qi]
				qi += 1
				if cur != p:
					var lname := cur.name.to_lower()
					if lname.contains("iap") or lname.contains("paywall"):
						has_iap_child = true
						break
					if cur is BaseButton:
						var tv: Variant = cur.get("text")
						var bt := String(tv) if tv != null else ""
						var buy_txt := tr_text("iap.buy")
						var res_txt := tr_text("iap.restore")
						if (buy_txt != "iap.buy" and bt.contains(buy_txt)) or (res_txt != "iap.restore" and bt.contains(res_txt)):
							has_iap_child = true
							break
				for ch in cur.get_children():
					queue.append(ch)
			if has_iap_child:
				return p
	return null

func get_iap_buy_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["btn_iap_buy", "iap_buy_btn", "buy_btn"], ["iap_buy", "iapbuy"], false, "button")
	if direct != null:
		return direct
	var panel := get_iap_panel(h_node)
	if panel != null:
		var buy_txt := tr_text("iap.buy")
		var buttons := find_nodes_of_type(panel, "BaseButton")
		for b in buttons:
			var lname := b.name.to_lower()
			var tv: Variant = b.get("text")
			var bt := String(tv) if tv != null else ""
			if lname.contains("buy") or lname.contains("purchase") or (buy_txt != "iap.buy" and bt.contains(buy_txt)):
				return b
		for b in buttons:
			var lname := b.name.to_lower()
			if not lname.contains("restore") and not lname.contains("close") and not lname.contains("cancel"):
				var tv: Variant = b.get("text")
				var lbt := (String(tv) if tv != null else "").to_lower()
				if lname.contains("confirm") or lbt.contains("buy") or lbt.contains("satın al") or lbt.contains("unlock"):
					return b
	return null

func get_iap_restore_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["btn_iap_restore", "iap_restore_btn", "restore_btn"], ["iap_restore", "iaprestore"], false, "button")
	if direct != null:
		return direct
	var panel := get_iap_panel(h_node)
	if panel != null:
		var res_txt := tr_text("iap.restore")
		for b in find_nodes_of_type(panel, "BaseButton"):
			var lname := b.name.to_lower()
			var tv: Variant = b.get("text")
			var bt := String(tv) if tv != null else ""
			if lname.contains("restore") or (res_txt != "iap.restore" and bt.contains(res_txt)):
				return b
	return null

func get_pause_panel(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["pause_panel", "pause_menu", "pause_modal", "pause_backdrop"], ["pause_panel", "pause_menu", "pausepanel", "pausemenu", "pause_modal", "pausemodal"], true, "panel")

func get_pause_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["btn_pause", "pause_btn", "pause_button"], ["btn_pause", "pause_btn", "pausebtn", "pausebutton"], false, "button")
	if direct != null:
		return direct
	for b in find_nodes_of_type(h_node, "BaseButton"):
		var tv: Variant = b.get("text")
		if tv != null and String(tv) in ["⏸", "❚❚", "||"]:
			return b
	return null

func get_pause_resume_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["btn_pause_resume", "pause_resume_btn", "btn_resume"], ["pause_resume", "pauseresume", "btn_resume"], false, "button")
	if direct != null:
		return direct
	var pp := get_pause_panel(h_node)
	if pp != null:
		var res_txt := tr_text("pause.resume")
		for b in find_nodes_of_type(pp, "BaseButton"):
			var tv: Variant = b.get("text")
			var bt := String(tv) if tv != null else ""
			if b.name.to_lower().contains("resume") or (res_txt != "pause.resume" and bt.contains(res_txt)):
				return b
	return null

func get_pause_lang_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	if h_node == null:
		return null
	var direct := find_ui_node(h_node, ["btn_pause_lang", "pause_lang_btn"], ["pause_lang", "pauselang"], false, "button")
	if direct != null:
		return direct
	var pp := get_pause_panel(h_node)
	if pp != null:
		for b in find_nodes_of_type(pp, "BaseButton"):
			if _is_lang_button(b):
				return b
	return null

func get_wind_gauge(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["wind_gauge", "wind_bar", "wind_indicator", "wind_panel", "wind_meter", "wind_lbl"], ["wind_gauge", "windgauge", "wind_bar", "wind_indicator"])

func find_touch_button(hud: Node, prop_name: String, action_name: String) -> TouchScreenButton:
	if hud == null or not is_instance_valid(hud):
		return null
	var direct: Variant = hud.get(prop_name)
	if direct is TouchScreenButton:
		return direct as TouchScreenButton
	var pad: Variant = hud.get("mobile_pad")
	if pad is Node:
		for node in find_nodes_of_type(pad as Node, "TouchScreenButton"):
			var tsb := node as TouchScreenButton
			if tsb.action == action_name:
				return tsb
	return null

func get_touch_button_hit_pos(btn: Variant) -> Vector2:
	if btn == null or not is_instance_valid(btn):
		return Vector2.ZERO
	if btn is TouchScreenButton:
		var tsb := btn as TouchScreenButton
		var gpos := tsb.global_position
		if tsb.texture_normal != null and tsb.shape_centered:
			return gpos + tsb.texture_normal.get_size() * tsb.global_scale * 0.5
		return gpos
	if btn is Control:
		return (btn as Control).get_global_rect().get_center()
	if btn is CanvasItem:
		return (btn as CanvasItem).get_global_transform_with_canvas().origin
	return Vector2.ZERO

func get_title_difficulty_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["title_btn_difficulty"], ["titlebtndifficulty", "title_btn_difficulty"], false, "button")

func get_pause_difficulty_button(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["btn_pause_difficulty"], ["btnpausedifficulty", "btn_pause_difficulty"], false, "button")

func get_whistle_cooldown_indicator(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["whistle_cd_bar"], ["whistlecdbar", "whistle_cd_bar"])

func get_knockout_label(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["knockout_lbl"], ["knockoutlbl", "knockout_lbl"])

func get_end_stars_box(hud: Node = null) -> Node:
	var h_node: Node = hud if hud != null else get_hud()
	return find_ui_node(h_node, ["end_stars_lbl", "end_stats_lbl"], ["endstarslbl", "end_stars_lbl"])


# Some memories sit high up (e.g. ch1_secret in the olive canopy, "min_h"): put Defne there.
func place_defne_for_moment(mom: Dictionary) -> void:
	var mx := float(mom.get("at", 0.0))
	place_defne_at_world_x(mx)
	if mom.has("min_h"):
		var defne := get_defne()
		if defne != null:
			var cd := get_chapters_data()
			var ch_id := String((get_world().get("chapter") as Dictionary).get("id", "zeytinlik"))
			var gy := float(cd.call("ground_pixel_y", ch_id, mx))
			defne.set("position", Vector2(mx * 64.0, gy - (float(mom["min_h"]) + 0.6) * 64.0))
			defne.set("velocity", Vector2.ZERO)
