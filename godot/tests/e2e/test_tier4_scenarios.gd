extends RefCounted

# Tier 4: Real-World End-to-End Playthrough Scenarios (16 full scenarios).

func get_case_defs() -> Array[Dictionary]:
	return [
		{"id": "T4_SCEN_01", "title": "Full Journey Playthrough: Title -> Prologue -> Ch I -> Ch II + Replay -> Ch III..VI -> Memorial -> Journal", "fn": Callable(self, "_t4_scen_01")},
		{"id": "T4_SCEN_02", "title": "Mobile Portrait/Notch Layout & Multi-Touch Simulation Playthrough", "fn": Callable(self, "_t4_scen_02")},
		{"id": "T4_SCEN_03", "title": "TR/EN Bilingual Live-Switching Playthrough Across All Screens", "fn": Callable(self, "_t4_scen_03")},
		{"id": "T4_SCEN_04", "title": "Free-to-Paid Journey & Store IAP/Restore Playthrough", "fn": Callable(self, "_t4_scen_04")},
		{"id": "T4_SCEN_05", "title": "Resilience, Corrupt-Save Recovery, Pause/Background Lifecycle & 0-Orphan-Node Playthrough", "fn": Callable(self, "_t4_scen_05")},
		{"id": "T4_SCEN_06", "title": "Oyunu_Baslat.bat & OpenGL Rendering Smoke Verification (poyraz_hero.png + 0 Leaks)", "fn": Callable(self, "_t4_scen_06")},
		{"id": "T4_SCEN_07", "title": "Complete 100% Lights (incl. digSpot) & Memories Collector Playthrough in Ch I", "fn": Callable(self, "_t4_scen_07")},
		{"id": "T4_SCEN_08", "title": "Battle Survival, Shelter Limit, Shield-Break, Combo & Retry Recovery Playthrough", "fn": Callable(self, "_t4_scen_08")},
		{"id": "T4_SCEN_09", "title": "High-Altitude Balloon Valley (perivadisi) Wind/Descend/Gale Playthrough", "fn": Callable(self, "_t4_scen_09")},
		{"id": "T4_SCEN_10", "title": "Dogu Ekspresi (train) & Tas Kasaba (festival) Late-Chapter Identity Playthrough", "fn": Callable(self, "_t4_scen_10")},
		{"id": "T4_SCEN_11", "title": "Ch I Perfect 3-Star Challenge Playthrough (scent+gate, ch1_secret, active parry, 0 KO)", "fn": Callable(self, "_t4_scen_11")},
		{"id": "T4_SCEN_12", "title": "Challenge Hazard KO, Checkpoint Respawn & <3-Star Recovery Playthrough", "fn": Callable(self, "_t4_scen_12")},
		{"id": "T4_SCEN_13", "title": "Mid-Run Difficulty Toggle (Challenge -> Story) & Save Persistence Across Reboot", "fn": Callable(self, "_t4_scen_13")},
		{"id": "T4_SCEN_14", "title": "Ch II & Ch III Vehicle Mastery Playthrough (Wave-Hop, Currents, Dolphin -> Thermals, Wind-Rings)", "fn": Callable(self, "_t4_scen_14")},
		{"id": "T4_SCEN_15", "title": "Ch V & Ch VI Climax Playthrough (Gaps, Steam, Dark Tunnel, Echo -> Ritual, Shadow, Phase 2 Boss)", "fn": Callable(self, "_t4_scen_15")},
		{"id": "T4_SCEN_16", "title": "Mobile Portrait (390x844 + Notch) Full R1-R4 HUD + Poyraz 12x10 Mesh + Strict Leak Check", "fn": Callable(self, "_t4_scen_16")},
		{"id": "T4_SCEN_17", "title": "Full Gamepad-Only Playthrough (Title -> Prologue -> Ch I + Battle Parry -> End)", "fn": Callable(self, "_t4_scen_17")},
		{"id": "T4_SCEN_18", "title": "Sub-stages I-1 -> I-2 (lantern planks) -> I-3 (mist chase) -> chapter complete", "fn": Callable(self, "_t4_scen_18")},
	]

func run(h: Variant, filter: String = "") -> void:
	for c in get_case_defs():
		var cid := String(c["id"])
		var title := String(c["title"])
		if filter != "" and not cid.to_lower().contains(filter.to_lower()) and not title.to_lower().contains(filter.to_lower()):
			continue
		await h.run_case(4, cid, title, c["fn"])

# ---------------------------------------------------------------------------

func _t4_scen_01(h: Variant) -> void:
	# Sequential full journey playthrough from fresh save (main chapters only; stages have their own test)
	h.reset_clean_save({"prologue_seen": false, "full_unlocked": true, "stages_enabled": false})
	await h.boot_main()
	var m = h.get_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()

	# Title -> Prologue -> Ch I
	h.assert_true(h.tap_control(hud.get("title_btn_play")), "Tap Play on Title")
	await h.step_frames(2)
	h.assert_true(bool(h.get_storybook().get("visible")), "Prologue opens from Title")
	await h.dismiss_storybook_if_open()
	h.assert_eq(String(m.get("chapter").get("id", "")), "zeytinlik", "Entered Ch I")

	# Ch I: digSpot + moment + encounters + finish -> End Banner -> Ch II
	var ch0: Dictionary = m.get("chapter")
	h.place_defne_at_world_x(h.get_moment_x(ch0, "ch1_embers"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "zeytinlik", "ch1_embers")), "Ch I ch1_embers moment discovered")
	h.place_defne_at_world_x(float(h.get_collectible(ch0, "c1_d1").get("x", 26.0)) - 0.5)
	await h.tap_action("whistle", 3)
	await h.step_physics(0.6)
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "Ch I c1_d1 digSpot collected via Poyraz whistle (F2)")
	h.assert_true(await h.defeat_all_chapter_encounters(ch0, true), "Win Ch I encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I completed")
	h.assert_true(h.tap_control(hud.get("btn_end_next")), "Tap Next Chapter after Ch I")
	await h.step_frames(3)

	# Ch II + Ch II Replay
	h.assert_eq(String(m.get("chapter").get("id", "")), "turkuaz", "Entered Ch II")
	var ch1: Dictionary = m.get("chapter")
	for _run in range(2):
		await h.light_required_moments(ch1)
		h.assert_eq((m.get("lit_moments") as Array).size(), 3, "Ch II lit all 3 buoys in run %d" % (_run + 1))
		var mv_lit: Dictionary = h.get_world().get("moment_visuals")
		h.assert_true(mv_lit.has("ch2_buoy1") and bool(mv_lit["ch2_buoy1"]["lit"]), "ch2_buoy1 visual lit in run %d" % (_run + 1))
		h.assert_true(await h.defeat_all_chapter_encounters(ch1, true), "Win Ch II encounters")
		h.place_defne_at_world_x(h.get_chapter_end_x(ch1))
		await h.step_frames(3)
		h.assert_true(bool(m.get("chapter_ended")), "Ch II completed (run %d)" % (_run + 1))
		if _run == 0:
			h.assert_true(h.tap_control(hud.get("btn_end_restart")), "Tap Restart on Ch II End Banner")
			await h.step_frames(3)
			h.assert_true((m.get("lit_moments") as Array).is_empty(), "Ch II replay resets per-run lit_moments (F1)")
			var mv_reset: Dictionary = h.get_world().get("moment_visuals")
			h.assert_true(mv_reset.has("ch2_buoy1") and not bool(mv_reset["ch2_buoy1"]["lit"]), "Ch II replay resets ch2_buoy1 visual lit=false (F1)")
	h.assert_true(h.tap_control(hud.get("btn_end_next")), "Tap Next Chapter after Ch II replay")
	await h.step_frames(3)

	# Ch III
	h.assert_eq(String(m.get("chapter").get("id", "")), "perivadisi", "Entered Ch III")
	var ch2: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch2, true), "Win Ch III encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch2))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch III completed")
	h.assert_true(h.tap_control(hud.get("btn_end_next")), "Tap Next Chapter after Ch III")
	await h.step_frames(3)

	# Ch IV
	h.assert_eq(String(m.get("chapter").get("id", "")), "fenerburnu", "Entered Ch IV")
	var ch3: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch3, true), "Win Ch IV encounters")
	await h.light_required_moments(ch3)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch3))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch IV completed")
	h.assert_true(h.tap_control(hud.get("btn_end_next")), "Tap Next Chapter after Ch IV")
	await h.step_frames(3)

	# Ch V
	h.assert_eq(String(m.get("chapter").get("id", "")), "doguekspresi", "Entered Ch V")
	var ch4: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch4, true), "Win Ch V encounters")
	await h.light_required_moments(ch4)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch4))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch V completed")
	h.assert_true(h.tap_control(hud.get("btn_end_next")), "Tap Next Chapter after Ch V")
	await h.step_frames(3)

	# Ch VI -> Final Memorial -> Journal
	h.assert_eq(String(m.get("chapter").get("id", "")), "taskasaba", "Entered Ch VI")
	var ch5: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch5, true), "Win Ch VI encounters")
	await h.light_required_moments(ch5)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch5))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch VI completed")
	var cc: Array = gs.get("completed_chapters")
	h.assert_eq(cc.size(), 6, "All 6 chapters completed")
	h.assert_true(h.tap_control(hud.get("btn_journal")), "Tap Journal at end of journey")
	await h.step_frames(2)
	h.assert_true(bool(hud.get("modal_backdrop").get("visible")), "Journal opens at end of journey")

func _t4_scen_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	var win = h.tree.root.get_window()
	var orig = win.size
	win.size = Vector2i(390, 844)
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in portrait 390x844")
	var hud = h.get_hud()
	h.assert_has_method(hud, "apply_safe_area_rect", "HudOverlay exposes apply_safe_area_rect (F17)")
	hud.call("apply_safe_area_rect", Rect2i(0, 48, 390, 760), Vector2i(390, 844))
	await h.step_frames(2)

	var safe_root: Control = hud.get("safe_root")
	h.assert_not_null(safe_root, "safe_root exists")
	h.assert_gt(safe_root.offset_top, 0.0, "Portrait notch applies safe_root.offset_top > 0 (F17)")
	h.assert_lt(safe_root.offset_bottom, 0.0, "Portrait home-bar applies safe_root.offset_bottom < 0 (F17)")
	var safe_rect_g: Rect2 = safe_root.get_global_rect()
	for ctrl_name in ["hud_panel", "top_right_box"]:
		var ctrl: Control = hud.get(ctrl_name)
		h.assert_not_null(ctrl, "%s exists" % ctrl_name)
		var cr: Rect2 = ctrl.get_global_rect()
		h.assert_ge(cr.position.x, safe_rect_g.position.x - 1.0, "%s left inside safe_root" % ctrl_name)
		h.assert_ge(cr.position.y, safe_rect_g.position.y - 1.0, "%s top inside safe_root" % ctrl_name)
		h.assert_le(cr.end.x, safe_rect_g.end.x + 1.0, "%s right inside safe_root" % ctrl_name)
		h.assert_le(cr.end.y, safe_rect_g.end.y + 1.0, "%s bottom inside safe_root" % ctrl_name)

	var tsbs = h.find_nodes_of_type(hud.get("mobile_pad"), "TouchScreenButton")
	h.assert_ge(float(tsbs.size()), 4.0, "TouchScreenButtons present in portrait")
	for node in tsbs:
		var tsb := node as TouchScreenButton
		if tsb.visible:
			h.assert_true(safe_rect_g.has_point(h.get_touch_button_hit_pos(tsb)), "TouchScreenButton %s stays inside safe_root" % tsb.name)

	var min_font := 999
	for ctrl in h.find_controls_with_font_override(hud):
		var fs: int = int(ctrl.get_theme_font_size("font_size"))
		if fs > 0 and fs < min_font:
			min_font = fs
	h.assert_ge(float(min_font), 16.0, "Portrait HUD fonts >= 16px")
	var cam: Camera2D = h.get_world().get("camera")
	h.assert_ge(cam.zoom.x, 1.10, "Portrait camera zoom ~1.15x active")

	# Genuine concurrent multi-touch simulation (finger 0 move_right + finger 1 jump)
	var b_right: TouchScreenButton = h.find_touch_button(hud, "btn_right", "move_right")
	var b_jump: TouchScreenButton = h.find_touch_button(hud, "btn_jump", "jump")
	h.assert_not_null(b_right, "TouchScreenButton btn_right exists (F16)")
	h.assert_not_null(b_jump, "TouchScreenButton btn_jump exists (F16)")
	var p_right: Vector2 = h.get_touch_button_hit_pos(b_right)
	var p_jump: Vector2 = h.get_touch_button_hit_pos(b_jump)
	var defne = h.get_defne()
	await h.step_physics(0.15)
	var x0 := float(defne.get("position").x)
	var jumped_flag := [false]
	defne.connect("jumped", func(): jumped_flag[0] = true, CONNECT_ONE_SHOT)
	h.send_touch_event(0, true, p_right)
	h.send_touch_event(1, true, p_jump)
	await h.step_physics(0.20)
	h.assert_true(Input.is_action_pressed("move_right") and Input.is_action_pressed("jump"), "Concurrent multi-touch move_right + jump active (F16)")
	h.assert_gt(float(defne.get("position").x), x0 + 10.0, "Multi-touch finger 0 moves Defne right")
	h.assert_true(jumped_flag[0], "Multi-touch finger 1 triggers Defne jump")
	h.send_touch_event(0, false, p_right)
	h.send_touch_event(1, false, p_jump)
	await h.step_frames(2)
	h.assert_false(Input.is_action_pressed("move_right"), "Releasing finger 0 clears move_right")
	h.assert_false(Input.is_action_pressed("jump"), "Releasing finger 1 clears jump")

	win.size = orig
	await h.step_frames(1)

func _t4_scen_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr", "discovered_moments": {"zeytinlik": ["ch1_embers"]}})
	await h.boot_main()
	var hud = h.get_hud()
	var battle = h.get_battle()
	var sb = h.get_storybook()
	# 1. Title TR -> EN
	h.assert_eq(String(hud.get("title_btn_play").get("text")), "Yolculuğa Başla", "Title starts in TR")
	h.assert_true(h.tap_control(hud.get("btn_lang")), "Toggle lang TR -> EN on Title")
	await h.step_frames(2)
	h.assert_eq(String(hud.get("title_btn_play").get("text")), "Begin the Walk", "Title switches live to EN")
	# 2. Journal EN -> TR (title + discovered memory body)
	h.assert_true(h.tap_control(hud.get("btn_journal")), "Open Journal in EN")
	await h.step_frames(2)
	var en_journal_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		en_journal_txt += (sub as Label).text + "\n"
	h.assert_contains(en_journal_txt, "Dawn-Ember in Grandpa's hearth", "Journal shows EN ch1.moment.embers body")
	h.assert_true(h.tap_control(hud.get("btn_lang")), "Toggle lang EN -> TR in open Journal")
	await h.step_frames(2)
	h.assert_eq(String(hud.get("modal_title").get("text")), "Dede'nin Hatıra Defteri", "Journal title switches live to TR")
	var tr_journal_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		tr_journal_txt += (sub as Label).text + "\n"
	h.assert_contains(tr_journal_txt, "Dede'nin ocağındaki Şafak Közü kıvılcımlandı", "Journal ch1.moment.embers body refreshes live to TR")
	h.assert_true(h.tap_control(hud.get("modal_close")), "Close Journal")
	# 3. Gameplay HUD + Battle + Storybook TR -> EN -> TR
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I for live TR/EN Battle & Storybook test")
	var ch0: Dictionary = h.get_main().get("chapter")
	h.place_defne_at_world_x(h.get_encounter_x(ch0, "enc_ch1_mist"))
	await h.step_physics(0.15)
	h.assert_true(bool(battle.get("visible")), "Battle opens in TR")
	var grid = battle.get("actions_grid")
	h.assert_eq(String(battle.get("spirit_name_lbl").get("text")), "Zeytinlik Sisi", "Battle spirit starts in TR")
	h.assert_contains(String(grid.get_child(0).get("text")), "Pirinç Fener Işını", "Battle action 0 starts in TR")
	h.assert_true(h.tap_control(hud.get("btn_lang")), "Toggle lang TR -> EN mid-Battle")
	await h.step_frames(2)
	h.assert_eq(String(battle.get("spirit_name_lbl").get("text")), "Olive Ridge Mist", "Battle spirit refreshes live to EN")
	h.assert_contains(String(grid.get_child(0).get("text")), "Brass Lantern Beam", "Battle action 0 refreshes live to EN")
	h.assert_contains(String(grid.get_child(1).get("text")), "Hearth-Scarf Lunge", "Battle action 1 refreshes live to EN")
	h.assert_contains(String(grid.get_child(2).get("text")), "Lantern Ward", "Battle action 2 refreshes live to EN")
	h.assert_contains(String(grid.get_child(3).get("text")), "Dawn-Ember Accord", "Battle action 3 refreshes live to EN")
	h.assert_true(await h.fight_battle_to_win(), "Win battle")
	h.assert_true(bool(sb.get("visible")), "Victory storybook opens")
	h.assert_true(h.tap_control(hud.get("btn_lang")), "Toggle lang EN -> TR mid-Storybook")
	await h.step_frames(2)
	h.assert_eq(String(sb.get("title_lbl").get("text")), "Zeytinlik Sisi Isındı", "Storybook title refreshes live to TR")
	h.assert_contains(String(sb.get("text_lbl").get("text")), "Mühürlü pirinç fenerden", "Storybook body refreshes live to TR")

func _t4_scen_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": false})
	await h.boot_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	var store = h.get_store()
	h.assert_not_null(store, "StoreService exists")
	# Attempt locked Ch IV via Atlas -> must open IAP modal, NOT silent unlock
	h.assert_true(h.tap_control(hud.get("btn_atlas")), "Open Atlas")
	await h.step_frames(2)
	var tapped_unlock := false
	for b in h.find_nodes_of_type(hud.get("modal_list"), "Button"):
		var btn := b as Button
		if not btn.disabled and btn.text.contains(h.tr_text("menu.unlockAction")):
			tapped_unlock = h.tap_control(btn)
			break
	h.assert_true(tapped_unlock, "Atlas displays active Unlock button for Ch IV")
	await h.step_frames(2)
	h.assert_false(bool(gs.get("full_unlocked")), "Locked chapter does not silently unlock without store flow")
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP modal presented")
	h.assert_true(bool(iap_panel.get("visible")), "IAP modal visible")

	# Verify honest non-native-billing status on Buy & Restore UI button clicks
	h.assert_false(bool(store.call("has_native_billing")), "Desktop/headless runtime has no native billing")
	var buy_btn = h.get_iap_buy_button(hud)
	var restore_btn = h.get_iap_restore_button(hud)
	h.assert_not_null(buy_btn, "IAP Buy button exists")
	h.assert_not_null(restore_btn, "IAP Restore button exists")
	h.assert_true(h.tap_control(buy_btn), "Tap IAP Buy button")
	await h.step_frames(2)
	var status_lbl: Label = hud.get("iap_status_lbl")
	h.assert_not_null(status_lbl, "IAP status label exists")
	h.assert_true(status_lbl.visible, "IAP status label shown after non-native buy")
	h.assert_eq(status_lbl.text, h.tr_text("iap.unavailable"), "Non-native buy reports honest iap.unavailable")
	h.assert_false(bool(gs.get("full_unlocked")), "Non-native buy keeps full_unlocked == false")

	h.assert_true(h.tap_control(restore_btn), "Tap IAP Restore button")
	await h.step_frames(2)
	h.assert_true(status_lbl.visible, "IAP status label shown after non-native restore")
	h.assert_eq(status_lbl.text, h.tr_text("iap.restoreEmpty"), "Non-native restore reports honest iap.restoreEmpty")
	h.assert_false(bool(gs.get("full_unlocked")), "Non-native restore keeps full_unlocked == false")
	h.assert_true(bool(iap_panel.get("visible")), "IAP modal stays open while unpurchased")

	# Unlock via dev/editor test hook & enter Ch IV via UI
	h.assert_has_method(store, "grant_test_entitlement", "StoreService exposes dev test hook grant_test_entitlement")
	store.call("grant_test_entitlement")
	await h.step_frames(2)
	h.assert_true(bool(store.call("is_full_unlocked")), "StoreService unlocks Ch IV via verified test hook (F18)")
	h.assert_false(bool(iap_panel.get("visible")), "IAP modal closes upon unlock")
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter unlocked Ch IV via UI")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "fenerburnu", "Ch IV playable after verified unlock")

func _t4_scen_05(h: Variant) -> void:
	# Syntax-corrupt & schema-corrupt save recovery -> boot -> pause/background/back lifecycle -> rapid transitions -> 0 orphan nodes
	var gs = h.get_game_state()
	# 1a. Syntax-corrupt JSON recovery from dirty in-memory state
	gs.set("current_chapter", 4)
	gs.set("full_unlocked", true)
	gs.set("prologue_seen", true)
	(gs.get("completed_chapters") as Array).assign([0, 1, 2])
	h.write_raw_save("{bad_json")
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "Syntax-corrupt JSON resets current_chapter to 0")
	h.assert_true((gs.get("completed_chapters") as Array).is_empty(), "Syntax-corrupt JSON resets completed_chapters to empty")
	h.assert_false(bool(gs.get("full_unlocked")), "Syntax-corrupt JSON resets full_unlocked to false")
	h.assert_false(bool(gs.get("prologue_seen")), "Syntax-corrupt JSON resets prologue_seen to false")

	# 1b. Schema-corrupt JSON recovery from dirty in-memory state
	gs.set("current_chapter", 4)
	gs.set("full_unlocked", true)
	gs.set("prologue_seen", true)
	(gs.get("completed_chapters") as Array).assign([0, 1, 2])
	h.write_raw_save(JSON.stringify({"current_chapter": "bad", "completed_chapters": "invalid", "full_unlocked": "yes", "prologue_seen": 1}))
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "Schema-corrupt JSON resets current_chapter to 0")
	h.assert_true((gs.get("completed_chapters") as Array).is_empty(), "Schema-corrupt JSON resets completed_chapters to empty")
	h.assert_false(bool(gs.get("full_unlocked")), "Schema-corrupt JSON resets full_unlocked to false")

	await h.boot_main()
	h.assert_true(bool(h.get_hud().get("title_panel").get("visible")), "Title screen visible after corrupt-save boot recovery")

	# 2. Seed fully unlocked progression so all 6 chapters transition legitimately
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2, 3, 4, 5], "current_chapter": 5})
	await h.boot_main()
	var m = h.get_main()
	var hud = h.get_hud()
	var aud = h.get_audio()
	h.assert_true(await h.wait_until(func(): return bool(aud.get("_tree_ticked")), 1.0), "Audio warmup finishes")
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I zeytinlik for lifecycle test")

	# 3. Background pause releases inputs & pauses Defne + Audio; resume restores both
	h.press_action("move_right")
	await h.step_frames(2)
	h.assert_true(Input.is_action_pressed("move_right"), "move_right active before APPLICATION_PAUSED")
	m.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await h.step_frames(2)
	h.assert_true(bool(h.get_defne().get("paused")), "Defne paused on APPLICATION_PAUSED")
	h.assert_true(bool(aud.get("_paused")), "Audio._paused == true on APPLICATION_PAUSED")
	h.assert_false(Input.is_action_pressed("move_right"), "Held move_right released on APPLICATION_PAUSED")
	m.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await h.step_frames(2)
	h.assert_false(bool(h.get_defne().get("paused")), "Defne unpaused on APPLICATION_RESUMED")
	h.assert_false(bool(aud.get("_paused")), "Audio._paused == false on APPLICATION_RESUMED")

	# 4. Android Back (NOTIFICATION_WM_GO_BACK_REQUEST) toggles Pause menu cleanly
	var pause_panel = h.get_pause_panel(hud)
	h.assert_not_null(pause_panel, "Pause panel exists (F17)")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await h.step_frames(2)
	h.assert_true(bool(pause_panel.get("visible")), "GO_BACK_REQUEST opens pause_panel during gameplay")
	h.assert_true(bool(h.get_defne().get("paused")), "Pause panel pauses Defne")
	h.assert_true(bool(aud.get("_paused")), "Pause panel pauses Audio")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await h.step_frames(2)
	h.assert_false(bool(pause_panel.get("visible")), "Second GO_BACK_REQUEST closes pause_panel")
	h.assert_false(bool(h.get_defne().get("paused")), "Closing pause_panel unpauses Defne")
	h.assert_false(bool(aud.get("_paused")), "Closing pause_panel unpauses Audio")

	# 5. Rapid transitions across all 6 chapters + return to Ch I -> 0 orphan nodes
	var expected_ids := ["zeytinlik", "turkuaz", "perivadisi", "fenerburnu", "doguekspresi", "taskasaba"]
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP panel exists")
	for idx in [0, 1, 2, 3, 4, 5, 0]:
		h.assert_true(await h.enter_chapter_via_ui(idx), "Rapid transition to chapter %d (%s) succeeds" % [idx, expected_ids[idx]])
		var ch: Dictionary = m.get("chapter")
		h.assert_eq(int(ch.get("index", -1)), idx, "Active chapter index == %d" % idx)
		h.assert_eq(String(ch.get("id", "")), expected_ids[idx], "Active chapter id == %s" % expected_ids[idx])
		h.assert_false(bool(iap_panel.get("visible")), "IAP panel stays closed on unlocked chapter %d" % idx)
	await h.step_frames(2)
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after full lifecycle stress")

func _t4_scen_06(h: Variant) -> void:
	# Verify Oyunu_Baslat.bat points to godot/ & Godot exe, and verify OpenGL/Mesh/Shader/Audio invariants
	var bat_path := ProjectSettings.globalize_path("res://../Oyunu_Baslat.bat")
	h.assert_true(FileAccess.file_exists(bat_path), "Oyunu_Baslat.bat exists at launcher root")
	var f := FileAccess.open(bat_path, FileAccess.READ)
	h.assert_not_null(f, "Oyunu_Baslat.bat readable")
	var bat_txt := f.get_as_text() if f != null else ""
	if f != null:
		f.close()
	h.assert_contains(bat_txt, "cd /d \"%~dp0godot\"", "Oyunu_Baslat.bat changes directory into godot/")
	h.assert_contains(bat_txt, "Godot_v4.7.2-stable_mono_win64.exe", "Oyunu_Baslat.bat launches Godot 4.7.2")
	h.assert_contains(bat_txt, "--path .", "Oyunu_Baslat.bat passes --path . inside godot/")

	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI for smoke verification")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "zeytinlik", "Ch I zeytinlik loaded")

	var dm: MeshInstance2D = h.get_poyraz().get("dog_mesh")
	h.assert_not_null(dm, "Poyraz dog_mesh exists")
	h.assert_not_null(dm.texture, "Poyraz mesh texture loaded")
	if dm.texture != null:
		h.assert_eq(String(dm.texture.resource_path), "res://assets/ch1/poyraz_hero.png", "Poyraz uses protected poyraz_hero.png")
		h.assert_eq(dm.texture.get_width(), 640, "poyraz_hero.png width == 640")
		h.assert_eq(dm.texture.get_height(), 501, "poyraz_hero.png height == 501")
	h.assert_true(dm.mesh is ArrayMesh, "Protected Poyraz ArrayMesh intact")
	var verts: PackedVector2Array = (dm.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	h.assert_eq(verts.size(), 720, "Protected Poyraz 720 verts / 240 tris intact")
	var dmat: ShaderMaterial = h.get_poyraz().get("dog_mat")
	h.assert_not_null(dmat, "Poyraz dog_mat ShaderMaterial exists")
	h.assert_not_null(dmat.shader, "Poyraz ShaderMaterial has shader")
	if dmat != null and dmat.shader != null:
		var sh_code := dmat.shader.code
		h.assert_contains(sh_code, "tail_m", "Poyraz vertex shader has tail_m UV mask")
		h.assert_contains(sh_code, "leg_m", "Poyraz vertex shader has leg_m UV mask")
		h.assert_contains(sh_code, "head_m", "Poyraz vertex shader has head_m UV mask")
	h.assert_not_null(dmat.get_shader_parameter("walk_phase"), "Poyraz vertex shader walk_phase active")

	var aud = h.get_audio()
	h.assert_not_null(aud, "Audio autoload exists")
	var ticked: bool = await h.wait_until(func(): return bool(aud.get("_tree_ticked")), 1.0)
	h.assert_true(ticked, "Audio warmup completed before playback check")
	var sfx_bank: Dictionary = aud.get("_sfx_bank")
	var amb_bank: Dictionary = aud.get("_ambient_bank")
	h.assert_ge(float(sfx_bank.size()), 16.0, "Audio _sfx_bank loaded (>= 16 WAVs) (F19)")
	h.assert_ge(float(amb_bank.size()), 8.0, "Audio _ambient_bank loaded (>= 8 WAVs) (F19)")
	aud.call("play_whistle")
	aud.call("play_chime")
	aud.call("set_chapter_ambient", "zeytinlik")
	await h.step_frames(2)
	h.assert_true(bool(aud.get("_ever_played")), "Audio played SFX and ambient via AudioStreamPlayer buses")
	h.assert_eq(String(aud.get("_current_ambient_id")), "zeytinlik", "Audio ambient active for zeytinlik")
	h.assert_null(aud.get("_playback"), "AudioStreamGeneratorPlayback leak eliminated (F19)")
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after smoke check")

func _t4_scen_07(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var gs = h.get_game_state()
	# Ch I full lights (incl. digSpots) + all moments
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI for collector playthrough")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "zeytinlik", "Ch I zeytinlik loaded")
	var ch0: Dictionary = h.get_chapters()[0]
	var total_col := (ch0.get("collectibles", []) as Array).size()
	var total_mom := (ch0.get("moments", []) as Array).size()
	for col in ch0.get("collectibles", []):
		if String(col.get("kind", "")) == "digSpot":
			await h.wait_whistle_ready()
			h.place_defne_at_world_x(float(col["x"]) - 0.5)
			await h.tap_action("whistle", 3)
			await h.step_physics(0.7)
		else:
			h.place_defne_at_world_x(float(col["x"]))
			var col_y = float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", float(col["x"]))) - float(col["y"]) * 64.0
			h.get_defne().set("position", Vector2(float(col["x"]) * 64.0, col_y + 30.0))
			await h.step_physics(0.25)
	for mom in ch0.get("moments", []):
		h.place_defne_at_world_x(float(mom["at"]))
		await h.tap_action("interact", 2)
		await h.dismiss_storybook_if_open()
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "Ch I digSpot c1_d1 collected (F2)")
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d2")), "Ch I digSpot c1_d2 collected (F2)")
	var ch0_lights: Array = (gs.get("collected_lights") as Dictionary).get("zeytinlik", [])
	h.assert_eq(ch0_lights.size(), total_col, "Ch I achieves %d/%d lights (including digSpots)" % [total_col, total_col])
	var ch0_moments: Array = (gs.get("discovered_moments") as Dictionary).get("zeytinlik", [])
	h.assert_eq(ch0_moments.size(), total_mom, "Ch I achieves %d/%d moments" % [total_mom, total_mom])
	h.assert_true(h.tap_control(h.get_hud().get("btn_journal")), "Tap Journal button after Ch I collection")
	await h.step_frames(2)
	var jtxt := ""
	for sub in h.find_nodes_of_type(h.get_hud().get("modal_list"), "Label"):
		jtxt += (sub as Label).text + "\n"
	h.assert_contains(jtxt, "%d/%d" % [total_col, total_col], "Journal shows full lights for Ch I")
	h.assert_contains(jtxt, h.tr_text("ch1.moment.embers"), "Journal shows Ch I embers memory")
	h.assert_contains(jtxt, h.tr_text("ch1.moment.bell"), "Journal shows Ch I bell memory")
	h.assert_contains(jtxt, h.tr_text("ch1.moment.milestone"), "Journal shows Ch I milestone memory")
	h.assert_contains(jtxt, h.tr_text("moment.ch1_secret.title"), "Journal shows Ch I hidden memory")

func _t4_scen_08(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter unlocked Ch IV fenerburnu via UI")
	var m = h.get_main()
	var hud = h.get_hud()
	var battle = h.get_battle()
	var ch3: Dictionary = h.get_chapters()[3]
	var boss: Dictionary = h.get_boss_encounter(ch3)
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP panel exists")
	h.assert_false(bool(iap_panel.get("visible")), "IAP modal stays closed in unlocked Ch IV")
	h.assert_eq(String(m.get("chapter").get("id", "")), "fenerburnu", "Loaded chapter is Ch IV fenerburnu")

	# Trigger Ch IV battle authentically via world encounter enc_ch4_tempest
	h.place_defne_at_world_x(h.get_encounter_x(ch3, "enc_ch4_tempest"))
	await h.step_physics(0.15)
	h.assert_true(bool(battle.get("visible")), "World encounter enc_ch4_tempest opens battle")
	h.assert_true(bool(h.get_defne().get("paused")), "World encounter pauses Defne")

	# 1. Full-arena tap during TIMING + enemy_shield = 30 absorption check -> beam
	battle.set("enemy_shield", 30)
	var hp_before := int(battle.get("enemy_hp"))
	h.assert_true(h.tap_control(battle.get("actions_grid").get_child(0)), "Select beam action")
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 1, "Beam enters TIMING state")
	var arena_stage := battle.get("arena_stage") as Control
	h.assert_not_null(arena_stage, "Battle arena_stage exists")
	battle.set("timing_pos", 0.5)
	await h.tap_screen_pos(arena_stage.get_global_rect().get_center())
	await h.step_frames(1)
	h.assert_ne(int(battle.get("state")), 1, "Full-arena tap confirms TIMING (F15)")
	var ok_beam: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(ok_beam, "Shield-break beam turn resolves cleanly")
	h.assert_lt(int(battle.get("enemy_shield")), 30, "Beam reduces enemy_shield below 30 (F15)")
	h.assert_le(hp_before - int(battle.get("enemy_hp")), 10, "enemy_shield=30 absorbs beam damage before enemy HP loss (<= 10) (F15)")

	# 2. Genuine shelter stall limit check (repeated shelter spam cannot climb to >= 88 HP from 60 HP)
	battle.call("start_encounter", boss, 60.0, 35.0, String(ch3["bg"]))
	await h.step_frames(2)
	for _t in range(4):
		var ok_s: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
		h.assert_true(ok_s, "Battle ready for shelter turn %d" % (_t + 1))
		h.assert_eq(int(battle.get("state")), 0, "Battle in CHOOSE state on shelter turn %d" % (_t + 1))
		h.assert_true(h.tap_control(battle.get("actions_grid").get_child(2)), "Tap shelter on turn %d" % (_t + 1))
		var ok_res: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
		h.assert_true(ok_res, "Shelter turn %d resolved" % (_t + 1))
	h.assert_ge(int(battle.get("shelter_streak")), 4, "shelter_streak reached >= 4 (F15)")
	h.assert_ge(int(battle.get("turn")), 5, "Battle reached turn >= 5 after 4 shelter turns (F15)")
	h.assert_lt(int(battle.get("player_hp")), 88, "Repeated shelter spam must enforce anti-infinite-stall limit (F15)")

	# 3. Genuine enemy defeat -> fair btn_retry (player_hp == 72) -> duoCombo -> victory
	battle.set("player_hp", 5)
	h.assert_true(h.tap_control(battle.get("actions_grid").get_child(0)), "Select beam before genuine defeat")
	await h.step_frames(1)
	h.assert_true(h.tap_control(battle.get("timing_btn")), "Confirm timing before genuine defeat")
	var defeated: bool = await h.wait_until(func(): return int(battle.get("state")) == 3 and bool(battle.get("btn_retry").get("visible")), 3.5)
	h.assert_true(defeated, "Genuine enemy attack triggers defeat screen")
	h.assert_eq(int(battle.get("player_hp")), 0, "Enemy attack dropped player_hp to 0")
	h.assert_false(bool(battle.get("btn_continue").get("visible")), "Continue button hidden on defeat")

	h.assert_true(h.tap_control(battle.get("btn_retry")), "Tap btn_retry after genuine defeat")
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 0, "Retry resets battle to CHOOSE")
	h.assert_eq(int(battle.get("player_hp")), 72, "Fair btn_retry restores player_hp to 72 (F15)")
	h.assert_false(bool(battle.get("result_box").get("visible")), "Result box hidden after retry")

	# Build 3 bond charges via 2 beams and execute duoCombo explicitly
	for _b in range(2):
		h.assert_true(h.tap_control(battle.get("actions_grid").get_child(0)), "Tap beam to build bond")
		await h.step_frames(1)
		battle.set("timing_pos", 0.5)
		h.assert_true(h.tap_control(battle.get("timing_btn")), "Confirm timing to build bond")
		h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Beam turn resolves before combo")
	h.assert_eq(int(battle.get("bond_charges")), 3, "2 beams build bond_charges to 3")
	h.assert_false(bool(battle.get("btn_combo").get("disabled")), "duoCombo enabled at 3 bond charges")
	var ehp_pre_combo := int(battle.get("enemy_hp"))
	h.assert_true(h.tap_control(battle.get("btn_combo")), "Execute duoCombo")
	await h.step_frames(1)
	await h.wait_until(func(): return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.14, 2.0)
	if int(battle.get("state")) == 1:
		h.assert_true(h.tap_control(battle.get("timing_btn")), "Confirm timing for duoCombo")
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5), "duoCombo resolves cleanly")
	h.assert_eq(int(battle.get("bond_charges")), 0, "duoCombo spends 3 bond charges")
	h.assert_le(int(battle.get("enemy_hp")), maxi(0, ehp_pre_combo - 38), "duoCombo deals heavy radiant damage")

	h.assert_true(await h.fight_battle_to_win(24, true), "Victory achieved after retry and duoCombo")
	await h.dismiss_storybook_if_open()
	h.assert_false(bool(h.get_defne().get("paused")), "World unpaused after Ch IV victory")

func _t4_scen_09(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III perivadisi via UI")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "perivadisi", "Loaded chapter is Ch III perivadisi")
	var hud = h.get_hud()
	var ch2: Dictionary = h.get_main().get("chapter")
	h.assert_true(bool(hud.get("btn_down").get("visible")), "Balloon move_down button visible (F16)")
	h.assert_false(bool(hud.get("btn_whistle").get("visible")), "Whistle button hidden in balloon mode (F16)")
	h.assert_true(bool(hud.get("wind_gauge").get("visible")), "Wind gauge visible in balloon mode (F16)")

	var defne = h.get_defne()
	h.press_action("move_up")
	await h.step_physics(0.7)
	h.release_action("move_up")
	var alt_high := float(defne.get("altitude"))
	h.assert_gt(alt_high, 0.55, "Balloon climbed into upper band")
	h.press_action("move_down")
	await h.step_physics(0.6)
	h.release_action("move_down")
	var alt_low := float(defne.get("altitude"))
	h.assert_lt(alt_low, alt_high - 0.10, "move_down genuinely lowers balloon altitude (F3/F16)")

	defne.set("altitude", 0.90) # high-altitude gale intercept check
	for enc_nb in ch2.get("encounters", []):
		if not bool((enc_nb as Dictionary).get("is_boss", false)):
			h.place_defne_at_world_x(float((enc_nb as Dictionary).get("at", (enc_nb as Dictionary).get("x", 0.0))))
			await h.step_physics(0.15)
			h.assert_true(await h.fight_battle_to_win(24, true), "Win Ch III non-boss encounter " + String((enc_nb as Dictionary).get("id", "")))
	h.place_defne_at_world_x(h.get_encounter_x(ch2, "enc_ch3_gale") - 4.0)
	await h.step_frames(2)
	h.assert_contains(String(hud.get("wind_lbl").get("text")), h.tr_text("hint.windHigh"), "Wind gauge indicates high stream band")
	await h.step_physics(1.3)
	h.assert_true(bool(h.get_battle().get("visible")), "High-altitude balloon cannot skip enc_ch3_gale")
	h.assert_true(await h.fight_battle_to_win(24, true), "Win Valley Gale")
	await h.dismiss_storybook_if_open()
	h.place_defne_at_world_x(h.get_chapter_end_x(ch2))
	await h.step_frames(3)
	h.assert_true(bool(h.get_main().get("chapter_ended")), "Balloon Valley completed")

func _t4_scen_10(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	var m = h.get_main()
	var w = h.get_world()
	var gs = h.get_game_state()
	# Ch V train identity
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V doguekspresi via UI")
	var ch5: Dictionary = m.get("chapter")
	h.assert_eq(String(ch5.get("id", "")), "doguekspresi", "Loaded chapter is Ch V doguekspresi")
	h.assert_eq(String(ch5.get("ground_shader_mode", "")), "rail_ballast", "Ch V ground_shader_mode == rail_ballast (F13)")
	h.assert_eq(String(h.get_defne().get("mode")), "train", "Ch V Defne mode == train (F11)")
	h.assert_has_method(w, "update_train_visuals", "Ch V train visuals active")
	h.assert_file_exists("res://assets/ch5/train_carriage.png", "Ch V carriage asset exists")
	h.assert_true(await h.defeat_all_chapter_encounters(ch5, true), "Win Ch V skirmish + boss")
	# Verify ch5_whistle gate blocks completion before locomotive whistle
	h.place_defne_at_world_x(h.get_chapter_end_x(ch5))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch V end gate blocks completion before ch5_whistle (F4)")
	h.place_defne_at_world_x(h.get_moment_x(ch5, "ch5_whistle"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "doguekspresi", "ch5_whistle")), "ch5_whistle discovered")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch5))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch V completed")
	# Ch VI festival identity
	h.assert_true(h.tap_control(h.get_hud().get("btn_end_next")), "Tap Next Chapter after Ch V")
	await h.step_frames(3)
	var ch6: Dictionary = m.get("chapter")
	h.assert_eq(String(ch6.get("id", "")), "taskasaba", "Transitioned to Ch VI taskasaba")
	h.assert_eq(String(h.get_defne().get("mode")), "festival", "Ch VI Defne mode == festival (F12)")
	h.assert_eq(String(ch6.get("ground_shader_mode", "")), "cobble", "Ch VI ground_shader_mode == cobble (F13)")
	h.assert_file_exists("res://assets/ch6/bg_festival_panorama.png", "Ch VI Stone Town panorama exists")
	h.assert_eq(int(w.get("festival_level")), 0, "Ch VI festival_level starts at 0")
	for lid in ["ch6_lantern1", "ch6_lantern2"]:
		h.place_defne_at_world_x(h.get_moment_x(ch6, lid))
		await h.tap_action("interact", 2)
		await h.step_frames(1)
	h.assert_eq(int(w.get("festival_level")), 2, "warm_festival() increases festival_level on ch6_lantern1 & ch6_lantern2 (F12)")
	h.assert_true(await h.defeat_all_chapter_encounters(ch6, true), "Win Ch VI skirmish + boss")
	# Verify ch6_home gate blocks completion before Grandpa's memorial
	h.place_defne_at_world_x(h.get_chapter_end_x(ch6))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch VI end gate blocks completion before ch6_home (F4)")
	h.place_defne_at_world_x(h.get_moment_x(ch6, "ch6_home"))
	await h.tap_action("interact", 2)
	await h.dismiss_storybook_if_open()
	h.assert_true(bool(gs.call("has_moment", "taskasaba", "ch6_home")), "ch6_home discovered")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch6))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch VI Stone Town completed")

# ---------------------------------------------------------------------------
# New R1-R4 Real-World Scenarios (T4_SCEN_11..16)
# ---------------------------------------------------------------------------

func _t4_scen_11(h: Variant) -> void:
	# Ch I Perfect 3-Star Challenge Playthrough
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Challenge")
	var m = h.get_main()
	var w = h.get_world()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	var ch0: Dictionary = m.get("chapter")

	# Solve switch/gate puzzle
	var sw: Dictionary = (ch0.get("switches", []) as Array)[0]
	h.place_defne_at_world_x(float(sw.get("x", 100.0)))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	h.assert_false(bool(w.call("is_gate_blocking", float(sw.get("gate_x", 114.0)))), "Stone gate opened")

	# Collect all lights (incl. digSpots) & all moments (incl. ch1_secret)
	for col in ch0.get("collectibles", []):
		if String(col.get("kind", "")) == "digSpot":
			await h.wait_whistle_ready()
			h.place_defne_at_world_x(float(col["x"]) - 0.5)
			await h.tap_action("whistle", 3)
			await h.step_physics(0.7)
		else:
			h.place_defne_at_world_x(float(col["x"]))
			var col_y := float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", float(col["x"]))) - float(col["y"]) * 64.0
			h.get_defne().set("position", Vector2(float(col["x"]) * 64.0, col_y + 30.0))
			await h.step_physics(0.2)
	for mom in ch0.get("moments", []):
		var mx := float(mom.get("at", 0.0))
		if String(mom.get("id", "")) == "ch1_secret":
			var top_l: Dictionary = (ch0.get("ledges", []) as Array)[4]
			var gy := float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", mx))
			h.get_defne().set("position", Vector2(mx * 64.0, gy - float(top_l.get("h", 2.95)) * 64.0 - 12.0))
		else:
			h.place_defne_at_world_x(mx)
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.dismiss_storybook_if_open()

	h.assert_true(await h.defeat_all_chapter_encounters(ch0, true), "Win skirmish + boss with active parries")
	h.assert_eq(int(m.get("knockout_count")), 0, "Zero knockouts achieved")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I completed")
	h.assert_eq(int(gs.call("get_chapter_stars", "zeytinlik")), 3, "Perfect Ch I earns 3 Golden Lantern Stars")
	h.assert_contains(String(hud.get("end_stars_lbl").get("text")), "★★★", "End Banner shows 3 golden stars")
	h.tap_control(hud.get("btn_end_home"))
	await h.step_frames(2)
	h.tap_control(hud.get("title_btn_atlas"))
	await h.step_frames(2)
	var star_lbl := hud.get("modal_list").get_child(0).get_node_or_null("StarLbl") as Label
	h.assert_not_null(star_lbl, "Atlas displays Ch I StarLbl")
	if star_lbl != null:
		h.assert_eq(star_lbl.text, "★★★", "Atlas shows 3 golden stars for Ch I")

func _t4_scen_12(h: Variant) -> void:
	# Challenge Hazard KO, Checkpoint Respawn & <3-Star Recovery
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV in Challenge")
	var m = h.get_main()
	var gs = h.get_game_state()
	var ch3: Dictionary = m.get("chapter")
	var cp2_x: float = h.get_checkpoint_x(ch3, 1)
	h.place_defne_at_world_x(cp2_x)
	await h.step_physics(0.1)
	h.assert_eq(String(m.get("active_checkpoint_id")), "ch4_cp2", "Ch IV CP #2 lit")
	h.place_defne_at_world_x(cp2_x + 15.0)
	m.set("warmth", 8.0)
	m.call("_on_hazard_hit", "h4_b3", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "KO respawn finishes")
	h.assert_eq(int(m.get("knockout_count")), 1, "knockout_count == 1")
	h.assert_eq(float(m.get("warmth")), 80.0, "Respawned with 80 warmth")
	h.assert_le(absf(float(h.get_defne().call("get_progress_x")) - cp2_x), 2.5, "Respawned at Ch IV CP #2")
	h.assert_true(await h.defeat_all_chapter_encounters(ch3, true), "Win Ch IV encounters")
	await h.light_required_moments(ch3)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch3))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch IV completed after KO recovery")
	h.assert_lt(int(gs.call("get_chapter_stars", "fenerburnu")), 3, "KO > 0 yields < 3 stars")

func _t4_scen_13(h: Variant) -> void:
	# Mid-Run Difficulty Switch (Challenge -> Story) + Save Persistence Across Reboot
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Challenge")
	var m = h.get_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	h.assert_eq(String(gs.get("difficulty")), "challenge", "Starts in Challenge")
	h.tap_control(h.get_pause_button(hud))
	await h.step_frames(2)
	h.tap_control(h.get_pause_difficulty_button(hud))
	await h.step_frames(2)
	h.assert_eq(String(gs.get("difficulty")), "story", "Mid-run toggle switches to Story")
	h.tap_control(h.get_pause_resume_button(hud))
	await h.step_frames(2)
	m.set("warmth", 22.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_eq(float(m.get("warmth")), 18.0, "Switched Story mode enforces soft 18.0 floor")
	var ch0: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch0, true), "Win Ch I in Story")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I completed")
	await h.boot_main()
	h.assert_eq(String(h.get_game_state().get("difficulty")), "story", "Story difficulty persisted across reboot")

func _t4_scen_14(h: Variant) -> void:
	# Ch II & Ch III Vehicle Mastery Playthrough (tests vehicles, not the paywall: Ch III is paid since 2026-11-27)
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var m = h.get_main()
	var w = h.get_world()
	var ch1: Dictionary = m.get("chapter")
	h.place_defne_at_world_x(h.get_hazard_x(ch1, "h2_r1") - 2.0)
	h.press_action("move_right")
	await h.tap_action("jump", 3)
	await h.step_physics(0.5)
	h.release_action("move_right")
	h.assert_eq(float(m.get("warmth")), 100.0, "Boat Wave-Hop cleared reef")
	h.place_defne_at_world_x(112.0)
	await h.step_physics(0.1)
	h.assert_ne(float(h.get_defne().get("external_push_x")), 0.0, "Boat moving current active")
	await h.tap_action("whistle", 2)
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 2)
	h.assert_ge(int(w.get("_dolphin_chain_count")), 2, "Dolphin chain achieved")
	await h.light_required_moments(ch1)
	h.assert_true(await h.defeat_all_chapter_encounters(ch1, true), "Defeat Ch II skirmish + Anafor boss")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch1))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch II completed")
	h.tap_control(h.get_hud().get("btn_end_next"))
	await h.step_frames(3)

	var ch2: Dictionary = m.get("chapter")
	h.assert_eq(String(ch2.get("id", "")), "perivadisi", "Transitioned to Ch III")
	var defne = h.get_defne()
	var th: Dictionary = (ch2.get("thermals", []) as Array)[0]
	defne.set("altitude", 0.35)
	h.place_defne_at_world_x(float(th.get("x", 46.0)))
	await h.step_physics(0.45)
	h.assert_gt(float(defne.get("altitude")), 0.40, "Thermal updraft lifted balloon")
	var ring: Dictionary = h.get_collectible(ch2, "c3_w1")
	defne.set("altitude", 0.25)
	h.place_defne_at_world_x(float(ring.get("x", 30.0)))
	await h.step_physics(0.2)
	h.assert_gt(float(defne.get("wind_boost_timer")), 0.0, "Wind-ring boost triggered")
	h.assert_true(await h.defeat_all_chapter_encounters(ch2, true), "Defeat Ch III skirmish + Bora boss")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch2))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch III completed")

func _t4_scen_15(h: Variant) -> void:
	# Ch V & Ch VI Climax Playthrough
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V")
	var m = h.get_main()
	var w = h.get_world()
	var ch5: Dictionary = m.get("chapter")
	var gap: Dictionary = (ch5.get("gaps", []) as Array)[0]
	h.place_defne_at_world_x(float(gap.get("x_start", 22.8)) - 0.6)
	h.press_action("move_right")
	await h.step_physics(0.1)
	await h.tap_action("jump", 3)
	await h.step_physics(0.85)
	h.release_action("move_right")
	h.assert_gt(float(h.get_defne().call("get_progress_x")), float(gap.get("x_end", 25.4)), "Cleared Ch V carriage gap")
	h.assert_eq(float(m.get("warmth")), 100.0, "Zero warmth lost jumping Ch V carriage gap")
	var tz: Dictionary = (ch5.get("dark_tunnels", []) as Array)[0]
	h.place_defne_at_world_x((float(tz.get("x_start", 88.0)) + float(tz.get("x_end", 128.0))) * 0.5)
	await h.step_frames(2)
	h.assert_true(bool((w.get("_tunnel_rect") as ColorRect).visible), "Dark tunnel visibility mask active")
	h.assert_true(await h.defeat_all_chapter_encounters(ch5, true), "Win Ch V skirmish + Echo")
	await h.light_required_moments(ch5)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch5))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch V completed")
	h.tap_control(h.get_hud().get("btn_end_next"))
	await h.step_frames(3)

	var ch6: Dictionary = m.get("chapter")
	h.assert_eq(String(ch6.get("id", "")), "taskasaba", "Transitioned to Ch VI")
	for lid in ch6.get("ritual_order", []):
		h.place_defne_at_world_x(h.get_moment_x(ch6, String(lid)))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
	h.assert_eq(int(m.get("ritual_step")), 4, "4-lantern ritual completed")
	h.assert_ge((w.get("canvas_mod") as CanvasModulate).color.r, 0.95, "Creeping night shadow cleared")
	h.assert_true(await h.defeat_all_chapter_encounters(ch6, true), "Win Ch VI skirmish + 2-phase Unutus Gecesi")
	await h.light_required_moments(ch6)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch6))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch VI Climax completed")

func _t4_scen_16(h: Variant) -> void:
	# Mobile Portrait (390x844 + Notch) Full R1-R4 HUD + Poyraz 12x10 Mesh + Strict Leak Compatibility
	h.reset_clean_save({"prologue_seen": true, "completed_chapters": [0], "chapter_stars": {"zeytinlik": 3}})
	var win = h.tree.root.get_window()
	var orig: Vector2i = win.size
	win.size = Vector2i(390, 844)
	await h.boot_main()
	var hud = h.get_hud()
	var tbtn = h.get_title_difficulty_button(hud)
	h.assert_not_null(tbtn, "Title difficulty button present in portrait")
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in portrait 390x844")
	hud.call("apply_safe_area_rect", Rect2i(0, 48, 390, 760), Vector2i(390, 844))
	await h.step_frames(2)
	var m = h.get_main()
	m.set("knockout_count", 1)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	var cd_bar = h.get_whistle_cooldown_indicator(hud)
	var ko_lbl = h.get_knockout_label(hud)
	h.assert_true(cd_bar != null and bool(cd_bar.get("visible")), "whistle_cd_bar visible in portrait")
	h.assert_true(ko_lbl != null and bool(ko_lbl.get("visible")), "knockout_lbl visible in portrait")
	var hp := hud.get("hud_panel") as Control
	var trb := hud.get("top_right_box") as Control
	var safe_r := (hud.get("safe_root") as Control).get_global_rect()
	h.assert_false(hp.get_global_rect().intersects(trb.get_global_rect()), "No HUD overlap in portrait with R1-R4 widgets")
	h.assert_true(safe_r.encloses(hp.get_global_rect().grow(-2.0)), "hud_panel inside notch safe_root")
	var dm: MeshInstance2D = h.get_poyraz().get("dog_mesh")
	h.assert_eq((dm.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size(), 720, "Poyraz 12x10 mesh intact in portrait")
	var lights: Array = h.find_nodes_of_type(h.get_world(), "PointLight2D")
	h.assert_le(float(lights.size()), 3.0, "Ch I PointLight2D budget <= 3")
	hud.set("_has_safe_override", false)
	win.size = orig
	await h.step_frames(1)

func _joy_tap(h: Variant, btn_idx: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = btn_idx
	ev.pressed = true
	Input.parse_input_event(ev)
	await h.step_frames(2)
	var rel := InputEventJoypadButton.new()
	rel.button_index = btn_idx
	rel.pressed = false
	Input.parse_input_event(rel)
	await h.step_frames(2)

func _fight_gamepad_battle(h: Variant, battle: Variant, story: Variant, verify_prompts: bool = false) -> bool:
	if verify_prompts:
		h.assert_eq(String(battle.get("timing_btn").get("text")), h.tr_text("battle.tapStrike.gamepad"), "Battle timing button shows gamepad prompt")
	var parry_done := false
	for _turn in range(16):
		if not bool(battle.get("visible")) or int(battle.get("state")) == 3:
			break
		if bool(story.get("visible")):
			await _joy_tap(h, JOY_BUTTON_A)
			continue
		await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3 or not bool(battle.get("visible")), 3.0)
		if int(battle.get("state")) == 3 or not bool(battle.get("visible")):
			break
		await _joy_tap(h, JOY_BUTTON_DPAD_RIGHT)
		await _joy_tap(h, JOY_BUTTON_DPAD_LEFT)
		await _joy_tap(h, JOY_BUTTON_A)
		await h.step_frames(2)
		battle.set("timing_pos", 0.5)
		await _joy_tap(h, JOY_BUTTON_A)
		var saw_parry: bool = await h.wait_until(func():
			return bool(battle.get("_parry_window_active")) or int(battle.get("state")) == 0 or int(battle.get("state")) == 3 or not bool(battle.get("visible"))
		, 3.0)
		if saw_parry and bool(battle.get("_parry_window_active")):
			if verify_prompts and not parry_done:
				h.assert_eq(String(battle.get("parry_btn").get("text")), h.tr_text("battle.parry_prompt.gamepad"), "Battle parry button shows gamepad prompt")
			await _joy_tap(h, JOY_BUTTON_A)
			parry_done = true
		await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3 or not bool(battle.get("visible")), 4.0)
	if verify_prompts:
		h.assert_true(parry_done, "Parried enemy projectile with JOY_A")
	if int(battle.get("state")) == 3:
		await _joy_tap(h, JOY_BUTTON_A)
		await h.step_frames(3)
		if bool(story.get("visible")):
			await _joy_tap(h, JOY_BUTTON_A)
		await h.step_frames(2)
		return true
	return false

func _t4_scen_17(h: Variant) -> void:
	# Full Gamepad-Only Playthrough: Title -> Prologue -> Ch I + Battle + End
	h.reset_clean_save({"prologue_seen": false, "difficulty": "challenge", "lang": "en"})
	await h.boot_main()
	var m = h.get_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	var story = h.get_storybook()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]

	# Press JOY_A on Title to start Prologue
	await _joy_tap(h, JOY_BUTTON_A)
	await h.step_frames(2)
	h.assert_true(bool(story.get("visible")), "JOY_A on Title starts Prologue")
	h.assert_eq(String(gs.get("last_input_device")), "gamepad", "Device detected as gamepad")

	# Advance all 5 prologue slides via JOY_A (incl. Grandpa's note)
	for _s in range(5):
		await _joy_tap(h, JOY_BUTTON_A)
	await h.step_frames(4)
	h.assert_false(bool(story.get("visible")), "Prologue completed via JOY_A")
	h.assert_false(bool(hud.get("title_panel").get("visible")), "Entered Ch I via gamepad")
	h.assert_eq(String(hud.get("hint_lbl").get("text")), h.tr_text("hint.walk.gamepad"), "Gamepad hint shown in Ch I")

	# Move via left stick axis + jump via JOY_A
	var x0 := float(h.get_defne().get("position").x)
	var ax_pos := InputEventJoypadMotion.new()
	ax_pos.axis = JOY_AXIS_LEFT_X
	ax_pos.axis_value = 1.0
	Input.parse_input_event(ax_pos)
	await h.step_physics(0.30)
	var ax_zero := InputEventJoypadMotion.new()
	ax_zero.axis = JOY_AXIS_LEFT_X
	ax_zero.axis_value = 0.0
	Input.parse_input_event(ax_zero)
	await h.step_frames(2)
	h.assert_gt(float(h.get_defne().get("position").x), x0 + 25.0, "Left stick moves Defne forward")

	await _joy_tap(h, JOY_BUTTON_A)
	await h.step_frames(2)
	# Headless frame timing varies, so by the time we sample, gravity may have eaten part of the
	# take-off speed (measured -99.3 in one run). Any clear upward velocity proves the jump fired.
	h.assert_lt(float(h.get_defne().get("velocity").y), -60.0, "JOY_A triggers jump")
	await h.step_physics(0.9)

	# Pause open/close via JOY_START / JOY_B
	await _joy_tap(h, JOY_BUTTON_START)
	h.assert_true(bool(hud.get("pause_panel").get("visible")), "JOY_START opens Pause")
	await _joy_tap(h, JOY_BUTTON_B)
	h.assert_false(bool(hud.get("pause_panel").get("visible")), "JOY_B closes Pause")

	# Claim moments + switch puzzle + whistle via gamepad buttons only
	for mid in ["ch1_embers", "ch1_bell", "ch1_milestone"]:
		h.place_defne_at_world_x(h.get_moment_x(ch0, mid))
		await h.step_frames(2)
		await _joy_tap(h, JOY_BUTTON_X)
	h.place_defne_at_world_x(139.0)
	await h.step_frames(2)
	await _joy_tap(h, JOY_BUTTON_X)
	h.place_defne_at_world_x(47.0)
	await h.step_frames(2)
	await _joy_tap(h, JOY_BUTTON_Y)

	# Clear all 3 Ch I encounters with gamepad buttons only (JOY_DPAD / JOY_A)
	for enc in ch0.get("encounters", []):
		if not (enc is Dictionary):
			continue
		var eid := String((enc as Dictionary).get("id", ""))
		var defeated: Array = m.get("defeated_encounters")
		if defeated.has(eid):
			continue
		h.place_defne_at_world_x(h.get_encounter_x(ch0, eid))
		h.assert_true(await h.wait_until(func(): return bool(battle.get("visible")), 2.0), "%s battle opens" % eid)
		var is_boss := bool((enc as Dictionary).get("is_boss", false))
		h.assert_true(await _fight_gamepad_battle(h, battle, story, is_boss), "%s defeated via gamepad" % eid)

	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(4)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I completed via gamepad")




func _t4_scen_18(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "tutorial_seen": true})
	await h.boot_main()
	var m = h.get_main()
	var gs = h.get_game_state()
	h.assert_eq(int(gs.call("stage_count_for", 0)), 3, "Ch I has three stages")
	h.assert_eq(int(gs.call("next_stage_for", 0)), 1, "Fresh save starts at I-1")
	# I-2: hidden planks only solidify near the lantern.
	m.call("_setup_chapter", 0, false, 2)
	await h.step_frames(3)
	var w = h.get_world()
	var ll: Array = w.get("lantern_ledges")
	h.assert_ge(float(ll.size()), 4.0, "I-2 builds lantern-revealed planks")
	h.place_defne_at_world_x(20.0)
	await h.step_frames(20)
	h.assert_false(bool(ll[0]["solid"]), "Plank stays hidden far from the lantern")
	h.place_defne_at_world_x(62.0)
	await h.step_frames(30)
	h.assert_true(bool(ll[0]["solid"]), "Plank solidifies when the lantern is near")
	h.assert_eq(String(m.get("chapter").get("roman", "")), "I-2", "HUD roman shows I-2")
	# I-3: the mist wall advances and catches an idle Defne.
	m.call("_setup_chapter", 0, false, 3)
	await h.step_frames(3)
	h.assert_true((m.get("chapter") as Dictionary).has("chase"), "I-3 has a chase")
	h.place_defne_at_world_x(6.0)
	var ko0 := int(m.get("knockout_count"))
	await h.step_physics(7.0)
	h.assert_gt(float(m.get("knockout_count")), float(ko0), "Mist catches an idle Defne")
	# Progress bookkeeping: only finishing I-3 completes the chapter.
	gs.call("mark_stage_completed", 0, 1)
	gs.call("mark_stage_completed", 0, 2)
	h.assert_eq(int(gs.call("next_stage_for", 0)), 3, "After I-2 the next stage is I-3")
	h.assert_false(bool(gs.get("completed_chapters").has(0)), "Ch I not complete before I-3")
