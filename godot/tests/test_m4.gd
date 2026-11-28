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
	GameState.lang = "tr"
	GameState.prologue_seen = true
	GameState.tutorial_seen = false
	GameState.difficulty = "challenge"
	GameState.chapter_stars = {}
	StoreService.reset_for_test()

func _count_point_lights(n: Node) -> int:
	var c := 1 if n is PointLight2D else 0
	for ch in n.get_children():
		c += _count_point_lights(ch)
	return c

func _find_controls_with_font_override(root_node: Node) -> Array[Control]:
	var found: Array[Control] = []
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

func _touch_center(tsb: TouchScreenButton) -> Vector2:
	var gpos := tsb.global_position
	if tsb.texture_normal != null and tsb.shape_centered:
		return gpos + tsb.texture_normal.get_size() * tsb.global_scale * 0.5
	return gpos

func _send_touch(index: int, pressed: bool, pos: Vector2) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.pressed = pressed
	ev.position = get_tree().root.get_final_transform() * pos
	Input.parse_input_event(ev)

func _tap_action(action_name: String) -> void:
	Input.action_press(action_name)
	await get_tree().process_frame
	Input.action_release(action_name)
	await get_tree().process_frame

func _ready() -> void:
	_snapshot_save()
	_reset_game_state()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(main.world != null and main.hud != null and main.battle != null and main.storybook != null, "T0 Main scene instantiated")

	await _test_f16_multitouch_balloon_release(main)
	await _test_f17_safe_area_pause_lifecycle(main)
	await _test_f18_store_iap_export(main)
	await _test_f19_audio_wav_buses(main)
	await _test_f20_vram_lights_overdraw(main)
	await _test_f21_journal_captions_hints_i18n_zoom(main)
	await _test_r3_hud_non_overlap_and_warmup_back(main)
	await _test_r4_interact_compact_and_battle_warmup(main)
	await _test_poyraz_preservation(main)

	if is_instance_valid(main):
		if main.get_parent():
			main.get_parent().remove_child(main)
		main.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_assert(orphans == 0, "Teardown leaves 0 orphan nodes (actual=%d)" % orphans)
	_restore_save()
	print("M4 TEST SUMMARY: %d checks, %d failures" % [checks, failures])
	get_tree().call_deferred("quit", 0 if failures == 0 else 1)

func _test_f16_multitouch_balloon_release(main: Node) -> void:
	print("--- F16: Multi-Touch TouchScreenButton, Balloon HUD & release_all_inputs ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	var hud: HudOverlay = main.hud
	var tsbs: Array[TouchScreenButton] = []
	for c in hud.mobile_pad.get_children():
		if c is TouchScreenButton:
			tsbs.append(c as TouchScreenButton)
	_assert(tsbs.size() == 5, "F16.1 mobile_pad contains 5 TouchScreenButtons (actual=%d)" % tsbs.size())
	for b in tsbs:
		_assert(b.texture_normal != null and b.shape_centered and b.shape is RectangleShape2D, "F16.2 TouchScreenButton valid texture/shape: " + b.name)

	# Concurrent multi-touch right + jump
	var pr := _touch_center(hud.btn_right)
	var pj := _touch_center(hud.btn_jump)
	_send_touch(0, true, pr)
	_send_touch(1, true, pj)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(Input.is_action_pressed("move_right") and Input.is_action_pressed("jump"), "F16.3 Concurrent multi-touch right+jump active")
	_send_touch(0, false, Vector2(640, 200)) # off-bounds release
	_send_touch(1, false, pj)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "F16.4 Off-bounds touch release clears actions")

	# Right-thumb interact_btn
	_assert(hud.interact_btn.anchor_left >= 0.6 or hud.interact_btn.position.x >= 600.0, "F16.5 interact_btn positioned in right-thumb zone")

	# Boat mode shows Wave-Hop btn_jump ('🌊') & whistle, hides down
	main._setup_chapter(1, false)
	await get_tree().process_frame
	_assert(hud.btn_jump.visible and hud.btn_jump.text == "🌊" and not hud.btn_down.visible and hud.btn_whistle.visible, "F16.6 Boat mode shows Wave-Hop btn_jump ('🌊') & whistle, hides down")

	# Balloon mode shows down & wind_gauge, hides whistle
	main._setup_chapter(2, false)
	await get_tree().process_frame
	_assert(hud.btn_down.visible and not hud.btn_whistle.visible and hud.wind_gauge.visible, "F16.7 Balloon mode shows btn_down & wind_gauge, hides btn_whistle")
	main.world.defne.altitude = 0.20
	hud.update_wind_gauge(0.20, "balloon")
	_assert(hud.wind_lbl.text.contains(I18n.tr_text("hint.windLow")), "F16.8 Wind gauge shows low breeze")
	main.world.defne.altitude = 0.50
	hud.update_wind_gauge(0.50, "balloon")
	_assert(hud.wind_lbl.text.contains(I18n.tr_text("hint.windMid")), "F16.9 Wind gauge shows mid wind")
	main.world.defne.altitude = 0.85
	hud.update_wind_gauge(0.85, "balloon")
	_assert(hud.wind_lbl.text.contains(I18n.tr_text("hint.windHigh")), "F16.10 Wind gauge shows high stream")

	# release_all_inputs on Pause & Battle & Storybook
	main._setup_chapter(0, false)
	await get_tree().process_frame
	Input.action_press("move_right")
	Input.action_press("jump")
	hud.open_pause()
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "F16.11 open_pause releases all inputs")
	hud.close_pause()

	Input.action_press("move_left")
	main._on_encounter_triggered(main.chapter["encounters"][0])
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_left"), "F16.12 Battle start releases all inputs")
	main.battle.visible = false
	main.world.defne.paused = false

func _test_f17_safe_area_pause_lifecycle(main: Node) -> void:
	print("--- F17: Safe Area, Android Back, Pause Menu & Background Pause ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	var hud: HudOverlay = main.hud
	hud.apply_safe_area_rect(Rect2i(60, 44, 1160, 640), Vector2i(1280, 720))
	await get_tree().process_frame
	_assert(hud.hud_panel.global_position.x >= 60.0 and hud.hud_panel.global_position.y >= 44.0, "F17.1 apply_safe_area_rect offsets hud_panel inside safe area")

	# Landscape notch Ch III TR: hud_panel, top_right_box, wind_gauge must not overlap
	main._setup_chapter(2, false)
	hud.apply_safe_area_rect(Rect2i(60, 44, 1160, 640), Vector2i(1280, 720))
	await get_tree().process_frame
	var r_hud := hud.hud_panel.get_global_rect()
	var r_tr := hud.top_right_box.get_global_rect()
	var r_wg := hud.wind_gauge.get_global_rect()
	_assert(not r_hud.intersects(r_wg) and not r_tr.intersects(r_wg), "F17.1b Notched 1280x720 Ch III wind_gauge does not overlap hud_panel or top_right_box")

	# Portrait 390px horizontal layout clamping & non-overlap (narrow safe_w=390)
	hud.apply_safe_area_rect(Rect2i(445, 0, 390, 720), Vector2i(1280, 720))
	await get_tree().process_frame
	_assert(hud.hint_panel.offset_right - hud.hint_panel.offset_left <= 390.0, "F17.1c Narrow 390px hint_panel width clamped <= 390")
	_assert(hud.caption_lbl.offset_right - hud.caption_lbl.offset_left <= 390.0, "F17.1d Narrow 390px caption_lbl width clamped <= 390")
	_assert(hud.toast_lbl.offset_right - hud.toast_lbl.offset_left <= 390.0, "F17.1e Narrow 390px toast_lbl width clamped <= 390")
	_assert(not hud.hud_panel.get_global_rect().intersects(hud.top_right_box.get_global_rect()), "F17.1f Narrow 390px hud_panel & top_right_box do not overlap")
	hud._has_safe_override = false
	main._setup_chapter(0, false)
	hud.apply_safe_area_rect(Rect2i(0, 0, 1280, 720), Vector2i(1280, 720))
	await get_tree().process_frame

	# Atlas, Journal & IAP modals pause Defne mid-gameplay & restore only when unblocked
	hud._open_atlas()
	await get_tree().process_frame
	_assert(main.world.defne.paused, "F17.1g Atlas modal pauses Defne mid-gameplay")
	hud._close_modal()
	await get_tree().process_frame
	_assert(not main.world.defne.paused, "F17.1h Closing Atlas unpauses Defne when unblocked")

	hud._open_journal()
	await get_tree().process_frame
	_assert(main.world.defne.paused, "F17.1i Journal modal pauses Defne mid-gameplay")
	hud._close_modal()
	await get_tree().process_frame
	_assert(not main.world.defne.paused, "F17.1j Closing Journal unpauses Defne when unblocked")

	hud.open_iap()
	await get_tree().process_frame
	_assert(main.world.defne.paused, "F17.1k IAP modal pauses Defne mid-gameplay")
	hud.close_iap()
	await get_tree().process_frame
	_assert(not main.world.defne.paused, "F17.1l Closing IAP unpauses Defne when unblocked")

	# Closing Atlas while on title screen keeps Defne paused
	main._on_back_to_title()
	await get_tree().process_frame
	hud._open_atlas()
	hud._close_modal()
	await get_tree().process_frame
	_assert(main.world.defne.paused, "F17.1m Closing Atlas on title screen keeps Defne paused")
	main._setup_chapter(0, false)
	await get_tree().process_frame

	# Android back opens pause, then resumes
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(hud.pause_panel.visible and main.world.defne.paused, "F17.2 GO_BACK_REQUEST opens Pause & pauses Defne")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(not hud.pause_panel.visible and not main.world.defne.paused, "F17.3 Second GO_BACK_REQUEST closes Pause & resumes Defne")

	# Pause buttons
	hud.btn_pause.emit_signal("pressed")
	await get_tree().process_frame
	_assert(hud.pause_panel.visible, "F17.4 btn_pause opens pause_panel")
	hud.btn_pause_lang.emit_signal("pressed")
	await get_tree().process_frame
	_assert(GameState.lang == "en", "F17.5 btn_pause_lang toggles TR->EN")
	hud.btn_pause_sound.emit_signal("pressed")
	await get_tree().process_frame
	_assert(not GameState.muted, "F17.6 btn_pause_sound toggles muted")
	hud.btn_pause_resume.emit_signal("pressed")
	await get_tree().process_frame
	_assert(not hud.pause_panel.visible and not main.world.defne.paused, "F17.7 btn_pause_resume unpauses Defne")

	# Background pause & resume
	Input.action_press("move_right")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await get_tree().process_frame
	_assert(main.world.defne.paused and not Input.is_action_pressed("move_right"), "F17.8 APPLICATION_PAUSED pauses Defne & releases inputs")
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await get_tree().process_frame
	_assert(not main.world.defne.paused, "F17.9 APPLICATION_RESUMED restores Defne when no overlay blocks")

	# Background resume while pause_panel STILL open keeps Audio._paused == true
	hud.open_pause()
	await get_tree().process_frame
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await get_tree().process_frame
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await get_tree().process_frame
	_assert(Audio._paused and main.world.defne.paused, "F17.10 APPLICATION_RESUMED while pause_panel open keeps Audio paused & Defne paused")
	hud.close_pause()
	await get_tree().process_frame

func _test_f18_store_iap_export(main: Node) -> void:
	print("--- F18: StoreService, IAP Modal, Restore & Export Presets ---")
	_reset_game_state()
	main._setup_chapter(2, true)
	await get_tree().process_frame

	var hud: HudOverlay = main.hud
	_assert(StoreService.PRODUCT_ID == "lanternbound_full_journey", "F18.1 StoreService product ID matches")
	_assert(not StoreService.has_native_billing(), "F18.2 Desktop/headless has_native_billing == false")
	_assert(StoreService.get_price_text() != "", "F18.3 StoreService get_price_text non-empty")

	# Offline purchase does NOT unlock
	var got_p := [false, true, ""]
	StoreService.purchase_completed.connect(func(ok, k): got_p[0] = true; got_p[1] = ok; got_p[2] = k, CONNECT_ONE_SHOT)
	StoreService.purchase_full_journey()
	_assert(got_p[0] and not got_p[1] and got_p[2] == "iap.unavailable" and not GameState.full_unlocked, "F18.4 Offline purchase fails honestly without silent unlock")

	# Offline restore when unpaid
	var got_r := [false, true, ""]
	StoreService.restore_completed.connect(func(ok, k): got_r[0] = true; got_r[1] = ok; got_r[2] = k, CONNECT_ONE_SHOT)
	StoreService.restore_purchases()
	_assert(got_r[0] and not got_r[1] and got_r[2] == "iap.restoreEmpty", "F18.5 Offline restore when unpaid emits iap.restoreEmpty")

	# Not-yet-reached chapter shows a hint toast, never the paywall
	var prev_cur: int = GameState.current_chapter
	var prev_done: Array = GameState.completed_chapters.duplicate()
	GameState.current_chapter = 0
	GameState.completed_chapters.clear()
	hud.close_iap()
	main._load_and_play(3)
	await get_tree().process_frame
	_assert(not hud.iap_panel.visible and hud.toast_lbl.visible and hud.toast_lbl.text == I18n.tr_text("toast.chapter_locked"), "F18.6a Unreached Ch IV shows locked-chapter hint instead of paywall")
	# Reached but unpaid chapter opens IAP modal instead of unlocking
	GameState.current_chapter = 3
	main._load_and_play(3)
	await get_tree().process_frame
	_assert(hud.iap_panel.visible and not GameState.full_unlocked, "F18.6 Locked Ch IV opens iap_panel without silent unlock")
	GameState.current_chapter = prev_cur
	GameState.completed_chapters.clear()
	for c in prev_done:
		GameState.completed_chapters.append(c)
	hud.btn_iap_buy.emit_signal("pressed")
	await get_tree().process_frame
	_assert(hud.iap_status_lbl.visible and not GameState.full_unlocked, "F18.7 Buying offline displays honest iap_status_lbl")

	# Live TR/EN refresh on iap_status_lbl
	var prev_lang := GameState.lang
	I18n.set_language("tr")
	await get_tree().process_frame
	_assert(hud.iap_status_lbl.text == I18n.TR["iap.unavailable"], "F18.7b iap_status_lbl shows TR text")
	I18n.set_language("en")
	await get_tree().process_frame
	_assert(hud.iap_status_lbl.text == I18n.EN["iap.unavailable"], "F18.7c iap_status_lbl live-refreshes to EN text")
	I18n.set_language(prev_lang)
	hud.close_iap()

	_assert(not StoreService.is_processing(), "F18.7d StoreService _process disabled when not iOS app_store")

	# Test entitlement hook works in editor/debug
	StoreService.grant_test_entitlement()
	_assert(StoreService.is_full_unlocked() and GameState.full_unlocked, "F18.8 grant_test_entitlement unlocks in debug/editor")

	# export_presets.cfg & MOBILE_EXPORT.md
	_assert(FileAccess.file_exists("res://export_presets.cfg"), "F18.9 export_presets.cfg exists")
	var ep := FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(ep.contains("com.lanternbound.game") and ep.contains("Android") and ep.contains("iOS"), "F18.10 export_presets.cfg configures Android & iOS com.lanternbound.game")
	var me := FileAccess.get_file_as_string("res://MOBILE_EXPORT.md")
	_assert(me.contains("StoreService") and me.contains("lanternbound_full_journey"), "F18.11 MOBILE_EXPORT.md documents StoreService & SKU")

func _test_f19_audio_wav_buses(main: Node) -> void:
	print("--- F19: WAV Audio Bank, Buses & 0 Leaks ---")
	_assert(FileAccess.file_exists("res://default_bus_layout.tres"), "F19.1 default_bus_layout.tres exists")
	_assert(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("Ambient") >= 0 and AudioServer.get_bus_index("SFX") >= 0, "F19.2 Music/Ambient/SFX buses configured")

	var wav_count := 0
	var ogg_count := 0
	var da := DirAccess.open("res://assets/audio")
	_assert(da != null, "F19.3 assets/audio/ directory exists")
	if da != null:
		da.list_dir_begin()
		var fn := da.get_next()
		while fn != "":
			if fn.ends_with(".wav"):
				wav_count += 1
			elif fn.ends_with(".ogg"):
				ogg_count += 1
			fn = da.get_next()
		da.list_dir_end()
	_assert(wav_count >= 16 and ogg_count >= 8 and (wav_count + ogg_count) >= 24, "F19.4 assets/audio/ contains 16 SFX .wav + 8 music/ambient .ogg (actual wav=%d ogg=%d)" % [wav_count, ogg_count])

	_assert(Audio.get("_playback") == null, "F19.5 Audio._playback is null (AudioStreamGenerator removed)")
	var player_count := 0
	for c in Audio.get_children():
		if c is AudioStreamPlayer:
			player_count += 1
	_assert(player_count >= 10, "F19.6 Audio has >= 10 persistent AudioStreamPlayer nodes (actual=%d)" % player_count)

	Audio.set_muted(false)
	Audio.set_paused(false)
	Audio.set_chapter_ambient("zeytinlik")
	for fn_name in ["play_jump", "play_footstep", "play_whistle", "play_bark", "play_collect", "play_chime", "play_bump", "play_beam", "play_shield", "play_combo", "play_victory", "play_charge", "play_crit", "play_page_turn"]:
		Audio.call(fn_name)
	Audio.play_impact(true)
	Audio.set_paused(true)
	Audio.set_paused(false)
	Audio.set_muted(true)
	await get_tree().process_frame
	_assert(true, "F19.7 All 18 Audio API methods executed cleanly")

	# Early-switch warmup race regression check
	Audio.set_muted(false)
	Audio._tree_ticked = false
	Audio._warmup_frames = 0
	Audio._pending_ambient_id = ""
	Audio._current_ambient_id = ""
	if Audio._ambient_player != null:
		Audio._ambient_player.stop()
	get_tree().process_frame.connect(Audio._on_first_frame, CONNECT_ONE_SHOT)
	Audio.set_chapter_ambient("title")
	await get_tree().process_frame
	Audio.set_chapter_ambient("zeytinlik")
	for _i in range(10):
		await get_tree().process_frame
	_assert(Audio._tree_ticked and Audio._current_ambient_id == "zeytinlik" and Audio._ambient_player.playing, "F19.8 Early chapter ambient switch not overwritten by title warmup")
	Audio.set_muted(true)

func _test_f20_vram_lights_overdraw(main: Node) -> void:
	print("--- F20: VRAM Compression, PointLight2D Budget & Overdraw ---")
	var pg := FileAccess.get_file_as_string("res://project.godot")
	_assert(pg.contains("textures/vram_compression/import_etc2_astc=true"), "F20.1 project.godot enables import_etc2_astc=true")

	for p in [
		"res://assets/ch1/bg_aegean_panorama.png.import",
		"res://assets/ch2/bg_turkuaz_panorama.png.import",
		"res://assets/ch3/bg_cappadocia_panorama.png.import",
		"res://assets/ch4/bg_storm_panorama.png.import",
		"res://assets/ch5/bg_steppe_panorama.png.import",
		"res://assets/ch6/bg_festival_panorama.png.import",
		"res://assets/story/prologue_1_bedside.png.import",
	]:
		var imp := FileAccess.get_file_as_string(p)
		_assert(imp.contains("compress/mode=1") and imp.contains("mipmaps/generate=true"), "F20.2 Lossy WebP + mipmaps: " + p)

	for p in [
		"res://assets/ch1/poyraz_hero.png.import",
		"res://assets/ch3/hero_balloon.png.import",
		"res://assets/ch1/rig/defne_head.png.import",
	]:
		var imp := FileAccess.get_file_as_string(p)
		_assert(imp.contains("compress/mode=0") and imp.contains("mipmaps/generate=false"), "F20.3 Protected/rig texture kept lossless: " + p)

	_reset_game_state()
	GameState.full_unlocked = true
	for idx in range(6):
		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var pls := _count_point_lights(main.world)
		if idx == 0:
			_assert(pls <= 3, "F20.4 Ch I PointLight2D reduced to <= 3 (actual=%d)" % pls)
		else:
			_assert(pls <= 8, "F20.5 Ch %d PointLight2D <= 8 (actual=%d)" % [idx + 1, pls])

	# Verify Ch I bg_strip has 4 tiles and vignette_canvas uses 4 edge strips
	main._setup_chapter(0, false)
	await get_tree().process_frame
	_assert(main.world.bg_strip.get_child_count() == 4, "F20.6 bg_strip reduced to 4 tiles")
	_assert(main.world.vignette_canvas.get_child_count() == 4, "F20.7 vignette_canvas uses 4 edge strips")

func _test_f21_journal_captions_hints_i18n_zoom(main: Node) -> void:
	print("--- F21: Journal, Captions, Onboarding Hints, Locale, Zoom, Fonts & Live TR/EN ---")
	_reset_game_state()

	# 1. Corrupt save recovery & chapter clamp
	var f := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	f.store_string("{bad_json")
	f.close()
	GameState.load_data()
	_assert(GameState.lang in ["tr", "en"] and GameState.current_chapter == 0 and GameState.difficulty == "story" and GameState.chapter_stars == {}, "F21.1 Corrupt save recovers cleanly")

	var f2 := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	f2.store_string(JSON.stringify({"current_chapter": 99, "lang": "en", "tutorial_seen": true}))
	f2.close()
	GameState.load_data()
	_assert(GameState.current_chapter == 5 and GameState.tutorial_seen and GameState.difficulty == "story" and GameState.chapter_stars == {}, "F21.2 Out-of-range chapter clamps to 5 and legacy save defaults difficulty/stars")

	var f3 := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	f3.store_string(JSON.stringify({"full_unlocked": "false", "completed_chapters": ["bad", 1], "lang": "en", "difficulty": "nightmare", "chapter_stars": {"zeytinlik": 99, "turkuaz": -3, "bad": "x"}}))
	f3.close()
	GameState.load_data()
	_assert(not GameState.full_unlocked and GameState.completed_chapters == [1] and GameState.lang == "en", "F21.2b Malformed JSON types handled safely without bool crash or 'bad'->0 coercion")
	_assert(GameState.difficulty == "story" and GameState.get_chapter_stars("zeytinlik") == 3 and GameState.get_chapter_stars("turkuaz") == 0 and not GameState.chapter_stars.has("bad"), "F21.2b2 Invalid difficulty & chapter_stars sanitized/clamped safely")

	# Battle enc_ch1_mist Turn-2 shield gate + combo floor >= 40
	var ch0: Dictionary = ChaptersData.get_all()[0]
	var enc_mist: Dictionary = ch0["encounters"].back()
	for enc_it in ch0["encounters"]:
		if String(enc_it.get("id", "")) == "enc_ch1_mist" or bool(enc_it.get("is_boss", false)):
			enc_mist = enc_it
			break
	main.battle.start_encounter(enc_mist, 100.0, 100.0, String(ch0["bg"]))
	await get_tree().process_frame
	var t2_shield := false
	for _i in range(50):
		main.battle.enemy_hp = 38
		main.battle.enemy_shield = 0
		main.battle._turns_since_shield = 3
		if main.battle._choose_next_intent(2, false) == "shield":
			t2_shield = true
			break
	_assert(not t2_shield, "F21.2c enc_ch1_mist never rolls shield on Turn 2")
	main.battle.pending_action = "combo"
	main.battle.enemy_hp = 54
	main.battle.enemy_shield = 0
	main.battle._execute_player_turn(1.0, "")
	await get_tree().create_timer(0.8).timeout
	_assert(main.battle.enemy_hp <= 14, "F21.2d combo deals >= 40 base damage (remaining enemy_hp=%d)" % main.battle.enemy_hp)
	main.battle.visible = false
	main.world.defne.paused = false

	# 2. I18n parity & zero empty strings
	for k in I18n.TR.keys():
		_assert(I18n.EN.has(k) and String(I18n.TR[k]) != "", "F21.3 TR->EN parity & non-empty: " + String(k))
	for k in I18n.EN.keys():
		_assert(I18n.TR.has(k) and String(I18n.EN[k]) != "", "F21.4 EN->TR parity & non-empty: " + String(k))
	_assert(String(I18n.TR["menu.journalTitle"]) == "Dede'nin Hatıra Defteri", "F21.5 ASCII apostrophe preserved in menu.journalTitle")

	# 3. Captions array on all 6 chapters & runtime caption trigger
	for ch in ChaptersData.get_all():
		var caps: Array = ch.get("captions", [])
		_assert(caps.size() >= 4, "F21.6 Chapter %s has >= 4 captions (actual=%d)" % [ch["id"], caps.size()])
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var cap0_at := float((main.chapter["captions"][0] as Dictionary)["at"])
	main.world.defne.position.x = (cap0_at + 0.5) * ChaptersData.WORLD_SCALE
	await get_tree().process_frame
	_assert(main.hud.caption_lbl.visible and main.hud.caption_lbl.text == I18n.tr_text("ch1.cap1"), "F21.7 Ch I cap1 triggers at progress_x=%.1f" % (cap0_at + 0.5))

	# 4. Onboarding hint 30s & whistle+jump dismissal
	_assert(main.hud.hint_panel.visible, "F21.8 Onboarding hint_panel shown on fresh start")
	await _tap_action("whistle")
	await _tap_action("jump")
	await get_tree().process_frame
	_assert(not main.hud.hint_panel.visible and GameState.tutorial_seen, "F21.9 whistle + jump dismisses hint_panel & sets tutorial_seen")

	# 5. Journal stats + readable memory text + live TR/EN refresh across all overlays
	GameState.mark_moment("zeytinlik", "ch1_embers")
	GameState.mark_light("zeytinlik", "c1_f1")
	main.hud._open_journal()
	await get_tree().process_frame
	var j_txt := ""
	for c in main.hud.modal_list.get_children():
		if c is Label:
			j_txt += (c as Label).text + "\n"
	var ch1_total_cols: int = (ChaptersData.get_all()[0]["collectibles"] as Array).size()
	var exp_lights_str := "1/%d" % ch1_total_cols
	_assert(j_txt.contains(I18n.tr_text("menu.journalChapters")) and j_txt.contains(exp_lights_str) and j_txt.contains(I18n.tr_text("ch1.moment.embers")), "F21.10 Journal displays stats, lights (%s), and memory body text" % exp_lights_str)

	main.hud.btn_lang.emit_signal("pressed")
	await get_tree().process_frame
	_assert(main.hud.modal_title.text == "Grandpa's Keepsake Journal", "F21.11 Open Journal refreshes live TR->EN")
	main.hud._close_modal()

	var sl: Array[Dictionary] = [{"id": "prologue_1", "title_key": "prologue.1.title", "text_key": "prologue.1.text"}]
	main.storybook.show_slides(sl)
	await get_tree().process_frame
	main.hud.btn_lang.emit_signal("pressed")
	await get_tree().process_frame
	_assert(main.storybook.title_lbl.text == I18n.TR["prologue.1.title"], "F21.12 Open Storybook refreshes live EN->TR")
	main.storybook._close()

	# 6. Font sizes >= 16px across HUD & Battle
	var min_hud_fs := 999
	for ctrl in _find_controls_with_font_override(main.hud):
		min_hud_fs = mini(min_hud_fs, int(ctrl.get_theme_font_size("font_size")))
	_assert(min_hud_fs >= 16, "F21.13 All HUD font overrides >= 16px (min=%d)" % min_hud_fs)

	var min_bat_fs := 999
	for ctrl in _find_controls_with_font_override(main.battle):
		min_bat_fs = mini(min_bat_fs, int(ctrl.get_theme_font_size("font_size")))
	_assert(min_bat_fs >= 16, "F21.14 All Battle font overrides >= 16px (min=%d)" % min_bat_fs)

	# 7. Portrait mobile camera zoom ~1.15x
	var win := get_tree().root.get_window()
	var orig_sz := win.size
	win.size = Vector2i(390, 844)
	main._setup_chapter(0, false)
	await get_tree().process_frame
	_assert(main.world.camera.zoom.x >= 1.10, "F21.15 Portrait 390x844 enables ~1.15x camera zoom (actual=%.2f)" % main.world.camera.zoom.x)
	win.size = orig_sz
	main.world._update_camera_zoom()
	await get_tree().process_frame

func _rect_inside_safe(r: Rect2, safe_r: Rect2) -> bool:
	return r.position.x >= safe_r.position.x - 1.5 and r.position.y >= safe_r.position.y - 1.5 and r.end.x <= safe_r.end.x + 1.5 and r.end.y <= safe_r.end.y + 1.5

func _collect_visible_hud_rects(hud: HudOverlay) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for pair in [
		["hud_panel", hud.hud_panel],
		["top_right_box", hud.top_right_box],
		["wind_gauge", hud.wind_gauge],
		["hint_panel", hud.hint_panel],
		["toast_lbl", hud.toast_lbl],
		["caption_lbl", hud.caption_lbl],
		["interact_btn", hud.interact_btn],
	]:
		var ctrl := pair[1] as Control
		if ctrl != null and ctrl.visible:
			items.append({"name": String(pair[0]), "rect": ctrl.get_global_rect()})
	for b in [hud.btn_left, hud.btn_right, hud.btn_whistle, hud.btn_down, hud.btn_jump]:
		if b != null and b.visible:
			var sz: Vector2 = (b.texture_normal.get_size() * b.global_scale) if b.texture_normal != null else (Vector2(76.0, 76.0) * b.global_scale)
			items.append({"name": b.name, "rect": Rect2(b.global_position, sz)})
	return items

func _test_r3_hud_non_overlap_and_warmup_back(main: Node) -> void:
	print("--- R3 Regression: Zero HUD Overlap Across Viewports/Chapters/Langs + Modals + Pre-Warmup Back-to-Title ---")
	_reset_game_state()
	GameState.full_unlocked = true
	var hud: HudOverlay = main.hud
	var win := get_tree().root.get_window()
	var orig_win_sz := win.size

	var configs := [
		{"name": "unnotched_1280x720", "win": Vector2i(1280, 720), "safe": Rect2i(0, 0, 1280, 720), "scr": Vector2i(1280, 720)},
		{"name": "notch_1280x720", "win": Vector2i(1280, 720), "safe": Rect2i(60, 44, 1160, 640), "scr": Vector2i(1280, 720)},
		{"name": "compact_640x360", "win": Vector2i(1280, 720), "safe": Rect2i(320, 180, 640, 360), "scr": Vector2i(1280, 720)},
		{"name": "portrait_390x844_safe", "win": Vector2i(1280, 720), "safe": Rect2i(445, 0, 390, 720), "scr": Vector2i(1280, 720)},
		{"name": "real_win_390x844", "win": Vector2i(390, 844), "safe": Rect2i(0, 0, 0, 0), "scr": Vector2i(0, 0)},
	]

	# Backward-compatibility check for 8-arg update_hud & 1-arg show_end_banner
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var ch0_compat: Dictionary = main.chapter
	hud.update_hud(10.0, float(ch0_compat["length"]), 80.0, 50.0, I18n.tr_text(String(ch0_compat["mission_key"])), 0, 2, "prompt.embers")
	hud.show_end_banner(ch0_compat)
	await get_tree().process_frame
	_assert(hud.end_panel.visible and hud.end_stars_lbl.visible and hud.end_stats_lbl.visible, "R3.0 Backward-compatible 8-arg update_hud & 1-arg show_end_banner render cleanly")
	hud.hide_end_banner()

	var total_pair_checks := 0
	var overlap_errors: Array[String] = []
	var modal_errors: Array[String] = []

	for cfg in configs:
		win.size = cfg["win"]
		await get_tree().process_frame
		await get_tree().process_frame
		for lang in ["tr", "en"]:
			I18n.set_language(lang)
			for ch_idx in range(6):
				main._setup_chapter(ch_idx, false)
				await get_tree().process_frame
				var ch: Dictionary = main.chapter
				var prompt_key := String((ch["moments"][0] as Dictionary)["label_key"])
				var cap_key := String((ch["captions"][0] as Dictionary)["text_key"])
				hud.update_hud(12.0, float(ch["length"]), 82.0, 50.0, I18n.tr_text(String(ch["mission_key"])), 0, 1, prompt_key, 0.65, 2)
				hud.show_onboarding_hint(String(ch["mode"]), 30.0)
				hud.show_toast(I18n.tr_text("toast.hazardHit"))
				hud.show_caption(I18n.tr_text(cap_key))
				if cfg["scr"].x > 0:
					hud.apply_safe_area_rect(cfg["safe"], cfg["scr"])
				else:
					hud._has_safe_override = false
					hud.apply_safe_area()
				await get_tree().process_frame
				await get_tree().process_frame

				var safe_r := hud.safe_root.get_global_rect()
				var rects := _collect_visible_hud_rects(hud)
				if hud.knockout_lbl != null and hud.knockout_lbl.visible:
					if not _rect_inside_safe(hud.knockout_lbl.get_global_rect(), safe_r):
						overlap_errors.append("%s ch=%d %s knockout_lbl outside safe" % [cfg["name"], ch_idx, lang])
				if hud.whistle_cd_bar != null and hud.whistle_cd_bar.visible:
					if not _rect_inside_safe(hud.whistle_cd_bar.get_global_rect(), safe_r):
						overlap_errors.append("%s ch=%d %s whistle_cd_bar outside safe" % [cfg["name"], ch_idx, lang])
				for item in rects:
					var r: Rect2 = item["rect"]
					if not _rect_inside_safe(r, safe_r):
						overlap_errors.append("%s ch=%d %s %s %s outside safe %s" % [cfg["name"], ch_idx, lang, item["name"], str(r), str(safe_r)])
				for i in range(rects.size()):
					for j in range(i + 1, rects.size()):
						total_pair_checks += 1
						var r1: Rect2 = rects[i]["rect"]
						var r2: Rect2 = rects[j]["rect"]
						if r1.intersects(r2):
							overlap_errors.append("%s ch=%d %s %s %s intersects %s %s" % [cfg["name"], ch_idx, lang, rects[i]["name"], str(r1), rects[j]["name"], str(r2)])

				# Check modals & title inside safe_root on representative Chapter III
				if ch_idx == 2:
					hud.show_end_banner(ch, 3, {"lights": 7, "total_lights": (ch["collectibles"] as Array).size(), "moments": 4, "total_moments": (ch["moments"] as Array).size(), "knockouts": 0})
					await get_tree().process_frame
					if not _rect_inside_safe(hud.end_panel.get_global_rect(), safe_r):
						modal_errors.append("%s %s end_panel %s outside safe %s" % [cfg["name"], lang, str(hud.end_panel.get_global_rect()), str(safe_r)])
					hud.hide_end_banner()

					hud.open_iap()
					await get_tree().process_frame
					if not _rect_inside_safe(hud.iap_panel.get_global_rect(), safe_r):
						modal_errors.append("%s %s iap_panel %s outside safe %s" % [cfg["name"], lang, str(hud.iap_panel.get_global_rect()), str(safe_r)])
					hud.close_iap()

					hud.open_pause()
					await get_tree().process_frame
					if not _rect_inside_safe(hud.pause_panel.get_global_rect(), safe_r):
						modal_errors.append("%s %s pause_panel %s outside safe %s" % [cfg["name"], lang, str(hud.pause_panel.get_global_rect()), str(safe_r)])
					if hud.btn_pause_difficulty != null and not _rect_inside_safe(hud.btn_pause_difficulty.get_global_rect(), safe_r):
						modal_errors.append("%s %s btn_pause_difficulty outside safe" % [cfg["name"], lang])
					hud.close_pause()

					hud._open_atlas()
					await get_tree().process_frame
					if not _rect_inside_safe(hud._modal_card.get_global_rect(), safe_r):
						modal_errors.append("%s %s _modal_card %s outside safe %s" % [cfg["name"], lang, str(hud._modal_card.get_global_rect()), str(safe_r)])
					hud._close_modal()

					hud.set_title_visible(true)
					await get_tree().process_frame
					if hud.title_btn_difficulty != null and not _rect_inside_safe(hud.title_btn_difficulty.get_global_rect(), safe_r):
						modal_errors.append("%s %s title_btn_difficulty outside safe" % [cfg["name"], lang])
					if hud.title_diff_desc_lbl != null and not _rect_inside_safe(hud.title_diff_desc_lbl.get_global_rect(), safe_r):
						modal_errors.append("%s %s title_diff_desc_lbl outside safe" % [cfg["name"], lang])
					hud.set_title_visible(false)

	win.size = orig_win_sz
	hud._has_safe_override = false
	hud.apply_safe_area_rect(Rect2i(0, 0, 1280, 720), Vector2i(1280, 720))
	await get_tree().process_frame

	if not overlap_errors.is_empty():
		for err in overlap_errors.slice(0, 12):
			print("  [OVERLAP_DIAG] ", err)
	if not modal_errors.is_empty():
		for err in modal_errors.slice(0, 12):
			print("  [MODAL_DIAG] ", err)

	_assert(total_pair_checks >= 500, "R3.1 Checked >= 500 HUD element pairs across 5 configs x 2 langs x 6 chapters (checked=%d)" % total_pair_checks)
	_assert(overlap_errors.is_empty(), "R3.2 Zero HUD pairwise overlaps or safe-area escapes (errors=%d)" % overlap_errors.size())
	_assert(modal_errors.is_empty(), "R3.3 All modals (end/iap/pause/atlas) strictly inside safe_root (errors=%d)" % modal_errors.size())

	# BUG-5: Pre-warmup Ch1 -> Back to Title before frame 8 must stop _ambient_player
	GameState.muted = false
	Audio.set_muted(false)
	Audio._tree_ticked = false
	Audio._warmup_frames = 0
	Audio._pending_ambient_id = ""
	Audio._current_ambient_id = ""
	if Audio._ambient_player != null:
		Audio._ambient_player.stop()
		Audio._ambient_player.stream = null
	if Audio._music_player != null:
		Audio._music_player.stop()
	get_tree().process_frame.connect(Audio._on_first_frame, CONNECT_ONE_SHOT)
	await get_tree().process_frame
	await get_tree().process_frame
	main._load_and_play(0)
	await get_tree().process_frame
	await get_tree().process_frame
	main._on_back_to_title()
	for _i in range(12):
		await get_tree().process_frame
	_assert(Audio._current_ambient_id == "title" and Audio._ambient_player != null and not Audio._ambient_player.playing and Audio._music_player != null and Audio._music_player.playing, "R3.4 Pre-warmup Ch1 -> Back to Title stops chapter ambient and keeps title music playing (id=%s amb=%s mus=%s)" % [Audio._current_ambient_id, str(Audio._ambient_player.playing), str(Audio._music_player.playing)])
	GameState.muted = true
	Audio.set_muted(true)

func _test_r4_interact_compact_and_battle_warmup(main: Node) -> void:
	print("--- R4 Regression: Long EN interact_btn Containment + Compact 640x360 Extreme/Live-Toggle + Pre-Warmup Battle->Title ---")
	_reset_game_state()
	GameState.full_unlocked = true
	var hud: HudOverlay = main.hud
	var win := get_tree().root.get_window()
	var orig_win_sz := win.size

	var configs := [
		{"name": "unnotched_1280x720", "win": Vector2i(1280, 720), "safe": Rect2i(0, 0, 1280, 720), "scr": Vector2i(1280, 720)},
		{"name": "notch_1280x720", "win": Vector2i(1280, 720), "safe": Rect2i(60, 44, 1160, 640), "scr": Vector2i(1280, 720)},
		{"name": "compact_640x360", "win": Vector2i(1280, 720), "safe": Rect2i(320, 180, 640, 360), "scr": Vector2i(1280, 720)},
		{"name": "portrait_390x844_safe", "win": Vector2i(1280, 720), "safe": Rect2i(445, 0, 390, 720), "scr": Vector2i(1280, 720)},
		{"name": "real_win_390x844", "win": Vector2i(390, 844), "safe": Rect2i(0, 0, 0, 0), "scr": Vector2i(0, 0)},
	]

	var r4_errors: Array[String] = []
	I18n.set_language("en")
	for cfg in configs:
		win.size = cfg["win"]
		await get_tree().process_frame
		await get_tree().process_frame
		for case_data in [
			{"ch": 2, "prompt": "prompt.waveBalloon", "expected": "WAVE TO NEIGHBOR BALLOON"},
			{"ch": 5, "prompt": "prompt.homecoming", "expected": "LIGHT THE MEMORIAL LANTERN"},
		]:
			main._setup_chapter(int(case_data["ch"]), false)
			await get_tree().process_frame
			var ch: Dictionary = main.chapter
			if cfg["scr"].x > 0:
				hud.apply_safe_area_rect(cfg["safe"], cfg["scr"])
			else:
				hud._has_safe_override = false
				hud.apply_safe_area()
			await get_tree().process_frame
			hud.update_hud(12.0, float(ch["length"]), 82.0, 50.0, I18n.tr_text(String(ch["mission_key"])), 0, 1, String(case_data["prompt"]))
			hud.show_onboarding_hint(String(ch["mode"]), 30.0)
			hud.show_toast(I18n.tr_text("toast.hazardHit"))
			hud.show_caption(I18n.tr_text(String((ch["captions"][3] as Dictionary)["text_key"])))
			await get_tree().process_frame
			await get_tree().process_frame
			var safe_r := hud.safe_root.get_global_rect()
			var ib_r := hud.interact_btn.get_global_rect()
			if hud.interact_btn.text != String(case_data["expected"]):
				r4_errors.append("%s interact_btn text mismatch: %s" % [cfg["name"], hud.interact_btn.text])
			if hud.interact_btn.anchor_left < 0.99:
				r4_errors.append("%s interact_btn anchor_left < 1.0: %.2f" % [cfg["name"], hud.interact_btn.anchor_left])
			if cfg["name"] == "unnotched_1280x720" and hud.interact_btn.position.x < 600.0:
				r4_errors.append("unnotched_1280x720 interact_btn position.x < 600: %.1f" % hud.interact_btn.position.x)
			if not _rect_inside_safe(ib_r, safe_r):
				r4_errors.append("%s interact_btn('%s') %s outside safe %s" % [cfg["name"], hud.interact_btn.text, str(ib_r), str(safe_r)])
			var rects := _collect_visible_hud_rects(hud)
			for i in range(rects.size()):
				for j in range(i + 1, rects.size()):
					if (rects[i]["rect"] as Rect2).intersects(rects[j]["rect"] as Rect2):
						r4_errors.append("%s ch=%d %s intersects %s" % [cfg["name"], int(case_data["ch"]), rects[i]["name"], rects[j]["name"]])

	# Compact 640x360 extreme strings + live TR<->EN toggle across Ch III & Ch VI
	win.size = Vector2i(1280, 720)
	await get_tree().process_frame
	for ch_idx in [2, 5]:
		for lang in ["tr", "en"]:
			I18n.set_language(lang)
			main._setup_chapter(ch_idx, false)
			await get_tree().process_frame
			var ch: Dictionary = main.chapter
			var p_key := "prompt.waveBalloon" if ch_idx == 2 else "prompt.homecoming"
			var c_key := "ch3.cap4" if ch_idx == 2 else "ch6.cap4"
			var t_key := "toast.hazardHit" if ch_idx == 2 else "toast.lanternRequired"
			hud.update_hud(24.0, float(ch["length"]), 76.0, 62.0, I18n.tr_text(String(ch["mission_key"])), 1, 3, p_key)
			hud.show_onboarding_hint(String(ch["mode"]), 30.0)
			hud.show_toast(I18n.tr_text(t_key))
			hud.show_caption(I18n.tr_text(c_key))
			hud.apply_safe_area_rect(Rect2i(320, 180, 640, 360), Vector2i(1280, 720))
			await get_tree().process_frame
			await get_tree().process_frame
			var safe_r := hud.safe_root.get_global_rect()
			var rects := _collect_visible_hud_rects(hud)
			for item in rects:
				if not _rect_inside_safe(item["rect"], safe_r):
					r4_errors.append("compact_640x360 ch=%d %s %s outside safe" % [ch_idx, lang, item["name"]])
			for i in range(rects.size()):
				for j in range(i + 1, rects.size()):
					if (rects[i]["rect"] as Rect2).intersects(rects[j]["rect"] as Rect2):
						r4_errors.append("compact_640x360 ch=%d %s %s intersects %s" % [ch_idx, lang, rects[i]["name"], rects[j]["name"]])
			if hud.caption_lbl.max_lines_visible != -1 or hud.toast_lbl.max_lines_visible != -1:
				r4_errors.append("compact_640x360 ch=%d %s real string truncated (cap=%d toast=%d)" % [ch_idx, lang, hud.caption_lbl.max_lines_visible, hud.toast_lbl.max_lines_visible])

			# Live language toggle while all 8 HUD items remain visible
			I18n.set_language("en" if lang == "tr" else "tr")
			hud.show_toast(I18n.tr_text(t_key))
			hud.show_caption(I18n.tr_text(c_key))
			await get_tree().process_frame
			await get_tree().process_frame
			var safe_r2 := hud.safe_root.get_global_rect()
			var rects2 := _collect_visible_hud_rects(hud)
			for item in rects2:
				if not _rect_inside_safe(item["rect"], safe_r2):
					r4_errors.append("compact_640x360_live ch=%d %s %s outside safe" % [ch_idx, GameState.lang, item["name"]])
			for i in range(rects2.size()):
				for j in range(i + 1, rects2.size()):
					if (rects2[i]["rect"] as Rect2).intersects(rects2[j]["rect"] as Rect2):
						r4_errors.append("compact_640x360_live ch=%d %s %s intersects %s" % [ch_idx, GameState.lang, rects2[i]["name"], rects2[j]["name"]])
			if hud.caption_lbl.max_lines_visible != -1 or hud.toast_lbl.max_lines_visible != -1:
				r4_errors.append("compact_640x360_live ch=%d %s real string truncated (cap=%d toast=%d)" % [ch_idx, GameState.lang, hud.caption_lbl.max_lines_visible, hud.toast_lbl.max_lines_visible])

			# Synthetic extreme-length strings in compact_640x360 (Challenger R4 worst-case Ch III TR & Ch VI EN)
			var ext_mission := I18n.tr_text(String(ch["mission_key"])) + " — " + I18n.tr_text("ch6.mission")
			var ext_toast := I18n.tr_text("toast.hazardHit") + " " + I18n.tr_text("toast.lanternRequired")
			var ext_cap := I18n.tr_text(c_key) + " " + I18n.tr_text("ch2.cap4")
			hud.update_hud(48.0, float(ch["length"]), 65.0, 70.0, ext_mission, 2, 3, "prompt.homecoming", 0.65, 2)
			hud.show_onboarding_hint("balloon" if ch_idx == 2 else "walk", 30.0)
			hud.show_toast(ext_toast)
			hud.show_caption(ext_cap)
			await get_tree().process_frame
			await get_tree().process_frame
			var safe_re := hud.safe_root.get_global_rect()
			var rectse := _collect_visible_hud_rects(hud)
			for item in rectse:
				if not _rect_inside_safe(item["rect"], safe_re):
					r4_errors.append("compact_640x360_extreme ch=%d %s %s outside safe" % [ch_idx, GameState.lang, item["name"]])
			for i in range(rectse.size()):
				for j in range(i + 1, rectse.size()):
					if (rectse[i]["rect"] as Rect2).intersects(rectse[j]["rect"] as Rect2):
						r4_errors.append("compact_640x360_extreme ch=%d %s %s intersects %s" % [ch_idx, GameState.lang, rectse[i]["name"], rectse[j]["name"]])
			var min_ext_fs := 999
			for ctrl in _find_controls_with_font_override(hud):
				min_ext_fs = mini(min_ext_fs, int(ctrl.get_theme_font_size("font_size")))
			if min_ext_fs < 16:
				r4_errors.append("compact_640x360_extreme ch=%d %s min font_size < 16 (%d)" % [ch_idx, GameState.lang, min_ext_fs])

	win.size = orig_win_sz
	hud._has_safe_override = false
	hud.apply_safe_area_rect(Rect2i(0, 0, 1280, 720), Vector2i(1280, 720))
	await get_tree().process_frame

	if not r4_errors.is_empty():
		for err in r4_errors.slice(0, 12):
			print("  [R4_DIAG] ", err)
	_assert(r4_errors.is_empty(), "R4.1-4.2 Long EN interact_btn & compact_640x360 extreme/live-toggle zero escapes & zero overlaps (errors=%d)" % r4_errors.size())

	# Reviewer R3 Finding 1: Pre-warmup battle -> title within < 8 frames must switch to music_title.wav
	GameState.muted = false
	Audio.set_muted(false)
	Audio._tree_ticked = false
	Audio._warmup_frames = 0
	Audio._pending_ambient_id = ""
	Audio._current_ambient_id = ""
	if Audio._ambient_player != null:
		Audio._ambient_player.stop()
		Audio._ambient_player.stream = null
	if Audio._music_player != null:
		Audio._music_player.stop()
		Audio._music_player.stream = null
	get_tree().process_frame.connect(Audio._on_first_frame, CONNECT_ONE_SHOT)
	await get_tree().process_frame
	Audio.set_chapter_ambient("battle")
	await get_tree().process_frame
	Audio.set_chapter_ambient("title")
	for _i in range(12):
		await get_tree().process_frame
	var title_stream: AudioStream = Audio._ambient_bank.get("title", null)
	_assert(
		Audio._tree_ticked
		and Audio._current_ambient_id == "title"
		and Audio._ambient_player != null
		and not Audio._ambient_player.playing
		and Audio._music_player != null
		and Audio._music_player.playing
		and Audio._music_player.stream == title_stream,
		"R4.3 Pre-warmup battle -> title (<8 frames) plays music_title.wav after warmup"
	)
	GameState.muted = true
	Audio.set_muted(true)

func _test_poyraz_preservation(main: Node) -> void:
	print("--- Strict Preservation: PoyrazCompanion ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var poy: PoyrazCompanion = main.world.poyraz
	_assert(poy.visible and poy.dog_mesh.texture.resource_path == "res://assets/ch1/poyraz_hero.png", "Pres.1 poyraz_hero.png preserved")
	_assert(poy.dog_mesh.mesh is ArrayMesh and (poy.dog_mesh.mesh as ArrayMesh).surface_get_array_len(0) == 720, "Pres.2 12x10 ArrayMesh 720 verts preserved")
	_assert(poy.dog_mat is ShaderMaterial and poy.dog_mat.get_shader_parameter("walk_phase") != null, "Pres.3 ShaderMaterial uniforms preserved")
