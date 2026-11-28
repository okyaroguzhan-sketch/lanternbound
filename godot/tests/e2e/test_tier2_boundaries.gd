extends RefCounted

# Tier 2: Boundary & Corner Cases (73 cases across all feature areas).

func get_case_defs() -> Array[Dictionary]:
	return [
		# Area 1: Ch II Replay Soft-Lock & Boat Boundaries (5)
		{"id": "T2_CH2_01", "title": "Ch II 2nd playthrough resets per-run buoys even when GameState.has_moment is true", "fn": Callable(self, "_t2_ch2_01")},
		{"id": "T2_CH2_02", "title": "Ch II end gate blocks completion when only 2/3 buoys are lit", "fn": Callable(self, "_t2_ch2_02")},
		{"id": "T2_CH2_03", "title": "Ch II end gate blocks completion when 3/3 buoys lit until skirmish and boss are defeated", "fn": Callable(self, "_t2_ch2_03")},
		{"id": "T2_CH2_04", "title": "Ch II buoy props start unlit on 2nd entry and mark lit on per-run interact", "fn": Callable(self, "_t2_ch2_04")},
		{"id": "T2_CH2_05", "title": "Ch II boat clamps horizontal position at [32.0, length*64] and omits duplicate oar", "fn": Callable(self, "_t2_ch2_05")},

		# Area 2: Interaction, pet_cooldown & digSpot Boundaries (5)
		{"id": "T2_INT_01", "title": "pet_cooldown enforces 10s guard inside _on_interact against infinite warmth/bond spam", "fn": Callable(self, "_t2_int_01")},
		{"id": "T2_INT_02", "title": "Petting Poyraz succeeds again once pet_cooldown reaches 0", "fn": Callable(self, "_t2_int_02")},
		{"id": "T2_INT_03", "title": "Interacting when Poyraz is beyond 160 px distance does not trigger pet boost", "fn": Callable(self, "_t2_int_03")},
		{"id": "T2_INT_04", "title": "Walking over digSpot or whistling far away does not collect c1_d1", "fn": Callable(self, "_t2_int_04")},
		{"id": "T2_INT_05", "title": "Whistling twice on same digSpot (after cooldown) does not double-grant light/bond", "fn": Callable(self, "_t2_int_05")},

		# Area 3: Balloon Altitude & Boss Intercept Boundaries (5)
		{"id": "T2_BAL_01", "title": "Balloon altitude clamps at lower bound 0.08 under sustained move_down", "fn": Callable(self, "_t2_bal_01")},
		{"id": "T2_BAL_02", "title": "Balloon altitude clamps at upper bound 0.95 under sustained move_up/jump", "fn": Callable(self, "_t2_bal_02")},
		{"id": "T2_BAL_03", "title": "Balloon at extreme high altitude (0.95) still triggers enc_ch3_gale", "fn": Callable(self, "_t2_bal_03")},
		{"id": "T2_BAL_04", "title": "Balloon at extreme low altitude (0.08) still triggers enc_ch3_gale", "fn": Callable(self, "_t2_bal_04")},
		{"id": "T2_BAL_05", "title": "Balloon vertical hitbox covers hero_balloon.png visual envelope", "fn": Callable(self, "_t2_bal_05")},

		# Area 4: Final Lantern Gates & Duplicate slide_id Boundaries (5)
		{"id": "T2_GATE_01", "title": "Ch IV end gate blocks finish if enc_ch4_tempest defeated but ch4_fresnel unlit", "fn": Callable(self, "_t2_gate_01")},
		{"id": "T2_GATE_02", "title": "Ch V end gate blocks finish if enc_ch5_echo defeated but ch5_whistle unlit", "fn": Callable(self, "_t2_gate_02")},
		{"id": "T2_GATE_03", "title": "Ch VI end gate blocks finish if enc_ch6_night defeated but ch6_home unlit", "fn": Callable(self, "_t2_gate_03")},
		{"id": "T2_GATE_04", "title": "No chapter reuses identical slide_id between encounter victory and final moment (Ch II, IV, VI)", "fn": Callable(self, "_t2_gate_04")},
		{"id": "T2_GATE_05", "title": "Completing Ch VI clamps GameState.current_chapter <= 5", "fn": Callable(self, "_t2_gate_05")},

		# Area 5: Battle Shield, Hit-Stop, Shelter Stall & Retry Boundaries (6)
		{"id": "T2_BAT_01", "title": "enemy_shield absorbs beam/combo damage properly instead of zeroing shield before hit", "fn": Callable(self, "_t2_bat_01")},
		{"id": "T2_BAT_02", "title": "Repeated shelter spam has anti-infinite-stall guard (diminishing heal/guard or cooldown)", "fn": Callable(self, "_t2_bat_02")},
		{"id": "T2_BAT_03", "title": "btn_retry scales fairly from entry warmth/bond rather than granting free 100/75 exploit", "fn": Callable(self, "_t2_bat_03")},
		{"id": "T2_BAT_04", "title": "Enemy hit awaits _hit_stop cleanly and never leaves BattleState stuck in ANIMATING", "fn": Callable(self, "_t2_bat_04")},
		{"id": "T2_BAT_05", "title": "Combo remains disabled and KEY_4 is ignored when bond_charges is 0, 1, or 2", "fn": Callable(self, "_t2_bat_05")},
		{"id": "T2_BAT_06", "title": "Timing bar auto-confirms cleanly at 2.2s timeout without freezing battle", "fn": Callable(self, "_t2_bat_06")},

		# Area 6: Multi-Touch & Stuck Input Release Boundaries (5)
		{"id": "T2_INP_01", "title": "Opening BattleOverlay while move_right is held releases all movement actions", "fn": Callable(self, "_t2_inp_01")},
		{"id": "T2_INP_02", "title": "Opening StorybookOverlay or Pause while move_left/jump held calls release_all_inputs", "fn": Callable(self, "_t2_inp_02")},
		{"id": "T2_INP_03", "title": "Simultaneous multi-touch (move_right index=0 + jump index=1) works concurrently", "fn": Callable(self, "_t2_inp_03")},
		{"id": "T2_INP_04", "title": "Touch release outside button bounds does not leave move_left/move_right stuck", "fn": Callable(self, "_t2_inp_04")},
		{"id": "T2_INP_05", "title": "Returning to Title or ending chapter releases inputs and sets defne.paused=true", "fn": Callable(self, "_t2_inp_05")},

		# Area 7: Save Corruption, Locale Fallback & Missing Asset Boundaries (6)
		{"id": "T2_SAV_01", "title": "Malformed JSON in lanternbound_save.json recovers cleanly to valid defaults", "fn": Callable(self, "_t2_sav_01")},
		{"id": "T2_SAV_02", "title": "Empty string or JSON array in save file recovers without script errors", "fn": Callable(self, "_t2_sav_02")},
		{"id": "T2_SAV_03", "title": "Out-of-range current_chapter (-5 or 99) clamps safely inside [0, 5]", "fn": Callable(self, "_t2_sav_03")},
		{"id": "T2_SAV_04", "title": "Missing save file selects startup lang from OS.get_locale_language()", "fn": Callable(self, "_t2_sav_04")},
		{"id": "T2_SAV_05", "title": "Unknown slide_id and unknown i18n key fall back gracefully without null texture", "fn": Callable(self, "_t2_sav_05")},
		{"id": "T2_SAV_06", "title": "StoreService offline/no-native-billing purchase & restore fail honestly without silent unlock", "fn": Callable(self, "_t2_sav_06")},

		# Area 8: Defne Rig Pivots, Ledge Bounds, Viewport Fonts & Festival Scaling (7)
		{"id": "T2_RIG_01", "title": "Defne lantern is parented under arm hand pivot (not floating directly on visual_root)", "fn": Callable(self, "_t2_rig_01")},
		{"id": "T2_RIG_02", "title": "Defne leg and scarf use joint pivots and head/arm animate during walk", "fn": Callable(self, "_t2_rig_02")},
		{"id": "T2_RIG_03", "title": "Ledge collision surface and width match visual stone_wall.png within <= 8 px", "fn": Callable(self, "_t2_rig_03")},
		{"id": "T2_RIG_04", "title": "Small viewport (640x360) and portrait (390x844) keep UI font sizes >= 16 px", "fn": Callable(self, "_t2_rig_04")},
		{"id": "T2_RIG_05", "title": "Simulated notch safe-area margins keep HUD/top-right controls inside safe rect", "fn": Callable(self, "_t2_rig_05")},
		{"id": "T2_RIG_06", "title": "Ch VI warm_festival denominator matches actual festival lantern count in chapter", "fn": Callable(self, "_t2_rig_06")},
		{"id": "T2_RIG_07", "title": "Repeated bramble hits respect hit_cooldown=1.4s in Challenge (<18) and Story (18.0 floor)", "fn": Callable(self, "_t2_rig_07")},

		# Area 9: Pause, Android Back, Background Lifecycle & Orphan Cleanup (6)
		{"id": "T2_LIF_01", "title": "NOTIFICATION_WM_GO_BACK_REQUEST opens Pause or closes active modal cleanly", "fn": Callable(self, "_t2_lif_01")},
		{"id": "T2_LIF_02", "title": "NOTIFICATION_APPLICATION_PAUSED pauses gameplay and Audio without crashes", "fn": Callable(self, "_t2_lif_02")},
		{"id": "T2_LIF_03", "title": "Pause Resume restores defne.paused=false and Audio playback", "fn": Callable(self, "_t2_lif_03")},
		{"id": "T2_LIF_04", "title": "Rapid chapter switching (0->1->2->0->2) leaves 0 orphan nodes", "fn": Callable(self, "_t2_lif_04")},
		{"id": "T2_LIF_05", "title": "Audio mute flag persists across full Main scene reload", "fn": Callable(self, "_t2_lif_05")},
		{"id": "T2_LIF_06", "title": "StorybookOverlay hides btn_skip on 1-slide story popups and shows on multi-slide", "fn": Callable(self, "_t2_lif_06")},

		# Area 10: R1 Risk, Checkpoint, Whistle Cooldown & Bond Aura Boundaries (6)
		{"id": "T2_R1_01", "title": "Warmth 0.1 stays alive vs <= 0.0 triggers KO & checkpoint respawn at 80.0", "fn": Callable(self, "_t2_r1_01")},
		{"id": "T2_R1_02", "title": "Two consecutive KOs increment knockout_count (1->2) and CP #2 overrides CP #1", "fn": Callable(self, "_t2_r1_02")},
		{"id": "T2_R1_03", "title": "Whistle cooldown boundary rejects at 0.1s and 3.3s, accepts at >= 3.5s", "fn": Callable(self, "_t2_r1_03")},
		{"id": "T2_R1_04", "title": "Bond aura boundary inactive at 74.9, active at 75.0, deactivates below 75.0", "fn": Callable(self, "_t2_r1_04")},
		{"id": "T2_R1_05", "title": "Re-touching an already-lit checkpoint is idempotent", "fn": Callable(self, "_t2_r1_05")},
		{"id": "T2_R1_06", "title": "Post-respawn hit_cooldown prevents immediate double-KO after respawn", "fn": Callable(self, "_t2_r1_06")},

		# Area 11: R2 Chapter Mechanics & Negative Puzzle Boundaries (6)
		{"id": "T2_R2_01", "title": "Ch I stone gate blocks at gate_x before switch and opens immediately on activate_switch", "fn": Callable(self, "_t2_r2_01")},
		{"id": "T2_R2_02", "title": "Ch II Wave-Hop boundary: sea-level boat takes reef hit vs apex clears jumpable reef", "fn": Callable(self, "_t2_r2_02")},
		{"id": "T2_R2_03", "title": "Ch III Thermal boundary: lift > 0 inside width, 0 outside, altitude clamped <= 0.95", "fn": Callable(self, "_t2_r2_03")},
		{"id": "T2_R2_04", "title": "Ch IV Lodos boundary: sheltered/braced has 0 push vs exposed; brace outside gust safe", "fn": Callable(self, "_t2_r2_04")},
		{"id": "T2_R2_05", "title": "Ch V carriage gap rescue and dark tunnel bounds (outside=0 darkness, low warmth narrows cone)", "fn": Callable(self, "_t2_r2_05")},
		{"id": "T2_R2_06", "title": "Ch VI out-of-order ritual rejection does not soft-lock subsequent [1..4] completion", "fn": Callable(self, "_t2_r2_06")},

		# Area 12: R3 Parry, Spirit Mechanics & Skirmish Boundaries (6)
		{"id": "T2_R3_01", "title": "Early or late parry input grants no bonus and never freezes battle", "fn": Callable(self, "_t2_r3_01")},
		{"id": "T2_R3_02", "title": "Parry timeout (zero input) resolves cleanly in <= 4.0s without wedging state", "fn": Callable(self, "_t2_r3_02")},
		{"id": "T2_R3_03", "title": "Parry at bond_charges==3 caps at 3 and counter-spark respects enemy_shield", "fn": Callable(self, "_t2_r3_03")},
		{"id": "T2_R3_04", "title": "Ch VI Phase 2 boundary: 51% HP stays Phase 1, <= 50% triggers Phase 2 once", "fn": Callable(self, "_t2_r3_04")},
		{"id": "T2_R3_05", "title": "Story vs Challenge combat scaling widens timing bands and reduces enemy damage", "fn": Callable(self, "_t2_r3_05")},
		{"id": "T2_R3_06", "title": "Defeating mid-chapter skirmish alone does NOT unlock chapter exit gate", "fn": Callable(self, "_t2_r3_06")},

		# Area 13: R4 Stars, 5-Viewport HUD, PointLight2D Budget & Teardown Safety (5)
		{"id": "T2_R4_01", "title": "record_chapter_stars keeps highest star score (max(3,1)==3) and clamps [0,3]", "fn": Callable(self, "_t2_r4_01")},
		{"id": "T2_R4_02", "title": "5-viewport HUD overlap & >=16px font check with R1-R4 widgets active", "fn": Callable(self, "_t2_r4_02")},
		{"id": "T2_R4_03", "title": "PointLight2D budget (<=3 Ch I, <=8 Ch II-VI) holds with all checkpoints & lanterns lit", "fn": Callable(self, "_t2_r4_03")},
		{"id": "T2_R4_04", "title": "Backward compatibility of 8-arg update_hud and 1-arg show_end_banner", "fn": Callable(self, "_t2_r4_04")},
		{"id": "T2_R4_05", "title": "Teardown/reload mid-parry or mid-KO respawn leaves 0 orphan nodes & no stale mutations", "fn": Callable(self, "_t2_r4_05")},
	]

func run(h: Variant, filter: String = "") -> void:
	for c in get_case_defs():
		var cid := String(c["id"])
		var title := String(c["title"])
		if filter != "" and not cid.to_lower().contains(filter.to_lower()) and not title.to_lower().contains(filter.to_lower()):
			continue
		await h.run_case(2, cid, title, c["fn"])

# ---------------------------------------------------------------------------
# Area 1: Ch II Replay & Boat Boundaries
# ---------------------------------------------------------------------------

func _t2_ch2_01(h: Variant) -> void:
	# Simulate a save where Ch II moments were ALREADY discovered in playthrough 1!
	h.reset_clean_save({
		"prologue_seen": true,
		"current_chapter": 1,
		"completed_chapters": [0, 1],
		"discovered_moments": {"turkuaz": ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3", "ch2_waterHand"]},
	})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II on 2nd playthrough")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(int(m.get("mission_done")), 0, "Replay starts with mission_done == 0")
	await h.light_required_moments(ch)
	h.assert_eq(int(m.get("mission_done")), 3, "On Ch II 2nd playthrough, all 3 buoys MUST still be lightable (F1)")

func _t2_ch2_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	# Light only n-1 buoys, defeat all encounters, try to exit
	var req: Array = ch.get("required_moments", [])
	for i in range(maxi(0, req.size() - 1)):
		h.place_defne_at_world_x(h.get_moment_x(ch, String(req[i])))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.dismiss_storybook_if_open()
	h.assert_true(await h.defeat_all_chapter_encounters(ch), "Ch II encounters defeated")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch II cannot end with only 2/3 buoys lit")

func _t2_ch2_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	await h.light_required_moments(ch)
	h.assert_eq(int(m.get("mission_done")), 3, "Lighting all 3 buoys brings mission_done to 3 before encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch II cannot end without defeating encounters")
	# Defeat skirmish only -> still blocks!
	var sk: Dictionary = h.get_skirmish_encounter(ch)
	if not sk.is_empty():
		h.place_defne_at_world_x(float(sk.get("at", sk.get("x", 0.0))))
		await h.step_physics(0.15)
		h.assert_true(await h.fight_battle_to_win(), "Skirmish won")
		h.place_defne_at_world_x(h.get_chapter_end_x(ch))
		await h.step_frames(3)
		h.assert_false(bool(m.get("chapter_ended")), "Ch II cannot end after skirmish alone while boss undefeated")
	# Now defeat enc_ch2_squall and verify end gate opens cleanly
	h.assert_true(await h.defeat_all_chapter_encounters(ch), "enc_ch2_squall battle won")
	h.assert_true((m.get("defeated_encounters") as Array).has("enc_ch2_squall"), "enc_ch2_squall recorded defeated")
	h.assert_eq(int(m.get("mission_done")), int(m.get("mission_total")), "3/3 buoys + all encounters completes mission_done == mission_total")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch II ends once 3/3 buoys lit and all encounters defeated")

func _t2_ch2_04(h: Variant) -> void:
	h.reset_clean_save({
		"prologue_seen": true,
		"current_chapter": 1,
		"completed_chapters": [0],
		"discovered_moments": {"turkuaz": ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"]},
	})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II on 2nd playthrough")
	var w = h.get_world()
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_has_method(w, "mark_moment_lit", "ChapterWorld.mark_moment_lit exists for per-run buoy visuals (F1)")
	var mv: Dictionary = w.get("moment_visuals")
	h.assert_true(mv.has("ch2_buoy1"), "moment_visuals tracks ch2_buoy1 runtime state (F1)")
	if mv.has("ch2_buoy1"):
		var entry_before: Dictionary = mv["ch2_buoy1"]
		h.assert_false(bool(entry_before.get("lit", true)), "Buoy starts unlit in per-run world on Ch II replay")
		var le_before: Dictionary = entry_before.get("light_entry", {})
		h.assert_false(bool(le_before.get("enabled", true)), "Buoy light_entry starts disabled on Ch II replay")
		var pl_before: PointLight2D = le_before.get("light")
		h.assert_not_null(pl_before, "Buoy PointLight2D exists")
		if pl_before != null:
			h.assert_false(pl_before.enabled, "Buoy PointLight2D starts disabled on Ch II replay")
		var halo_before: Sprite2D = entry_before.get("halo")
		if halo_before != null:
			h.assert_le(halo_before.modulate.a, 0.05, "Buoy halo alpha starts unlit on Ch II replay")
		h.place_defne_at_world_x(h.get_moment_x(ch, "ch2_buoy1"))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
		await h.dismiss_storybook_if_open()
		var entry_after: Dictionary = (w.get("moment_visuals") as Dictionary)["ch2_buoy1"]
		h.assert_true(bool(entry_after.get("lit", false)), "Buoy marked lit in world after interact")
		h.assert_true(bool((entry_after.get("light_entry", {}) as Dictionary).get("enabled", false)), "Buoy light_entry enabled after interact")
		if pl_before != null:
			h.assert_true(pl_before.enabled, "Buoy PointLight2D enabled after interact")
		if halo_before != null:
			h.assert_ge(halo_before.modulate.a, 0.4, "Buoy halo illuminates after interact")
		# Verify buoy visual resets again on subsequent replay
		h.assert_true(await h.enter_chapter_via_ui(1), "Re-enter Ch II to verify buoy visual reset")
		var mv2: Dictionary = h.get_world().get("moment_visuals")
		h.assert_true(mv2.has("ch2_buoy1"), "ch2_buoy1 present on subsequent replay")
		if mv2.has("ch2_buoy1"):
			h.assert_false(bool((mv2["ch2_buoy1"] as Dictionary).get("lit", true)), "Buoy visual resets to unlit on subsequent replay")

func _t2_ch2_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var defne = h.get_defne()
	h.assert_null(defne.get("boat_oar"), "No duplicate Polygon2D boat_oar in Ch II (F8)")
	h.press_action("move_left")
	await h.step_physics(0.8)
	h.release_action("move_left")
	var left_x := float(defne.get("position").x)
	h.assert_ge(left_x, 32.0, "Boat position.x clamped >= 32.0")
	h.assert_le(left_x, 33.0, "Boat reached lower horizontal clamp boundary (32.0)")
	var max_px := float(defne.get("chapter_length")) * 64.0
	defne.set("position", Vector2(max_px - 24.0, 530.0))
	defne.set("velocity", Vector2.ZERO)
	h.press_action("move_right")
	await h.step_physics(0.8)
	h.release_action("move_right")
	var end_x := float(defne.get("position").x)
	h.assert_le(end_x, max_px, "Boat position.x clamped <= length*64.0")
	h.assert_ge(end_x, max_px - 1.0, "Boat reached upper horizontal clamp boundary (length*64.0)")

# ---------------------------------------------------------------------------
# Area 2: Interaction, pet_cooldown & digSpot Boundaries
# ---------------------------------------------------------------------------

func _t2_int_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	m.set("warmth", 60.0)
	m.set("bond", 35.0)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	var b1 = float(m.get("bond"))
	var w1 = float(m.get("warmth"))
	h.assert_gt(b1, 35.0, "First pet grants bond")
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_le(float(m.get("bond")), b1 + 0.1, "Second immediate pet must be blocked by pet_cooldown (F5)")
	h.assert_le(float(m.get("warmth")), w1 + 0.5, "Second immediate pet must not spam warmth (F5)")

func _t2_int_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	m.set("bond", 35.0)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	var b1 = float(m.get("bond"))
	# Simulate cooldown expiration
	m.set("pet_cooldown", 0.0)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_gt(float(m.get("bond")), b1, "Petting works again once pet_cooldown reaches 0")

func _t2_int_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var poyraz = h.get_poyraz()
	poyraz.set("position", Vector2(2000.0, 540.0))
	var b0 = float(m.get("bond"))
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_eq(float(m.get("bond")), b0, "Petting outside 160px does not grant bond")

func _t2_int_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var gs = h.get_game_state()
	var ch0: Dictionary = h.get_main().get("chapter")
	var d1_x := float(h.get_collectible(ch0, "c1_d1").get("x", 26.0))
	# Walk right onto c1_d1 without whistling
	h.place_defne_at_world_x(d1_x)
	await h.step_physics(0.3)
	h.assert_false(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "Walking over digSpot must not auto-collect without Poyraz dig")
	# Whistle far away at x=5.0
	h.place_defne_at_world_x(5.0)
	await h.tap_action("whistle", 2)
	await h.step_physics(0.3)
	h.assert_false(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "Whistling far from digSpot must not collect c1_d1")

func _t2_int_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var gs = h.get_game_state()
	var ch0: Dictionary = m.get("chapter")
	var d1_x := float(h.get_collectible(ch0, "c1_d1").get("x", 26.0))
	h.place_defne_at_world_x(d1_x - 0.5)
	await h.tap_action("whistle", 3)
	await h.step_physics(0.8)
	var collected_first = bool(gs.call("has_light", "zeytinlik", "c1_d1"))
	h.assert_true(collected_first, "First whistle near c1_d1 collects digSpot")
	var b1 = float(m.get("bond"))
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 3)
	await h.step_physics(0.5)
	h.assert_eq(float(m.get("bond")), b1, "Repeating whistle on already-dug spot (off cooldown) does not double-grant bond")

# ---------------------------------------------------------------------------
# Area 3: Balloon Altitude & Boss Intercept Boundaries
# ---------------------------------------------------------------------------

func _t2_bal_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var defne = h.get_defne()
	defne.set("altitude", 0.12)
	h.press_action("move_down")
	await h.step_physics(0.8)
	h.release_action("move_down")
	h.assert_ge(float(defne.get("altitude")), 0.08, "Balloon altitude clamped >= 0.08")
	h.assert_le(float(defne.get("altitude")), 0.10, "Balloon altitude descends near 0.08 floor")

func _t2_bal_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var defne = h.get_defne()
	defne.set("altitude", 0.90)
	h.press_action("move_up")
	await h.step_physics(0.8)
	h.release_action("move_up")
	h.assert_le(float(defne.get("altitude")), 0.95, "Balloon altitude clamped <= 0.95")
	h.assert_ge(float(defne.get("altitude")), 0.93, "Balloon altitude rises to 0.95 ceiling")

func _t2_bal_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var defne = h.get_defne()
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var boss_x: float = h.get_encounter_x(ch, "enc_ch3_gale")
	defne.set("altitude", 0.95)
	h.place_defne_at_world_x(boss_x - 4.0)
	h.press_action("move_up")
	await h.step_physics(1.2)
	h.release_action("move_up")
	h.assert_true(bool(battle.get("visible")), "Balloon at max altitude 0.95 MUST NOT fly over enc_ch3_gale without triggering battle (F3)")

func _t2_bal_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var defne = h.get_defne()
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var boss_x: float = h.get_encounter_x(ch, "enc_ch3_gale")
	defne.set("altitude", 0.08)
	h.place_defne_at_world_x(boss_x - 4.0)
	h.press_action("move_down")
	h.press_action("move_right")
	await h.step_physics(2.0)
	h.release_action("move_down")
	h.release_action("move_right")
	h.assert_true(bool(battle.get("visible")), "Balloon at min altitude 0.08 MUST trigger enc_ch3_gale (F3)")

func _t2_bal_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var defne = h.get_defne()
	var shapes = h.find_nodes_of_type(defne, "CollisionShape2D")
	h.assert_gt(float(shapes.size()), 0.0, "Balloon has CollisionShape2D")
	if shapes.size() > 0:
		var cs := shapes[0] as CollisionShape2D
		h.assert_le(cs.position.y, -80.0, "CollisionShape2D aligned to balloon sprite center (F3)")
		if cs.shape is CapsuleShape2D:
			h.assert_ge((cs.shape as CapsuleShape2D).radius, 28.0, "Balloon collision radius matches basket/envelope width")
		elif cs.shape is RectangleShape2D:
			h.assert_ge((cs.shape as RectangleShape2D).size.x, 56.0, "Balloon rectangle collision covers sprite")

# ---------------------------------------------------------------------------
# Area 4: Final Lantern Gates & Duplicate slide_id Boundaries
# ---------------------------------------------------------------------------

func _t2_gate_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Ch IV encounters won")
	h.assert_true((m.get("defeated_encounters") as Array).has("enc_ch4_tempest"), "enc_ch4_tempest recorded defeated")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch IV must block completion when ch4_fresnel is unlit (F4)")

func _t2_gate_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Ch V encounters won")
	h.assert_true((m.get("defeated_encounters") as Array).has("enc_ch5_echo"), "enc_ch5_echo recorded defeated")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch V must block completion when ch5_whistle is unlit (F4)")

func _t2_gate_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI")
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Ch VI encounters won")
	h.assert_true((m.get("defeated_encounters") as Array).has("enc_ch6_night"), "enc_ch6_night recorded defeated")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch VI must block completion when ch6_home memorial lantern is unlit (F4)")

func _t2_gate_04(h: Variant) -> void:
	for ch in h.get_chapters():
		var cid = String(ch.get("id", ""))
		var used_slides := {}
		for enc in ch.get("encounters", []):
			var sid = String(enc.get("victory_slide_id", enc.get("slide_id", "")))
			if sid != "":
				h.assert_false(used_slides.has(sid), "Duplicate slide_id '%s' in chapter %s" % [sid, cid])
				used_slides[sid] = true
		for mom in ch.get("moments", []):
			var msid = String(mom.get("slide_id", ""))
			if msid != "":
				h.assert_false(used_slides.has(msid), "Moment slide_id '%s' duplicates encounter slide in chapter %s (F4)" % [msid, cid])
				used_slides[msid] = true

func _t2_gate_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	var gs = h.get_game_state()
	gs.call("mark_chapter_completed", 5)
	h.assert_le(int(gs.get("current_chapter")), 5, "current_chapter stays <= 5 after Ch VI completion")

# ---------------------------------------------------------------------------
# Area 5: Battle Shield, Hit-Stop, Shelter Stall & Retry Boundaries
# ---------------------------------------------------------------------------

func _t2_bat_01(h: Variant) -> void:
	# Opaque-box shield absorption math: enemy_shield=30 must absorb damage before enemy_hp drops
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	battle.set("enemy_shield", 30)
	var hp_before = int(battle.get("enemy_hp"))
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var ok: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 5.5)
	h.assert_true(ok, "Beam resolves against shielded enemy")
	h.assert_lt(int(battle.get("enemy_shield")), 30, "Beam reduces or breaks enemy_shield")
	h.assert_le(hp_before - int(battle.get("enemy_hp")), 10, "enemy_shield=30 must absorb beam damage before enemy HP loss (<= 10) (F15)")
	# Also verify combo shield absorption when bond_charges >= 3
	h.assert_eq(int(battle.get("state")), 0, "Battle returned to CHOOSE state for combo shield test")
	if int(battle.get("state")) == 0:
		battle.set("bond_charges", 3)
		battle.set("enemy_shield", 30)
		battle.set("enemy_hp", maxi(50, int(battle.get("enemy_hp"))))
		battle.call("_sync_ui", true)
		var combo_hp_before = int(battle.get("enemy_hp"))
		h.tap_control(battle.get("btn_combo"))
		await h.step_frames(2)
		battle.set("timing_pos", 0.25)
		h.tap_control(battle.get("timing_btn"))
		var ok_combo: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 5.5)
		h.assert_true(ok_combo, "Combo resolves against shielded enemy")
		h.assert_eq(int(battle.get("enemy_shield")), 0, "Combo breaks enemy_shield=30")
		h.assert_le(combo_hp_before - int(battle.get("enemy_hp")), 16, "enemy_shield=30 must absorb combo damage before enemy HP loss (<= 16) (F15)")

func _t2_bat_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 60.0, 0.0, String(ch0["bg"]))
	await h.step_frames(2)
	for _t in range(4):
		var ok: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
		if not ok or int(battle.get("state")) == 3:
			break
		h.tap_control(battle.get("actions_grid").get_child(2)) # shelter spam
		await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	# Consecutive shelter spam from 60 HP must NOT allow effortless net climb to >= 88 HP (F15)
	h.assert_lt(int(battle.get("player_hp")), 88, "Repeated shelter spam must have anti-infinite-stall limit (diminishing heal/guard or cooldown) (F15)")

func _t2_bat_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	# Enter with low warmth=60, low bond=0
	battle.call("start_encounter", h.get_boss_encounter(ch0), 60.0, 0.0, String(ch0["bg"]))
	await h.step_frames(2)
	# Force defeat screen
	battle.set("player_hp", 0)
	battle.set("state", 3)
	battle.get("actions_grid").set("visible", false)
	battle.get("result_box").set("visible", true)
	battle.get("btn_continue").set("visible", false)
	battle.get("btn_retry").set("visible", true)
	h.tap_control(battle.get("btn_retry"))
	await h.step_frames(2)
	# btn_retry should NOT blindly grant 100 HP + 75 bond exploit above entry (F15)
	var retry_hp = int(battle.get("player_hp"))
	var retry_bond = int(battle.get("bond_charges"))
	h.assert_true(retry_hp < 100 or retry_bond < 2, "btn_retry must scale fairly from entry warmth/bond, not grant free 100 HP + 75 bond (F15)")

func _t2_bat_04(h: Variant) -> void:
	var f := FileAccess.open("res://scripts/ui/battle_overlay.gd", FileAccess.READ)
	var src := f.get_as_text() if f != null else ""
	if f != null: f.close()
	h.assert_contains(src, "await _hit_stop(", "BattleOverlay must await _hit_stop on enemy hit (F15)")
	h.assert_false(src.contains("\t_hit_stop("), "Un-awaited _hit_stop() call must be fixed (F15)")
	# Runtime verification: execute a real battle turn with hit-stop and verify BattleState leaves ANIMATING (2)
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var hp0 := int(battle.get("enemy_hp"))
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 1, "Battle enters TIMING state")
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	await h.step_frames(1)
	h.assert_eq(int(battle.get("state")), 2, "Battle enters ANIMATING state during hit-stop/turn")
	var settled: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(settled, "Battle leaves ANIMATING cleanly after hit-stop without wedging (F15)")
	h.assert_ne(int(battle.get("state")), 2, "BattleState is not stuck in ANIMATING")
	h.assert_lt(int(battle.get("enemy_hp")), hp0, "Enemy took hit damage during hit-stop turn")

func _t2_bat_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 0.0, String(ch0["bg"]))
	await h.step_frames(2)
	for b_val in [0, 1, 2]:
		battle.set("bond_charges", b_val)
		battle.call("_sync_ui", true)
		h.assert_true(bool(battle.get("btn_combo").get("disabled")), "Combo disabled at bond=%d" % b_val)
		await h.send_key_press(KEY_4)
		h.assert_eq(int(battle.get("state")), 0, "KEY_4 ignored at bond=%d" % b_val)

func _t2_bat_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 1, "Entered TIMING state")
	var resolved: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 5.5)
	h.assert_true(resolved, "Timing bar auto-confirms at 2.2s timeout and completes turn")

# ---------------------------------------------------------------------------
# Area 6: Multi-Touch & Stuck Input Release Boundaries
# ---------------------------------------------------------------------------

func _t2_inp_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	var ch0: Dictionary = h.get_main().get("chapter")
	h.assert_has_method(hud, "release_all_inputs", "HudOverlay must expose release_all_inputs() (F16)")
	h.press_action("move_right")
	await h.step_frames(2)
	h.place_defne_at_world_x(h.get_encounter_x(ch0))
	await h.step_physics(0.15)
	h.assert_true(bool(h.get_battle().get("visible")), "Battle opened")
	h.assert_false(Input.is_action_pressed("move_right"), "Opening BattleOverlay must release move_right (F16)")

func _t2_inp_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	h.assert_has_method(hud, "open_pause", "HudOverlay exposes open_pause() (F17)")
	h.press_action("move_left")
	h.press_action("jump")
	await h.step_frames(2)
	hud.call("open_pause")
	await h.step_frames(2)
	h.assert_false(Input.is_action_pressed("move_left"), "Overlay open must release move_left (F16)")
	h.assert_false(Input.is_action_pressed("jump"), "Overlay open must release jump (F16)")

func _t2_inp_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	var tsbs = h.find_nodes_of_type(hud.get("mobile_pad"), "TouchScreenButton")
	h.assert_ge(float(tsbs.size()), 4.0, "TouchScreenButton controls present for true multi-touch (F16)")
	if tsbs.size() >= 4:
		var b_right: TouchScreenButton = h.find_touch_button(hud, "btn_right", "move_right")
		var b_jump: TouchScreenButton = h.find_touch_button(hud, "btn_jump", "jump")
		h.assert_not_null(b_right, "TouchScreenButton for move_right found (F16)")
		h.assert_not_null(b_jump, "TouchScreenButton for jump found (F16)")
		if b_right != null and b_jump != null:
			var p_right: Vector2 = h.get_touch_button_hit_pos(b_right)
			var p_jump: Vector2 = h.get_touch_button_hit_pos(b_jump)
			h.send_touch_event(0, true, p_right)
			h.send_touch_event(1, true, p_jump)
			await h.step_frames(3)
			h.assert_true(Input.is_action_pressed("move_right") and Input.is_action_pressed("jump"), "Concurrent multi-touch right+jump active")
			h.send_touch_event(0, false, p_right)
			h.send_touch_event(1, false, p_jump)

func _t2_inp_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	var tsb: TouchScreenButton = h.find_touch_button(hud, "btn_right", "move_right")
	h.assert_not_null(tsb, "move_right control must be TouchScreenButton for clean off-bounds touch release (F16)")
	if tsb != null:
		var pos: Vector2 = h.get_touch_button_hit_pos(tsb)
		h.send_touch_event(0, true, pos)
		await h.step_frames(2)
		h.assert_true(Input.is_action_pressed("move_right"), "Touch down on TouchScreenButton presses move_right")
		h.send_touch_event(0, false, Vector2(640, 200)) # release off-button
		await h.step_frames(2)
		h.assert_false(Input.is_action_pressed("move_right"), "Releasing touch off-button releases move_right cleanly")

func _t2_inp_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	h.press_action("move_right")
	await h.step_frames(2)
	hud.emit_signal("back_to_title_pressed")
	await h.step_frames(2)
	h.assert_true(bool(h.get_defne().get("paused")), "Back to title pauses Defne")
	h.assert_false(Input.is_action_pressed("move_right"), "Back to title clears held movement inputs")

# ---------------------------------------------------------------------------
# Area 7: Save Corruption, Locale Fallback & Missing Asset Boundaries
# ---------------------------------------------------------------------------

func _t2_sav_01(h: Variant) -> void:
	h.write_raw_save("{corrupt_json_missing_brace")
	var gs = h.get_game_state()
	# Seed dirty state BEFORE load_data() to prove load_data() genuinely resets defaults
	gs.set("current_chapter", 4)
	gs.set("full_unlocked", true)
	gs.set("prologue_seen", true)
	(gs.get("completed_chapters") as Array).assign([0, 1, 2])
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "Corrupt save resets dirty current_chapter to 0")
	h.assert_true((gs.get("completed_chapters") as Array).is_empty(), "Corrupt save resets completed_chapters to empty")
	h.assert_false(bool(gs.get("full_unlocked")), "Corrupt save resets full_unlocked to false")
	h.assert_false(bool(gs.get("prologue_seen")), "Corrupt save resets prologue_seen to false")
	h.assert_true(String(gs.get("lang")) in ["tr", "en"], "Corrupt save resets lang to valid tr/en")
	var m: Node = await h.boot_main()
	h.assert_not_null(m, "Main boots cleanly even with corrupt save JSON")

func _t2_sav_02(h: Variant) -> void:
	var gs = h.get_game_state()
	h.write_raw_save("")
	gs.set("current_chapter", 3)
	gs.set("full_unlocked", true)
	(gs.get("completed_chapters") as Array).assign([0, 1])
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "Empty save resets current_chapter to 0")
	h.assert_true((gs.get("completed_chapters") as Array).is_empty(), "Empty save resets completed_chapters to empty")
	h.assert_false(bool(gs.get("full_unlocked")), "Empty save resets full_unlocked to false")
	h.write_raw_save("[1, 2, 3]")
	gs.set("current_chapter", 5)
	gs.set("full_unlocked", true)
	(gs.get("completed_chapters") as Array).assign([0, 1, 2])
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "JSON array save resets current_chapter to 0")
	h.assert_true((gs.get("completed_chapters") as Array).is_empty(), "JSON array save resets completed_chapters to empty")
	h.assert_false(bool(gs.get("full_unlocked")), "JSON array save resets full_unlocked to false")
	var m: Node = await h.boot_main()
	h.assert_not_null(m, "Main boots cleanly with empty or array JSON save")

func _t2_sav_03(h: Variant) -> void:
	var gs = h.get_game_state()
	h.write_raw_save(JSON.stringify({"current_chapter": -5, "lang": "fr"}))
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 0, "Negative chapter -5 clamps safely to 0")
	h.assert_true(String(gs.get("lang")) in ["tr", "en"], "Invalid locale 'fr' falls back to tr/en")
	h.write_raw_save(JSON.stringify({"current_chapter": 99, "lang": "en"}))
	gs.call("load_data")
	h.assert_eq(int(gs.get("current_chapter")), 5, "Over-max chapter 99 clamps safely to 5")
	await h.boot_main()
	var ch: Dictionary = h.get_main().get("chapter")
	var idx = int(ch.get("index", -1))
	h.assert_ge(float(idx), 0.0, "Negative/invalid chapter clamps >= 0")
	h.assert_le(float(idx), 5.0, "Out-of-range chapter 99 clamps <= 5")

func _t2_sav_04(h: Variant) -> void:
	h.remove_save_file()
	var gs = h.get_game_state()
	var f := FileAccess.open("res://scripts/autoload/game_state.gd", FileAccess.READ)
	var src := f.get_as_text() if f != null else ""
	if f != null: f.close()
	h.assert_contains(src, "get_locale_language", "GameState must derive initial locale via OS.get_locale_language() when no save exists (F21)")
	gs.call("load_data")
	h.assert_true(String(gs.get("lang")) in ["tr", "en"], "Initial lang is valid tr/en")

func _t2_sav_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_eq(h.tr_text("nonexistent.key.xyz"), "nonexistent.key.xyz", "Unknown i18n key returns raw key")
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "nonexistent_slide_xyz", "title_key": "game.title", "text_key": "game.subtitle"}])
	await h.step_frames(2)
	h.assert_not_null(sb.get("art_rect").get("texture"), "Unknown slide_id falls back safely without null texture")

func _t2_sav_06(h: Variant) -> void:
	var store = h.get_store()
	h.assert_not_null(store, "StoreService exists")
	if store != null:
		h.reset_clean_save({"full_unlocked": false})
		h.assert_false(bool(store.call("has_native_billing")), "Offline/desktop runtime reports has_native_billing == false")
		var cb_hit := [false]
		var cb_success := [true]
		store.connect("purchase_completed", func(ok, _msg):
			cb_hit[0] = true
			cb_success[0] = bool(ok)
		, CONNECT_ONE_SHOT)
		store.call("purchase_full_journey")
		await h.step_frames(3)
		h.assert_true(cb_hit[0], "StoreService emits purchase_completed even when offline/non-native")
		h.assert_false(cb_success[0], "Offline purchase without native billing does not falsely report success (F18)")
		h.assert_false(bool(h.get_game_state().get("full_unlocked")), "Offline purchase does not silently flip full_unlocked (F18)")

		var res_hit := [false]
		var res_success := [true]
		var res_msg := [""]
		store.connect("restore_completed", func(ok, msg):
			res_hit[0] = true
			res_success[0] = bool(ok)
			res_msg[0] = String(msg)
		, CONNECT_ONE_SHOT)
		store.call("restore_purchases")
		await h.step_frames(3)
		h.assert_true(res_hit[0], "StoreService emits restore_completed even when offline/non-native (F18)")
		h.assert_false(res_success[0], "Offline restore without native billing fails honestly (F18)")
		h.assert_eq(res_msg[0], "iap.restoreEmpty", "Offline restore reports iap.restoreEmpty")
		h.assert_false(bool(h.get_game_state().get("full_unlocked")), "Offline restore does not silently flip full_unlocked (F18)")

# ---------------------------------------------------------------------------
# Area 8: Defne Rig Pivots, Ledge Bounds, Viewport Fonts & Festival Scaling
# ---------------------------------------------------------------------------

func _t2_rig_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var defne = h.get_defne()
	var arm: Node = defne.get("arm")
	var lantern: Node = defne.get("lantern")
	h.assert_not_null(arm, "Defne arm exists")
	h.assert_not_null(lantern, "Defne lantern exists")
	if arm != null and lantern != null:
		h.assert_eq(lantern.get_parent(), arm, "Defne lantern MUST be parented under arm hand pivot (F7)")

func _t2_rig_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var defne = h.get_defne()
	var leg_f: Sprite2D = defne.get("leg_front")
	var scarf: Sprite2D = defne.get("scarf")
	var arm: Sprite2D = defne.get("arm")
	var head: Sprite2D = defne.get("head")
	h.assert_gt(absf(leg_f.offset.y), 10.0, "leg_front must use hip pivot offset, not (0,0) center (F7)")
	h.assert_ne(scarf.offset, Vector2.ZERO, "scarf must use neck pivot offset, not (0,0) center (F7)")
	var arm_r0 := arm.rotation
	var head_r0 := head.rotation
	var head_y0 := head.position.y
	var max_arm_dr := 0.0
	var max_head_dr := 0.0
	var max_head_dy := 0.0
	h.press_action("move_right")
	for _s in range(11):
		await h.step_physics(0.05)
		max_arm_dr = maxf(max_arm_dr, absf(arm.rotation - arm_r0))
		max_head_dr = maxf(max_head_dr, absf(head.rotation - head_r0))
		max_head_dy = maxf(max_head_dy, absf(head.position.y - head_y0))
	h.release_action("move_right")
	h.assert_gt(max_arm_dr, 0.01, "Defne arm must animate during walking (F7)")
	h.assert_true(max_head_dr > 0.005 and max_head_dy > 0.2, "Defne head must animate in rotation & vertical bob relative to initial pose during walking (F7)")

func _t2_rig_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var w = h.get_world()
	var ch0: Dictionary = h.get_main().get("chapter")
	var l0: Dictionary = (ch0.get("ledges", []) as Array)[0] as Dictionary
	var lx := float(l0.get("x", 31.0))
	var expected_tex := String(l0.get("tex", "res://assets/ch1/stone_wall.png")).get_file()
	# Inspect actual one-way StaticBody2D/CollisionShape2D ledge collider near first ledge x
	var ledge_cs: CollisionShape2D = null
	for node in h.find_nodes_of_type(w, "CollisionShape2D"):
		var cs := node as CollisionShape2D
		if cs.one_way_collision and cs.get_parent() is StaticBody2D and cs.shape is RectangleShape2D:
			if absf(cs.global_position.x - lx * 64.0) < 20.0:
				ledge_cs = cs
				break
	h.assert_not_null(ledge_cs, "One-way ledge StaticBody2D/CollisionShape2D at x=%.1f" % lx)
	var stone_wall_sprite: Sprite2D = null
	for sp in h.find_nodes_of_type(w, "Sprite2D"):
		var s := sp as Sprite2D
		if s.texture != null and String(s.texture.resource_path).ends_with(expected_tex) and absf(s.global_position.x - lx * 64.0) < 20.0:
			stone_wall_sprite = s
			break
	h.assert_not_null(stone_wall_sprite, "%s visual prop at x=%.1f" % [expected_tex, lx])
	if ledge_cs != null and stone_wall_sprite != null:
		var body := ledge_cs.get_parent() as StaticBody2D
		var rect := ledge_cs.shape as RectangleShape2D
		var col_top_y := body.global_position.y + ledge_cs.position.y - rect.size.y * 0.5
		var col_width := rect.size.x
		var visual_top_y := stone_wall_sprite.global_position.y - float(stone_wall_sprite.texture.get_height()) * absf(stone_wall_sprite.scale.y) * 0.5
		var visual_width := float(stone_wall_sprite.texture.get_width()) * absf(stone_wall_sprite.scale.x)
		h.assert_le(absf(visual_top_y - col_top_y), 8.0, "Ledge collision top must align with stone_wall visual top <= 8px (F9)")
		h.assert_le(absf(visual_width - col_width), 16.0, "Ledge collision width must align with stone_wall visual width <= 16px (F9)")

func _t2_rig_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var hud = h.get_hud()
	var win = h.tree.root.get_window()
	var orig_size = win.size
	for sz in [Vector2i(640, 360), Vector2i(390, 844)]:
		win.size = sz
		await h.step_frames(2)
		var min_font := 999
		var font_count := 0
		for ctrl in h.find_controls_with_font_override(hud):
			var fs: int = int(ctrl.get_theme_font_size("font_size"))
			if fs > 0:
				font_count += 1
				if fs < min_font:
					min_font = fs
		h.assert_gt(float(font_count), 0.0, "HUD controls expose font_size overrides at %s" % str(sz))
		h.assert_lt(float(min_font), 999.0, "Found positive font_size overrides at %s" % str(sz))
		h.assert_ge(float(min_font), 16.0, "All HUD font overrides must be >= 16px at %s (F21)" % str(sz))
	win.size = orig_size
	await h.step_frames(1)

func _t2_rig_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var hud = h.get_hud()
	h.assert_has_method(hud, "apply_safe_area_rect", "HudOverlay exposes apply_safe_area_rect() (F17)")
	if hud.has_method("apply_safe_area_rect"):
		hud.call("apply_safe_area_rect", Rect2i(60, 44, 1160, 640), Vector2i(1280, 720))
		await h.step_frames(2)
		var hp: Control = hud.get("hud_panel")
		var trb: Control = hud.get("top_right_box")
		h.assert_not_null(hp, "hud_panel exists")
		h.assert_not_null(trb, "top_right_box exists")
		if hp != null:
			h.assert_ge(hp.global_position.x, 60.0, "hud_panel respects left safe area margin (F17)")
			h.assert_ge(hp.global_position.y, 44.0, "hud_panel respects top safe area margin (F17)")
			h.assert_le(hp.global_position.x + hp.size.x, 1221.0, "hud_panel stays within right safe area margin (F17)")
		if trb != null:
			h.assert_ge(trb.global_position.x, 60.0, "top_right_box respects left safe area margin (F17)")
			h.assert_ge(trb.global_position.y, 44.0, "top_right_box respects top safe area margin (F17)")
			h.assert_le(trb.global_position.x + trb.size.x, 1221.0, "top_right_box respects right safe area margin (F17)")
			h.assert_le(trb.global_position.y + trb.size.y, 685.0, "top_right_box stays within bottom safe area margin (F17)")

func _t2_rig_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI")
	var w = h.get_world()
	var ch: Dictionary = h.get_main().get("chapter")
	var lantern_count := 0
	for m in ch.get("moments", []):
		if String(m.get("kind", "")) == "festivalLantern":
			lantern_count += 1
			w.call("warm_festival")
	var cm: CanvasModulate = w.get("canvas_mod")
	h.assert_ge(cm.color.r, 0.95, "Lighting all %d festival lanterns reaches full festival warmth (F12)" % lantern_count)

func _t2_rig_07(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Challenge")
	var m = h.get_main()
	m.set("warmth", 25.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_eq(float(m.get("warmth")), 11.0, "Challenge bramble drops warmth below 18.0 (25 -> 11)")
	m.set("warmth", 50.0)
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	h.assert_eq(float(m.get("warmth")), 50.0, "Second hazard hit blocked during hit_cooldown=1.4s in Challenge")

	h.reset_clean_save({"prologue_seen": true, "difficulty": "story"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Story")
	m = h.get_main()
	m.set("warmth", 25.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_eq(float(m.get("warmth")), 18.0, "Story bramble retains soft 18.0 warmth floor")
	m.set("warmth", 50.0)
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	h.assert_eq(float(m.get("warmth")), 50.0, "Second hazard hit blocked during hit_cooldown=1.4s in Story")

# ---------------------------------------------------------------------------
# Area 9: Pause, Android Back, Background Lifecycle & Orphan Cleanup
# ---------------------------------------------------------------------------

func _t2_lif_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var hud = h.get_hud()
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await h.step_frames(2)
	var pp = h.get_pause_panel(hud)
	h.assert_not_null(pp, "Pause panel exists on GO_BACK_REQUEST (F17)")
	if pp != null:
		h.assert_true(bool(pp.get("visible")), "GO_BACK_REQUEST opens Pause menu during gameplay (F17)")
		m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await h.step_frames(2)
		h.assert_false(bool(pp.get("visible")), "Subsequent GO_BACK_REQUEST closes active Pause menu (F17)")
	# Also verify GO_BACK_REQUEST closes active modal (Journal)
	var btn_j = hud.get("btn_journal")
	h.tap_control(btn_j)
	await h.step_frames(2)
	var mb = hud.get("modal_backdrop")
	h.assert_true(bool(mb.get("visible")), "Journal modal opened")
	m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await h.step_frames(2)
	h.assert_false(bool(mb.get("visible")), "GO_BACK_REQUEST closes active Journal modal cleanly (F17)")

func _t2_lif_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	m.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await h.step_frames(2)
	h.assert_true(bool(h.get_defne().get("paused")), "APPLICATION_PAUSED pauses Defne (F17)")

func _t2_lif_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	h.assert_has_method(hud, "open_pause", "HudOverlay exposes open_pause() (F17)")
	hud.call("open_pause")
	await h.step_frames(2)
	var btn_res = h.get_pause_resume_button(hud)
	h.assert_not_null(btn_res, "Pause menu has Resume button (F17)")
	if btn_res != null:
		h.tap_control(btn_res)
		await h.step_frames(2)
		h.assert_false(bool(h.get_defne().get("paused")), "Resume unpauses Defne")

func _t2_lif_04(h: Variant) -> void:
	h.reset_clean_save({
		"prologue_seen": true,
		"full_unlocked": true,
		"completed_chapters": [0, 1, 2],
		"current_chapter": 2,
	})
	await h.boot_main()
	var m = h.get_main()
	for idx in [0, 1, 2, 0, 2, 1]:
		h.assert_true(await h.enter_chapter_via_ui(idx), "Rapid switch to chapter %d succeeds (F6)" % idx)
		var ch_dict: Dictionary = m.get("chapter")
		h.assert_eq(int(ch_dict.get("index", -1)), idx, "Active chapter index is %d after switch" % idx)
	await h.step_frames(3)
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after rapid chapter switches")

func _t2_lif_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "muted": false})
	await h.boot_main()
	h.tap_control(h.get_hud().get("btn_mute"))
	await h.step_frames(2)
	await h.boot_main()
	var gs = h.get_game_state()
	h.assert_true(bool(gs.get("muted")), "Muted flag persists across Main reboot")
	h.assert_true(bool(h.get_hud().get("btn_mute").get_meta("muted", false)), "Mute icon reflects persisted muted state")

func _t2_lif_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "story_ch2_cove", "title_key": "story.ch2.cove.title", "text_key": "story.ch2.cove.text"}])
	await h.step_frames(2)
	h.assert_false(bool(sb.get("btn_skip").get("visible")), "1-slide storybook hides Skip button")
	h.show_storybook_slides([
		{"id": "prologue_1", "title_key": "prologue.1.title", "text_key": "prologue.1.text"},
		{"id": "prologue_2", "title_key": "prologue.2.title", "text_key": "prologue.2.text"},
	])
	await h.step_frames(2)
	h.assert_true(bool(sb.get("btn_skip").get("visible")), "Multi-slide storybook shows Skip button")

# ---------------------------------------------------------------------------
# Area 10: R1 Risk, Checkpoint, Whistle Cooldown & Bond Aura Boundaries
# ---------------------------------------------------------------------------

func _t2_r1_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	m.set("warmth", 0.1)
	await h.step_physics(0.15)
	h.assert_eq(int(m.get("knockout_count")), 0, "warmth=0.1 stays alive without KO")
	h.assert_false(bool(m.get("_is_respawning")), "warmth=0.1 does not trigger respawn")
	m.set("warmth", 10.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "KO respawn completes")
	h.assert_eq(int(m.get("knockout_count")), 1, "warmth <= 0.0 triggers KO")
	h.assert_eq(float(m.get("warmth")), 80.0, "Respawn restores warmth to 80.0")

func _t2_r1_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var ch0: Dictionary = m.get("chapter")
	var cp1_x: float = h.get_checkpoint_x(ch0, 0)
	var cp2_x: float = h.get_checkpoint_x(ch0, 1)
	h.place_defne_at_world_x(cp1_x)
	await h.step_physics(0.1)
	m.set("warmth", 5.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "KO #1 finishes")
	h.assert_eq(int(m.get("knockout_count")), 1, "KO count == 1")
	h.assert_le(absf(float(h.get_defne().call("get_progress_x")) - cp1_x), 2.5, "KO #1 respawns at CP #1")

	h.place_defne_at_world_x(cp2_x)
	await h.step_physics(0.1)
	h.assert_eq(String(m.get("active_checkpoint_id")), "ch1_cp2", "CP #2 overrides CP #1")
	m.set("hit_cooldown", 0.0)
	m.set("warmth", 5.0)
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "KO #2 finishes")
	h.assert_eq(int(m.get("knockout_count")), 2, "KO count increments 1 -> 2")
	h.assert_le(absf(float(h.get_defne().call("get_progress_x")) - cp2_x), 2.5, "KO #2 respawns at CP #2")

func _t2_r1_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var ch0: Dictionary = m.get("chapter")
	await h.tap_action("whistle", 2)
	await h.step_physics(0.1)
	h.place_defne_at_world_x(h.get_hazard_x(ch0, "h1_b1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(1)
	h.assert_false((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle rejected at ~0.1s cooldown")
	await h.step_physics(3.15)
	h.assert_gt(float(m.get("whistle_cooldown")), 0.05, "Cooldown still > 0 around 3.3s")
	await h.tap_action("whistle", 2)
	await h.step_frames(1)
	h.assert_false((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle rejected at ~3.3s before 3.5s")
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_true((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle accepted once >= 3.5s elapsed")

func _t2_r1_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var defne = h.get_defne()
	var poyraz = h.get_poyraz()
	m.set("bond", 74.9)
	await h.step_physics(0.1)
	h.assert_false(bool(defne.get("bond_aura_active")), "Bond aura inactive at 74.9")
	h.assert_false(bool(poyraz.get("bond_aura_active")), "Poyraz aura inactive at 74.9")
	m.set("bond", 75.0)
	await h.step_physics(0.1)
	h.assert_true(bool(defne.get("bond_aura_active")), "Bond aura active at 75.0")
	h.assert_true(bool(poyraz.get("bond_aura_active")), "Poyraz aura active at 75.0")
	m.set("bond", 74.0)
	await h.step_physics(0.1)
	h.assert_false(bool(defne.get("bond_aura_active")), "Bond aura deactivates below 75.0")

func _t2_r1_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var ch0: Dictionary = m.get("chapter")
	var cp1_x: float = h.get_checkpoint_x(ch0, 0)
	h.place_defne_at_world_x(cp1_x)
	await h.step_physics(0.15)
	var count_1 := (m.get("lit_checkpoints") as Array).size()
	h.assert_eq(count_1, 1, "First touch lights 1 checkpoint")
	h.get_hud().call("show_toast", "")
	h.place_defne_at_world_x(cp1_x - 5.0)
	await h.step_physics(0.1)
	h.place_defne_at_world_x(cp1_x)
	await h.step_physics(0.15)
	h.assert_eq((m.get("lit_checkpoints") as Array).size(), 1, "Re-touching checkpoint is idempotent")
	h.assert_eq(String(h.get_hud().get("toast_lbl").get("text")), "", "No duplicate checkpoint toast on re-touch")

func _t2_r1_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	m.set("warmth", 5.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_true(await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5), "Respawn completes")
	h.assert_gt(float(m.get("hit_cooldown")), 1.0, "Post-respawn hit_cooldown >= 1.0s")
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	h.assert_eq(float(m.get("warmth")), 80.0, "Immediate hazard hit after respawn is blocked by hit_cooldown")
	h.assert_eq(int(m.get("knockout_count")), 1, "No instant double-KO on respawn frame")

# ---------------------------------------------------------------------------
# Area 11: R2 Chapter Mechanics & Negative Puzzle Boundaries
# ---------------------------------------------------------------------------

func _t2_r2_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var w = h.get_world()
	var ch0: Dictionary = h.get_main().get("chapter")
	var sw: Dictionary = (ch0.get("switches", []) as Array)[0]
	var gate_x := float(sw.get("gate_x", 114.0))
	h.assert_true(bool(w.call("is_gate_blocking", gate_x)), "Gate blocks at gate_x before switch")
	var gates: Dictionary = w.get("gate_nodes")
	var g_entry: Dictionary = gates[String(sw.get("id", "sw_ch1_1")) + "_gate"]
	h.assert_false(bool((g_entry["shape"] as CollisionShape2D).disabled), "Gate collider active before switch")
	w.call("activate_switch", String(sw.get("id", "sw_ch1_1")))
	await h.step_frames(2)
	h.assert_false(bool(w.call("is_gate_blocking", gate_x)), "Gate unblocked immediately after activate_switch")
	h.assert_true(bool((g_entry["shape"] as CollisionShape2D).disabled), "Gate collider disabled after activate_switch")

func _t2_r2_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0], "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var m = h.get_main()
	var ch1: Dictionary = m.get("chapter")
	var r1_x: float = h.get_hazard_x(ch1, "h2_r1")
	# Sea-level contact damages boat
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(r1_x)
	await h.step_physics(0.15)
	h.assert_lt(float(m.get("warmth")), 100.0, "Sea-level boat takes reef hit")
	# Wave-Hop apex clears reef with 0 extra damage
	m.set("hit_cooldown", 0.0)
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(r1_x - 2.2)
	h.press_action("move_right")
	await h.tap_action("jump", 3)
	await h.step_physics(0.5)
	h.release_action("move_right")
	h.assert_eq(float(m.get("warmth")), 100.0, "Wave-Hop apex clears jumpable reef cleanly")

func _t2_r2_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var w = h.get_world()
	var defne = h.get_defne()
	var ch2: Dictionary = h.get_main().get("chapter")
	var th: Dictionary = (ch2.get("thermals", []) as Array)[0]
	var thx := float(th.get("x", 46.0))
	var thw := float(th.get("width", 8.0))
	h.assert_gt(float(w.call("get_thermal_lift_at", thx)), 0.0, "Thermal lift > 0 inside width")
	h.assert_eq(float(w.call("get_thermal_lift_at", thx + thw * 0.5 + 1.0)), 0.0, "Thermal lift == 0 outside width")
	defne.set("altitude", 0.93)
	h.place_defne_at_world_x(thx)
	await h.step_physics(0.5)
	h.assert_le(float(defne.get("altitude")), 0.95, "Thermal lift respects altitude ceiling <= 0.95")

func _t2_r2_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV")
	var m = h.get_main()
	var w = h.get_world()
	var defne = h.get_defne()
	# Outside gust -> whistle should not freeze/stick state
	w.set("_lodos_timer", 0.5)
	h.place_defne_at_world_x(60.0)
	await h.step_physics(0.1)
	h.assert_false(bool((w.call("get_lodos_state") as Dictionary).get("active", true)), "Calm phase active=false")
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_false(bool(defne.get("paused")), "Whistle outside gust does not stick Defne paused")
	# Active gust sheltered vs exposed
	w.set("_lodos_timer", 5.8)
	h.place_defne_at_world_x(60.0)
	await h.step_physics(0.1)
	h.assert_lt(float(defne.get("external_push_x")), -50.0, "Exposed in active Lodos receives pushback")
	var sh_x := float((((m.get("chapter") as Dictionary).get("shelter_walls", []) as Array)[0] as Dictionary).get("x", 42.0))
	h.place_defne_at_world_x(sh_x)
	await h.step_physics(0.1)
	h.assert_eq(float(defne.get("external_push_x")), 0.0, "Sheltered inside wall has 0 pushback")

func _t2_r2_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V")
	var m = h.get_main()
	var w = h.get_world()
	var defne = h.get_defne()
	var ch4: Dictionary = m.get("chapter")
	var tz: Dictionary = (ch4.get("dark_tunnels", []) as Array)[0]
	var tz_xs := float(tz.get("x_start", 88.0))
	var tz_xe := float(tz.get("x_end", 128.0))
	var trect: ColorRect = w.get("_tunnel_rect")
	h.place_defne_at_world_x(10.0)
	await h.step_frames(2)
	h.assert_false(trect.visible, "Dark tunnel overlay hidden outside tunnel")
	m.set("warmth", 100.0)
	h.place_defne_at_world_x((tz_xs + tz_xe) * 0.5)
	await h.step_frames(2)
	var r_100 := float((trect.material as ShaderMaterial).get_shader_parameter("cone_radius"))
	m.set("warmth", 15.0)
	await h.step_frames(2)
	var r_15 := float((trect.material as ShaderMaterial).get_shader_parameter("cone_radius"))
	h.assert_lt(r_15, r_100 - 0.15, "cone_radius shrinks sharply from warmth=100 to warmth=15")
	# Gap fall recovery
	var gap: Dictionary = (ch4.get("gaps", []) as Array)[0]
	var g_mid := (float(gap.get("x_start", 22.8)) + float(gap.get("x_end", 25.4))) * 0.5
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(g_mid)
	await h.step_physics(0.55)
	h.assert_eq(float(m.get("warmth")), 82.0, "Challenge gap fall deals 18.0 dmg and rescues Defne")
	h.assert_lt(float(defne.get("position").y), 650.0, "Defne rescued back onto carriage deck")

func _t2_r2_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI")
	var m = h.get_main()
	var w = h.get_world()
	var ch5: Dictionary = m.get("chapter")
	# Reject out-of-order lantern #2 first
	h.place_defne_at_world_x(h.get_moment_x(ch5, "ch6_lantern2"))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_eq(int(m.get("ritual_step")), 0, "Wrong order keeps ritual_step == 0")
	h.assert_eq(String(h.get_hud().get("toast_lbl").get("text")), h.tr_text("toast.ritual_wrong"), "ritual_wrong toast displayed")
	# Must NOT soft-lock subsequent [1..4] completion
	for lid in ch5.get("ritual_order", []):
		h.place_defne_at_world_x(h.get_moment_x(ch5, String(lid)))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
	h.assert_eq(int(m.get("ritual_step")), 4, "Ritual completes cleanly after prior wrong-order attempt")
	h.assert_ge((w.get("canvas_mod") as CanvasModulate).color.r, 0.95, "Festival achieves full warm light after recovery")

# ---------------------------------------------------------------------------
# Area 12: R3 Parry, Spirit Mechanics & Skirmish Boundaries
# ---------------------------------------------------------------------------

func _t2_r3_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	# Spam KEY_SPACE early before _parry_window_active
	await h.send_key_press(KEY_SPACE)
	# Wait for late window after projectile hits
	await h.wait_until(func(): return bool(battle.get("_parry_late_window")) or int(battle.get("state")) == 0, 3.0)
	if bool(battle.get("_parry_late_window")):
		await h.send_key_press(KEY_SPACE)
	var ok: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(ok, "Battle never freezes on early/late parry spam")
	h.assert_false(bool(battle.get("_parry_succeeded")), "Early/late parry spam does not grant parry success")

func _t2_r3_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch3: Dictionary = h.get_chapters()[3]
	battle.call("start_encounter", h.get_boss_encounter(ch3), 100.0, 35.0, String(ch3["bg"]))
	await h.step_frames(2)
	var t0 := Time.get_ticks_msec()
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.tap_control(battle.get("timing_btn"))
	var resolved: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 4.0)
	var dt := Time.get_ticks_msec() - t0
	h.assert_true(resolved, "Zero-input parry resolves cleanly")
	h.assert_le(float(dt), 4000.0, "Zero-input double_strike turn resolves <= 4.0s")
	h.assert_ne(int(battle.get("state")), 2, "BattleState never wedged in ANIMATING")

func _t2_r3_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 100.0, String(ch0["bg"]))
	await h.step_frames(2)
	battle.set("bond_charges", 3)
	battle.set("enemy_shield", 20)
	var ehp0 := int(battle.get("enemy_hp"))
	h.tap_control(battle.get("actions_grid").get_child(2)) # shelter (keeps bond_charges=3, no beam dmg)
	h.assert_true(await h.wait_and_trigger_parry(3.5), "Parry triggered at bond=3")
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5), "Turn resolves")
	h.assert_eq(int(battle.get("bond_charges")), 3, "bond_charges caps cleanly at 3 without overflow")
	h.assert_lt(int(battle.get("enemy_shield")), 20, "Counter-spark absorbed by enemy_shield first")
	h.assert_eq(int(battle.get("enemy_hp")), ehp0, "Counter-spark (6..10) absorbed by 20 shield without bypassing")

func _t2_r3_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch5: Dictionary = h.get_chapters()[5]
	battle.call("start_encounter", h.get_boss_encounter(ch5), 100.0, 35.0, String(ch5["bg"])) # max_hp=130
	await h.step_frames(2)
	battle.set("enemy_hp", 90) # beam deals 16..20 (<= 24 on good) -> leaves >= 66 (> 65 = 50%)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	battle.set("timing_pos", 0.25)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 4.0), "Turn 1 resolves")
	h.assert_gt(int(battle.get("enemy_hp")), 65, "Enemy HP still > 50%")
	h.assert_false(bool(battle.get("_phase2_triggered")), "Phase 2 stays inactive above 50% HP")
	# Now drop <= 65 (<= 50%)
	battle.set("enemy_hp", 70)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 4.0), "Turn 2 resolves")
	h.assert_true(bool(battle.get("_phase2_triggered")), "Phase 2 activates at <= 50% HP")

func _t2_r3_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	var boss: Dictionary = h.get_boss_encounter(ch0)
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var ch_perf := float(battle.get("_perf_dist"))
	var ch_good := float(battle.get("_good_dist"))

	h.get_game_state().call("set_difficulty", "story")
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var st_perf := float(battle.get("_perf_dist"))
	var st_good := float(battle.get("_good_dist"))
	h.assert_gt(st_perf, ch_perf, "Story widens perfect timing band")
	h.assert_gt(st_good, ch_good, "Story widens good timing band")
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 4.0), "Story turn resolves")
	h.assert_le(int(battle.get("_last_enemy_dmg")), 10, "Story scales enemy damage by 0.68x (<= 10 vs max 14)")

func _t2_r3_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var ch0: Dictionary = m.get("chapter")
	var sk: Dictionary = h.get_skirmish_encounter(ch0)
	h.place_defne_at_world_x(float(sk.get("at", sk.get("x", 134.0))))
	await h.step_physics(0.15)
	h.assert_true(await h.fight_battle_to_win(), "Win Ch I skirmish")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Defeating skirmish alone does NOT unlock exit gate while boss undefeated")

# ---------------------------------------------------------------------------
# Area 13: R4 Stars, 5-Viewport HUD, PointLight2D Budget & Teardown Safety
# ---------------------------------------------------------------------------

func _t2_r4_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	var gs = h.get_game_state()
	h.assert_eq(int(gs.call("record_chapter_stars", "", 3)), 0, "Empty chapter_id returns 0 safely")
	h.assert_eq(int(gs.call("record_chapter_stars", "zeytinlik", 3)), 3, "Records 3 stars")
	h.assert_eq(int(gs.call("record_chapter_stars", "zeytinlik", 1)), 3, "Preserves highest star score max(3,1)==3")
	h.assert_eq(int(gs.call("record_chapter_stars", "turkuaz", 9)), 3, "Clamps >3 to 3")
	h.assert_eq(int(gs.call("record_chapter_stars", "perivadisi", -2)), 0, "Clamps <0 to 0")

func _t2_r4_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "completed_chapters": [0], "chapter_stars": {"zeytinlik": 3}})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	var win = h.tree.root.get_window()
	var orig: Vector2i = win.size
	hud.call("update_hud", 50.0, 225.0, 80.0, 80.0, h.tr_text("ch1.mission"), 1, 2, "prompt.switch", 0.65, 1)
	var viewports := [
		{"sz": Vector2i(1280, 720), "safe": Rect2i()},
		{"sz": Vector2i(1280, 720), "safe": Rect2i(60, 44, 1160, 640)},
		{"sz": Vector2i(640, 360), "safe": Rect2i()},
		{"sz": Vector2i(390, 844), "safe": Rect2i(0, 48, 390, 760)},
		{"sz": Vector2i(390, 844), "safe": Rect2i()},
	]
	for vp in viewports:
		var sz: Vector2i = vp["sz"]
		var sf: Rect2i = vp["safe"]
		win.size = sz
		if sf.size.x > 0:
			hud.call("apply_safe_area_rect", sf, sz)
		else:
			hud.set("_has_safe_override", false)
			hud.call("apply_safe_area")
		await h.step_frames(2)
		var hp := hud.get("hud_panel") as Control
		var trb := hud.get("top_right_box") as Control
		var safe_r := (hud.get("safe_root") as Control).get_global_rect()
		h.assert_false(hp.get_global_rect().intersects(trb.get_global_rect()), "No HUD overlap at %s" % str(sz))
		h.assert_true(safe_r.encloses(hp.get_global_rect().grow(-2.0)), "hud_panel inside safe_root at %s" % str(sz))
		for ctrl in h.find_controls_with_font_override(hud):
			var fs := int(ctrl.get_theme_font_size("font_size"))
			if fs > 0:
				h.assert_ge(float(fs), 16.0, "HUD font >= 16px at %s" % str(sz))
	hud.set("_has_safe_override", false)
	win.size = orig
	await h.step_frames(1)

func _t2_r4_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2, 3, 4], "current_chapter": 5})
	await h.boot_main()
	for idx in range(6):
		h.assert_true(await h.enter_chapter_via_ui(idx), "Enter Ch %d" % idx)
		var w = h.get_world()
		var ch: Dictionary = h.get_main().get("chapter")
		for cp in ch.get("checkpoints", []):
			w.call("mark_checkpoint_lit", String(cp.get("id", "")))
		for mom in ch.get("moments", []):
			w.call("mark_moment_lit", String(mom.get("id", "")))
		var lights: Array = h.find_nodes_of_type(w, "PointLight2D")
		var limit := 3.0 if idx == 0 else 8.0
		h.assert_le(float(lights.size()), limit, "PointLight2D count <= %d in Ch %d with all checkpoints/moments lit" % [int(limit), idx])

func _t2_r4_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	var ch0: Dictionary = h.get_main().get("chapter")
	# Legacy 8-arg update_hud call
	hud.call("update_hud", 25.0, 225.0, 90.0, 40.0, "Test", 1, 2, "")
	await h.step_frames(1)
	h.assert_false(bool(hud.get("whistle_cd_bar").get("visible")), "8-arg update_hud defaults whistle_cd_ratio=0")
	h.assert_false(bool(hud.get("knockout_lbl").get("visible")), "8-arg update_hud defaults knockout_count=0")
	# Legacy 1-arg show_end_banner call
	hud.call("show_end_banner", ch0)
	await h.step_frames(1)
	h.assert_true(bool(hud.get("end_panel").get("visible")), "1-arg show_end_banner opens End Banner")

func _t2_r4_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge", "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var battle = h.get_battle()
	var ch0: Dictionary = m.get("chapter")
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.tap_control(battle.get("timing_btn"))
	await h.wait_until(func(): return bool(battle.get("_parry_window_active")), 2.0)
	# Teardown mid-parry await
	await h.teardown_main()
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after teardown mid-parry")
	# Reboot & reload mid-KO respawn fade
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Re-enter Ch I")
	m = h.get_main()
	m.set("warmth", 5.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	await h.step_frames(2)
	h.assert_true(await h.enter_chapter_via_ui(1), "Reload Ch II mid-KO respawn")
	await h.step_physics(0.5)
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Stale KO respawn coroutine did not mutate Ch II")
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after mid-KO reload")

