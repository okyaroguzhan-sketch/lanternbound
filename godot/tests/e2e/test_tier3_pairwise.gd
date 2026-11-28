extends RefCounted

# Tier 3: Cross-Feature Pairwise Combinations (34 cases).

func get_case_defs() -> Array[Dictionary]:
	return [
		{"id": "T3_PW_01", "title": "Chapter progression -> Battle -> Victory Slide -> End Banner -> Next Chapter", "fn": Callable(self, "_t3_pw_01")},
		{"id": "T3_PW_02", "title": "Language toggle mid-Title + Atlas modal refreshes titles, subtitles, and badges", "fn": Callable(self, "_t3_pw_02")},
		{"id": "T3_PW_03", "title": "Language toggle mid-Journal updates header, counters, and discovered memories live", "fn": Callable(self, "_t3_pw_03")},
		{"id": "T3_PW_04", "title": "Language toggle mid-Battle refreshes spirit name, actions, intent, and timing button", "fn": Callable(self, "_t3_pw_04")},
		{"id": "T3_PW_05", "title": "Language toggle mid-Storybook refreshes slide title, body, skip, and next buttons", "fn": Callable(self, "_t3_pw_05")},
		{"id": "T3_PW_06", "title": "Language toggle inside Pause menu updates Pause labels and HUD simultaneously", "fn": Callable(self, "_t3_pw_06")},
		{"id": "T3_PW_07", "title": "Touch movement + Safe Area + Battle trigger releases inputs + Pause/Resume", "fn": Callable(self, "_t3_pw_07")},
		{"id": "T3_PW_08", "title": "StoreService locked Ch IV-VI -> Atlas Unlock -> IAP Modal -> Unlock -> Chapter Load", "fn": Callable(self, "_t3_pw_08")},
		{"id": "T3_PW_09", "title": "End Banner at Ch II end -> IAP Modal gate when unpaid -> Unlock -> Ch III", "fn": Callable(self, "_t3_pw_09")},
		{"id": "T3_PW_10", "title": "Ch I digSpot + pet_cooldown + Bramble clear + Battle warmth/bond carry-over", "fn": Callable(self, "_t3_pw_10")},
		{"id": "T3_PW_11", "title": "Ch I ledge alignment + elevated firefly pickup + Journal count sync", "fn": Callable(self, "_t3_pw_11")},
		{"id": "T3_PW_12", "title": "Audio mute + Background pause notification + Resume + Chapter ambient switch", "fn": Callable(self, "_t3_pw_12")},
		{"id": "T3_PW_13", "title": "Ch II Dolphin companion + Reef/Whirlpool clear + Seaspark pickup", "fn": Callable(self, "_t3_pw_13")},
		{"id": "T3_PW_14", "title": "Ch II 3 Buoys + Skirmish/Boss + Victory Slide + 2nd Replay completion", "fn": Callable(self, "_t3_pw_14")},
		{"id": "T3_PW_15", "title": "Ch III move_up/move_down + Wind-Lantern companion + windRing + gustCloud", "fn": Callable(self, "_t3_pw_15")},
		{"id": "T3_PW_16", "title": "Ch III High-altitude wind band + enc_ch3_gale intercept + Victory + ch3_tea", "fn": Callable(self, "_t3_pw_16")},
		{"id": "T3_PW_17", "title": "Ch IV storm cliff + ch4_clockwork + encounters + ch4_fresnel gate + End Banner", "fn": Callable(self, "_t3_pw_17")},
		{"id": "T3_PW_18", "title": "Ch V train mode + Poyraz 12x10 mesh + Samovar + ch5_whistle gate + encounters", "fn": Callable(self, "_t3_pw_18")},
		{"id": "T3_PW_19", "title": "Ch VI festival mode + warm_festival lanterns + bandir + encounters + ch6_home", "fn": Callable(self, "_t3_pw_19")},
		{"id": "T3_PW_20", "title": "Battle beam shield break + enemy shield intent + bark weaken + combo finish", "fn": Callable(self, "_t3_pw_20")},
		{"id": "T3_PW_21", "title": "Battle defeat + btn_retry recovery + subsequent win + unpaused world", "fn": Callable(self, "_t3_pw_21")},
		{"id": "T3_PW_22", "title": "Portrait viewport (390x844) + Safe Area + Mobile 1.15x camera zoom + TouchScreenButtons", "fn": Callable(self, "_t3_pw_22")},
		{"id": "T3_PW_23", "title": "Onboarding 30s hints + first whistle & jump clear hints cleanly", "fn": Callable(self, "_t3_pw_23")},
		{"id": "T3_PW_24", "title": "Save persistence across teardown & reboot (chapters, moments, lights, lang, muted, unlocked)", "fn": Callable(self, "_t3_pw_24")},
		{"id": "T3_PW_25", "title": "Story difficulty + Ch I hazards/soft protection + Battle parry + End Banner stars", "fn": Callable(self, "_t3_pw_25")},
		{"id": "T3_PW_26", "title": "Challenge difficulty + CP #1->#2 -> KO respawn at #2 -> < 3 Stars", "fn": Callable(self, "_t3_pw_26")},
		{"id": "T3_PW_27", "title": "Whistle 3.5s cooldown + Bond Aura (>=75%) + Ch I switch/gate + ch1_secret", "fn": Callable(self, "_t3_pw_27")},
		{"id": "T3_PW_28", "title": "Ch II Wave-Hop + Dolphin chain + Current + Skirmish -> Anafor armor_regen + Parry", "fn": Callable(self, "_t3_pw_28")},
		{"id": "T3_PW_29", "title": "Ch III Thermal updraft + Wind-ring + Storm cloud + Skirmish -> Bora accel_bar + Parry", "fn": Callable(self, "_t3_pw_29")},
		{"id": "T3_PW_30", "title": "Ch IV Lodos gust + Shelter/Poyraz brace + Debris + Skirmish -> Lodos double_strike", "fn": Callable(self, "_t3_pw_30")},
		{"id": "T3_PW_31", "title": "Ch V Carriage gap jump + Steam vent + Dark tunnel warmth + Skirmish -> Echo mimic", "fn": Callable(self, "_t3_pw_31")},
		{"id": "T3_PW_32", "title": "Ch VI Creeping shadow + Shadow sparks + 4-lantern ritual + 2-Phase Enrage Boss", "fn": Callable(self, "_t3_pw_32")},
		{"id": "T3_PW_33", "title": "Live TR/EN language switch across R1-R4 Title/Pause/Battle/End/Atlas UI", "fn": Callable(self, "_t3_pw_33")},
		{"id": "T3_PW_34", "title": "Save round-trip persistence for difficulty, chapter_stars, ch*_secret, collected_lights", "fn": Callable(self, "_t3_pw_34")},
	]

func run(h: Variant, filter: String = "") -> void:
	for c in get_case_defs():
		var cid := String(c["id"])
		var title := String(c["title"])
		if filter != "" and not cid.to_lower().contains(filter.to_lower()) and not title.to_lower().contains(filter.to_lower()):
			continue
		await h.run_case(3, cid, title, c["fn"])

# ---------------------------------------------------------------------------

func _t3_pw_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI")
	var m = h.get_main()
	var hud = h.get_hud()
	var ch0: Dictionary = m.get("chapter")
	for enc_it in ch0.get("encounters", []):
		var enc := enc_it as Dictionary
		if not bool(enc.get("is_boss", false)):
			h.place_defne_at_world_x(float(enc.get("at", enc.get("x", 0.0))))
			await h.step_physics(0.15)
			h.assert_true(bool(h.get_battle().get("visible")), "Ch I skirmish %s triggers" % String(enc.get("id", "")))
			h.assert_true(await h.fight_battle_to_win(), "Win Ch I skirmish %s" % String(enc.get("id", "")))
	h.place_defne_at_world_x(h.get_encounter_x(ch0, "enc_ch1_mist"))
	await h.step_physics(0.15)
	h.assert_true(bool(h.get_battle().get("visible")), "Ch I boss triggers")
	h.assert_true(await h.fight_battle_to_win(), "Win Ch I boss")
	h.assert_true(bool(h.get_storybook().get("visible")), "Victory slide opens")
	await h.dismiss_storybook_if_open()
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I ended")
	h.assert_true(bool(hud.get("end_panel").get("visible")), "End banner visible")
	h.tap_control(hud.get("btn_end_next"))
	await h.step_frames(3)
	# Since v0.14 every chapter is played as X-1, X-2, X-3: "Next" after I-1 opens I-2.
	h.assert_eq(String(m.get("chapter").get("id", "")), "zeytinlik", "Next after I-1 stays in the olive grove")
	h.assert_eq(int(m.get("current_stage")), 2, "Next after I-1 opens stage I-2")
	h.assert_eq(String(m.get("chapter").get("roman", "")), "I-2", "HUD roman shows I-2")
	h.assert_false(bool(h.get_game_state().get("completed_chapters").has(0)), "Ch I is not complete until I-3")

func _t3_pw_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr", "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": false})
	await h.boot_main()
	var hud = h.get_hud()
	h.assert_eq(String(hud.get("title_sub_lbl").get("text")), "Fener Yolu — eski bir harita, sıcak bir yol arkadaşı", "Title subtitle starts in TR")
	h.assert_eq(String(hud.get("title_btn_play").get("text")), "Yolculuğa Devam Et", "Title play button starts in TR")
	h.assert_eq(String(hud.get("title_btn_atlas").get("text")), "Bölümler", "Title atlas button starts in TR")
	h.tap_control(hud.get("btn_atlas"))
	await h.step_frames(2)
	h.assert_eq(String(hud.get("modal_title").get("text")), "Dede'nin Haritası", "Atlas opens in TR")
	h.assert_eq(String(hud.get("modal_close").get("text")), "Kapat", "Atlas close button in TR")
	var tr_lbls := ""
	for l in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		tr_lbls += (l as Label).text + "\n"
	var tr_btns := ""
	for b in h.find_nodes_of_type(hud.get("modal_list"), "Button"):
		tr_btns += (b as Button).text + "\n"
	h.assert_contains(tr_lbls, "Zeytinlik Yolu — ilk ışık", "TR Atlas row title/subtitle")
	h.assert_contains(tr_lbls, "Fener Burnu — fırtına ve şafak", "TR Atlas Ch IV title/subtitle")
	h.assert_contains(tr_lbls, "Önceki geçidi tamamlayarak", "TR Atlas locked row subtitle")
	h.assert_contains(tr_btns, "Oyna", "TR Atlas play badge")
	h.assert_contains(tr_btns, "Kilidi Aç", "TR Atlas unlock badge")
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_eq(String(hud.get("modal_title").get("text")), "Grandpa's Map", "Open Atlas live-refreshes to EN (F21)")
	h.assert_eq(String(hud.get("modal_close").get("text")), "Close", "Atlas close button refreshes to EN")
	h.assert_eq(String(hud.get("title_sub_lbl").get("text")), "an old map, a warm companion", "Title subtitle refreshes to EN")
	h.assert_eq(String(hud.get("title_btn_play").get("text")), "Continue Journey", "Title play button refreshes to EN")
	h.assert_eq(String(hud.get("title_btn_atlas").get("text")), "Chapters", "Title atlas button refreshes to EN")
	var en_lbls := ""
	for l in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		en_lbls += (l as Label).text + "\n"
	var en_btns := ""
	for b in h.find_nodes_of_type(hud.get("modal_list"), "Button"):
		en_btns += (b as Button).text + "\n"
	h.assert_contains(en_lbls, "Olive Grove Trail — first light", "EN Atlas row title/subtitle")
	h.assert_contains(en_lbls, "Cape Lighthouse — gale and sunrise", "EN Atlas Ch IV title/subtitle")
	h.assert_contains(en_lbls, "Complete the previous passage", "EN Atlas locked row subtitle")
	h.assert_contains(en_btns, "Play", "EN Atlas play badge")
	h.assert_contains(en_btns, "Unlock", "EN Atlas unlock badge")

func _t3_pw_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr", "discovered_moments": {"zeytinlik": ["ch1_embers"]}})
	await h.boot_main()
	var hud = h.get_hud()
	var total_m := 0
	var total_l := 0
	for ch in h.get_chapters():
		total_m += (ch.get("moments", []) as Array).size()
		total_l += (ch.get("collectibles", []) as Array).size()
	h.tap_control(hud.get("btn_journal"))
	await h.step_frames(2)
	h.assert_eq(String(hud.get("modal_title").get("text")), "Dede'nin Hatıra Defteri", "Journal opens in TR")
	var tr_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		tr_txt += (sub as Label).text + "\n"
	h.assert_contains(tr_txt, "Tamamlanan Bölüm: 0/6", "TR Journal chapter counter")
	h.assert_contains(tr_txt, "Keşfedilen An: 1/%d" % total_m, "TR Journal moment counter")
	h.assert_contains(tr_txt, "Toplanan Işık: 0/%d" % total_l, "TR Journal light counter")
	h.assert_contains(tr_txt, "KÖZÜ KARIŞTIR", "TR Journal discovered memory title")
	h.assert_contains(tr_txt, "Dedenin ocağında fenerini yaktın", "TR Journal discovered memory body")
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_eq(String(hud.get("modal_title").get("text")), "Grandpa's Keepsake Journal", "Open Journal live-refreshes title to EN (F21)")
	h.assert_eq(String(hud.get("modal_close").get("text")), "Close", "Journal close button refreshes to EN")
	var full_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		full_txt += (sub as Label).text + "\n"
	h.assert_contains(full_txt, "Chapters Completed: 0/6", "Open Journal live-refreshes chapter counter to EN (F21)")
	h.assert_contains(full_txt, "Moments Lit: 1/%d" % total_m, "Open Journal live-refreshes moment counter to EN (F21)")
	h.assert_contains(full_txt, "Lights Collected: 0/%d" % total_l, "Open Journal live-refreshes light counter to EN (F21)")
	h.assert_contains(full_txt, "Olive Grove Trail", "Open Journal live-refreshes chapter header to EN (F21)")
	h.assert_contains(full_txt, "STIR THE EMBERS", "Open Journal live-refreshes memory label to EN (F21)")
	h.assert_contains(full_txt, "lantern at Grandpa's hearth", "Open Journal live-refreshes memory body to EN (F21)")
	h.assert_contains(full_txt, "Undiscovered Memory", "Open Journal live-refreshes undiscovered placeholder to EN (F21)")

func _t3_pw_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var grid = battle.get("actions_grid")
	h.assert_contains(String(battle.get("badge_lbl").get("text")), "Fener Mücadelesi", "Battle badge starts in TR")
	h.assert_eq(String(battle.get("spirit_name_lbl").get("text")), "Zeytinlik Sisi", "Battle spirit name starts in TR")
	h.assert_contains(String(grid.get_child(0).get("text")), "Pirinç Fener Işını", "Battle action 0 starts in TR")
	h.assert_contains(String(battle.get("intent_lbl").get("text")), "Saldırıya Hazırlanıyor", "Battle intent starts in TR")
	h.assert_eq(String(battle.get("timing_btn").get("text")), "IŞIĞI ODAKLA! (Boşluk / Tıkla)", "Battle timing button starts in TR")
	h.tap_control(h.get_hud().get("btn_lang"))
	await h.step_frames(2)
	h.assert_contains(String(battle.get("badge_lbl").get("text")), "Lantern Encounter", "Battle badge refreshes live to EN (F21)")
	h.assert_eq(String(battle.get("spirit_name_lbl").get("text")), "Olive Ridge Mist", "Battle spirit name refreshes live to EN (F21)")
	h.assert_contains(String(grid.get_child(0).get("text")), "Brass Lantern Beam", "Battle action 0 refreshes live to EN (F21)")
	h.assert_contains(String(grid.get_child(1).get("text")), "Hearth-Scarf Lunge", "Battle action 1 refreshes live to EN (F21)")
	h.assert_contains(String(grid.get_child(2).get("text")), "Lantern Ward", "Battle action 2 refreshes live to EN (F21)")
	h.assert_contains(String(grid.get_child(3).get("text")), "Dawn-Ember Accord", "Battle action 3 refreshes live to EN (F21)")
	h.assert_contains(String(battle.get("intent_lbl").get("text")), "Preparing to Strike", "Battle intent refreshes live to EN (F21)")
	h.assert_eq(String(battle.get("timing_btn").get("text")), "FOCUS LIGHT! (Space / Click)", "Battle timing button refreshes live to EN (F21)")
	h.assert_contains(String(battle.get("log_lbl").get("text")), "Calm it with your lantern", "Battle log refreshes live to EN (F21)")

func _t3_pw_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([
		{"id": "prologue_1", "title_key": "prologue.1.title", "text_key": "prologue.1.text"},
		{"id": "prologue_4", "title_key": "prologue.4.title", "text_key": "prologue.4.text"},
	])
	await h.step_frames(2)
	h.assert_true(bool(sb.get("visible")), "Storybook visible")
	h.assert_true(bool(sb.get("btn_skip").get("visible")), "Skip button visible on multi-slide storybook")
	h.assert_eq(String(sb.get("title_lbl").get("text")), "Dede'nin Hikâyesi", "Storybook title starts in TR")
	h.assert_contains(String(sb.get("text_lbl").get("text")), "Dede her gece", "Storybook body starts in TR")
	h.assert_eq(String(sb.get("btn_skip").get("text")), "Atla", "Storybook skip starts in TR")
	h.assert_eq(String(sb.get("btn_next").get("text")), "Devam Et →", "Storybook next starts in TR")
	h.tap_control(h.get_hud().get("btn_lang"))
	await h.step_frames(2)
	h.assert_eq(String(sb.get("title_lbl").get("text")), "Grandpa's Story", "Open Storybook title refreshes live to EN (F21)")
	h.assert_contains(String(sb.get("text_lbl").get("text")), "Every night Grandpa", "Open Storybook body refreshes live to EN (F21)")
	h.assert_eq(String(sb.get("btn_skip").get("text")), "Skip", "Open Storybook skip refreshes live to EN (F21)")
	h.assert_eq(String(sb.get("btn_next").get("text")), "Next →", "Open Storybook next refreshes live to EN (F21)")
	# Advance to the final prologue slide (5 slides since the "Dede'nin İzinde" story update).
	var guard := 0
	while int(sb.get("idx")) < (sb.get("slides") as Array).size() - 1 and guard < 8:
		h.tap_control(sb.get("btn_next"))
		await h.step_frames(2)
		guard += 1
	h.assert_eq(String(sb.get("title_lbl").get("text")), "A Cap on the Porch", "Final slide title in EN")
	h.assert_eq(String(sb.get("btn_next").get("text")), "Set Forth", "Final slide begin button in EN")

func _t3_pw_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI")
	var hud = h.get_hud()
	var btn_pause = h.get_pause_button(hud)
	h.assert_not_null(btn_pause, "Pause button exists in HUD")
	h.assert_true(h.tap_control(btn_pause), "Open Pause menu via UI button")
	await h.step_frames(2)
	var pause_panel = h.get_pause_panel(hud)
	h.assert_not_null(pause_panel, "Pause panel exists (F17)")
	h.assert_true(bool(pause_panel.get("visible")), "Pause panel is visible before toggling language")
	h.assert_eq(String(hud.get("pause_title_lbl").get("text")), "Yolculuk Duraklatıldı", "Pause title starts in TR")
	h.assert_eq(String(hud.get("btn_pause_resume").get("text")), "Devam Et", "Pause resume starts in TR")
	h.assert_contains(String(hud.get("chap_lbl").get("text")), "Zeytinlik Yolu", "HUD chapter label starts in TR")
	var pause_lang = h.get_pause_lang_button(hud)
	h.assert_not_null(pause_lang, "Pause menu has language toggle (F17)")
	h.assert_true(h.tap_control(pause_lang), "Tap Pause language toggle")
	await h.step_frames(2)
	h.assert_eq(String(h.get_game_state().get("lang")), "en", "Pause language toggle flips to EN")
	h.assert_true(bool(pause_panel.get("visible")), "Pause panel remains open after language toggle")
	h.assert_eq(String(hud.get("pause_title_lbl").get("text")), "Journey Paused", "Pause title refreshes live to EN")
	h.assert_contains(String(hud.get("pause_sub_lbl").get("text")), "Keep the lantern warm", "Pause subtitle refreshes live to EN")
	h.assert_eq(String(hud.get("btn_pause_resume").get("text")), "Resume", "Pause resume refreshes live to EN")
	h.assert_eq(String(hud.get("btn_pause_restart").get("text")), "Restart Chapter", "Pause restart refreshes live to EN")
	h.assert_eq(String(hud.get("btn_pause_sound").get("text")), "Sound: On", "Pause sound button refreshes live to EN")
	h.assert_eq(String(hud.get("btn_pause_lang").get("text")), "Language: TR / EN", "Pause language label refreshes live")
	h.assert_eq(String(hud.get("btn_pause_home").get("text")), "Back to Title", "Pause home button refreshes live to EN")
	h.assert_contains(String(hud.get("chap_lbl").get("text")), "Olive Grove Trail", "Underlying HUD chapter label refreshes to EN")
	h.assert_contains(String(hud.get("mission_lbl").get("text")), "Follow Grandpa's trail", "Underlying HUD mission label refreshes to EN")

func _t3_pw_07(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI")
	var hud = h.get_hud()
	h.assert_has_method(hud, "release_all_inputs", "release_all_inputs exists (F16)")
	h.assert_has_method(hud, "apply_safe_area_rect", "apply_safe_area_rect exists (F17)")
	hud.call("apply_safe_area_rect", Rect2i(60, 48, 1160, 636), Vector2i(1280, 720))
	await h.step_frames(2)
	var safe_root: Control = hud.get("safe_root")
	h.assert_not_null(safe_root, "safe_root exists")
	var vp_sz: Vector2 = safe_root.get_viewport().get_visible_rect().size
	var sx := vp_sz.x / 1280.0
	var sy := vp_sz.y / 720.0
	h.assert_true(is_equal_approx(safe_root.offset_left, 60.0 * sx), "Safe area left inset applied")
	h.assert_true(is_equal_approx(safe_root.offset_top, 48.0 * sy), "Safe area top inset applied")
	h.assert_true(is_equal_approx(safe_root.offset_right, -60.0 * sx), "Safe area right inset applied")
	h.assert_true(is_equal_approx(safe_root.offset_bottom, -36.0 * sy), "Safe area bottom inset applied")
	var b_right: TouchScreenButton = h.find_touch_button(hud, "btn_right", "move_right")
	h.assert_not_null(b_right, "TouchScreenButton btn_right exists")
	var p_right: Vector2 = h.get_touch_button_hit_pos(b_right)
	h.assert_true(safe_root.get_global_rect().has_point(p_right), "btn_right stays inside safe_root bounds")
	h.send_touch_event(0, true, p_right)
	await h.step_frames(2)
	h.assert_true(Input.is_action_pressed("move_right"), "TouchScreenButton press activates move_right")
	h.place_defne_at_world_x(h.get_encounter_x(h.get_main().get("chapter")))
	await h.step_physics(0.15)
	h.assert_true(bool(h.get_battle().get("visible")), "Battle opened")
	h.assert_false(Input.is_action_pressed("move_right"), "Held touch movement released on battle start")
	h.send_touch_event(0, false, p_right)
	await h.step_frames(1)
	h.assert_true(await h.fight_battle_to_win(), "Win Ch I boss")
	await h.dismiss_storybook_if_open()
	var btn_pause = h.get_pause_button(hud)
	h.assert_not_null(btn_pause, "Pause button exists after battle")
	h.assert_true(h.tap_control(btn_pause), "Open Pause via UI button")
	await h.step_frames(2)
	var pause_panel = h.get_pause_panel(hud)
	h.assert_not_null(pause_panel, "Pause panel exists")
	h.assert_true(bool(pause_panel.get("visible")), "Pause panel opens after battle")
	h.assert_true(bool(h.get_defne().get("paused")), "Pause stops Defne after battle")
	var btn_res = h.get_pause_resume_button(hud)
	h.assert_not_null(btn_res, "Pause Resume button exists")
	h.assert_true(h.tap_control(btn_res), "Tap Pause Resume")
	await h.step_frames(2)
	h.assert_false(bool(pause_panel.get("visible")), "Resume closes Pause panel")
	h.assert_false(bool(h.get_defne().get("paused")), "Resume restores movement")

func _t3_pw_08(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": false})
	await h.boot_main()
	var hud = h.get_hud()
	var store = h.get_store()
	h.assert_not_null(store, "StoreService exists (F18)")
	h.tap_control(hud.get("btn_atlas"))
	await h.step_frames(2)
	for b in h.find_nodes_of_type(hud.get("modal_list"), "Button"):
		var btn := b as Button
		if not btn.disabled and btn.text.contains(h.tr_text("menu.unlockAction")):
			h.tap_control(btn)
			break
	await h.step_frames(2)
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP paywall modal opens (F18)")
	if iap_panel != null:
		h.assert_true(bool(iap_panel.get("visible")), "IAP modal visible")
		h.assert_not_null(h.get_iap_buy_button(hud), "IAP buy button exists")
		h.assert_not_null(h.get_iap_restore_button(hud), "IAP restore button exists")
	# Unconditional Ch IV unlock leg (never silently skipped!)
	var unlocked := false
	if store != null:
		if store.has_method("grant_test_entitlement"):
			store.call("grant_test_entitlement")
		elif store.has_method("set_test_entitlement"):
			store.call("set_test_entitlement", true)
		elif store.has_method("has_native_billing") and bool(store.call("has_native_billing")):
			if store.has_method("restore_purchases"):
				store.call("restore_purchases")
				await h.step_frames(3)
			if store.has_method("is_full_unlocked") and not bool(store.call("is_full_unlocked")) and store.has_method("purchase_full_journey"):
				store.call("purchase_full_journey")
		await h.step_frames(2)
		if store.has_method("is_full_unlocked"):
			unlocked = bool(store.call("is_full_unlocked"))
	h.assert_true(unlocked, "StoreService must unlock Ch IV via verified entitlement/restore/purchase flow (F18)")
	if iap_panel != null:
		h.assert_false(bool(iap_panel.get("visible")), "IAP modal closes after unlock completion")
	if unlocked:
		h.assert_true(await h.enter_chapter_via_ui(3), "Enter unlocked Ch IV via UI")
		h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "fenerburnu", "Unlocked Ch IV loads cleanly")

func _t3_pw_09(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0], "full_unlocked": false})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II via UI")
	var m = h.get_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	var store = h.get_store()
	h.assert_not_null(store, "StoreService exists (F18)")
	# Complete Ch II (last free chapter) so completed_chapters gains 1 (unlocking the Ch III slot)
	var ch2: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch2), "Win Ch II encounters")
	# Ch II also requires its three harbour buoys before the chapter can end.
	await h.light_required_moments(ch2)
	h.place_defne_at_world_x(h.get_chapter_end_x(ch2))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch II ended")
	h.assert_true(bool(hud.get("end_panel").get("visible")), "End banner visible at Ch II end")
	h.assert_eq(String(hud.get("btn_end_next").get("text")), h.tr_text("menu.unlockNext"), "End banner after Ch II shows Unlock Full Journey when unpaid")
	h.tap_control(hud.get("btn_end_next"))
	await h.step_frames(2)
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP modal exists")
	h.assert_true(bool(iap_panel.get("visible")), "Clicking Unlock Full Journey on End Banner opens IAP modal (F18)")
	h.assert_false(bool(gs.get("full_unlocked")), "Clicking Unlock Full Journey must not silently unlock (F18)")
	if store != null:
		if store.has_method("grant_test_entitlement"):
			store.call("grant_test_entitlement")
		elif store.has_method("set_test_entitlement"):
			store.call("set_test_entitlement", true)
		elif store.has_method("has_native_billing") and bool(store.call("has_native_billing")):
			if store.has_method("purchase_full_journey"):
				store.call("purchase_full_journey")
	await h.step_frames(2)
	h.assert_true(bool(store.call("is_full_unlocked")), "StoreService unlocks Full Journey")
	h.assert_false(bool(iap_panel.get("visible")), "IAP modal closes upon unlock")
	h.assert_true(bool(hud.get("end_panel").get("visible")), "End banner remains visible behind IAP modal")
	h.assert_eq(String(hud.get("btn_end_next").get("text")), h.tr_text("menu.nextChapter"), "End banner button updates to Next Chapter after unlock")
	h.tap_control(hud.get("btn_end_next"))
	await h.step_frames(3)
	h.assert_eq(String(m.get("chapter").get("id", "")), "perivadisi", "Refreshed End Banner transitions into Ch III perivadisi")
	h.assert_false(bool(iap_panel.get("visible")), "IAP modal stays closed in unlocked Ch III")

func _t3_pw_10(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI")
	var m = h.get_main()
	var gs = h.get_game_state()
	var defne = h.get_defne()
	var poyraz = h.get_poyraz()
	var ch0: Dictionary = m.get("chapter")
	var d1_x := float(h.get_collectible(ch0, "c1_d1").get("x", 26.0))
	# Dig c1_d1 with Poyraz nearby
	h.place_defne_at_world_x(d1_x - 0.5)
	poyraz.set("position", Vector2((d1_x - 1.8) * 64.0, float(defne.get("position").y)))
	await h.tap_action("whistle", 3)
	var near: bool = await h.wait_until(func(): return absf(float(defne.get("position").x) - float(poyraz.get("position").x)) < 140.0, 2.5)
	h.assert_true(near, "Poyraz reaches digSpot c1_d1")
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "c1_d1 dug up")
	# Pet Poyraz once within <160 px, verify genuine bond/warmth boost + cooldown, then verify 2nd pet blocked
	var dist_before_pet := absf(float(defne.get("position").x) - float(poyraz.get("position").x))
	h.assert_lt(dist_before_pet, 160.0, "Poyraz within 160 px petting range")
	m.set("warmth", 75.0)
	var b0 := float(m.get("bond"))
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	var b1 := float(m.get("bond"))
	var w1 := float(m.get("warmth"))
	h.assert_gt(b1, b0, "First pet genuinely increases bond")
	h.assert_gt(w1, 75.0, "First pet genuinely increases warmth")
	h.assert_gt(float(m.get("pet_cooldown")), 0.0, "First pet activates pet_cooldown (F5)")
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_le(float(m.get("bond")), b1 + 0.1, "pet_cooldown prevents bond spam before battle")
	h.assert_le(float(m.get("warmth")), w1 + 0.5, "pet_cooldown prevents warmth spam before battle")
	# Wait for 3.5s whistle cooldown before clearing bramble h1_b1
	await h.wait_whistle_ready()
	h.place_defne_at_world_x(h.get_hazard_x(ch0, "h1_b1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_true((m.get("cleared_hazards") as Array).has("h1_b1"), "Poyraz clears bramble h1_b1")
	# Carry warmth & bond into Ch I encounter
	var carry_w = float(m.get("warmth"))
	var carry_b = float(m.get("bond"))
	h.place_defne_at_world_x(h.get_encounter_x(ch0))
	await h.step_physics(0.15)
	var battle = h.get_battle()
	h.assert_true(bool(battle.get("visible")), "Battle opened")
	h.assert_eq(int(battle.get("player_hp")), maxi(60, mini(100, int(round(carry_w)))), "Battle HP reflects carry-over warmth")
	h.assert_eq(int(battle.get("bond_charges")), mini(3, maxi(1, int(carry_b / 34.0))), "Battle bond_charges reflects carry-over bond")
	h.assert_ge(float(battle.get("bond_charges")), 2.0, "dig + pet + bramble yields >= 2 battle bond charges")

func _t3_pw_11(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I via UI")
	var gs = h.get_game_state()
	var w = h.get_world()
	var defne = h.get_defne()
	var ch0: Dictionary = h.get_main().get("chapter")
	var lx := float(((ch0.get("ledges", []) as Array)[0] as Dictionary).get("x", 31.0))
	# Place Defne onto the actual one-way ledge collider surface above ground
	var ledge_cs: CollisionShape2D = null
	for node in h.find_nodes_of_type(w, "CollisionShape2D"):
		var cs := node as CollisionShape2D
		if cs.one_way_collision and cs.get_parent() is StaticBody2D and cs.shape is RectangleShape2D:
			if absf(cs.global_position.x - lx * 64.0) < 20.0:
				ledge_cs = cs
				break
	h.assert_not_null(ledge_cs, "One-way ledge collider exists at x=%.1f (F9)" % lx)
	if ledge_cs == null:
		return
	var body := ledge_cs.get_parent() as StaticBody2D
	var rect := ledge_cs.shape as RectangleShape2D
	var ledge_top_y := body.global_position.y + ledge_cs.position.y - rect.size.y * 0.5
	var ledge_sprite: Sprite2D = null
	for child in body.get_children():
		if child is Sprite2D:
			ledge_sprite = child as Sprite2D
			break
	h.assert_not_null(ledge_sprite, "Ledge Sprite2D visual exists on body (F9)")
	if ledge_sprite != null and ledge_sprite.texture != null:
		var vis_top_y := ledge_sprite.global_position.y - ledge_sprite.texture.get_height() * ledge_sprite.scale.y * 0.5
		h.assert_le(absf(vis_top_y - ledge_top_y), 8.0, "Ledge visual top aligns within 8 px of collider top (F9)")
	defne.set("position", Vector2(lx * 64.0, ledge_top_y - 2.0))
	defne.set("velocity", Vector2(0.0, 20.0))
	await h.step_physics(0.15)
	var ground_y := float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", lx))
	h.assert_true(bool(defne.call("is_on_floor")), "Defne stands on_floor on the elevated ledge surface")
	h.assert_lt(float(defne.get("position").y), ground_y - 24.0, "Defne is elevated above ground on ledge before jumping")
	# Jump from ledge to collect elevated firefly c1_f2
	await h.tap_action("jump", 3)
	await h.step_physics(0.45)
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_f2")), "Jumping from ledge collects elevated firefly c1_f2")
	h.tap_control(h.get_hud().get("btn_journal"))
	await h.step_frames(2)
	var full_txt := ""
	for sub in h.find_nodes_of_type(h.get_hud().get("modal_list"), "Label"):
		full_txt += (sub as Label).text + "\n"
	var ch0_l := (ch0.get("collectibles", []) as Array).size()
	var total_l := 0
	for ch in h.get_chapters():
		total_l += (ch.get("collectibles", []) as Array).size()
	h.assert_contains(full_txt, "1/%d" % ch0_l, "Journal Ch I light counter reflects picked firefly")
	h.assert_contains(full_txt, "1/%d" % total_l, "Journal total light counter reflects picked firefly")

func _t3_pw_12(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true, "muted": false})
	await h.boot_main()
	var aud = h.get_audio()
	var gs = h.get_game_state()
	var m = h.get_main()
	var hud = h.get_hud()
	h.assert_has_method(aud, "set_paused", "Audio.set_paused exists (F19)")
	h.assert_has_method(aud, "set_chapter_ambient", "Audio.set_chapter_ambient exists (F19)")
	var ticked: bool = await h.wait_until(func(): return bool(aud.get("_tree_ticked")), 1.0)
	h.assert_true(ticked, "Audio warmup finishes before ambient switch checks")
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I zeytinlik")
	h.assert_eq(String(m.get("chapter").get("id", "")), "zeytinlik", "Ch I loaded")
	h.assert_eq(String(aud.get("_current_ambient_id")), "zeytinlik", "Ch I ambient active")
	h.assert_eq(String(aud.get("_pending_ambient_id")), "", "No pending ambient after warmup")
	var btn_mute = hud.get("btn_mute")
	h.assert_not_null(btn_mute, "Mute button exists")
	h.assert_true(h.tap_control(btn_mute), "Tap mute button")
	await h.step_frames(2)
	var master_idx := AudioServer.get_bus_index("Master")
	h.assert_true(bool(gs.get("muted")), "GameState.muted becomes true")
	h.assert_true(bool(aud.get("_muted")), "Audio._muted becomes true")
	h.assert_true(AudioServer.is_bus_mute(master_idx), "AudioServer Master bus muted")
	h.assert_true(bool(btn_mute.get_meta("muted", false)), "Mute button icon reflects muted state")
	m.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await h.step_frames(2)
	var amb_player: AudioStreamPlayer = aud.get("_ambient_player")
	h.assert_true(bool(h.get_defne().get("paused")), "APPLICATION_PAUSED pauses Defne (F17)")
	h.assert_true(bool(aud.get("_paused")), "APPLICATION_PAUSED pauses Audio (F17/F19)")
	h.assert_true(amb_player.stream_paused, "Ambient stream paused while backgrounded")
	m.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await h.step_frames(2)
	h.assert_false(bool(h.get_defne().get("paused")), "APPLICATION_RESUMED unpauses Defne")
	h.assert_false(bool(aud.get("_paused")), "APPLICATION_RESUMED unpauses Audio")
	h.assert_true(bool(aud.get("_muted")), "Mute state preserved across pause/resume")
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter unlocked Ch IV fenerburnu via UI")
	await h.step_frames(2)
	h.assert_eq(String(m.get("chapter").get("id", "")), "fenerburnu", "Ch IV fenerburnu actually loaded")
	var iap_panel = h.get_iap_panel(hud)
	if iap_panel != null:
		h.assert_false(bool(iap_panel.get("visible")), "IAP modal does not block unlocked Ch IV")
	h.assert_eq(String(aud.get("_current_ambient_id")), "fenerburnu", "Audio ambient switched to fenerburnu")
	h.assert_eq(String(aud.get("_pending_ambient_id")), "", "No pending ambient in Ch IV")
	var amb_bank: Dictionary = aud.get("_ambient_bank")
	h.assert_eq(amb_player.stream, amb_bank.get("fenerburnu"), "Ambient player stream switched to fenerburnu WAV")
	h.assert_false(amb_player.playing, "Ambient player stays stopped while muted")
	h.assert_true(bool(aud.get("_muted")), "Audio remains muted across chapter switch")
	# Unmute and verify ambient playback resumes
	h.assert_true(h.tap_control(btn_mute), "Unmute via mute button")
	await h.step_frames(2)
	h.assert_false(bool(gs.get("muted")), "GameState.muted becomes false")
	h.assert_false(bool(aud.get("_muted")), "Audio._muted becomes false")
	h.assert_false(AudioServer.is_bus_mute(master_idx), "AudioServer Master bus unmuted")
	h.assert_false(amb_player.stream_paused, "Ambient player stream_paused cleared on unmute")
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes across mute + pause + ambient switch")

func _t3_pw_13(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II turkuaz")
	var m = h.get_main()
	var w = h.get_world()
	var ch1: Dictionary = m.get("chapter")
	h.assert_false(bool(h.get_poyraz().get("visible")), "Poyraz hidden in Ch II boat mode (F10)")
	h.assert_null(h.get_defne().get("boat_oar"), "No duplicate Polygon2D boat_oar in Ch II (F8)")
	# Clear reef h2_r1 via Dolphin companion
	h.place_defne_at_world_x(h.get_hazard_x(ch1, "h2_r1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_not_null(w.get_node_or_null("DolphinCompanionFX"), "Dolphin actor spawned in boat mode (F10)")
	h.assert_true((m.get("cleared_hazards") as Array).has("h2_r1"), "Dolphin clears reef h2_r1")
	h.assert_eq(String(h.get_hud().get("toast_lbl").get("text")), h.tr_text("toast.dolphin"), "Dolphin toast shown")
	# Wait 3.5s whistle cooldown, then clear wave_crest h2_w1 via Dolphin companion
	await h.wait_whistle_ready()
	h.place_defne_at_world_x(h.get_hazard_x(ch1, "h2_w1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_true((m.get("cleared_hazards") as Array).has("h2_w1"), "Dolphin clears wave_crest h2_w1")
	# Pick up seaspark c2_s1
	h.place_defne_at_world_x(float(h.get_collectible(ch1, "c2_s1").get("x", 20.0)))
	await h.step_physics(0.25)
	h.assert_true(bool(h.get_game_state().call("has_light", "turkuaz", "c2_s1")), "Seaspark c2_s1 collected")

func _t3_pw_14(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	var m = h.get_main()
	var hud = h.get_hud()
	# Playthrough 1
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II turkuaz")
	var ch1: Dictionary = m.get("chapter")
	await h.light_required_moments(ch1)
	h.assert_true(await h.defeat_all_chapter_encounters(ch1), "Win Ch II encounters (run 1)")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch1))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch II Playthrough 1 completed")
	# Playthrough 2 (Replay!)
	h.tap_control(hud.get("btn_end_restart"))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Restart resets chapter_ended to false")
	h.assert_eq(int(m.get("mission_done")), 0, "Restart resets mission_done to 0")
	h.assert_true((m.get("lit_moments") as Array).is_empty(), "Restart clears per-run lit_moments")
	h.assert_false(bool(hud.get("end_panel").get("visible")), "Restart hides end_panel")
	await h.light_required_moments(ch1)
	h.assert_true(await h.defeat_all_chapter_encounters(ch1), "Win Ch II encounters (run 2)")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch1))
	await h.step_frames(3)
	h.assert_eq(int(m.get("mission_done")), int(m.get("mission_total")), "Ch II Playthrough 2 completes all mission steps")
	h.assert_true(bool(m.get("chapter_ended")), "Ch II Playthrough 2 (replay) must also complete cleanly (F1)")

func _t3_pw_15(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III perivadisi")
	var defne = h.get_defne()
	var hud = h.get_hud()
	var ch2: Dictionary = h.get_main().get("chapter")
	h.assert_true(bool(hud.get("btn_down").get("visible")), "Balloon move_down button visible")
	h.assert_false(bool(hud.get("btn_whistle").get("visible")), "Whistle touch button hidden in balloon mode")
	var alt0 := float(defne.get("altitude"))
	h.press_action("move_up")
	await h.step_physics(0.45)
	h.release_action("move_up")
	var alt_up := float(defne.get("altitude"))
	h.assert_gt(alt_up, alt0 + 0.05, "move_up genuinely raises balloon altitude")
	h.assert_le(alt_up, 0.95, "Balloon altitude stays <= 0.95 ceiling")
	h.press_action("move_down")
	await h.step_physics(0.85)
	h.release_action("move_down")
	var alt_down := float(defne.get("altitude"))
	h.assert_lt(alt_down, alt_up - 0.05, "move_down genuinely lowers balloon altitude")
	h.assert_ge(alt_down, 0.08, "Balloon altitude stays >= 0.08 floor")
	# Fly through windRing c3_w1
	var c3w1: Dictionary = h.get_collectible(ch2, "c3_w1")
	defne.set("altitude", 0.25)
	h.place_defne_at_world_x(float(c3w1.get("x", 30.0)) - 0.5)
	await h.step_physics(0.35)
	h.assert_true(bool(h.get_game_state().call("has_light", "perivadisi", "c3_w1")), "Balloon collects windRing c3_w1")
	# Clear gustCloud h3_g1 via Wind-Lantern companion
	h.place_defne_at_world_x(h.get_hazard_x(ch2, "h3_g1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_not_null(h.get_world().get_node_or_null("WindLanternFX"), "WindLanternFX spawned in balloon mode (F10)")
	h.assert_true((h.get_main().get("cleared_hazards") as Array).has("h3_g1"), "Wind-lantern clears gustCloud h3_g1")
	h.assert_eq(String(hud.get("toast_lbl").get("text")), h.tr_text("toast.wind_lantern"), "Wind-lantern toast shown")

func _t3_pw_16(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III perivadisi")
	var ch2: Dictionary = h.get_main().get("chapter")
	var boss_x: float = h.get_encounter_x(ch2, "enc_ch3_gale")
	h.get_defne().set("altitude", 0.88) # high wind band
	h.place_defne_at_world_x(boss_x - 4.0)
	await h.step_frames(2)
	h.assert_contains(String(h.get_hud().get("wind_lbl").get("text")), h.tr_text("hint.windHigh"), "Wind gauge reflects high stream band")
	await h.step_physics(1.3)
	h.assert_true(bool(h.get_battle().get("visible")), "High-altitude balloon triggers enc_ch3_gale (F3)")
	h.assert_true(await h.fight_battle_to_win(24, true), "Win enc_ch3_gale")
	h.assert_true(bool(h.get_storybook().get("visible")), "Victory slide opens after enc_ch3_gale")
	await h.dismiss_storybook_if_open()
	h.place_defne_at_world_x(h.get_moment_x(ch2, "ch3_tea"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(h.get_game_state().call("has_moment", "perivadisi", "ch3_tea")), "ch3_tea discovered after boss")
	h.assert_true((h.get_main().get("lit_moments") as Array).has("ch3_tea"), "ch3_tea recorded in per-run lit_moments")

func _t3_pw_17(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV fenerburnu")
	var m = h.get_main()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	var ch3: Dictionary = m.get("chapter")
	h.place_defne_at_world_x(h.get_moment_x(ch3, "ch4_clockwork"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "fenerburnu", "ch4_clockwork")), "ch4_clockwork discovered")
	h.assert_true(await h.defeat_all_chapter_encounters(ch3, true), "Win Ch IV skirmish + enc_ch4_tempest")
	# Verify ch4_fresnel gate blocks completion before Fresnel is lit
	h.place_defne_at_world_x(h.get_chapter_end_x(ch3))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch IV gate blocks completion before ch4_fresnel (F4)")
	h.assert_false(bool(hud.get("end_panel").get("visible")), "End banner stays hidden before ch4_fresnel")
	# Light ch4_fresnel and finish
	h.place_defne_at_world_x(h.get_moment_x(ch3, "ch4_fresnel"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(h.get_storybook().get("visible")), "ch4_fresnel story slide opens")
	await h.dismiss_storybook_if_open()
	h.assert_true(bool(gs.call("has_moment", "fenerburnu", "ch4_fresnel")), "ch4_fresnel discovered")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch3))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch IV completes once clockwork + tempest + ch4_fresnel done")
	h.assert_true(bool(hud.get("end_panel").get("visible")), "Ch IV End Banner visible")

func _t3_pw_18(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V doguekspresi")
	var m = h.get_main()
	var gs = h.get_game_state()
	var poyraz = h.get_poyraz()
	var ch4: Dictionary = m.get("chapter")
	h.assert_true(bool(poyraz.get("visible")), "Poyraz visible in Ch V train mode")
	var dm = poyraz.get("dog_mesh")
	h.assert_not_null(dm, "Poyraz dog_mesh intact in train mode")
	h.assert_true(dm.mesh is ArrayMesh, "Poyraz uses ArrayMesh in train mode")
	h.assert_eq((dm.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size(), 720, "Poyraz 12x10 mesh has 720 verts in train mode")
	h.assert_not_null(poyraz.get("dog_mat"), "Poyraz dog_mat ShaderMaterial active in train mode")
	h.assert_has_method(h.get_world(), "update_train_visuals", "Train visuals active in Ch V")
	h.place_defne_at_world_x(h.get_moment_x(ch4, "ch5_tea"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "doguekspresi", "ch5_tea")), "Samovar moment ch5_tea discovered")
	h.assert_true(await h.defeat_all_chapter_encounters(ch4, true), "Win Ch V skirmish + enc_ch5_echo")
	# Verify ch5_whistle gate blocks completion before whistle moment
	h.place_defne_at_world_x(h.get_chapter_end_x(ch4))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch V gate blocks completion before ch5_whistle (F4)")
	# Pull locomotive whistle and finish
	h.place_defne_at_world_x(h.get_moment_x(ch4, "ch5_whistle"))
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "doguekspresi", "ch5_whistle")), "ch5_whistle discovered")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch4))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch V completes once enc_ch5_echo + ch5_whistle done")

func _t3_pw_19(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI taskasaba")
	var m = h.get_main()
	var w = h.get_world()
	var gs = h.get_game_state()
	var ch: Dictionary = m.get("chapter")
	var lantern_count := 0
	for mom in ch.get("moments", []):
		var kind := String(mom.get("kind", ""))
		if kind == "festivalLantern" or kind == "bandirDrum":
			h.place_defne_at_world_x(float(mom.get("at", 0.0)))
			await h.step_frames(2)
			await h.tap_action("interact", 2)
			await h.dismiss_storybook_if_open()
			if kind == "festivalLantern":
				lantern_count += 1
	h.assert_ge(float(lantern_count), 2.0, "Ch VI contains festivalLantern moments")
	h.assert_ge(int(w.get("festival_level")), lantern_count, "Festival lighting progress advances across all festivalLanterns")
	h.assert_true(bool(gs.call("has_moment", "taskasaba", "ch6_bandir")), "ch6_bandir discovered")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Win Ch VI skirmish + enc_ch6_night")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch VI gate blocks completion before ch6_home (F4)")
	h.place_defne_at_world_x(h.get_moment_x(ch, "ch6_home"))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	h.assert_true(bool(h.get_storybook().get("visible")), "ch6_home memorial slide opens")
	await h.dismiss_storybook_if_open()
	h.assert_true(bool(gs.call("has_moment", "taskasaba", "ch6_home")), "ch6_home discovered")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch VI completes once all festival/boss/memorial done")
	h.assert_ge(w.get("canvas_mod").color.r, 0.95, "Ch VI reaches full warm festival glow")

func _t3_pw_20(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var battle = h.get_battle()
	var ch3: Dictionary = h.get_chapters()[3] # enc_ch4_tempest: max_hp=94, deterministic shield on turn 4, double_strike
	battle.call("start_encounter", h.get_boss_encounter(ch3), 100.0, 68.0, String(ch3["bg"]))
	await h.step_frames(2)
	# Turn 1 (attack): beam with good/perfect timing
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(1)
	await h.wait_until(func(): return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.14, 2.0)
	if int(battle.get("state")) == 1:
		h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Turn 1 resolves to CHOOSE")
	# Turn 2 (attack) & Turn 3 (heavy): shelter to preserve HP and reach turn 4 shield intent
	for t_idx in [2, 3]:
		h.tap_control(battle.get("actions_grid").get_child(2))
		h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Turn %d resolves to CHOOSE" % t_idx)
	# Turn 4: genuine enemy shield intent
	h.assert_eq(String(battle.get("next_intent")), "shield", "Enemy genuinely announces shield intent on turn 4")
	h.tap_control(battle.get("actions_grid").get_child(2)) # shelter
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Turn 4 resolves to CHOOSE")
	h.assert_eq(int(battle.get("enemy_shield")), 15, "Enemy genuinely gained 15 shield from shield intent")
	h.assert_true(bool(battle.get("enemy_shield_fx").get("visible")), "Enemy shield VFX visible")
	# Turn 5: beam breaks genuine enemy shield (aim good/perfect)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(1)
	await h.wait_until(func(): return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.14, 2.0)
	if int(battle.get("state")) == 1:
		h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Turn 5 beam resolves to CHOOSE")
	h.assert_eq(int(battle.get("enemy_shield")), 0, "Beam broke genuine enemy shield")
	# Turn 6 (heavy): bark weakens heavy double_strike attack
	h.tap_control(battle.get("actions_grid").get_child(1))
	await h.step_frames(1)
	await h.wait_until(func(): return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.14, 2.0)
	if int(battle.get("state")) == 1:
		h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5), "Turn 6 bark resolves to CHOOSE")
	h.assert_le(int(battle.get("_last_enemy_dmg")), 13, "Bark weakened enemy heavy attack")
	h.assert_eq(int(battle.get("bond_charges")), 3, "3 bond charges ready for Duo Combo")
	# Turn 7: Duo Combo with PERFECT timing finishes remaining HP
	h.tap_control(battle.get("btn_combo"))
	await h.step_frames(1)
	await h.wait_until(func(): return int(battle.get("state")) != 1 or absf(float(battle.get("timing_pos")) - 0.5) <= 0.065, 2.0)
	if int(battle.get("state")) == 1:
		h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 3, 3.5), "Combo ends battle cleanly")
	h.assert_eq(int(battle.get("enemy_hp")), 0, "Combo finishes spirit cleanly")
	h.assert_true(bool(battle.get("btn_continue").get("visible")), "Victory Continue button shown")

func _t3_pw_21(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I zeytinlik")
	var battle = h.get_battle()
	var defne = h.get_defne()
	var ch0: Dictionary = h.get_main().get("chapter")
	# Trigger enc_ch1_mist genuinely via world placement so main pauses Defne
	h.place_defne_at_world_x(h.get_encounter_x(ch0, "enc_ch1_mist"))
	await h.step_physics(0.15)
	h.assert_true(bool(battle.get("visible")), "World encounter enc_ch1_mist opens battle")
	h.assert_true(bool(defne.get("paused")), "Encounter pauses Defne in world")
	# Lower HP so genuine enemy Turn 1 attack (8..14 dmg) causes natural defeat
	battle.set("player_hp", 5)
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(1)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 3 and bool(battle.get("btn_retry").get("visible")), 3.5), "Genuine enemy attack triggers defeat screen")
	h.assert_eq(int(battle.get("player_hp")), 0, "Enemy attack dropped player_hp to 0")
	h.assert_false(bool(battle.get("btn_continue").get("visible")), "Continue button hidden on defeat")
	h.assert_true(bool(defne.get("paused")), "World remains paused on defeat")
	# Retry recovery -> win -> victory slide -> unpaused world
	h.tap_control(battle.get("btn_retry"))
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 0, "Retry resets battle to CHOOSE")
	h.assert_ge(int(battle.get("player_hp")), 72, "Retry restores fair warmth HP")
	h.assert_false(bool(battle.get("result_box").get("visible")), "Result box hidden after reset")
	h.assert_false((battle.get("btn_retry") as Control).is_visible_in_tree(), "Retry button hidden in tree after reset")
	h.assert_true(bool(battle.get("actions_grid").get("visible")), "Actions grid visible after reset")
	h.assert_true(await h.fight_battle_to_win(), "Can win after retry")
	h.assert_true(bool(h.get_storybook().get("visible")), "Victory slide opens after retry win")
	await h.dismiss_storybook_if_open()
	h.assert_false(bool(defne.get("paused")), "World unpaused after retry + win + victory slide")

func _t3_pw_22(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	var win = h.tree.root.get_window()
	var orig = win.size
	win.size = Vector2i(390, 844)
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in portrait 390x844")
	var hud = h.get_hud()
	var cam: Camera2D = h.get_world().get("camera")
	var defne = h.get_defne()
	h.assert_ge(cam.zoom.x, 1.10, "Mobile portrait viewport applies ~1.15x camera zoom X (F21)")
	h.assert_ge(cam.zoom.y, 1.10, "Mobile portrait viewport applies ~1.15x camera zoom Y (F21)")
	h.assert_has_method(hud, "apply_safe_area_rect", "HudOverlay exposes apply_safe_area_rect (F17)")
	hud.call("apply_safe_area_rect", Rect2i(0, 48, 390, 760), Vector2i(390, 844))
	await h.step_frames(2)
	var safe_root: Control = hud.get("safe_root")
	h.assert_gt(safe_root.offset_top, 0.0, "Portrait safe_root applies top notch inset")
	h.assert_lt(safe_root.offset_bottom, 0.0, "Portrait safe_root applies bottom home-bar inset")
	var tsbs = h.find_nodes_of_type(hud.get("mobile_pad"), "TouchScreenButton")
	h.assert_ge(float(tsbs.size()), 4.0, "TouchScreenButtons active in portrait viewport")
	var b_right: TouchScreenButton = h.find_touch_button(hud, "btn_right", "move_right")
	h.assert_not_null(b_right, "TouchScreenButton btn_right exists in portrait")
	h.assert_true(b_right.is_visible_in_tree(), "btn_right visible in portrait")
	var x0 := float(defne.get("position").x)
	var pos_r: Vector2 = h.get_touch_button_hit_pos(b_right)
	h.send_touch_event(0, true, pos_r)
	await h.step_physics(0.15)
	h.assert_true(Input.is_action_pressed("move_right"), "Portrait TouchScreenButton press activates move_right")
	h.assert_gt(float(defne.get("position").x), x0 + 5.0, "Portrait TouchScreenButton moves Defne right")
	h.send_touch_event(0, false, pos_r)
	await h.step_frames(2)
	h.assert_false(Input.is_action_pressed("move_right"), "Portrait TouchScreenButton release clears move_right")
	win.size = orig
	await h.step_frames(1)

func _t3_pw_23(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "tutorial_seen": false})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I for onboarding hints")
	var hud = h.get_hud()
	var gs = h.get_game_state()
	var hint_ui: Variant = hud.get("hint_panel")
	h.assert_not_null(hint_ui, "Onboarding hint_panel exists for first 30s (F21)")
	h.assert_ne(gs.get("tutorial_seen"), null, "GameState tracks tutorial_seen (F21)")
	h.assert_false(bool(gs.get("tutorial_seen")), "tutorial_seen starts false")
	h.assert_true(bool(hint_ui.get("visible")), "Onboarding hint_panel is visible before whistle + jump")
	h.assert_gt(float(hud.get("_hint_timer")), 20.0, "Onboarding hint timer starts ~30s")
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_true(bool(hint_ui.get("visible")), "Hint stays visible until jump also executes")
	await h.tap_action("jump", 3)
	await h.step_physics(0.25)
	var dismissed: bool = await h.wait_until(func(): return not bool(hint_ui.get("visible")), 1.5)
	h.assert_true(dismissed, "Executing whistle + jump dismisses onboarding hints cleanly (F21)")
	h.assert_true(bool(gs.get("tutorial_seen")), "Completing whistle + jump persists tutorial_seen = true (F21)")

func _t3_pw_24(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": false, "lang": "tr"})
	await h.boot_main()
	var gs = h.get_game_state()
	gs.set("prologue_seen", true)
	gs.set("tutorial_seen", true)
	gs.set("lang", "en")
	gs.set("muted", true)
	gs.set("full_unlocked", true)
	gs.call("mark_chapter_completed", 0)
	gs.call("mark_moment", "zeytinlik", "ch1_embers")
	gs.call("mark_light", "zeytinlik", "c1_f1")
	gs.call("save_data")
	await h.teardown_main()
	h.assert_true(FileAccess.file_exists("user://lanternbound_save.json"), "Save file exists on disk")
	# Wipe in-memory GameState to defaults WITHOUT saving to prove disk round-trip
	gs.set("current_chapter", 0)
	(gs.get("completed_chapters") as Array).clear()
	gs.set("discovered_moments", {})
	gs.set("collected_lights", {})
	gs.set("full_unlocked", false)
	gs.set("muted", false)
	gs.set("lang", "tr")
	gs.set("prologue_seen", false)
	gs.set("tutorial_seen", false)
	gs.call("load_data")
	await h.boot_main()
	var gs2 = h.get_game_state()
	h.assert_true(bool(gs2.get("prologue_seen")), "prologue_seen reloaded from disk")
	h.assert_true(bool(gs2.get("tutorial_seen")), "tutorial_seen reloaded from disk")
	h.assert_eq(String(gs2.get("lang")), "en", "lang reloaded from disk")
	h.assert_true(bool(gs2.get("muted")), "muted reloaded from disk")
	h.assert_true(bool(gs2.get("full_unlocked")), "full_unlocked reloaded from disk")
	h.assert_eq(int(gs2.get("current_chapter")), 1, "current_chapter == 1 reloaded from disk")
	h.assert_true((gs2.get("completed_chapters") as Array).has(0), "completed_chapters.has(0) reloaded from disk")
	h.assert_true(bool(gs2.call("has_moment", "zeytinlik", "ch1_embers")), "discovered_moments reloaded from disk")
	h.assert_true(bool(gs2.call("has_light", "zeytinlik", "c1_f1")), "collected_lights reloaded from disk")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Rebooted main loads Ch II turkuaz")
	h.assert_true(bool(h.get_audio().get("_muted")), "Rebooted Audio honors reloaded muted state")
	h.assert_eq(String(h.get_hud().get("title_btn_play").get("text")), "Continue Journey", "Rebooted title reflects EN + saved progression")

func _t3_pw_25(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "story"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Story")
	var m = h.get_main()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	var ch0: Dictionary = m.get("chapter")
	m.set("warmth", 25.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_eq(float(m.get("warmth")), 18.0, "Story retains soft 18.0 warmth floor")
	h.assert_true(await h.defeat_all_chapter_encounters(ch0, true), "Win Ch I encounters with parry in Story")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch I completes in Story mode")
	h.assert_ge(int(gs.call("get_chapter_stars", "zeytinlik")), 2, "0-KO Story clear awards >= 2 stars")
	h.assert_true(bool(hud.get("end_stars_lbl").get("visible")), "End Banner displays stars")

func _t3_pw_26(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Challenge")
	var m = h.get_main()
	var gs = h.get_game_state()
	var ch0: Dictionary = m.get("chapter")
	h.place_defne_at_world_x(h.get_checkpoint_x(ch0, 0))
	await h.step_physics(0.1)
	h.place_defne_at_world_x(h.get_checkpoint_x(ch0, 1))
	await h.step_physics(0.1)
	h.assert_eq(String(m.get("active_checkpoint_id")), "ch1_cp2", "CP #2 active")
	m.set("warmth", 5.0)
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "KO respawn finishes")
	h.assert_eq(int(m.get("knockout_count")), 1, "KO count == 1")
	h.assert_eq(float(m.get("warmth")), 80.0, "Respawn at CP #2 with 80 warmth")
	h.assert_le(absf(float(h.get_defne().call("get_progress_x")) - h.get_checkpoint_x(ch0, 1)), 2.5, "Respawned at CP #2")
	h.assert_true(await h.defeat_all_chapter_encounters(ch0, true), "Win Ch I encounters after KO")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_lt(int(gs.call("get_chapter_stars", "zeytinlik")), 3, "KO > 0 prevents 3-star rating")

func _t3_pw_27(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var w = h.get_world()
	var gs = h.get_game_state()
	var ch0: Dictionary = m.get("chapter")
	m.set("bond", 76.0)
	await h.step_physics(0.1)
	h.assert_true(bool(h.get_defne().get("bond_aura_active")), "Bond aura active >= 75%")
	var sw: Dictionary = (ch0.get("switches", []) as Array)[0]
	h.place_defne_at_world_x(float(sw.get("x", 100.0)))
	await h.step_frames(2)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_false(bool(w.call("is_gate_blocking", float(sw.get("gate_x", 114.0)))), "Whistle activates switch & opens gate")
	# Cooldown blocks immediate re-whistle
	h.place_defne_at_world_x(h.get_hazard_x(ch0, "h1_b1") - 3.0)
	await h.tap_action("whistle", 2)
	h.assert_false((m.get("cleared_hazards") as Array).has("h1_b1"), "3.5s whistle cooldown blocks immediate hazard clear")
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 2)
	h.assert_true((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle clears hazard after 3.5s cooldown")
	# Discover ch1_secret
	var s1_x: float = h.get_moment_x(ch0, "ch1_secret")
	var top_l: Dictionary = (ch0.get("ledges", []) as Array)[4]
	var gy := float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", s1_x))
	h.get_defne().set("position", Vector2(s1_x * 64.0, gy - float(top_l.get("h", 2.95)) * 64.0 - 12.0))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	h.assert_true(bool(gs.call("has_moment", "zeytinlik", "ch1_secret")), "ch1_secret discovered")

func _t3_pw_28(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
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
	h.assert_eq(float(m.get("warmth")), 100.0, "Wave-Hop clears reef")
	h.place_defne_at_world_x(112.0)
	await h.step_physics(0.1)
	h.assert_ne(float(h.get_defne().get("external_push_x")), 0.0, "Current pushes boat in cur2_1")
	await h.tap_action("whistle", 2)
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 2)
	h.assert_ge(int(w.get("_dolphin_chain_count")), 2, "Dolphin chain reached >= 2")
	h.assert_true(await h.defeat_all_chapter_encounters(ch1, true), "Defeat Ch II skirmish + Anafor boss with parry")

func _t3_pw_29(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var m = h.get_main()
	var defne = h.get_defne()
	var ch2: Dictionary = m.get("chapter")
	var th: Dictionary = (ch2.get("thermals", []) as Array)[0]
	defne.set("altitude", 0.35)
	h.place_defne_at_world_x(float(th.get("x", 46.0)))
	await h.step_physics(0.45)
	h.assert_gt(float(defne.get("altitude")), 0.40, "Thermal updraft lifts balloon")
	var ring: Dictionary = h.get_collectible(ch2, "c3_w1")
	defne.set("altitude", 0.25)
	h.place_defne_at_world_x(float(ring.get("x", 30.0)))
	await h.step_physics(0.2)
	h.assert_gt(float(defne.get("wind_boost_timer")), 0.0, "Wind-ring activates speed boost")
	defne.set("altitude", 0.12)
	h.place_defne_at_world_x(h.get_hazard_x(ch2, "h3_g1"))
	await h.step_physics(0.25)
	h.assert_lt(float(m.get("warmth")), 100.0, "Storm cloud damages balloon")
	h.assert_true(await h.defeat_all_chapter_encounters(ch2, true), "Defeat Ch III skirmish + Bora accel_bar boss with parry")

func _t3_pw_30(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV")
	var m = h.get_main()
	var w = h.get_world()
	var defne = h.get_defne()
	var ch3: Dictionary = m.get("chapter")
	w.set("_lodos_timer", 5.8)
	h.place_defne_at_world_x(60.0)
	await h.step_physics(0.1)
	h.assert_lt(float(defne.get("external_push_x")), -50.0, "Exposed Lodos gust pushes Defne")
	await h.tap_action("whistle", 2)
	await h.step_physics(0.1)
	h.assert_eq(float(defne.get("external_push_x")), 0.0, "Poyraz brace negates Lodos gust push")
	h.assert_true(await h.defeat_all_chapter_encounters(ch3, true), "Defeat Ch IV skirmish + double_strike boss")

func _t3_pw_31(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V")
	var m = h.get_main()
	var w = h.get_world()
	var ch4: Dictionary = m.get("chapter")
	var gap: Dictionary = (ch4.get("gaps", []) as Array)[0]
	h.place_defne_at_world_x(float(gap.get("x_start", 22.8)) - 0.6)
	h.press_action("move_right")
	await h.step_physics(0.1)
	await h.tap_action("jump", 3)
	await h.step_physics(0.85)
	h.release_action("move_right")
	h.assert_gt(float(h.get_defne().call("get_progress_x")), float(gap.get("x_end", 25.4)), "Jumped cleanly across carriage gap")
	h.assert_eq(float(m.get("warmth")), 100.0, "Zero warmth lost jumping carriage gap")
	var tz: Dictionary = (ch4.get("dark_tunnels", []) as Array)[0]
	h.place_defne_at_world_x((float(tz.get("x_start", 88.0)) + float(tz.get("x_end", 128.0))) * 0.5)
	await h.step_frames(2)
	h.assert_true(bool((w.get("_tunnel_rect") as ColorRect).visible), "Dark tunnel active")
	# Test Echo mimic repeat vs alternate on Ch V boss
	var battle = h.get_battle()
	battle.call("start_encounter", h.get_boss_encounter(ch4), 100.0, 35.0, String(ch4["bg"]))
	await h.step_frames(2)
	for _i in range(2):
		h.tap_control(battle.get("actions_grid").get_child(0))
		await h.step_frames(2)
		battle.set("timing_pos", 0.5)
		h.tap_control(battle.get("timing_btn"))
		h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 4.0), "Echo turn resolves")
	h.assert_true(bool(battle.get("_echo_empowered")), "Repeating beam empowers Echo mimic")
	h.tap_control(battle.get("actions_grid").get_child(1)) # alternate to bark
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 4.0), "Alternating action turn resolves")
	h.assert_false(bool(battle.get("_echo_empowered")), "Alternating clears Echo mimic empowerment")

func _t3_pw_32(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI")
	var m = h.get_main()
	var w = h.get_world()
	var ch5: Dictionary = m.get("chapter")
	# Wrong ritual -> valid ritual
	h.place_defne_at_world_x(h.get_moment_x(ch5, "ch6_lantern2"))
	await h.tap_action("interact", 2)
	h.assert_eq(int(m.get("ritual_step")), 0, "Wrong ritual resets to 0")
	for lid in ch5.get("ritual_order", []):
		h.place_defne_at_world_x(h.get_moment_x(ch5, String(lid)))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
	h.assert_eq(int(m.get("ritual_step")), 4, "4-lantern ritual completed")
	# Phase 2 Boss Enrage
	var battle = h.get_battle()
	h.place_defne_at_world_x(h.get_encounter_x(ch5, "enc_ch6_night"))
	await h.step_physics(0.15)
	h.assert_true(bool(battle.get("visible")), "Final boss battle opens")
	battle.set("enemy_hp", 68)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 4.0), "Phase 2 trigger turn resolves")
	h.assert_true(bool(battle.get("_phase2_triggered")), "Phase 2 Enrage active")
	h.assert_true(await h.fight_battle_to_win(24, true), "Win 2-phase Final Boss with parry")

func _t3_pw_33(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr", "completed_chapters": [0], "chapter_stars": {"zeytinlik": 3}})
	await h.boot_main()
	var hud = h.get_hud()
	var battle = h.get_battle()
	var tbtn = h.get_title_difficulty_button(hud)
	h.assert_contains(String(tbtn.get("text")), "Macera", "Title difficulty TR")
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_contains(String(tbtn.get("text")), "Challenge", "Title difficulty live EN")
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	h.tap_control(h.get_pause_button(hud))
	await h.step_frames(2)
	var pbtn = h.get_pause_difficulty_button(hud)
	h.assert_contains(String(pbtn.get("text")), "Challenge", "Pause difficulty EN")
	h.tap_control(hud.get("btn_pause_lang"))
	await h.step_frames(2)
	h.assert_contains(String(pbtn.get("text")), "Macera", "Pause difficulty live TR")
	h.tap_control(h.get_pause_resume_button(hud))
	await h.step_frames(2)
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.assert_eq(String(battle.get("parry_btn").get("text")), h.tr_text("battle.parry_prompt"), "Parry button starts TR")
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_eq(String(battle.get("parry_btn").get("text")), h.tr_text("battle.parry_prompt"), "Parry button refreshes live EN")
	battle.set("visible", false)
	hud.call("show_end_banner", ch0, 3, {"lights": 11, "total_lights": 11, "moments": 4, "total_moments": 4, "knockouts": 0})
	await h.step_frames(2)
	h.assert_contains(String(hud.get("end_stars_lbl").get("text")), h.tr_text("stars.summary"), "End stars refreshed EN")

func _t3_pw_34(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var gs = h.get_game_state()
	gs.call("set_difficulty", "story")
	gs.call("record_chapter_stars", "zeytinlik", 3)
	gs.call("mark_moment", "zeytinlik", "ch1_secret")
	gs.call("mark_light", "zeytinlik", "c1_f3")
	gs.call("save_data")
	await h.teardown_main()
	gs.set("difficulty", "challenge")
	gs.set("chapter_stars", {})
	gs.set("discovered_moments", {})
	gs.set("collected_lights", {})
	gs.call("load_data")
	await h.boot_main()
	var gs2 = h.get_game_state()
	h.assert_eq(String(gs2.get("difficulty")), "story", "difficulty persisted across reboot")
	h.assert_eq(int(gs2.call("get_chapter_stars", "zeytinlik")), 3, "chapter_stars persisted across reboot")
	h.assert_true(bool(gs2.call("has_moment", "zeytinlik", "ch1_secret")), "ch1_secret persisted across reboot")
	h.assert_true(bool(gs2.call("has_light", "zeytinlik", "c1_f3")), "collected_lights persisted across reboot")

