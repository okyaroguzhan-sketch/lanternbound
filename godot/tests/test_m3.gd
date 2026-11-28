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
	GameState.amber_sparks = 0
	GameState.upgrades = {"flame": 0, "poyraz": 0, "shield": 0}
	GameState.unlocked_seals = ["sharp_dawn", "poyraz_guard"]
	GameState.equipped_seals = []
	GameState.storm_mode = false

func _tap_action(action_name: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	var ev_rel := InputEventAction.new()
	ev_rel.action = action_name
	ev_rel.pressed = false
	Input.parse_input_event(ev_rel)
	await get_tree().process_frame

func _count_point_lights(n: Node) -> int:
	var c := 1 if n is PointLight2D else 0
	for ch in n.get_children():
		c += _count_point_lights(ch)
	return c

func _wait_battle_idle(battle: BattleOverlay, max_sec: float = 6.0) -> void:
	var t0 := Time.get_ticks_msec()
	while battle.visible and battle.state != BattleOverlay.BattleState.CHOOSE and battle.state != BattleOverlay.BattleState.ENDED and float(Time.get_ticks_msec() - t0) / 1000.0 < max_sec:
		await get_tree().process_frame

func _get_boss_encounter(ch: Dictionary) -> Dictionary:
	for enc in ch.get("encounters", []):
		if bool(enc.get("is_boss", false)):
			return enc
	var encs: Array = ch.get("encounters", [])
	return encs.back() if not encs.is_empty() else {}

func _ready() -> void:
	_snapshot_save()
	_reset_game_state()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	_assert(main.world != null and main.world.defne != null and main.hud != null and main.battle != null, "T0 Main scene instantiated cleanly")

	await _test_f11_ch5_train(main)
	await _test_f12_ch6_stone_town(main)
	await _test_f13_biome_ground_shaders(main)
	await _test_f14_story_spirits_balloon_prose(main)
	await _test_f15_battle_overhaul(main)
	await _test_poyraz_preservation(main)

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

	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_assert(orphans == 0, "Teardown leaves 0 orphan nodes (actual=%d)" % orphans)
	_restore_save()
	print("M3 TEST SUMMARY: %d checks, %d failures" % [checks, failures])
	get_tree().call_deferred("quit", 0 if failures == 0 else 1)

func _test_f11_ch5_train(main: Node) -> void:
	print("--- F11: Ch V Eastern Express Train Mode ---")
	_reset_game_state()
	GameState.full_unlocked = true
	main._setup_chapter(4, false)
	await get_tree().process_frame

	var ch: Dictionary = main.chapter
	_assert(String(ch["id"]) == "doguekspresi" and String(ch["mode"]) == "train", "F11.1 Ch V id=doguekspresi and mode=train")
	_assert((ch["props"] as Array).size() > 2, "F11.2 Ch V props populated (> 2)")
	var ch5_ledges: Array = ch["ledges"]
	var has_58 := false
	for l in ch5_ledges:
		if is_equal_approx(float(l["x"]), 58.0):
			has_58 = true
			break
	_assert(ch5_ledges.size() >= 1 and has_58 and not (ch.get("gaps", []) as Array).is_empty() and not (ch.get("steam_vents", []) as Array).is_empty() and not (ch.get("dark_tunnels", []) as Array).is_empty() and not (ch.get("checkpoints", []) as Array).is_empty(), "F11.3 Ch V preserves x=58.0 ledge and defines gaps/steam_vents/dark_tunnels/checkpoints")

	for p in [
		"res://assets/ch5/train_carriage.png",
		"res://assets/ch5/train_locomotive.png",
		"res://assets/ch5/tea_vendor_cart.png",
		"res://assets/ch5/ground_rail_ballast.png",
	]:
		_assert(FileAccess.file_exists(p) and FileAccess.file_exists(p + ".import"), "F11.4 Asset & .import exist: " + p)
		var tex: Texture2D = load(p)
		_assert(tex != null, "F11.5 Texture2D loads cleanly: " + p)

	var w: ChapterWorld = main.world
	_assert(w.has_method("update_train_visuals"), "F11.6 ChapterWorld exposes update_train_visuals")
	_assert(w.train_sleepers.size() > 10 and w.train_poles.size() > 5, "F11.7 Train sleepers & poles constructed")
	var sx0: float = w.train_sleepers[0].position.x
	var px0: float = w.train_poles[0].position.x
	w.update_train_visuals(0.25)
	_assert(w.train_sleepers[0].position.x < sx0 and w.train_poles[0].position.x < px0, "F11.8 update_train_visuals scrolls sleepers and poles")
	_assert(_count_point_lights(w) <= 8, "F11.9 Ch V PointLight2D count <= 8")

	var d: DefneController = w.defne
	var x0 := d.get_progress_x()
	Input.action_press("move_right")
	for _i in range(25):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(d.get_progress_x() > x0 + 0.8, "F11.10 Defne walks forward in train mode")
	_assert(d.leg_front != null and d.arm != null and d.lantern != null, "F11.11 Defne skeletal rig preserved in train mode")

func _test_f12_ch6_stone_town(main: Node) -> void:
	print("--- F12: Ch VI Stone Town & warm_festival ---")
	_reset_game_state()
	GameState.full_unlocked = true
	main._setup_chapter(5, false)
	await get_tree().process_frame

	var ch: Dictionary = main.chapter
	_assert(String(ch["id"]) == "taskasaba" and String(ch["mode"]) == "festival", "F12.1 Ch VI id=taskasaba and mode=festival")
	_assert(ch["required_moments"] == ["ch6_home"], "F12.2 required_moments preserved as ['ch6_home']")
	_assert(String(ch["bg"]) != "res://assets/ch1/bg_aegean_panorama.png", "F12.3 Ch VI bg does not clone Ch I")
	_assert(String(ch["mid"]) != "res://assets/ch1/mid_olive_hills.png", "F12.4 Ch VI mid does not clone Ch I")

	for p in [
		"res://assets/ch6/bg_festival_panorama.png",
		"res://assets/ch6/mid_stone_town.png",
		"res://assets/ch6/stone_archway_house.png",
		"res://assets/ch6/festival_lantern_post.png",
		"res://assets/ch6/grandpa_cottage.png",
		"res://assets/ch6/ground_cobble.png",
	]:
		_assert(FileAccess.file_exists(p) and FileAccess.file_exists(p + ".import"), "F12.5 Ch VI asset & .import exist: " + p)
		var tex: Texture2D = load(p)
		_assert(tex != null, "F12.6 Ch VI Texture2D loads: " + p)

	var props_str := ""
	for pr in ch["props"]:
		props_str += String(pr["tex"]) + ";"
	_assert(not props_str.contains("assets/ch1/"), "F12.7 Ch VI props contain zero Ch I clones")

	var w: ChapterWorld = main.world
	_assert(_count_point_lights(w) <= 8, "F12.8 Ch VI PointLight2D count <= 8 (actual=%d)" % _count_point_lights(w))

	var lantern_moments: Dictionary = {}
	for m in ch["moments"]:
		if String(m["kind"]) == "festivalLantern":
			lantern_moments[String(m["id"])] = m
	_assert(lantern_moments.size() >= 4, "F12.9 Ch VI has >= 4 festivalLantern moments (actual=%d)" % lantern_moments.size())

	var ritual_order: Array = ch.get("ritual_order", [])
	_assert(ritual_order.size() == lantern_moments.size(), "F12.9b Ch VI ritual_order covers all festivalLanterns")
	if ritual_order.size() >= 2:
		var wrong_id := String(ritual_order[1])
		var wrong_m: Dictionary = lantern_moments[wrong_id]
		var wx_bad := float(wrong_m["at"])
		w.defne.position = Vector2(wx_bad * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("taskasaba", wx_bad) - 4.0)
		await get_tree().process_frame
		await _tap_action("interact")
		_assert(w.festival_level == 0 and main.hud.toast_lbl.text == I18n.tr_text("toast.ritual_wrong"), "F12.10a Out-of-order ritual lantern shows toast.ritual_wrong without advancing festival_level")

	for rid_v in ritual_order:
		var m: Dictionary = lantern_moments[String(rid_v)]
		var wx := float(m["at"])
		w.defne.position = Vector2(wx * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("taskasaba", wx) - 4.0)
		await get_tree().process_frame
		await _tap_action("interact")
	_assert(w.festival_level >= lantern_moments.size(), "F12.10 festival_level reaches all festivalLantern count in ritual_order")
	_assert(w.canvas_mod.color.r >= 0.95, "F12.11 canvas_mod.color.r >= 0.95 after lighting all lanterns (actual=%.3f)" % w.canvas_mod.color.r)

func _test_f13_biome_ground_shaders(main: Node) -> void:
	print("--- F13: Biome Ground Tiles & Shaders ---")
	var all := ChaptersData.get_all()
	var seen_tex := {}
	var seen_modes := {}
	for ch in all:
		var mode := String(ch["mode"])
		if mode == "boat":
			continue
		var gtex := String(ch.get("ground_tex", ""))
		var gmode := String(ch.get("ground_shader_mode", ""))
		_assert(gtex != "" and gmode != "", "F13.1 Land chapter %s defines ground_tex & ground_shader_mode" % ch["id"])
		_assert(FileAccess.file_exists(gtex) and FileAccess.file_exists(gtex + ".import"), "F13.2 ground_tex & .import exist: " + gtex)
		var tex: Texture2D = load(gtex)
		_assert(tex != null, "F13.3 ground_tex loads cleanly: " + gtex)
		seen_tex[gtex] = true
		seen_modes[gmode] = true
	_assert(seen_tex.size() == 5 and seen_modes.size() == 5, "F13.4 All 5 land biomes use unique ground_tex & ground_shader_mode")

	_reset_game_state()
	GameState.full_unlocked = true
	main._setup_chapter(4, false)
	await get_tree().process_frame
	var found_rail_mesh := false
	for node in main.world.get_children():
		if node is MeshInstance2D and (node as MeshInstance2D).texture != null:
			var mi := node as MeshInstance2D
			if String(mi.texture.resource_path).ends_with("ground_rail_ballast.png"):
				found_rail_mesh = (mi.texture_repeat == CanvasItem.TEXTURE_REPEAT_ENABLED)
	_assert(found_rail_mesh, "F13.5 Ch V rail_ballast ribbon uses TEXTURE_REPEAT_ENABLED for scrolling")

func _test_f14_story_spirits_balloon_prose(main: Node) -> void:
	print("--- F14: Story Slides, Boss Spirits, Hero Balloon & Ch II Prose ---")
	var slide_ids := [
		"prologue_1", "prologue_2", "prologue_3", "prologue_4",
		"story_ch1_mist", "story_ch2_cove", "story_ch2_squall", "story_ch3_gale",
		"story_ch4_tempest", "story_ch4_fresnel", "story_ch5_echo", "story_ch6_night", "story_ch6_memorial"
	]
	for sid in slide_ids:
		var path: String = main.storybook._slide_path(sid)
		_assert(path.begins_with("res://assets/story/") and FileAccess.file_exists(path), "F14.1 Slide %s uses dedicated assets/story/ art (%s)" % [sid, path])
		var tex: Texture2D = load(path)
		_assert(tex != null, "F14.2 Slide texture loads: " + path)

	var spirit_paths := {}
	for ch in ChaptersData.get_all():
		_assert((ch["encounters"] as Array).size() >= 2, "F14.3a Chapter %s has >= 2 encounters" % ch["id"])
		for enc_all in ch["encounters"]:
			var sp_all := String(enc_all.get("sprite", ""))
			_assert((sp_all.begins_with("res://assets/spirits/") or sp_all.begins_with("res://assets/ch1/spirit_")) and FileAccess.file_exists(sp_all), "F14.3b Encounter %s spirit exists: %s" % [enc_all["id"], sp_all])
		var enc: Dictionary = _get_boss_encounter(ch)
		var sp := String(enc.get("sprite", ""))
		_assert(sp.begins_with("res://assets/spirits/") and FileAccess.file_exists(sp), "F14.3 Boss %s defines spirit sprite: %s" % [enc["id"], sp])
		var stex: Texture2D = load(sp)
		_assert(stex != null, "F14.4 Spirit texture loads: " + sp)
		spirit_paths[sp] = true
	_assert(spirit_paths.size() == 6, "F14.5 All 6 bosses use 6 distinct spirit textures")

	var hb_tex: Texture2D = load("res://assets/ch3/hero_balloon.png")
	_assert(hb_tex != null and hb_tex.get_width() == 687 and hb_tex.get_height() == 1024, "F14.6 hero_balloon.png retains 687x1024 dimensions")
	var hb_img := hb_tex.get_image()
	var warm_outfit_px := 0
	for y in range(790, 900, 3):
		for x in range(230, 440, 3):
			var c := hb_img.get_pixel(x, y)
			if c.a > 0.5 and c.r > 0.55 and c.g < 0.42 and c.b < 0.25:
				warm_outfit_px += 1
	_assert(warm_outfit_px > 40, "F14.7 hero_balloon.png basket passengers wear crimson/burnt-orange attire (px=%d)" % warm_outfit_px)

	_assert(not String(I18n.TR["story.ch2.squall.text"]).contains("Poyraz"), "F14.8 TR story.ch2.squall.text omits Poyraz in boat mode")
	_assert(not String(I18n.TR["ch2.moment.waterHand"]).contains("Poyraz"), "F14.9 TR ch2.moment.waterHand omits Poyraz in boat mode")
	_assert(not String(I18n.EN["ch2.moment.waterHand"]).contains("Poyraz"), "F14.10 EN ch2.moment.waterHand omits Poyraz in boat mode")

func _test_f15_battle_overhaul(main: Node) -> void:
	print("--- F15: Battle Overhaul ---")
	var battle: BattleOverlay = main.battle
	var chs := ChaptersData.get_all()

	# 1. Per-boss sprites in BattleOverlay
	var seen_battle_sprites := {}
	for ch in chs:
		var enc: Dictionary = _get_boss_encounter(ch)
		battle.start_encounter(enc, 100.0, 35.0, String(ch["bg"]))
		await get_tree().process_frame
		_assert(battle.spirit_img.texture != null, "F15.1 BattleOverlay loads spirit texture for " + String(enc["id"]))
		if battle.spirit_img.texture != null:
			seen_battle_sprites[battle.spirit_img.texture.resource_path] = true
	_assert(seen_battle_sprites.size() == 6, "F15.2 BattleOverlay displays 6 distinct boss textures")

	var ch0_boss: Dictionary = _get_boss_encounter(chs[0])
	# 2. Full-arena tap during TIMING
	battle.start_encounter(ch0_boss, 100.0, 35.0, String(chs[0]["bg"]))
	await get_tree().process_frame
	battle._on_action("beam")
	await get_tree().process_frame
	_assert(battle.state == BattleOverlay.BattleState.TIMING, "F15.3 Beam enters TIMING")
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = get_tree().root.get_final_transform() * battle.arena_stage.get_global_rect().get_center()
	Input.parse_input_event(touch)
	await get_tree().process_frame
	await get_tree().process_frame
	var touch_up := InputEventScreenTouch.new()
	touch_up.index = 0
	touch_up.pressed = false
	touch_up.position = touch.position
	Input.parse_input_event(touch_up)
	await get_tree().process_frame
	_assert(battle.state != BattleOverlay.BattleState.TIMING, "F15.4 Tapping arena_stage confirms TIMING")
	await _wait_battle_idle(battle)

	# 3. Shield absorption order (beam & combo)
	battle.start_encounter(ch0_boss, 100.0, 35.0, String(chs[0]["bg"]))
	await get_tree().process_frame
	battle.enemy_shield = 30
	var ehp0 := battle.enemy_hp
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	await _wait_battle_idle(battle)
	_assert(battle.enemy_shield < 30 and (ehp0 - battle.enemy_hp) <= 10, "F15.5 enemy_shield=30 absorbs beam before HP loss (shield=%d, hp_loss=%d)" % [battle.enemy_shield, ehp0 - battle.enemy_hp])

	battle.bond_charges = 3
	battle.enemy_shield = 30
	battle.enemy_hp = maxi(50, battle.enemy_hp)
	ehp0 = battle.enemy_hp
	battle._on_action("combo")
	await get_tree().process_frame
	battle.timing_pos = 0.25
	battle._confirm_timing()
	await _wait_battle_idle(battle)
	_assert(battle.enemy_shield == 0 and (ehp0 - battle.enemy_hp) <= 16, "F15.6 enemy_shield=30 absorbs combo before HP loss (shield=%d, hp_loss=%d)" % [battle.enemy_shield, ehp0 - battle.enemy_hp])

	# 4. Shelter rebalance (single >= 74 from 70; 4x spam < 88 from 60)
	battle.start_encounter(ch0_boss, 70.0, 35.0, String(chs[0]["bg"]))
	await get_tree().process_frame
	battle._on_action("shelter")
	await _wait_battle_idle(battle)
	_assert(battle.player_hp >= 74, "F15.7 First shelter from 70 leaves player_hp >= 74 (actual=%d)" % battle.player_hp)

	battle.start_encounter(ch0_boss, 60.0, 0.0, String(chs[0]["bg"]))
	await get_tree().process_frame
	for _t in range(4):
		if battle.state != BattleOverlay.BattleState.CHOOSE:
			break
		battle._on_action("shelter")
		await _wait_battle_idle(battle)
	_assert(battle.player_hp < 88, "F15.8 4x consecutive shelter from 60 stays < 88 (actual=%d)" % battle.player_hp)

	# 5. Fair btn_retry & await _hit_stop source check
	battle.start_encounter(ch0_boss, 60.0, 0.0, String(chs[0]["bg"]))
	await get_tree().process_frame
	battle.btn_retry.emit_signal("pressed")
	await get_tree().process_frame
	_assert(battle.player_hp < 100 and battle.bond_charges < 2, "F15.9 btn_retry scales fairly from low entry warmth/bond")

	var f := FileAccess.open("res://scripts/ui/battle_overlay.gd", FileAccess.READ)
	var src := f.get_as_text() if f != null else ""
	if f != null: f.close()
	_assert(src.contains("await _hit_stop(") and not src.contains("\t_hit_stop("), "F15.10 BattleOverlay awaits _hit_stop()")

	battle.visible = false

func _test_poyraz_preservation(main: Node) -> void:
	print("--- Preservation: PoyrazCompanion 12x10 Mesh across M3 Land Modes ---")
	_reset_game_state()
	GameState.full_unlocked = true
	for ch_idx in [0, 3, 4, 5]:
		main._setup_chapter(ch_idx, false)
		await get_tree().process_frame
		var p: PoyrazCompanion = main.world.poyraz
		_assert(p.visible, "Poy.1 Poyraz visible in ch_idx=%d" % ch_idx)
		_assert(p.dog_mesh.texture.resource_path == "res://assets/ch1/poyraz_hero.png", "Poy.2 poyraz_hero.png preserved in ch_idx=%d" % ch_idx)
		_assert((p.dog_mesh.mesh as ArrayMesh).surface_get_array_len(0) == 720, "Poy.3 12x10 ArrayMesh 720 verts preserved in ch_idx=%d" % ch_idx)
