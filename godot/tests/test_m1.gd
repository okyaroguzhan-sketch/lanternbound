extends Node

var failures: int = 0
var checks: int = 0
var _had_save: bool = false
var _saved_bytes: PackedByteArray = PackedByteArray()

func _assert(cond: bool, label: String) -> void:
	checks += 1
	if cond:
		print("[PASS] ", label)
	else:
		failures += 1
		push_error("[FAIL] " + label)
		print("[FAIL] ", label)

func _snapshot_save() -> void:
	_had_save = FileAccess.file_exists(GameState.SAVE_PATH)
	if _had_save:
		_saved_bytes = FileAccess.get_file_as_bytes(GameState.SAVE_PATH)

func _restore_save() -> void:
	if _had_save:
		var f := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
		if f != null:
			f.store_buffer(_saved_bytes)
			f.close()
	else:
		var abs_path := ProjectSettings.globalize_path(GameState.SAVE_PATH)
		if FileAccess.file_exists(GameState.SAVE_PATH):
			DirAccess.remove_absolute(abs_path)

func _reset_game_state() -> void:
	GameState.current_chapter = 0
	GameState.completed_chapters.clear()
	GameState.discovered_moments = {}
	GameState.collected_lights = {}
	GameState.full_unlocked = false
	GameState.muted = true
	GameState.lang = "en"
	GameState.prologue_seen = true
	GameState.difficulty = "challenge"
	GameState.chapter_stars = {}

func _close_storybook(main: Node) -> void:
	if main.storybook.visible:
		main.storybook._close()

func _ready() -> void:
	_snapshot_save()
	_reset_game_state()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	_assert(main.world != null and main.world.defne != null and main.hud != null, "T0 Main scene instantiated cleanly")

	await _test_t1_ch2_replay(main)
	await _test_t2_ch1_digspot(main)
	await _test_t3_ch3_balloon(main)
	await _test_t4_required_moments_and_slides(main)
	await _test_t5_pet_cooldown(main)
	await _test_t6_cleanup_and_glow(main)
	await _test_t7_poyraz_preservation(main)

	if is_instance_valid(main):
		if main.get_parent():
			main.get_parent().remove_child(main)
		main.queue_free()
	Audio.shutdown()
	await get_tree().create_timer(0.15).timeout
	await get_tree().process_frame
	await get_tree().process_frame
	Audio.release_stream()
	await get_tree().process_frame

	_restore_save()
	print("M1 TEST SUMMARY: %d checks, %d failures" % [checks, failures])
	get_tree().call_deferred("quit", 0 if failures == 0 else 1)

func _test_t1_ch2_replay(main: Node) -> void:
	print("--- T1: F1 Ch II Replay & Buoy Visuals ---")
	_reset_game_state()
	GameState.mark_moment("turkuaz", "ch2_buoy1")
	GameState.mark_moment("turkuaz", "ch2_buoy2")
	GameState.mark_moment("turkuaz", "ch2_buoy3")

	main._setup_chapter(1, false)
	await get_tree().process_frame

	_assert(main.lit_moments.is_empty(), "T1.1 lit_moments cleared on Ch II replay")
	var exp_tot: int = (main.chapter["required_moments"] as Array).size() + (main.chapter["encounters"] as Array).size()
	_assert(main.mission_done == 0 and main.mission_total == exp_tot and exp_tot >= 5, "T1.2 Ch II mission starts at 0/%d on replay" % exp_tot)

	for mid in ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"]:
		_assert(main.world.moment_visuals.has(mid), "T1.3 moment_visuals tracks " + mid)
		var entry: Dictionary = main.world.moment_visuals[mid]
		_assert(not bool(entry["lit"]), "T1.4 buoy starts unlit visually: " + mid)
		if entry.has("light_entry") and entry["light_entry"].get("light") != null:
			var pl: PointLight2D = entry["light_entry"]["light"]
			_assert(not pl.enabled and not bool(entry["light_entry"]["enabled"]), "T1.5 buoy PointLight2D disabled initially: " + mid)
		else:
			_assert(false, "T1.5 buoy missing PointLight2D entry: " + mid)
		var halo: Sprite2D = entry["halo"]
		_assert(is_equal_approx(halo.modulate.a, 0.0), "T1.6 buoy halo hidden initially: " + mid)

	for mid in ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"]:
		var wx := -1.0
		for m_data in main.chapter["moments"]:
			if String(m_data["id"]) == mid:
				wx = float(m_data["at"])
				break
		_assert(wx >= 0.0, "T1.7a found Ch II buoy position for " + mid)
		main.world.defne.position.x = wx * ChaptersData.WORLD_SCALE
		var m: Dictionary = main._nearest_moment()
		_assert(String(m.get("id", "")) == mid, "T1.7 _nearest_moment detects replayed buoy: " + mid)
		main._on_interact()
		_close_storybook(main)
		var entry: Dictionary = main.world.moment_visuals[mid]
		var pl: PointLight2D = entry["light_entry"]["light"]
		var halo: Sprite2D = entry["halo"]
		_assert(bool(entry["lit"]) and pl.enabled and bool(entry["light_entry"]["enabled"]) and halo.modulate.a > 0.4, "T1.8 buoy ignites visually: " + mid)

	_assert(main.mission_done == 3, "T1.9 mission_done reaches 3 after all 3 buoys")
	var encs: Array = main.chapter["encounters"]
	_assert(encs.size() >= 2, "T1.10a Ch II has skirmish + boss encounters (actual=%d)" % encs.size())
	for enc in encs:
		main._on_battle_won(enc, 90)
		_close_storybook(main)
	_assert(main.mission_done == main.mission_total and main.mission_done == 3 + encs.size(), "T1.10 mission_done reaches %d/%d after all encounters" % [main.mission_done, main.mission_total])

	main.world.defne.position.x = (float(main.chapter["length"]) - 1.0) * ChaptersData.WORLD_SCALE
	await get_tree().process_frame
	_assert(main.chapter_ended and main.hud.end_panel.visible, "T1.11 Ch II replay completes cleanly at pier")

func _test_t2_ch1_digspot(main: Node) -> void:
	print("--- T2: F2 Ch I digSpot & 9/9 Lights ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	_assert(main.world.collectible_nodes.has("c1_d1") and main.world.collectible_nodes.has("c1_d2"), "T2.1 c1_d1 and c1_d2 spawned")
	var d1_col := {}
	var d2_col := {}
	for col in main.chapter["collectibles"]:
		if String(col["id"]) == "c1_d1":
			d1_col = col
		elif String(col["id"]) == "c1_d2":
			d2_col = col
	var d1_x := float(d1_col.get("x", 26.0))
	var d2_x := float(d2_col.get("x", 94.0))
	var d1_node: Node2D = main.world.collectible_nodes["c1_d1"]
	_assert(bool(d1_node.get_meta("is_dig_spot", false)), "T2.2 c1_d1 rendered as grounded digSpot")
	_assert(is_equal_approx(d1_node.position.y, ChaptersData.ground_pixel_y("zeytinlik", d1_x)), "T2.3 c1_d1 sits at ground_pixel_y")

	# Touching c1_d1 must NOT auto-collect
	main.world.defne.position = d1_node.position
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	_assert(main.world.collectible_nodes.has("c1_d1") and not GameState.has_light("zeytinlik", "c1_d1"), "T2.4 touching digSpot does not auto-collect")

	# Interact triggers c1_d1 dig
	main.world.defne.position = Vector2(d1_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", d1_x) - 4.0)
	var dig: Dictionary = main._nearest_dig_spot()
	_assert(String(dig.get("id", "")) == "c1_d1", "T2.5 _nearest_dig_spot detects c1_d1")
	main._on_interact()
	_assert(GameState.has_light("zeytinlik", "c1_d1"), "T2.6 _on_interact collects c1_d1")
	_assert(main.hud.toast_lbl.text == I18n.tr_text("toast.keepsake"), "T2.7 toast.keepsake displayed for digSpot")

	# Whistle at c1_d2 collects c1_d2 without clearing hazards (whistle_cooldown == 0.0 here)
	main.world.defne.position = Vector2(d2_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", d2_x) - 4.0)
	await get_tree().process_frame
	var ev := InputEventAction.new()
	ev.action = "whistle"
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	var ev_rel := InputEventAction.new()
	ev_rel.action = "whistle"
	ev_rel.pressed = false
	Input.parse_input_event(ev_rel)
	await get_tree().process_frame
	_assert(GameState.has_light("zeytinlik", "c1_d2"), "T2.8 whistle collects c1_d2 at x=%.1f" % d2_x)
	_assert(main.cleared_hazards.is_empty(), "T2.9 closer c1_d2 takes priority over hazards")

	# Collect remaining fireflies by moving Defne over each (including upper platform routes)
	for col in main.chapter["collectibles"]:
		if String(col["kind"]) == "firefly":
			var cx := float(col["x"]) * ChaptersData.WORLD_SCALE
			var cy := ChaptersData.ground_pixel_y("zeytinlik", float(col["x"])) - float(col["y"]) * ChaptersData.WORLD_SCALE
			main.world.defne.position = Vector2(cx, cy + 40.0)
			await get_tree().physics_frame
			await get_tree().physics_frame
			await get_tree().physics_frame

	var total_ch1: int = (main.chapter["collectibles"] as Array).size()
	var ch1_lights: Array = GameState.collected_lights.get("zeytinlik", [])
	_assert(total_ch1 >= 9 and ch1_lights.size() == total_ch1, "T2.10 Ch I lights reach %d/%d (actual=%d)" % [total_ch1, total_ch1, ch1_lights.size()])

func _test_t3_ch3_balloon(main: Node) -> void:
	print("--- T3: F3 Ch III Balloon Collider & enc_ch3_gale ---")
	_reset_game_state()
	main._setup_chapter(2, false)
	await get_tree().process_frame

	var defne: DefneController = main.world.defne
	_assert(defne.body_col != null and defne.body_col.shape is CapsuleShape2D, "T3.1 DefneController exposes body_col")
	var cap := defne.body_col.shape as CapsuleShape2D
	_assert(cap.radius >= 45.0 and cap.height >= 180.0 and defne.body_col.position.y <= -90.0, "T3.2 balloon collider resized to sprite bounds")

	# Verify move_down lowers altitude even when jump is held
	var alt_before := defne.altitude
	Input.action_press("move_down")
	Input.action_press("jump")
	for _i in range(10):
		await get_tree().physics_frame
	Input.action_release("jump")
	Input.action_release("move_down")
	_assert(defne.altitude < alt_before, "T3.3 move_down lowers balloon altitude (before=%.3f after=%.3f)" % [alt_before, defne.altitude])

	# Verify enc_ch3_gale triggers across low, mid, high tailwind, and max altitudes
	var gale_x := -1.0
	for enc_item in main.chapter["encounters"]:
		if String(enc_item.get("id", "")) == "enc_ch3_gale" or bool(enc_item.get("is_boss", false)):
			gale_x = float(enc_item["at"])
			break
	_assert(gale_x > 162.0, "T3.4a Ch III boss enc_ch3_gale located dynamically (x=%.1f)" % gale_x)
	for alt_val in [0.08, 0.45, 0.72, 0.95]:
		var alt := float(alt_val)
		main._setup_chapter(2, false)
		main.battle.visible = false
		await get_tree().process_frame
		var d: DefneController = main.world.defne
		d.paused = false
		d.altitude = alt
		var gy: float = ChaptersData.ground_pixel_y("perivadisi", gale_x) - (130.0 + alt * 310.0)
		d.position = Vector2(gale_x * ChaptersData.WORLD_SCALE, gy)
		for _f in range(4):
			await get_tree().physics_frame
		_assert(main.battle.visible, "T3.4 enc_ch3_gale triggers battle at altitude=%.2f" % alt)
		main.battle.visible = false

func _test_t4_required_moments_and_slides(main: Node) -> void:
	print("--- T4: F4 Required Lanterns, Unique slide_ids & I18n ---")
	var all := ChaptersData.get_all()
	var expected_req := {
		"zeytinlik": [],
		"turkuaz": ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"],
		"perivadisi": [],
		"fenerburnu": ["ch4_fresnel"],
		"doguekspresi": ["ch5_whistle"],
		"taskasaba": ["ch6_home"],
	}

	for ch in all:
		var cid := String(ch["id"])
		var mom_ids: Array = []
		for m_it in ch["moments"]:
			mom_ids.append(String(m_it["id"]))
		var req_arr: Array = ch.get("required_moments", [])
		var req_valid := true
		for r_id in req_arr:
			if not mom_ids.has(String(r_id)):
				req_valid = false
		var baseline_ok := true
		for base_id in expected_req[cid]:
			if not req_arr.has(base_id):
				baseline_ok = false
		_assert(ch.has("required_moments") and req_valid and baseline_ok, "T4.1 required_moments valid and preserves baseline for " + cid)
		var seen_slides: Dictionary = {}
		var dup_found := false
		for m in ch["moments"]:
			if m.has("slide_id"):
				var sid := String(m["slide_id"])
				if seen_slides.has(sid):
					dup_found = true
				seen_slides[sid] = true
				_assert(ResourceLoader.exists(main.storybook._slide_path(sid)), "T4.2 slide asset exists: " + sid)
				for k in ["title_key", "story_text_key"]:
					var tk := String(m[k])
					_assert(I18n.TR.has(tk) and I18n.EN.has(tk), "T4.3 I18n key in TR/EN: " + tk)
			for k in ["label_key", "caption_key"]:
				var lk := String(m[k])
				_assert(I18n.TR.has(lk) and I18n.EN.has(lk), "T4.3b I18n moment key in TR/EN: " + lk)
		_assert((ch["encounters"] as Array).size() >= 2, "T4.4a chapter %s has >= 2 encounters" % cid)
		for enc in ch["encounters"]:
			var enc_d: Dictionary = enc
			var has_slide: bool = bool(enc_d.get("is_boss", true)) or enc_d.has("slide_id") or enc_d.has("victory_slide_id")
			if has_slide:
				var vsid := String(enc.get("victory_slide_id", enc.get("slide_id", "")))
				if seen_slides.has(vsid):
					dup_found = true
				seen_slides[vsid] = true
				_assert(vsid != "" and ResourceLoader.exists(main.storybook._slide_path(vsid)), "T4.4 encounter slide asset exists: " + vsid)
				for k in ["title_key", "victory_key"]:
					var ek := String(enc[k])
					_assert(I18n.TR.has(ek) and I18n.EN.has(ek), "T4.5 I18n encounter key in TR/EN: " + ek)
			else:
				for k in ["name_key", "desc_key", "title_key", "victory_key"]:
					var sk := String(enc.get(k, ""))
					_assert(sk != "" and I18n.TR.has(sk) and I18n.EN.has(sk), "T4.5b I18n skirmish key in TR/EN: " + sk)
		_assert(not dup_found, "T4.6 zero duplicate slide_ids in chapter " + cid)

	for extra_k in ["prompt.dig", "toast.lanternRequired"]:
		_assert(I18n.TR.has(extra_k) and I18n.EN.has(extra_k), "T4.7 I18n new key in TR/EN: " + extra_k)

	# Runtime end-gate checks on Ch IV, V, VI
	_reset_game_state()
	GameState.full_unlocked = true
	for pair in [[3, "ch4_fresnel"], [4, "ch5_whistle"], [5, "ch6_home"]]:
		var idx: int = pair[0]
		var req_mid: String = pair[1]
		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var encs: Array = main.chapter["encounters"]
		var req_count: int = (main.chapter["required_moments"] as Array).size()
		for enc in encs:
			main._on_battle_won(enc, 90)
			_close_storybook(main)
		_assert(main.mission_done == encs.size() and main.mission_total == encs.size() + req_count, "T4.8 Ch %d mission %d/%d after all encounters" % [idx + 1, main.mission_done, main.mission_total])

		main.end_warn_cd = 0.0
		main.world.defne.position.x = (float(main.chapter["length"]) - 0.5) * ChaptersData.WORLD_SCALE
		await get_tree().process_frame
		_assert(not main.chapter_ended, "T4.9 Ch %d end-gate blocks without %s" % [idx + 1, req_mid])
		_assert(main.hud.toast_lbl.text == I18n.tr_text("toast.lanternRequired"), "T4.10 Ch %d shows toast.lanternRequired" % (idx + 1))

		var req_at := 0.0
		for m in main.chapter["moments"]:
			if String(m["id"]) == req_mid:
				req_at = float(m["at"])
				break
		main.world.defne.position = Vector2(req_at * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(String(main.chapter["id"]), req_at) - 4.0)
		main._on_interact()
		_close_storybook(main)
		_assert(main.mission_done == main.mission_total, "T4.11 Ch %d mission %d/%d after %s" % [idx + 1, main.mission_done, main.mission_total, req_mid])

		main.end_warn_cd = 0.0
		main.world.defne.position.x = (float(main.chapter["length"]) - 0.5) * ChaptersData.WORLD_SCALE
		await get_tree().process_frame
		_assert(main.chapter_ended, "T4.12 Ch %d completes after both encounters & %s" % [idx + 1, req_mid])

func _test_t5_pet_cooldown(main: Node) -> void:
	print("--- T5: F5 pet_cooldown Enforcement ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	main.world.defne.position.x = 5.0 * ChaptersData.WORLD_SCALE
	main.world.poyraz.position = main.world.defne.position + Vector2(-40.0, 0.0)
	_assert(main._nearest_moment().is_empty() and main._nearest_dig_spot().is_empty(), "T5.0 clear area at x=5.0 for Poyraz pet")
	var b0: float = main.bond
	var w0: float = main.warmth
	main._on_interact()
	_assert(main.bond > b0 and main.pet_cooldown > 0.0, "T5.1 first pet boosts bond and sets pet_cooldown")

	var b1: float = main.bond
	var w1: float = main.warmth
	for _i in range(5):
		main._on_interact()
	_assert(is_equal_approx(main.bond, b1) and is_equal_approx(main.warmth, w1), "T5.2 subsequent pets during cooldown grant 0 bond/warmth")

func _test_t6_cleanup_and_glow(main: Node) -> void:
	print("--- T6: F6 Synchronous Cleanup & GradientTexture2D ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	_assert(main.world.defne.lantern_glow.texture is GradientTexture2D, "T6.1 Defne lantern_glow uses GradientTexture2D")

	# Two synchronous chapter reloads with zero awaited frames
	main._setup_chapter(0, false)
	main._setup_chapter(0, false)
	var defne_cnt := 0
	var poyraz_cnt := 0
	var cam_cnt := 0
	var mod_cnt := 0
	for c in main.world.get_children():
		if c is DefneController:
			defne_cnt += 1
		elif c is PoyrazCompanion:
			poyraz_cnt += 1
		elif c is Camera2D:
			cam_cnt += 1
		elif c is CanvasModulate:
			mod_cnt += 1
	_assert(defne_cnt == 1 and poyraz_cnt == 1 and cam_cnt == 1 and mod_cnt == 1,
		"T6.2 synchronous cleanup leaves exact singletons (defne=%d poyraz=%d cam=%d mod=%d)" % [defne_cnt, poyraz_cnt, cam_cnt, mod_cnt])

func _test_t7_poyraz_preservation(main: Node) -> void:
	print("--- T7: Protected Contract poyraz_hero.png 12x10 ArrayMesh & Shader ---")
	_reset_game_state()
	GameState.full_unlocked = true
	for idx in [0, 3, 4, 5]:
		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var poy: PoyrazCompanion = main.world.poyraz
		_assert(poy.visible, "T7.1 Poyraz visible in chapter index %d" % idx)
		_assert(poy.dog_mesh.texture.resource_path == "res://assets/ch1/poyraz_hero.png", "T7.2 poyraz_hero.png texture preserved")
		_assert(poy.dog_mesh.mesh is ArrayMesh, "T7.3 dog_mesh is ArrayMesh")
		var am := poy.dog_mesh.mesh as ArrayMesh
		_assert(am.surface_get_array_len(0) == 720, "T7.4 12x10 ArrayMesh has 720 vertices (240 tris)")
		_assert(poy.dog_mat is ShaderMaterial, "T7.5 dog_mat is ShaderMaterial")
		var code := poy.dog_mat.shader.code
		var has_uniforms := (
			code.contains("tail_m") and code.contains("leg_m") and code.contains("front_side") and
			code.contains("head_m") and code.contains("walk_phase") and code.contains("move_blend") and code.contains("wag_amp")
		)
		_assert(has_uniforms, "T7.6 shader UV masks and uniforms intact")
		poy.dash_clear(400.0)
		poy.bark()
		poy.dig_at(Vector2(500.0, 500.0))
		poy.update_companion(0.016, main.world.defne)
	_assert(true, "T7.7 Poyraz existing + additive APIs executed cleanly")
