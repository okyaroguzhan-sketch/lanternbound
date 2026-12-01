extends RefCounted

# Tier 1: Feature Coverage (>=5 tests per feature area; 101 cases).
# Covers F1..F21 + R1..R4 from PROJECT.md and ORIGINAL_REQUEST.md.

func get_case_defs() -> Array[Dictionary]:
	return [
		# Area 1: Startup, Boot & ChaptersData Core Contracts (5)
		{"id": "T1_CORE_01", "title": "Main scene boots with World, HUD, Battle, Storybook and autoloads", "fn": Callable(self, "_t1_core_01")},
		{"id": "T1_CORE_02", "title": "ChaptersData exposes 6 chapters with valid scale, lengths, and modes", "fn": Callable(self, "_t1_core_02")},
		{"id": "T1_CORE_03", "title": "ChaptersData defines biome ground_tex, ground_shader_mode, and required_moments", "fn": Callable(self, "_t1_core_03")},
		{"id": "T1_CORE_04", "title": "ChaptersData height_at and ground_pixel_y are finite across all chapters", "fn": Callable(self, "_t1_core_04")},
		{"id": "T1_CORE_05", "title": "ChapterWorld load_chapter detaches prior children cleanly without accumulation", "fn": Callable(self, "_t1_core_05")},

		# Area 2: Prologue (prologue_1..4) (5)
		{"id": "T1_PROL_01", "title": "First Start press opens StorybookOverlay on prologue_1 when prologue_seen is false", "fn": Callable(self, "_t1_prol_01")},
		{"id": "T1_PROL_02", "title": "Prologue advances through prologue_1..4 with localized TR/EN text", "fn": Callable(self, "_t1_prol_02")},
		{"id": "T1_PROL_03", "title": "Finishing prologue_4 sets prologue_seen=true and enters Chapter I unpaused", "fn": Callable(self, "_t1_prol_03")},
		{"id": "T1_PROL_04", "title": "Watch Prologue button opens prologue slides and Skip closes cleanly", "fn": Callable(self, "_t1_prol_04")},
		{"id": "T1_PROL_05", "title": "Prologue slide 4 (prologue_4) uses dedicated art instead of panorama fallback", "fn": Callable(self, "_t1_prol_05")},

		# Area 3: Chapter I — zeytinlik (6)
		{"id": "T1_CH1_01", "title": "Ch I zeytinlik loads in walk mode with 3-act moments, collectibles, hazards, and encounters", "fn": Callable(self, "_t1_ch1_01")},
		{"id": "T1_CH1_02", "title": "Ch I Defne walk movement and jump advance progress_x and emit footstep/jumped", "fn": Callable(self, "_t1_ch1_02")},
		{"id": "T1_CH1_03", "title": "Ch I moments (embers, bell, milestone) discover and display captions", "fn": Callable(self, "_t1_ch1_03")},
		{"id": "T1_CH1_04", "title": "Ch I whistle near bramble clears hazard and grants +15 bond", "fn": Callable(self, "_t1_ch1_04")},
		{"id": "T1_CH1_05", "title": "Ch I digSpot (c1_d1, c1_d2) render dig mounds and collect via Poyraz dig_at", "fn": Callable(self, "_t1_ch1_05")},
		{"id": "T1_CH1_06", "title": "Ch I story_ch1_mist uses dedicated storybook art instead of panorama fallback", "fn": Callable(self, "_t1_ch1_06")},

		# Area 4: Chapter II — turkuaz (5)
		{"id": "T1_CH2_01", "title": "Ch II turkuaz loads in boat mode with buoys, seasparks, hazards, checkpoints, and encounters", "fn": Callable(self, "_t1_ch2_01")},
		{"id": "T1_CH2_02", "title": "Ch II rowing moves boat, emits oar_pulled, and omits duplicate Polygon2D oar", "fn": Callable(self, "_t1_ch2_02")},
		{"id": "T1_CH2_03", "title": "Ch II lighting all 3 buoys updates mission_done=3 and marks buoy props lit", "fn": Callable(self, "_t1_ch2_03")},
		{"id": "T1_CH2_04", "title": "Ch II companion uses Dolphin actor/summon rather than invisible dog bark", "fn": Callable(self, "_t1_ch2_04")},
		{"id": "T1_CH2_05", "title": "Ch II completing 3 buoys + encounters opens end banner and marks Ch II completed", "fn": Callable(self, "_t1_ch2_05")},

		# Area 5: Chapter III — perivadisi (5)
		{"id": "T1_CH3_01", "title": "Ch III perivadisi loads in balloon mode with Poyraz hidden and 3-act moments", "fn": Callable(self, "_t1_ch3_01")},
		{"id": "T1_CH3_02", "title": "Ch III balloon move_up and move_down adjust altitude within [0.08, 0.95]", "fn": Callable(self, "_t1_ch3_02")},
		{"id": "T1_CH3_03", "title": "Ch III wind bands vary horizontal speed and HUD shows wind_gauge / hides whistle", "fn": Callable(self, "_t1_ch3_03")},
		{"id": "T1_CH3_04", "title": "Ch III companion uses Wind-Lantern gust push instead of dog bark", "fn": Callable(self, "_t1_ch3_04")},
		{"id": "T1_CH3_05", "title": "Ch III hero_balloon collision matches sprite and story_ch3_gale uses dedicated art", "fn": Callable(self, "_t1_ch3_05")},

		# Area 6: Chapter IV — fenerburnu (5)
		{"id": "T1_CH4_01", "title": "Ch IV fenerburnu loads in lighthouse mode when unlocked with moments and storm boss", "fn": Callable(self, "_t1_ch4_01")},
		{"id": "T1_CH4_02", "title": "Ch IV terrain climbs to cliff plateau and uses distinct storm ground biome", "fn": Callable(self, "_t1_ch4_02")},
		{"id": "T1_CH4_03", "title": "Ch IV enc_ch4_tempest and ch4_fresnel have distinct slide IDs", "fn": Callable(self, "_t1_ch4_03")},
		{"id": "T1_CH4_04", "title": "Ch IV requires ch4_fresnel moment to complete chapter", "fn": Callable(self, "_t1_ch4_04")},
		{"id": "T1_CH4_05", "title": "Ch IV story_ch4_tempest uses dedicated storybook art instead of panorama fallback", "fn": Callable(self, "_t1_ch4_05")},

		# Area 7: Chapter V — doguekspresi (5)
		{"id": "T1_CH5_01", "title": "Ch V doguekspresi loads in train mode with samovar, viaduct, whistle, and encounters", "fn": Callable(self, "_t1_ch5_01")},
		{"id": "T1_CH5_02", "title": "Ch V DefneController and ChapterWorld implement dedicated train mode visuals & motion", "fn": Callable(self, "_t1_ch5_02")},
		{"id": "T1_CH5_03", "title": "Ch V dedicated train assets exist in assets/ch5 and appear in chapter props", "fn": Callable(self, "_t1_ch5_03")},
		{"id": "T1_CH5_04", "title": "Ch V moments (samovar tea, viaduct, steam whistle) work and ch5_whistle is required", "fn": Callable(self, "_t1_ch5_04")},
		{"id": "T1_CH5_05", "title": "Ch V uses rail ballast ground biome and story_ch5_echo uses dedicated art", "fn": Callable(self, "_t1_ch5_05")},

		# Area 8: Chapter VI — taskasaba (5)
		{"id": "T1_CH6_01", "title": "Ch VI taskasaba loads in festival mode with ritual lanterns, bandir, secret, and encounters", "fn": Callable(self, "_t1_ch6_01")},
		{"id": "T1_CH6_02", "title": "Ch VI uses dedicated assets/ch6 Stone Town art instead of purple Ch I clones", "fn": Callable(self, "_t1_ch6_02")},
		{"id": "T1_CH6_03", "title": "Ch VI warm_festival reaches full festival warmth with Ch VI lanterns", "fn": Callable(self, "_t1_ch6_03")},
		{"id": "T1_CH6_04", "title": "Ch VI ch6_home has distinct slide_id from enc_ch6_night and is required to finish", "fn": Callable(self, "_t1_ch6_04")},
		{"id": "T1_CH6_05", "title": "Ch VI uses stone cobble ground and final end banner hides Next Chapter button", "fn": Callable(self, "_t1_ch6_05")},

		# Area 9: Protected poyraz_hero.png 12x10 ArrayMesh & Shader (5)
		{"id": "T1_POY_01", "title": "poyraz_hero.png loads at 640x501 and matches PoyrazCompanion mesh texture", "fn": Callable(self, "_t1_poy_01")},
		{"id": "T1_POY_02", "title": "PoyrazCompanion dog_mesh is 12x10 ArrayMesh with 720 vertices (240 triangles)", "fn": Callable(self, "_t1_poy_02")},
		{"id": "T1_POY_03", "title": "PoyrazCompanion ShaderMaterial exposes walk_phase, move_blend, wag_amp and UV masks", "fn": Callable(self, "_t1_poy_03")},
		{"id": "T1_POY_04", "title": "Walking and barking dynamically drive Poyraz shader uniforms walk_phase, move_blend, wag_amp", "fn": Callable(self, "_t1_poy_04")},
		{"id": "T1_POY_05", "title": "Protected poyraz_hero.png 12x10 mesh & shader persist across all 4 land chapters", "fn": Callable(self, "_t1_poy_05")},

		# Area 10: Battle Arena (6)
		{"id": "T1_BAT_01", "title": "BattleOverlay starts in CHOOSE state with 4 actions and combo locked below 3 bond", "fn": Callable(self, "_t1_bat_01")},
		{"id": "T1_BAT_02", "title": "Battle beam action enters TIMING, deals damage on confirm, and adds +1 bond", "fn": Callable(self, "_t1_bat_02")},
		{"id": "T1_BAT_03", "title": "Battle bark action weakens enemy attack and adds +1 bond", "fn": Callable(self, "_t1_bat_03")},
		{"id": "T1_BAT_04", "title": "Battle shelter action heals warmth and guards incoming enemy damage", "fn": Callable(self, "_t1_bat_04")},
		{"id": "T1_BAT_05", "title": "Battle combo activates at 3 bond charges, deals heavy radiant damage + heal, and wins", "fn": Callable(self, "_t1_bat_05")},
		{"id": "T1_BAT_06", "title": "Battle uses chapter-distinct spirit sprites and supports full-arena tap during TIMING", "fn": Callable(self, "_t1_bat_06")},

		# Area 11: Storybook Slides & Journal Memories (5)
		{"id": "T1_STR_01", "title": "All 5 previously missing slides use dedicated assets/story art (no panorama fallbacks)", "fn": Callable(self, "_t1_str_01")},
		{"id": "T1_STR_02", "title": "StorybookOverlay show_slides([]) emits finished immediately without staying open", "fn": Callable(self, "_t1_str_02")},
		{"id": "T1_STR_03", "title": "Journal displays accurate summary counters for completed chapters, moments, and lights", "fn": Callable(self, "_t1_str_03")},
		{"id": "T1_STR_04", "title": "Journal displays readable memory body text (caption_key) for discovered moments", "fn": Callable(self, "_t1_str_04")},
		{"id": "T1_STR_05", "title": "Journal masks undiscovered moments and locked chapters appropriately", "fn": Callable(self, "_t1_str_05")},

		# Area 12: Audio Bank, Buses & 0 ObjectDB Leaks (5)
		{"id": "T1_AUD_01", "title": "Audio autoload exposes complete public SFX/music/ambient/mute/pause API", "fn": Callable(self, "_t1_aud_01")},
		{"id": "T1_AUD_02", "title": "assets/audio/ contains pre-baked WAV/OGG music and SFX bank files", "fn": Callable(self, "_t1_aud_02")},
		{"id": "T1_AUD_03", "title": "Audio uses AudioStreamPlayer buses instead of AudioStreamGenerator _process loop", "fn": Callable(self, "_t1_aud_03")},
		{"id": "T1_AUD_04", "title": "Mute toggle updates Audio mute state and persists GameState.muted", "fn": Callable(self, "_t1_aud_04")},
		{"id": "T1_AUD_05", "title": "Playing all Audio SFX and ambient methods produces 0 orphan nodes", "fn": Callable(self, "_t1_aud_05")},
		{"id": "T1_AUD_06", "title": "All music & ambient OGG loops are >= 45s AudioStreamOggVorbis, crossfade active & Credits modal works", "fn": Callable(self, "_t1_aud_06")},

		# Area 13: TR/EN Localization Parity & Live Refresh (5)
		{"id": "T1_I18N_01", "title": "I18n TR and EN dictionaries have 100% key parity and non-empty translations", "fn": Callable(self, "_t1_i18n_01")},
		{"id": "T1_I18N_02", "title": "I18n tr_text switches between TR and EN and falls back safely on unknown keys", "fn": Callable(self, "_t1_i18n_02")},
		{"id": "T1_I18N_03", "title": "I18n exposes and emits language_changed(lang) signal on toggle", "fn": Callable(self, "_t1_i18n_03")},
		{"id": "T1_I18N_04", "title": "I18n contains all M2/M4 keys (wind_lantern, pause.*, iap.bullet*, hint.*, ch*.cap*)", "fn": Callable(self, "_t1_i18n_04")},
		{"id": "T1_I18N_05", "title": "Toggling language live refreshes Title, HUD, and active overlays", "fn": Callable(self, "_t1_i18n_05")},

		# Area 14: Mobile Controls, Safe Area, Pause, StoreService, Export & VRAM (8)
		{"id": "T1_MOB_01", "title": "Mobile pad uses TouchScreenButton multi-touch controls and right-thumb interact", "fn": Callable(self, "_t1_mob_01")},
		{"id": "T1_MOB_02", "title": "HudOverlay supports safe-area inset margins for notched displays", "fn": Callable(self, "_t1_mob_02")},
		{"id": "T1_MOB_03", "title": "Pause menu exists with resume, restart, language, sound, and home controls", "fn": Callable(self, "_t1_mob_03")},
		{"id": "T1_MOB_04", "title": "StoreService autoload exists with billing, restore, price, and completion signals", "fn": Callable(self, "_t1_mob_04")},
		{"id": "T1_MOB_05", "title": "Locked Ch IV-VI opens IAP Paywall modal with bullets and Restore rather than silent unlock", "fn": Callable(self, "_t1_mob_05")},
		{"id": "T1_MOB_06", "title": "export_presets.cfg exists with Android/iOS presets and MOBILE_EXPORT.md is updated", "fn": Callable(self, "_t1_mob_06")},
		{"id": "T1_MOB_07", "title": "Large PNG .import files use lossy WebP (compress/mode=1) and mipmaps for a small download", "fn": Callable(self, "_t1_mob_07")},
		{"id": "T1_MOB_08", "title": "DefneController glow uses GradientTexture2D (no 16K pixel loop) and PointLight2D count is bounded", "fn": Callable(self, "_t1_mob_08")},
		{"id": "T1_PERF_01", "title": "Staggered GPU texture warmup preloads chapter/battle textures and first battle opens < 100ms", "fn": Callable(self, "_t1_perf_01")},
		{"id": "T1_INP_01", "title": "InputMap separates Space jump from E interact, focus hold-repeat (0.42s/0.12s) & dynamic device hints work", "fn": Callable(self, "_t1_inp_01")},
		{"id": "T1_CMB_HITSTOP", "title": "Combat & world hazard hits trigger real hit-stop freezing actor pose while VFX animate, then release recoil", "fn": Callable(self, "_t1_cmb_hitstop")},
		{"id": "T1_VIS_CONTRAST", "title": "Dark chapters (Ch IV & VI) preserve walkable rim lines, hazard glows, PointLight2D budget & bg separation", "fn": Callable(self, "_t1_vis_contrast")},
		{"id": "T1_CAM_JITTER", "title": "Camera tracks Walk, Boat (wave-bob decoupled) and Balloon smoothly with zero directional jitter", "fn": Callable(self, "_t1_cam_jitter")},
		{"id": "T1_REG_AUDIT_08", "title": "Regression guard for historical P0 audit bugs (ChII replay buoys, ChI digSpots, ChIII max-alt boss, ChIV/VI lantern gate)", "fn": Callable(self, "_t1_reg_audit_08")},
		{"id": "T1_R1_01", "title": "R1.1 Challenge mode removes 18.0 warmth floor and passive +1.4/s regen", "fn": Callable(self, "_t1_r1_01")},
		{"id": "T1_R1_02", "title": "R1.1 Story mode retains soft warmth protection (0.6x dmg, 18.0 floor, +1.4/s regen)", "fn": Callable(self, "_t1_r1_02")},
		{"id": "T1_R1_03", "title": "R1.2 All 6 chapters provide 2-3 checkpoints within PointLight2D budget", "fn": Callable(self, "_t1_r1_03")},
		{"id": "T1_R1_04", "title": "R1.2 0-warmth triggers KO and respawns at active checkpoint with 80 warmth & KO counter", "fn": Callable(self, "_t1_r1_04")},
		{"id": "T1_R1_05", "title": "R1.3 Whistle enforces 3.5s cooldown with HUD whistle_cd_bar and unlocks after 3.5s", "fn": Callable(self, "_t1_r1_05")},
		{"id": "T1_R1_06", "title": "R1.3 Bond >= 75% activates golden aura (+10% speed and brighter lantern)", "fn": Callable(self, "_t1_r1_06")},

		# Area 16: R2 Extended Chapters I-VI Mechanics & Puzzles (8)
		{"id": "T1_R2_01", "title": "R2 Chapters I-VI span 215..390u with skirmish+boss encounters and ch*_secret memories", "fn": Callable(self, "_t1_r2_01")},
		{"id": "T1_R2_02", "title": "R2 Ch I patrolling hazards move and scent/switch puzzle opens locked gate", "fn": Callable(self, "_t1_r2_02")},
		{"id": "T1_R2_03", "title": "R2 Ch II Wave-Hop clears jumpable reef, currents push boat, dolphin chain grants bonus", "fn": Callable(self, "_t1_r2_03")},
		{"id": "T1_R2_04", "title": "R2 Ch III Thermal updrafts lift balloon, windRings boost speed, storm corridor hurts", "fn": Callable(self, "_t1_r2_04")},
		{"id": "T1_R2_05", "title": "R2 Ch IV Telegraphed Lodos gusts push exposed Defne vs shelter wall or Poyraz brace", "fn": Callable(self, "_t1_r2_05")},
		{"id": "T1_R2_06", "title": "R2 Ch V Carriage roof gaps drop Defne, steam vents hurt when active, tunnel narrows on low warmth", "fn": Callable(self, "_t1_r2_06")},
		{"id": "T1_R2_07", "title": "R2 Ch VI 4-lantern ritual rejects wrong order and lights festival + shadow sparks patrol", "fn": Callable(self, "_t1_r2_07")},
		{"id": "T1_R2_08", "title": "R2 Upper ledge bonus routes unlock hidden ch*_secret memories in GameState & Journal", "fn": Callable(self, "_t1_r2_08")},

		# Area 17: R3 Skill-Based Combat, Active Parry & Spirit Mechanics (6)
		{"id": "T1_R3_01", "title": "R3.1 Active Parry during SAVUN!/PARRY! cuts dmg ~60%, reflects spark, adds +1 bond", "fn": Callable(self, "_t1_r3_01")},
		{"id": "T1_R3_02", "title": "R3.1 Missed/no-input parry applies full dmg and resolves turn cleanly <= 4.0s", "fn": Callable(self, "_t1_r3_02")},
		{"id": "T1_R3_03", "title": "R3.2 Ch II Boss (armor_regen) regenerates shield on even non-shield turns", "fn": Callable(self, "_t1_r3_03")},
		{"id": "T1_R3_04", "title": "R3.2 Ch III Boss (accel_bar) accelerates timing cursor speed over timing_elapsed", "fn": Callable(self, "_t1_r3_04")},
		{"id": "T1_R3_05", "title": "R3.2 Ch IV Boss (double_strike) executes 2 sequential parryable enemy hits", "fn": Callable(self, "_t1_r3_05")},
		{"id": "T1_R3_06", "title": "R3.2 Ch VI Boss (phase2_enrage) triggers Phase 2 Enrage at <= 50% HP", "fn": Callable(self, "_t1_r3_06")},

		# Area 18: R4 Difficulty Selector, Golden Lantern Stars & I18n (6)
		{"id": "T1_R4_01", "title": "R4.1 Title difficulty selector defaults to challenge and toggles to story", "fn": Callable(self, "_t1_r4_01")},
		{"id": "T1_R4_02", "title": "R4.1 Pause difficulty selector toggles mid-chapter and persists across reboot", "fn": Callable(self, "_t1_r4_02")},
		{"id": "T1_R4_03", "title": "R4.1/4.2 Corrupt difficulty and out-of-range chapter_stars sanitize safely on load", "fn": Callable(self, "_t1_r4_03")},
		{"id": "T1_R4_04", "title": "R4.2 Golden Lantern Stars award 1, 2, or 3 stars based on collection & KO count", "fn": Callable(self, "_t1_r4_04")},
		{"id": "T1_R4_05", "title": "R4.2 End Banner and Journey Atlas display earned Golden Lantern Stars (>= 16px)", "fn": Callable(self, "_t1_r4_05")},
		{"id": "T1_R4_06", "title": "R4.3 All new R1-R4 I18n keys have 100% TR/EN parity and live-refresh UI", "fn": Callable(self, "_t1_r4_06")},
	]

func run(h: Variant, filter: String = "") -> void:
	for c in get_case_defs():
		var cid := String(c["id"])
		var title := String(c["title"])
		if filter != "" and not cid.to_lower().contains(filter.to_lower()) and not title.to_lower().contains(filter.to_lower()):
			continue
		await h.run_case(1, cid, title, c["fn"])

# ---------------------------------------------------------------------------
# Area 1: Startup & Core Contracts
# ---------------------------------------------------------------------------

func _t1_core_01(h: Variant) -> void:
	h.reset_clean_save()
	var m: Node = await h.boot_main()
	h.assert_not_null(m, "Main node must boot")
	h.assert_not_null(h.get_world(), "ChapterWorld child must exist")
	h.assert_not_null(h.get_hud(), "HudOverlay child must exist")
	h.assert_not_null(h.get_battle(), "BattleOverlay child must exist")
	h.assert_not_null(h.get_storybook(), "StorybookOverlay child must exist")
	h.assert_not_null(h.get_game_state(), "GameState autoload must exist")
	h.assert_not_null(h.get_i18n(), "I18n autoload must exist")
	h.assert_not_null(h.get_audio(), "Audio autoload must exist")

func _t1_core_02(h: Variant) -> void:
	var cd: Script = h.get_chapters_data()
	h.assert_not_null(cd, "ChaptersData script must load")
	var chapters: Array = h.get_chapters()
	h.assert_eq(chapters.size(), 6, "ChaptersData.get_all() count")
	var expected_ids := ["zeytinlik", "turkuaz", "perivadisi", "fenerburnu", "doguekspresi", "taskasaba"]
	var expected_modes := ["walk", "boat", "balloon", "lighthouse", "train", "festival"]
	for i in range(6):
		if i < chapters.size():
			var ch: Dictionary = chapters[i]
			h.assert_eq(String(ch.get("id", "")), expected_ids[i], "Chapter %d id" % i)
			h.assert_eq(String(ch.get("mode", "")), expected_modes[i], "Chapter %d mode" % i)
			h.assert_gt(float(ch.get("length", 0.0)), 100.0, "Chapter %d length" % i)

func _t1_core_03(h: Variant) -> void:
	var chapters: Array = h.get_chapters()
	var land_modes := ["walk", "balloon", "lighthouse", "train", "festival"]
	var seen_ground_tex := {}
	var seen_shader_modes := {}
	for ch in chapters:
		var cid = String(ch.get("id", ""))
		var mode = String(ch.get("mode", ""))
		if mode in land_modes:
			var gtex = String(ch.get("ground_tex", ""))
			var gsh = String(ch.get("ground_shader_mode", ""))
			h.assert_ne(gtex, "", "Chapter %s must define biome ground_tex" % cid)
			if gtex != "":
				h.assert_file_exists(gtex, "Chapter %s ground_tex file" % cid)
				seen_ground_tex[gtex] = true
			h.assert_ne(gsh, "", "Chapter %s must define ground_shader_mode" % cid)
			if gsh != "":
				seen_shader_modes[gsh] = true
		if cid in ["turkuaz", "fenerburnu", "doguekspresi", "taskasaba"]:
			var req = ch.get("required_moments", [])
			h.assert_true(req is Array and (req as Array).size() > 0, "Chapter %s must define required_moments" % cid)
	h.assert_ge(float(seen_ground_tex.size()), 4.0, "Land chapters should have distinct biome ground textures")
	h.assert_ge(float(seen_shader_modes.size()), 4.0, "Land chapters should have distinct ground shader modes")

func _t1_core_04(h: Variant) -> void:
	var cd: Script = h.get_chapters_data()
	for ch in h.get_chapters():
		var cid = String(ch.get("id", ""))
		var length = float(ch.get("length", 140.0))
		for sample_x in [0.0, length * 0.25, length * 0.5, length * 0.75, length]:
			var hy = float(cd.call("height_at", cid, sample_x))
			var py = float(cd.call("ground_pixel_y", cid, sample_x))
			h.assert_false(is_nan(hy) or is_inf(hy), "height_at finite for %s @ %s" % [cid, sample_x])
			h.assert_false(is_nan(py) or is_inf(py), "ground_pixel_y finite for %s @ %s" % [cid, sample_x])
			h.assert_lt(py, 1200.0, "ground_pixel_y within world bounds for %s" % cid)

func _t1_core_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "completed_chapters": [0, 1, 2], "current_chapter": 2, "full_unlocked": true})
	await h.boot_main()
	var w = h.get_world()
	var counts: Array[int] = []
	for spec in [[0, "zeytinlik", "walk"], [1, "turkuaz", "boat"], [2, "perivadisi", "balloon"], [0, "zeytinlik", "walk"]]:
		var idx := int(spec[0])
		var expected_id := String(spec[1])
		var expected_mode := String(spec[2])
		h.assert_true(await h.enter_chapter_via_ui(idx), "Chapter %d must load" % idx)
		var ch: Dictionary = h.get_main().get("chapter")
		h.assert_eq(String(ch.get("id", "")), expected_id, "Loaded chapter id for %d" % idx)
		h.assert_eq(String(ch.get("mode", "")), expected_mode, "Loaded chapter mode for %d" % idx)
		counts.append(w.get_child_count())
	# Re-entering Ch 0 should produce the exact same child count (no lingering queue_free ghosts)
	h.assert_eq(counts[3], counts[0], "Re-loading Chapter I must not accumulate stale children")

# ---------------------------------------------------------------------------
# Area 2: Prologue
# ---------------------------------------------------------------------------

func _t1_prol_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": false})
	await h.boot_main()
	var hud = h.get_hud()
	var sb = h.get_storybook()
	h.tap_control(hud.get("title_btn_play"))
	await h.step_frames(3)
	h.assert_true(bool(sb.get("visible")), "StorybookOverlay must open on first Start")
	var slides: Array = sb.get("slides")
	h.assert_eq(slides.size(), 3, "Prologue should contain 3 short slides (incl. Grandpa's note) so play starts fast")
	if slides.size() > 0:
		h.assert_eq(String(slides[0].get("id", "")), "prologue_2", "First prologue slide id (hands + lantern close-up)")

func _t1_prol_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": false})
	await h.boot_main()
	var hud = h.get_hud()
	var sb = h.get_storybook()
	h.tap_control(hud.get("title_btn_play"))
	await h.step_frames(2)
	for i in range(3):
		h.assert_true(bool(sb.get("visible")), "Storybook visible on slide %d" % i)
		h.assert_eq(int(sb.get("idx")), i, "Current slide idx")
		var title_lbl = sb.get("title_lbl")
		var text_lbl = sb.get("text_lbl")
		h.assert_ne(String(title_lbl.get("text")), "", "Prologue slide %d title non-empty" % (i + 1))
		h.assert_false(String(title_lbl.get("text")).begins_with("prologue."), "Prologue slide %d title localized" % (i + 1))
		h.assert_ne(String(text_lbl.get("text")), "", "Prologue slide %d text non-empty" % (i + 1))
		h.tap_control(sb.get("btn_next"))
		await h.step_frames(2)

func _t1_prol_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": false})
	await h.boot_main()
	var hud = h.get_hud()
	var sb = h.get_storybook()
	var gs = h.get_game_state()
	h.tap_control(hud.get("title_btn_play"))
	await h.step_frames(2)
	await h.dismiss_storybook_if_open()
	h.assert_false(bool(sb.get("visible")), "Storybook closes after prologue_4")
	h.assert_true(bool(gs.get("prologue_seen")), "GameState.prologue_seen marked true")
	h.assert_false(bool(h.get_defne().get("paused")), "Defne unpaused in Ch I after prologue")
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_eq(String(ch.get("id", "")), "zeytinlik", "Prologue finishes into Chapter I zeytinlik")
	h.assert_false(bool(hud.get("title_panel").get("visible")), "Title screen hidden after entering Ch I")

func _t1_prol_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var hud = h.get_hud()
	var sb = h.get_storybook()
	h.tap_control(hud.get("title_btn_prologue"))
	await h.step_frames(2)
	h.assert_true(bool(sb.get("visible")), "Watch Prologue opens StorybookOverlay")
	h.tap_control(sb.get("btn_skip"))
	await h.step_frames(2)
	h.assert_false(bool(sb.get("visible")), "Skip closes StorybookOverlay")

func _t1_prol_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": false})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "prologue_4", "title_key": "prologue.4.title", "text_key": "prologue.4.text"}])
	await h.step_frames(2)
	var art_rect = sb.get("art_rect")
	var tex = art_rect.get("texture")
	h.assert_not_null(tex, "prologue_4 texture must load")
	if tex != null:
		var rpath := String(tex.resource_path)
		h.assert_ne(rpath, "res://assets/ch1/bg_aegean_panorama.png", "prologue_4 must NOT fallback to bg_aegean_panorama.png")
		h.assert_contains(rpath, "story", "prologue_4 should use dedicated assets/story art")

# ---------------------------------------------------------------------------
# Area 3: Chapter I — zeytinlik
# ---------------------------------------------------------------------------

func _t1_ch1_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(String(ch.get("id", "")), "zeytinlik", "Ch I id")
	h.assert_eq(String(ch.get("mode", "")), "walk", "Ch I mode")
	h.assert_true(bool(ch.get("free", false)), "Ch I is free")
	h.assert_ge(float((ch.get("moments", []) as Array).size()), 4.0, "Ch I has >= 4 moments (incl. ch1_secret)")
	h.assert_ge(float((ch.get("collectibles", []) as Array).size()), 9.0, "Ch I has >= 9 collectibles")
	h.assert_ge(float((ch.get("hazards", []) as Array).size()), 3.0, "Ch I has >= 3 hazards")
	h.assert_ge(float((ch.get("encounters", []) as Array).size()), 2.0, "Ch I has skirmish + boss encounters")
	var cps: Array = ch.get("checkpoints", [])
	h.assert_true(cps.size() >= 2 and cps.size() <= 3, "Ch I has 2-3 checkpoints")
	h.assert_ge(float((ch.get("switches", []) as Array).size()), 1.0, "Ch I has pressure switch puzzle")

func _t1_ch1_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var defne = h.get_defne()
	var x0 = float(defne.call("get_progress_x"))
	var jumped_count := [0]
	var step_count := [0]
	defne.connect("jumped", func(): jumped_count[0] += 1)
	defne.connect("footstep", func(): step_count[0] += 1)
	h.press_action("move_right")
	await h.step_physics(0.7)
	await h.tap_action("jump", 3)
	await h.step_physics(0.35)
	h.release_action("move_right")
	var x1 = float(defne.call("get_progress_x"))
	h.assert_gt(x1, x0 + 1.0, "Defne must walk forward in Ch I")
	h.assert_gt(float(jumped_count[0]), 0.0, "Defne jump must emit jumped signal")
	h.assert_gt(float(step_count[0]), 0.0, "Defne walk must emit footstep signal")

func _t1_ch1_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var gs = h.get_game_state()
	var hud = h.get_hud()
	var ch: Dictionary = h.get_main().get("chapter")
	for mid in ["ch1_embers", "ch1_bell", "ch1_milestone"]:
		h.place_defne_at_world_x(h.get_moment_x(ch, mid))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
		h.assert_true(bool(gs.call("has_moment", "zeytinlik", mid)), "Moment %s discovered" % mid)
		var cap_lbl = hud.get("caption_lbl")
		# Since v0.15 a story card holds the caption back until it closes (one reading text at a time).
		var card_up := bool(hud.get("story_card_panel").get("visible")) and String(hud.get("_pending_caption")) != ""
		h.assert_true(bool(cap_lbl.get("visible")) or card_up, "Caption visible (or queued behind story card) for %s" % mid)

func _t1_ch1_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	var bond_before = float(m.get("bond"))
	h.place_defne_at_world_x(h.get_hazard_x(ch, "h1_b1") - 3.0)
	await h.step_frames(2)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	var cleared: Array = m.get("cleared_hazards")
	h.assert_true(cleared.has("h1_b1"), "h1_b1 bramble cleared by whistle")
	h.assert_ge(float(m.get("bond")), bond_before + 15.0, "Whistle clear grants +15 bond")

func _t1_ch1_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var gs = h.get_game_state()
	var w = h.get_world()
	var ch: Dictionary = h.get_main().get("chapter")
	var poyraz = h.get_poyraz()
	h.assert_has_method(poyraz, "dig_at", "PoyrazCompanion must support additive dig_at(target_px)")
	var col_nodes: Dictionary = w.get("collectible_nodes")
	h.assert_true(col_nodes.has("c1_d1"), "c1_d1 digSpot node spawned")
	if col_nodes.has("c1_d1"):
		var dnode: Node = col_nodes["c1_d1"]
		h.assert_gt(float(dnode.get_child_count()), 1.0, "c1_d1 digSpot has visual mound/marker children")
	var d1_x := float(h.get_collectible(ch, "c1_d1").get("x", 26.0))
	h.place_defne_at_world_x(d1_x - 0.5)
	await h.step_frames(2)
	await h.tap_action("whistle", 3)
	await h.step_physics(0.8)
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d1")), "c1_d1 digSpot collected via whistle/Poyraz dig")
	await h.wait_whistle_ready()
	var d2_x := float(h.get_collectible(ch, "c1_d2").get("x", 94.0))
	h.place_defne_at_world_x(d2_x - 0.5)
	await h.step_frames(2)
	await h.tap_action("whistle", 3)
	await h.step_physics(0.8)
	h.assert_true(bool(gs.call("has_light", "zeytinlik", "c1_d2")), "c1_d2 digSpot collected via whistle/Poyraz dig")

func _t1_ch1_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "story_ch1_mist", "title_key": "story.ch1.mist.title", "text_key": "story.ch1.mist.text"}])
	await h.step_frames(2)
	var tex = sb.get("art_rect").get("texture")
	h.assert_not_null(tex, "story_ch1_mist texture loads")
	if tex != null:
		h.assert_ne(String(tex.resource_path), "res://assets/ch1/bg_aegean_panorama.png", "story_ch1_mist must NOT fallback to bg_aegean_panorama.png")

# ---------------------------------------------------------------------------
# Area 4: Chapter II — turkuaz
# ---------------------------------------------------------------------------

func _t1_ch2_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	await h.enter_chapter_via_ui(1)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(String(ch.get("id", "")), "turkuaz", "Ch II id")
	h.assert_eq(String(ch.get("mode", "")), "boat", "Ch II mode")
	h.assert_ge(int(m.get("mission_total")), 4, "Ch II mission_total >= 4 (3 buoys + skirmish + boss)")
	h.assert_ge(float((ch.get("collectibles", []) as Array).size()), 6.0, "Ch II has >= 6 seasparks")
	h.assert_ge(float((ch.get("hazards", []) as Array).size()), 4.0, "Ch II has >= 4 hazards")
	h.assert_ge(float((ch.get("encounters", []) as Array).size()), 2.0, "Ch II has skirmish + boss encounters")
	var cps: Array = ch.get("checkpoints", [])
	h.assert_true(cps.size() >= 2 and cps.size() <= 3, "Ch II has 2-3 checkpoints")

func _t1_ch2_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Ch II must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Ch II id")
	var defne = h.get_defne()
	var oar_count := [0]
	defne.connect("oar_pulled", func(): oar_count[0] += 1)
	h.press_action("move_right")
	await h.step_physics(0.9)
	h.release_action("move_right")
	h.assert_gt(float(defne.call("get_progress_x")), 1.2, "Boat moves forward")
	h.assert_gt(float(oar_count[0]), 0.0, "Rowing emits oar_pulled")
	var extra_oar = defne.get("boat_oar")
	h.assert_null(extra_oar, "Redundant Polygon2D boat_oar must be removed over sandal_boat.png (F8)")

func _t1_ch2_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Ch II must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Ch II id")
	var m = h.get_main()
	var w = h.get_world()
	var ch: Dictionary = m.get("chapter")
	h.assert_has_method(w, "mark_moment_lit", "ChapterWorld must expose mark_moment_lit(moment_id)")
	await h.light_required_moments(ch)
	h.assert_eq(int(m.get("mission_done")), 3, "All 3 buoys lit -> mission_done == 3")

func _t1_ch2_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Ch II must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Ch II id")
	var w = h.get_world()
	var ch: Dictionary = h.get_main().get("chapter")
	var poyraz = h.get_poyraz()
	var hud = h.get_hud()
	h.assert_false(bool(poyraz.get("visible")), "Poyraz dog hidden in Ch II boat mode")
	h.assert_has_method(w, "summon_dolphin", "ChapterWorld must expose summon_dolphin(target_px) in Ch II (F10)")
	h.place_defne_at_world_x(h.get_hazard_x(ch, "h2_r1") - 3.0)
	await h.step_frames(2)
	await h.tap_action("whistle", 2)
	await h.step_frames(3)
	var toast_txt = String(hud.get("toast_lbl").get("text"))
	h.assert_eq(toast_txt, h.tr_text("toast.dolphin"), "Ch II hazard clear must show toast.dolphin, not dog toast")

func _t1_ch2_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Ch II must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "turkuaz", "Ch II id")
	var m = h.get_main()
	var gs = h.get_game_state()
	var ch: Dictionary = m.get("chapter")
	await h.light_required_moments(ch)
	h.assert_true(await h.defeat_all_chapter_encounters(ch), "Must defeat Ch II skirmish + enc_ch2_squall")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch II completes after 3 buoys + encounters")
	var cc: Array = gs.get("completed_chapters")
	h.assert_true(cc.has(1), "Ch II index 1 recorded in completed_chapters")

# ---------------------------------------------------------------------------
# Area 5: Chapter III — perivadisi
# ---------------------------------------------------------------------------

func _t1_ch3_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	await h.enter_chapter_via_ui(2)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(String(ch.get("id", "")), "perivadisi", "Ch III id")
	h.assert_eq(String(ch.get("mode", "")), "balloon", "Ch III mode")
	h.assert_false(bool(h.get_poyraz().get("visible")), "Poyraz hidden in Ch III balloon mode")
	h.assert_ge(float((ch.get("moments", []) as Array).size()), 4.0, "Ch III has >= 4 moments (incl. ch3_secret)")

func _t1_ch3_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Ch III must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "perivadisi", "Ch III id")
	var defne = h.get_defne()
	var alt0 = float(defne.get("altitude"))
	h.press_action("move_up")
	await h.step_physics(0.6)
	h.release_action("move_up")
	var alt_up = float(defne.get("altitude"))
	h.assert_gt(alt_up, alt0 + 0.05, "move_up increases balloon altitude")
	h.press_action("move_down")
	await h.step_physics(0.8)
	h.release_action("move_down")
	var alt_dn = float(defne.get("altitude"))
	h.assert_lt(alt_dn, alt_up - 0.05, "move_down decreases balloon altitude")

func _t1_ch3_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Ch III must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "perivadisi", "Ch III id")
	var defne = h.get_defne()
	var hud = h.get_hud()
	# Check wind bands: mid band (0.34..0.64) pushes backward, high (>=0.64) pushes fast forward
	defne.set("altitude", 0.50)
	await h.step_physics(0.4)
	var vx_mid = float(defne.get("velocity").x)
	defne.set("altitude", 0.80)
	await h.step_physics(1.6)
	var vx_high = float(defne.get("velocity").x)
	h.assert_lt(vx_mid, 0.0, "Mid altitude band pushes balloon against wind")
	h.assert_gt(vx_high, 200.0, "High altitude band pushes balloon fast forward")
	var wg = h.get_wind_gauge(hud)
	h.assert_not_null(wg, "HUD must expose wind_gauge in balloon mode (F16)")
	if wg != null:
		h.assert_true(bool(wg.get("visible")), "HUD wind_gauge must be visible in balloon mode (F16)")
	var btn_wh = hud.get("btn_whistle")
	if btn_wh != null:
		h.assert_false(bool(btn_wh.get("visible")), "Whistle dog button must be hidden in balloon mode (F16)")

func _t1_ch3_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Ch III must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "perivadisi", "Ch III id")
	var w = h.get_world()
	var hud = h.get_hud()
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_has_method(w, "trigger_wind_lantern", "ChapterWorld must expose trigger_wind_lantern in Ch III (F10)")
	h.place_defne_at_world_x(h.get_hazard_x(ch, "h3_g1") - 3.0)
	await h.step_frames(2)
	await h.tap_action("whistle", 2)
	await h.step_frames(3)
	var toast_txt = String(hud.get("toast_lbl").get("text"))
	h.assert_eq(toast_txt, h.tr_text("toast.wind_lantern"), "Ch III hazard clear must show toast.wind_lantern, not dog toast")

func _t1_ch3_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Ch III must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "perivadisi", "Ch III id")
	var defne = h.get_defne()
	var shapes = h.find_nodes_of_type(defne, "CollisionShape2D")
	h.assert_gt(float(shapes.size()), 0.0, "Defne has CollisionShape2D in balloon mode")
	if shapes.size() > 0:
		var col_y := float((shapes[0] as Node2D).position.y)
		# hero_balloon sprite is centered around y=-110; feet capsule at -52 misses high hitboxes
		h.assert_le(col_y, -80.0, "Balloon CollisionShape2D must align up with hero_balloon.png sprite")
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "story_ch3_gale", "title_key": "story.ch3.gale.title", "text_key": "story.ch3.gale.text"}])
	await h.step_frames(2)
	var tex = sb.get("art_rect").get("texture")
	h.assert_not_null(tex, "story_ch3_gale texture loads")
	if tex != null:
		h.assert_ne(String(tex.resource_path), "res://assets/ch3/bg_cappadocia_panorama.png", "story_ch3_gale must NOT fallback to bg_cappadocia_panorama.png")

# ---------------------------------------------------------------------------
# Area 6: Chapter IV — fenerburnu
# ---------------------------------------------------------------------------

func _t1_ch4_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(3)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(String(ch.get("id", "")), "fenerburnu", "Ch IV id")
	h.assert_eq(String(ch.get("mode", "")), "lighthouse", "Ch IV mode")
	h.assert_false(bool(ch.get("free", true)), "Ch IV is paid")
	h.assert_ge(float((ch.get("moments", []) as Array).size()), 3.0, "Ch IV has >= 3 moments (incl. ch4_secret)")

func _t1_ch4_02(h: Variant) -> void:
	var cd = h.get_chapters_data()
	var h0 = float(cd.call("height_at", "fenerburnu", 5.0))
	var h1 = float(cd.call("height_at", "fenerburnu", 90.0))
	h.assert_gt(h1, h0 + 2.5, "Ch IV climbs up to lighthouse cliff")
	var ch = h.get_chapter_by_id("fenerburnu")
	h.assert_ne(String(ch.get("ground_tex", "")), "res://assets/ch1/ground_tile.png", "Ch IV uses storm cliff ground texture, not Ch I grass")

func _t1_ch4_03(h: Variant) -> void:
	var ch = h.get_chapter_by_id("fenerburnu")
	var enc: Dictionary = h.get_boss_encounter(ch)
	var fresnel: Dictionary = {}
	for m in ch.get("moments", []):
		if String(m.get("id", "")) == "ch4_fresnel":
			fresnel = m
	var enc_slide = String(enc.get("victory_slide_id", enc.get("slide_id", "")))
	var mom_slide = String(fresnel.get("slide_id", ""))
	h.assert_ne(enc_slide, mom_slide, "Ch IV enc_ch4_tempest and ch4_fresnel must not share duplicate slide_id (F4)")

func _t1_ch4_04(h: Variant) -> void:
	var ch = h.get_chapter_by_id("fenerburnu")
	var req: Array = ch.get("required_moments", [])
	h.assert_true(req.has("ch4_fresnel"), "Ch IV required_moments must include ch4_fresnel (F4)")
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Ch IV must load")
	var m = h.get_main()
	h.assert_eq(String(m.get("chapter").get("id", "")), "fenerburnu", "Ch IV id")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Must defeat Ch IV skirmish + enc_ch4_tempest")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(m.get("chapter_ended")), "Ch IV keeps chapter_ended == false while ch4_fresnel is unlit (F4)")
	h.place_defne_at_world_x(h.get_moment_x(ch, "ch4_fresnel"))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	await h.dismiss_storybook_if_open()
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_true(bool(m.get("chapter_ended")), "Ch IV sets chapter_ended == true after ch4_fresnel and encounters (F4)")

func _t1_ch4_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "story_ch4_tempest", "title_key": "story.ch4.tempest.title", "text_key": "story.ch4.tempest.text"}])
	await h.step_frames(2)
	var tex = sb.get("art_rect").get("texture")
	h.assert_not_null(tex, "story_ch4_tempest texture loads")
	if tex != null:
		h.assert_ne(String(tex.resource_path), "res://assets/ch4/bg_storm_panorama.png", "story_ch4_tempest must NOT fallback to bg_storm_panorama.png")

# ---------------------------------------------------------------------------
# Area 7: Chapter V — doguekspresi
# ---------------------------------------------------------------------------

func _t1_ch5_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(4)
	var m = h.get_main()
	var ch: Dictionary = m.get("chapter")
	h.assert_eq(String(ch.get("id", "")), "doguekspresi", "Ch V id")
	h.assert_eq(String(ch.get("mode", "")), "train", "Ch V mode")
	h.assert_ge(float((ch.get("moments", []) as Array).size()), 4.0, "Ch V has >= 4 moments (incl. ch5_secret)")

func _t1_ch5_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Ch V must load")
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_eq(String(ch.get("id", "")), "doguekspresi", "Ch V id")
	var w = h.get_world()
	var defne = h.get_defne()
	h.assert_has_method(w, "update_train_visuals", "ChapterWorld must implement update_train_visuals for Ch V train mode (F11)")
	var props: Array = ch.get("props", [])
	h.assert_gt(float(props.size()), 2.0, "Ch V must have rich train carriage/locomotive/samovar props, not a single stone wall")
	var x0 = float(defne.call("get_progress_x"))
	h.press_action("move_right")
	await h.step_physics(0.5)
	h.release_action("move_right")
	h.assert_gt(float(defne.call("get_progress_x")), x0 + 0.8, "Defne walks in Ch V train mode")

func _t1_ch5_03(h: Variant) -> void:
	h.assert_file_exists("res://assets/ch5/train_carriage.png", "Ch V train_carriage.png asset (F11)")
	h.assert_file_exists("res://assets/ch5/train_locomotive.png", "Ch V train_locomotive.png asset (F11)")
	h.assert_file_exists("res://assets/ch5/tea_vendor_cart.png", "Ch V tea_vendor_cart.png asset (F11)")
	var ch = h.get_chapter_by_id("doguekspresi")
	var prop_texs := ""
	for p in ch.get("props", []):
		prop_texs += String(p.get("tex", "")) + ";"
	h.assert_contains(prop_texs, "assets/ch5/", "Ch V props must reference assets/ch5/ train art")

func _t1_ch5_04(h: Variant) -> void:
	var ch = h.get_chapter_by_id("doguekspresi")
	var req: Array = ch.get("required_moments", [])
	h.assert_true(req.has("ch5_whistle"), "Ch V required_moments must include ch5_whistle (F4)")
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Ch V must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "doguekspresi", "Ch V id")
	var gs = h.get_game_state()
	for mid in ["ch5_tea", "ch5_viaduct", "ch5_whistle"]:
		h.place_defne_at_world_x(h.get_moment_x(ch, mid))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.dismiss_storybook_if_open()
		h.assert_true(bool(gs.call("has_moment", "doguekspresi", mid)), "Ch V moment %s discovered" % mid)

func _t1_ch5_05(h: Variant) -> void:
	var ch = h.get_chapter_by_id("doguekspresi")
	h.assert_eq(String(ch.get("ground_shader_mode", "")), "rail_ballast", "Ch V ground_shader_mode == rail_ballast (F13)")
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	h.show_storybook_slides([{"id": "story_ch5_echo", "title_key": "story.ch5.echo.title", "text_key": "story.ch5.echo.text"}])
	await h.step_frames(2)
	var tex = sb.get("art_rect").get("texture")
	h.assert_not_null(tex, "story_ch5_echo texture loads")
	if tex != null:
		h.assert_ne(String(tex.resource_path), "res://assets/ch5/bg_steppe_panorama.png", "story_ch5_echo must NOT fallback to bg_steppe_panorama.png")

# ---------------------------------------------------------------------------
# Area 8: Chapter VI — taskasaba
# ---------------------------------------------------------------------------

func _t1_ch6_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(5)
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_eq(String(ch.get("id", "")), "taskasaba", "Ch VI id")
	h.assert_eq(String(ch.get("mode", "")), "festival", "Ch VI mode")
	var moments: Array = ch.get("moments", [])
	h.assert_ge(float(moments.size()), 4.0, "Ch VI has >= 4 moments")
	var kinds := {}
	for m in moments:
		kinds[String(m.get("kind", ""))] = true
	h.assert_true(kinds.has("festivalLantern"), "Ch VI has festivalLantern moment")
	h.assert_true(kinds.has("bandirDrum"), "Ch VI has bandirDrum moment")
	h.assert_true(kinds.has("homecoming"), "Ch VI has homecoming moment")

func _t1_ch6_02(h: Variant) -> void:
	for fname in ["bg_festival_panorama.png", "mid_stone_town.png", "stone_archway_house.png", "festival_lantern_post.png", "grandpa_cottage.png"]:
		h.assert_file_exists("res://assets/ch6/" + fname, "Ch VI dedicated asset %s (F12)" % fname)
	var ch = h.get_chapter_by_id("taskasaba")
	h.assert_ne(String(ch.get("bg", "")), "res://assets/ch1/bg_aegean_panorama.png", "Ch VI bg must NOT clone Ch I panorama")
	h.assert_ne(String(ch.get("mid", "")), "res://assets/ch1/mid_olive_hills.png", "Ch VI mid must NOT clone Ch I olive hills")

func _t1_ch6_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Ch VI must load")
	var w = h.get_world()
	var ch: Dictionary = h.get_main().get("chapter")
	h.assert_eq(String(ch.get("id", "")), "taskasaba", "Ch VI id")
	var lantern_xs: Array[float] = []
	for m in ch.get("moments", []):
		if String(m.get("kind", "")) == "festivalLantern":
			lantern_xs.append(float(m.get("at", 0.0)))
	h.assert_eq(lantern_xs.size(), 4, "Ch VI has 4 festivalLanterns")
	for lx in lantern_xs:
		h.place_defne_at_world_x(lx)
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
	var cm: CanvasModulate = w.get("canvas_mod")
	h.assert_not_null(cm, "CanvasModulate exists in Ch VI")
	if cm != null:
		# Lighting all festival lanterns in Ch VI should bring festival warmth near full (Color ~ #fff2dc -> r > 0.95)
		h.assert_ge(cm.color.r, 0.95, "Lighting all Ch VI festival lanterns must achieve full warm lighting (F12)")

func _t1_ch6_04(h: Variant) -> void:
	var ch = h.get_chapter_by_id("taskasaba")
	var req: Array = ch.get("required_moments", [])
	h.assert_true(req.has("ch6_home"), "Ch VI required_moments must include ch6_home (F4)")
	var enc: Dictionary = h.get_boss_encounter(ch)
	var home_m: Dictionary = {}
	for m in ch.get("moments", []):
		if String(m.get("id", "")) == "ch6_home":
			home_m = m
	var enc_slide = String(enc.get("victory_slide_id", enc.get("slide_id", "")))
	var home_slide = String(home_m.get("slide_id", ""))
	h.assert_ne(enc_slide, home_slide, "Ch VI enc_ch6_night and ch6_home must not share duplicate slide_id (F4)")
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Ch VI must load")
	var main_n = h.get_main()
	h.assert_eq(String(main_n.get("chapter").get("id", "")), "taskasaba", "Ch VI id")
	h.assert_true(await h.defeat_all_chapter_encounters(ch, true), "Must defeat Ch VI skirmish + enc_ch6_night")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_false(bool(main_n.get("chapter_ended")), "Ch VI keeps chapter_ended == false while ch6_home is unlit (F4)")
	h.place_defne_at_world_x(h.get_moment_x(ch, "ch6_home"))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	await h.dismiss_storybook_if_open()
	h.place_defne_at_world_x(h.get_chapter_end_x(ch))
	await h.step_frames(3)
	h.assert_true(bool(main_n.get("chapter_ended")), "Ch VI sets chapter_ended == true after ch6_home and encounters (F4)")

func _t1_ch6_05(h: Variant) -> void:
	var ch = h.get_chapter_by_id("taskasaba")
	h.assert_eq(String(ch.get("ground_shader_mode", "")), "cobble", "Ch VI ground_shader_mode == cobble (F13)")
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Ch VI must load")
	h.assert_eq(String(h.get_main().get("chapter").get("id", "")), "taskasaba", "Ch VI id")
	var hud = h.get_hud()
	hud.call("show_end_banner", ch)
	await h.step_frames(2)
	h.assert_false(bool(hud.get("btn_end_next").get("visible")), "Ch VI final end banner hides Next Chapter button")

# ---------------------------------------------------------------------------
# Area 9: Protected poyraz_hero.png 12x10 ArrayMesh & Shader
# ---------------------------------------------------------------------------

func _t1_poy_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var tex: Texture2D = load("res://assets/ch1/poyraz_hero.png")
	h.assert_not_null(tex, "poyraz_hero.png loads")
	if tex != null:
		h.assert_eq(tex.get_width(), 640, "poyraz_hero.png width == 640")
		h.assert_eq(tex.get_height(), 501, "poyraz_hero.png height == 501")
	var poyraz = h.get_poyraz()
	var dm: MeshInstance2D = poyraz.get("dog_mesh")
	h.assert_not_null(dm, "Poyraz dog_mesh exists")
	if dm != null and dm.texture != null:
		h.assert_eq(String(dm.texture.resource_path), "res://assets/ch1/poyraz_hero.png", "dog_mesh uses poyraz_hero.png")

func _t1_poy_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var dm: MeshInstance2D = h.get_poyraz().get("dog_mesh")
	h.assert_true(dm.mesh is ArrayMesh, "dog_mesh.mesh must be ArrayMesh")
	if dm.mesh is ArrayMesh:
		var am := dm.mesh as ArrayMesh
		var arrays := am.surface_get_arrays(0)
		var verts: PackedVector2Array = arrays[Mesh.ARRAY_VERTEX]
		# 12x10 grid * 2 triangles/cell * 3 verts/triangle = 720 verts (240 triangles)
		h.assert_eq(verts.size(), 720, "12x10 subdivided ArrayMesh has 720 vertices (240 triangles)")

func _t1_poy_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var dmat: ShaderMaterial = h.get_poyraz().get("dog_mat")
	h.assert_true(dmat is ShaderMaterial, "dog_mat must be ShaderMaterial")
	if dmat != null and dmat.shader != null:
		var code := dmat.shader.code
		h.assert_contains(code, "tail_m", "Vertex shader has tail_m UV mask")
		h.assert_contains(code, "leg_m", "Vertex shader has leg_m UV mask")
		h.assert_contains(code, "front_side", "Vertex shader has front_side UV mask")
		h.assert_contains(code, "head_m", "Vertex shader has head_m UV mask")
		h.assert_not_null(dmat.get_shader_parameter("walk_phase"), "walk_phase uniform exists")
		h.assert_not_null(dmat.get_shader_parameter("move_blend"), "move_blend uniform exists")
		h.assert_not_null(dmat.get_shader_parameter("wag_amp"), "wag_amp uniform exists")

func _t1_poy_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var poyraz = h.get_poyraz()
	var dmat: ShaderMaterial = poyraz.get("dog_mat")
	var wp0 := float(dmat.get_shader_parameter("walk_phase"))
	h.press_action("move_right")
	await h.step_physics(0.9)
	h.release_action("move_right")
	var wp1 := float(dmat.get_shader_parameter("walk_phase"))
	var mb1 := float(dmat.get_shader_parameter("move_blend"))
	h.assert_gt(wp1, wp0, "walk_phase advances as Poyraz follows Defne")
	h.assert_gt(mb1, 0.05, "move_blend > 0 while Poyraz moves")
	poyraz.call("bark")
	await h.step_frames(2)
	var wag := float(dmat.get_shader_parameter("wag_amp"))
	h.assert_ge(wag, 0.9, "wag_amp increases on bark()")

func _t1_poy_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "completed_chapters": [0, 1, 2, 3, 4], "current_chapter": 5, "full_unlocked": true})
	await h.boot_main()
	for spec in [[0, "zeytinlik"], [3, "fenerburnu"], [4, "doguekspresi"], [5, "taskasaba"]]:
		var idx := int(spec[0])
		var expected_id := String(spec[1])
		h.assert_true(await h.enter_chapter_via_ui(idx), "Land chapter %d must load" % idx)
		var ch: Dictionary = h.get_main().get("chapter")
		h.assert_eq(String(ch.get("id", "")), expected_id, "Loaded chapter id for %d" % idx)
		var iap_panel = h.get_iap_panel(h.get_hud())
		h.assert_false(iap_panel != null and bool(iap_panel.get("visible")), "IAP modal must not block unlocked chapter %d" % idx)
		var poyraz = h.get_poyraz()
		h.assert_true(bool(poyraz.get("visible")), "Poyraz visible in land chapter index %d" % idx)
		var dm: MeshInstance2D = poyraz.get("dog_mesh")
		h.assert_not_null(dm, "dog_mesh present in chapter %d" % idx)
		if dm != null and dm.mesh is ArrayMesh:
			var verts: PackedVector2Array = (dm.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			h.assert_eq(verts.size(), 720, "12x10 ArrayMesh preserved in chapter %d" % idx)

# ---------------------------------------------------------------------------
# Area 10: Battle Arena
# ---------------------------------------------------------------------------

func _t1_bat_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var enc: Dictionary = h.get_boss_encounter(ch)
	battle.call("start_encounter", enc, 90.0, 35.0, String(ch["bg"]))
	await h.step_frames(2)
	h.assert_true(bool(battle.get("visible")), "BattleOverlay visible")
	h.assert_eq(int(battle.get("state")), 0, "Battle starts in CHOOSE state")
	h.assert_eq(int(battle.get("actions_grid").get_child_count()), 4, "4 action buttons")
	h.assert_true(bool(battle.get("btn_combo").get("disabled")), "Combo disabled when bond_charges < 3")

func _t1_bat_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var enc: Dictionary = h.get_boss_encounter(ch)
	battle.call("start_encounter", enc, 100.0, 35.0, String(ch["bg"]))
	await h.step_frames(2)
	var hp0 = int(battle.get("enemy_hp"))
	var bond0 = int(battle.get("bond_charges"))
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 1, "Beam enters TIMING state")
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var done: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(done, "Battle returns to CHOOSE/ENDED after beam")
	h.assert_lt(int(battle.get("enemy_hp")), hp0, "Beam reduces enemy HP")
	h.assert_eq(int(battle.get("bond_charges")), bond0 + 1, "Beam adds +1 bond charge")

func _t1_bat_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var enc: Dictionary = h.get_boss_encounter(ch)
	battle.call("start_encounter", enc, 100.0, 35.0, String(ch["bg"]))
	await h.step_frames(2)
	var hp0 = int(battle.get("enemy_hp"))
	h.tap_control(battle.get("actions_grid").get_child(1)) # bark
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var done: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(done, "Battle resolves bark turn")
	h.assert_lt(int(battle.get("enemy_hp")), hp0, "Bark damages enemy")
	h.assert_ge(int(battle.get("bond_charges")), 2, "Bark grants +1 bond")

func _t1_bat_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var enc: Dictionary = h.get_boss_encounter(ch)
	battle.call("start_encounter", enc, 70.0, 35.0, String(ch["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(2)) # shelter
	var done: bool = await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5)
	h.assert_true(done, "Shelter resolves and returns to CHOOSE")
	h.assert_ge(int(battle.get("turn")), 2, "Turn increments after shelter")
	# With 70 -> +14 heal = 84, guarded enemy hit (~3-5 dmg) leaves HP >= 74
	h.assert_ge(int(battle.get("player_hp")), 74, "Shelter healed and guarded incoming hit")

func _t1_bat_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var battle = h.get_battle()
	var ch: Dictionary = h.get_main().get("chapter")
	var enc: Dictionary = h.get_boss_encounter(ch)
	battle.call("start_encounter", enc, 80.0, 70.0, String(ch["bg"])) # bond_charges == 2
	await h.step_frames(2)
	# Perform 1 beam turn to earn 3rd bond charge
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var ready_combo: bool = await h.wait_until(func(): return int(battle.get("state")) == 0, 3.5)
	h.assert_true(ready_combo, "Battle ready for combo after building 3rd bond charge")
	h.assert_false(bool(battle.get("btn_combo").get("disabled")), "Combo enabled at 3 bond charges")
	var ehp0 = int(battle.get("enemy_hp"))
	h.tap_control(battle.get("btn_combo"))
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var done: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(done, "Combo resolves cleanly")
	h.assert_eq(int(battle.get("bond_charges")), 0, "Combo spends 3 bond charges")
	h.assert_le(int(battle.get("enemy_hp")), maxi(0, ehp0 - 35), "Combo deals >= 35 damage (or defeats enemy)")

func _t1_bat_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true})
	await h.boot_main()
	var battle = h.get_battle()
	var spirit_paths := {}
	for idx in range(6):
		var ch: Dictionary = h.get_chapters()[idx]
		var enc: Dictionary = h.get_boss_encounter(ch)
		battle.call("start_encounter", enc, 100.0, 35.0, String(ch["bg"]))
		await h.step_frames(2)
		var simg = battle.get("spirit_img")
		if simg != null and simg.get("texture") != null:
			spirit_paths[String(simg.get("texture").resource_path)] = true
	h.assert_ge(float(spirit_paths.size()), 4.0, "Boss encounters must use distinct chapter spirit sprites, not all spirit_mist.png (F14/F15)")
	# Verify full-arena tap confirms TIMING (F15)
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.assert_eq(int(battle.get("state")), 1, "Battle in TIMING before arena tap")
	var arena_stage = battle.get("arena_stage")
	var tap_pos := Vector2(400, 260)
	if arena_stage != null and arena_stage is Control:
		var rect: Rect2 = (arena_stage as Control).get_global_rect()
		tap_pos = rect.get_center()
	await h.tap_screen_pos(tap_pos)
	await h.step_frames(2)
	h.assert_ne(int(battle.get("state")), 1, "Tapping anywhere on arena_stage must confirm TIMING (F15)")

# ---------------------------------------------------------------------------
# Area 11: Storybook Slides & Journal Memories
# ---------------------------------------------------------------------------

func _t1_str_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	var checks := [
		["prologue_4", "res://assets/ch1/bg_aegean_panorama.png"],
		["story_ch1_mist", "res://assets/ch1/bg_aegean_panorama.png"],
		["story_ch3_gale", "res://assets/ch3/bg_cappadocia_panorama.png"],
		["story_ch4_tempest", "res://assets/ch4/bg_storm_panorama.png"],
		["story_ch5_echo", "res://assets/ch5/bg_steppe_panorama.png"],
	]
	for pair in checks:
		h.show_storybook_slides([{"id": pair[0], "title_key": "game.title", "text_key": "game.subtitle"}])
		await h.step_frames(2)
		var tex = sb.get("art_rect").get("texture")
		h.assert_not_null(tex, "Slide %s loads texture" % pair[0])
		if tex != null:
			h.assert_ne(String(tex.resource_path), String(pair[1]), "Slide %s must use dedicated art, not panorama fallback (F14)" % pair[0])

func _t1_str_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var sb = h.get_storybook()
	var done_flag := [false]
	sb.connect("finished", func(): done_flag[0] = true)
	h.show_storybook_slides([])
	await h.step_frames(2)
	h.assert_true(done_flag[0], "Empty slides array emits finished immediately")
	h.assert_false(bool(sb.get("visible")), "Storybook stays hidden on empty slides")

func _t1_str_03(h: Variant) -> void:
	h.reset_clean_save({
		"prologue_seen": true,
		"current_chapter": 1,
		"completed_chapters": [0],
		"discovered_moments": {"zeytinlik": ["ch1_embers", "ch1_bell"]},
		"collected_lights": {"zeytinlik": ["c1_f1", "c1_f2", "c1_f3"]},
	})
	await h.boot_main()
	var hud = h.get_hud()
	h.tap_control(hud.get("btn_journal"))
	await h.step_frames(2)
	var mlist = hud.get("modal_list")
	var full_txt := ""
	for c in mlist.get_children():
		if c is Label:
			full_txt += (c as Label).text + "\n"
		else:
			for sub in h.find_nodes_of_type(c, "Label"):
				full_txt += (sub as Label).text + "\n"
	var ch0_total := (h.get_chapter_by_id("zeytinlik").get("collectibles", []) as Array).size()
	h.assert_contains(full_txt, "3/%d" % ch0_total, "Journal shows 3/%d lights for Ch I" % ch0_total)
	h.assert_contains(full_txt, h.tr_text("menu.journalChapters"), "Journal must display summary counter menu.journalChapters (F21)")
	h.assert_contains(full_txt, h.tr_text("menu.journalMoments"), "Journal must display summary counter menu.journalMoments (F21)")

func _t1_str_04(h: Variant) -> void:
	h.reset_clean_save({
		"prologue_seen": true,
		"discovered_moments": {"zeytinlik": ["ch1_embers"]},
	})
	await h.boot_main()
	var hud = h.get_hud()
	h.tap_control(hud.get("btn_journal"))
	await h.step_frames(2)
	var mlist = hud.get("modal_list")
	var full_txt := ""
	for sub in h.find_nodes_of_type(mlist, "Label"):
		full_txt += (sub as Label).text + "\n"
	h.assert_contains(full_txt, h.tr_text("ch1.moment.embers"), "Journal must render readable memory body caption_key text (F21)")

func _t1_str_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 0, "discovered_moments": {}})
	await h.boot_main()
	var hud = h.get_hud()
	h.tap_control(hud.get("btn_journal"))
	await h.step_frames(2)
	var full_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		full_txt += (sub as Label).text + "\n"
	h.assert_contains(full_txt, h.tr_text("menu.undiscovered"), "Undiscovered moments masked in Journal")
	h.assert_contains(full_txt, h.tr_text("menu.lockedChapter"), "Locked chapters masked in Journal")

# ---------------------------------------------------------------------------
# Area 12: Audio Bank, Buses & 0 ObjectDB Leaks
# ---------------------------------------------------------------------------

func _t1_aud_01(h: Variant) -> void:
	var aud = h.get_audio()
	h.assert_not_null(aud, "Audio autoload exists")
	for fn in [
		"play_jump", "play_footstep", "play_whistle", "play_bark", "play_collect",
		"play_chime", "play_bump", "play_beam", "play_shield", "play_combo",
		"play_victory", "play_charge", "play_impact", "play_crit", "play_page_turn",
		"set_chapter_ambient", "set_muted", "set_paused"
	]:
		h.assert_has_method(aud, fn, "Audio public API method %s" % fn)

func _t1_aud_02(h: Variant) -> void:
	var da := DirAccess.open("res://assets/audio")
	h.assert_not_null(da, "godot/assets/audio/ directory must exist (F19)")
	if da != null:
		var count := 0
		da.list_dir_begin()
		var f := da.get_next()
		while f != "":
			if f.ends_with(".wav") or f.ends_with(".ogg"):
				count += 1
			f = da.get_next()
		da.list_dir_end()
		h.assert_ge(float(count), 8.0, "assets/audio/ must contain pre-baked WAV/OGG SFX & music bank (F19)")

func _t1_aud_03(h: Variant) -> void:
	var aud = h.get_audio()
	var players = h.find_nodes_of_type(aud, "AudioStreamPlayer")
	h.assert_ge(float(players.size()), 2.0, "Audio should use AudioStreamPlayer pool/buses (F19)")
	var playback = aud.get("_playback")
	h.assert_null(playback, "Audio must NOT retain AudioStreamGeneratorPlayback (F19)")

func _t1_aud_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "muted": false})
	await h.boot_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	h.tap_control(hud.get("btn_mute"))
	await h.step_frames(2)
	h.assert_true(bool(gs.get("muted")), "Mute button sets GameState.muted = true")
	h.assert_true(bool(hud.get("btn_mute").get_meta("muted", false)), "Mute button updates icon (brass disc sound_off)")

func _t1_aud_05(h: Variant) -> void:
	var aud = h.get_audio()
	for fn in ["play_jump", "play_footstep", "play_whistle", "play_bark", "play_collect", "play_chime", "play_bump", "play_beam", "play_shield", "play_combo", "play_victory", "play_charge", "play_crit", "play_page_turn"]:
		if aud.has_method(fn):
			aud.call(fn)
	if aud.has_method("play_impact"):
		aud.call("play_impact", true)
	if aud.has_method("set_chapter_ambient"):
		aud.call("set_chapter_ambient", "zeytinlik")
	await h.step_frames(2)
	h.assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "0 orphan nodes after Audio calls")

func _t1_aud_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var aud = h.get_audio()
	var bank: Dictionary = aud.get("_ambient_bank")
	for k in ["title", "battle", "zeytinlik", "turkuaz", "perivadisi", "fenerburnu", "doguekspresi", "taskasaba"]:
		h.assert_true(bank.has(k), "Audio ambient_bank contains real OGG for %s" % k)
		var st = bank.get(k)
		h.assert_true(st is AudioStreamOggVorbis, "%s stream is AudioStreamOggVorbis" % k)
		if st is AudioStreamOggVorbis:
			var ogg := st as AudioStreamOggVorbis
			h.assert_true(ogg.loop, "%s OGG loop is enabled" % k)
			h.assert_ge(ogg.get_length(), 45.0, "%s length >= 45s (got %.1fs)" % [k, ogg.get_length()])
	h.assert_not_null(aud.get("_music_fade_player"), "MusicFadePlayer exists for crossfade")
	h.assert_not_null(aud.get("_ambient_fade_player"), "AmbientFadePlayer exists for crossfade")
	var hud = h.get_hud()
	var cred_btn: Button = hud.get("title_btn_credits")
	h.assert_not_null(cred_btn, "Title screen Credits button exists")
	h.tap_control(cred_btn)
	await h.step_frames(2)
	h.assert_true(bool(hud.get("modal_backdrop").get("visible")), "Credits modal opens cleanly")
	var full_txt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		full_txt += (sub as Label).text + "\n"
	h.assert_contains(full_txt, "Kevin MacLeod", "Credits modal displays Kevin MacLeod attribution")
	h.assert_contains(full_txt, "CC BY 3.0", "Credits modal displays Creative Commons license")
	h.tap_control(hud.get("modal_close"))
	await h.step_frames(2)

# ---------------------------------------------------------------------------
# Area 13: TR/EN Localization Parity & Live Refresh
# ---------------------------------------------------------------------------

func _t1_i18n_01(h: Variant) -> void:
	var i18n = h.get_i18n()
	var tr_d: Dictionary = i18n.get("TR")
	var en_d: Dictionary = i18n.get("EN")
	h.assert_gt(float(tr_d.size()), 100.0, "TR dict populated")
	for k in tr_d.keys():
		h.assert_true(en_d.has(k), "EN missing key: %s" % String(k))
		h.assert_ne(String(tr_d[k]), "", "TR empty value for key: %s" % String(k))
	for k in en_d.keys():
		h.assert_true(tr_d.has(k), "TR missing key: %s" % String(k))
		h.assert_ne(String(en_d[k]), "", "EN empty value for key: %s" % String(k))

func _t1_i18n_02(h: Variant) -> void:
	h.reset_clean_save({"lang": "tr"})
	var gs = h.get_game_state()
	h.assert_eq(h.tr_text("menu.start"), "Yolculuğa Başla", "TR menu.start")
	gs.set("lang", "en")
	h.assert_eq(h.tr_text("menu.start"), "Begin the Walk", "EN menu.start")
	h.assert_eq(h.tr_text("missing.test.key.404"), "missing.test.key.404", "Unknown key returns key itself")

func _t1_i18n_03(h: Variant) -> void:
	var i18n = h.get_i18n()
	h.assert_has_signal(i18n, "language_changed", "I18n must declare signal language_changed(lang) (F21)")
	if i18n.has_signal("language_changed"):
		h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
		await h.boot_main()
		var emitted := [""]
		i18n.connect("language_changed", func(nl): emitted[0] = String(nl))
		h.tap_control(h.get_hud().get("btn_lang"))
		await h.step_frames(2)
		h.assert_eq(emitted[0], "en", "language_changed emitted with 'en'")

func _t1_i18n_04(h: Variant) -> void:
	var i18n = h.get_i18n()
	var tr_d: Dictionary = i18n.get("TR")
	var en_d: Dictionary = i18n.get("EN")
	for k in [
		"action.wind_lantern", "toast.wind_lantern",
		"iap.restore", "iap.bullet1", "iap.bullet2", "iap.bullet3",
		"pause.title", "pause.resume",
		"hint.whistle", "hint.jump",
		"ch1.cap1", "ch2.cap1", "ch3.cap1", "ch4.cap1", "ch5.cap1", "ch6.cap1"
	]:
		h.assert_true(tr_d.has(k), "TR has required M2/M4 key '%s'" % k)
		h.assert_true(en_d.has(k), "EN has required M2/M4 key '%s'" % k)

func _t1_i18n_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
	await h.boot_main()
	var hud = h.get_hud()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	battle.call("start_encounter", h.get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_eq(String(hud.get("title_btn_play").get("text")), "Begin the Walk", "HUD title button refreshed to EN")
	h.assert_contains(String(battle.get("badge_lbl").get("text")), "Light Duel", "Open BattleOverlay live-refreshed to EN (F21)")

# ---------------------------------------------------------------------------
# Area 14: Mobile Controls, Safe Area, Pause, StoreService, Export & VRAM
# ---------------------------------------------------------------------------

func _t1_mob_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var hud = h.get_hud()
	var pad: Node = hud.get("mobile_pad")
	var tsbs = h.find_nodes_of_type(pad, "TouchScreenButton")
	h.assert_ge(float(tsbs.size()), 4.0, "mobile_pad must use TouchScreenButton nodes for true multi-touch (F16)")
	var ib: Control = hud.get("interact_btn")
	# Right-thumb zone: right half of viewport (offset/position x >= 640 or anchor_left >= 0.6)
	h.assert_true(ib.anchor_left >= 0.6 or ib.position.x >= 600.0, "interact_btn positioned in right-thumb zone (F16)")

func _t1_mob_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Ch I must load for safe-area test")
	var hud = h.get_hud()
	h.assert_has_method(hud, "apply_safe_area_rect", "HudOverlay must expose apply_safe_area_rect (F17)")
	var sr: Control = hud.get("safe_root") as Control
	h.assert_not_null(sr, "HudOverlay must expose safe_root Control (F17)")
	if sr != null and hud.has_method("apply_safe_area_rect"):
		var orig_l := sr.offset_left
		var orig_t := sr.offset_top
		var vp_sz: Vector2 = hud.get_viewport().get_visible_rect().size
		if vp_sz.x <= 1.0 or vp_sz.y <= 1.0:
			vp_sz = Vector2(1280.0, 720.0)
		hud.call("apply_safe_area_rect", Rect2i(60, 44, 1160, 640), Vector2i(1280, 720))
		await h.step_frames(2)
		var sx := vp_sz.x / 1280.0
		var sy := vp_sz.y / 720.0
		var exp_l := 60.0 * sx
		var exp_t := 44.0 * sy
		var exp_r := 60.0 * sx
		var exp_b := 36.0 * sy
		h.assert_le(absf(sr.offset_left - exp_l), 0.5, "safe_root.offset_left matches scaled safe inset")
		h.assert_le(absf(sr.offset_top - exp_t), 0.5, "safe_root.offset_top matches scaled safe inset")
		h.assert_le(absf(sr.offset_right + exp_r), 0.5, "safe_root.offset_right matches scaled safe inset")
		h.assert_le(absf(sr.offset_bottom + exp_b), 0.5, "safe_root.offset_bottom matches scaled safe inset")
		var hp: Control = hud.get("hud_panel") as Control
		if hp != null:
			h.assert_ge(hp.global_position.x, exp_l - 0.5, "hud_panel stays right of left safe inset")
			h.assert_ge(hp.global_position.y, exp_t - 0.5, "hud_panel stays below top safe inset")
		var trb: Control = hud.get("top_right_box") as Control
		if trb != null:
			h.assert_ge(trb.global_position.y, exp_t - 0.5, "top_right_box stays below top safe inset")
			h.assert_le(trb.get_global_rect().end.x, vp_sz.x - exp_r + 1.0, "top_right_box stays left of right safe inset")
		hud.set("_has_safe_override", false)
		hud.call("apply_safe_area")
		await h.step_frames(1)
		h.assert_le(absf(sr.offset_left - orig_l), 0.5, "safe_root.offset_left restored cleanly")
		h.assert_le(absf(sr.offset_top - orig_t), 0.5, "safe_root.offset_top restored cleanly")

func _t1_mob_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Ch I must load")
	var hud = h.get_hud()
	var btn_pause = h.get_pause_button(hud)
	var pause_panel = h.get_pause_panel(hud)
	h.assert_not_null(btn_pause, "HUD must provide btn_pause (F17)")
	h.assert_not_null(pause_panel, "HUD must provide pause_panel (F17)")
	if btn_pause != null and pause_panel != null:
		h.tap_control(btn_pause)
		await h.step_frames(2)
		h.assert_true(bool(pause_panel.get("visible")), "Opening Pause makes pause_panel visible (F17)")
		h.assert_true(bool(h.get_defne().get("paused")), "Opening Pause pauses Defne")
		for prop in ["btn_pause_resume", "btn_pause_restart", "btn_pause_sound", "btn_pause_lang", "btn_pause_home"]:
			var pb = hud.get(prop)
			h.assert_not_null(pb, "Pause menu control %s exists (F17)" % prop)
			if pb != null:
				h.assert_true(bool(pb.get("visible")), "Pause menu control %s is visible (F17)" % prop)
		h.tap_control(hud.get("btn_pause_resume"))
		await h.step_frames(2)
		h.assert_false(bool(pause_panel.get("visible")), "Tapping Resume closes pause_panel (F17)")
		h.assert_false(bool(h.get_defne().get("paused")), "Tapping Resume unpauses Defne (F17)")

func _t1_mob_04(h: Variant) -> void:
	var store = h.get_store()
	h.assert_not_null(store, "StoreService autoload must exist at /root/StoreService (F18)")
	if store != null:
		for fn in ["is_full_unlocked", "has_native_billing", "get_price_text", "purchase_full_journey", "restore_purchases"]:
			h.assert_has_method(store, fn, "StoreService.%s" % fn)
		h.assert_has_signal(store, "purchase_completed", "StoreService.purchase_completed")
		h.assert_has_signal(store, "restore_completed", "StoreService.restore_completed")

func _t1_mob_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": false})
	await h.boot_main()
	var hud = h.get_hud()
	var gs = h.get_game_state()
	h.tap_control(hud.get("btn_atlas"))
	await h.step_frames(2)
	# Find the Unlock button for Ch IV inside modal_list
	var unlock_btn: Button = null
	for b in h.find_nodes_of_type(hud.get("modal_list"), "Button"):
		var btn := b as Button
		if not btn.disabled and btn.text.contains(h.tr_text("menu.unlockAction")):
			unlock_btn = btn
			break
	h.assert_not_null(unlock_btn, "Atlas shows Unlock button for locked Ch IV")
	if unlock_btn != null:
		h.tap_control(unlock_btn)
		await h.step_frames(2)
	# Must open IAP paywall modal instead of silently setting full_unlocked = true!
	h.assert_false(bool(gs.get("full_unlocked")), "Clicking locked Ch IV must NOT silently unlock full_unlocked without IAP modal (F18)")
	var iap_panel = h.get_iap_panel(hud)
	h.assert_not_null(iap_panel, "IAP paywall modal panel must exist (F18)")
	if iap_panel != null:
		h.assert_true(bool(iap_panel.get("visible")), "IAP paywall modal must open visible (F18)")
	var btn_buy = h.get_iap_buy_button(hud)
	var btn_restore = h.get_iap_restore_button(hud)
	h.assert_not_null(btn_buy, "IAP buy button must exist (F18)")
	h.assert_not_null(btn_restore, "IAP restore button must exist (F18)")
	if btn_buy != null:
		h.assert_true(bool(btn_buy.get("visible")), "IAP buy button must be visible (F18)")
	if btn_restore != null:
		h.assert_true(bool(btn_restore.get("visible")), "IAP restore button must be visible (F18)")
	var bullets = hud.get("iap_bullet_lbls")
	h.assert_true(bullets is Array and (bullets as Array).size() == 4, "IAP modal must display 4 bullet points, one per paid chapter III-VI (F18)")
	if bullets is Array:
		for bl in bullets:
			h.assert_ne(String(bl.get("text")).strip_edges(), "", "IAP bullet text non-empty (F18)")

func _t1_mob_06(h: Variant) -> void:
	h.assert_file_exists("res://export_presets.cfg", "godot/export_presets.cfg must exist (F18)")
	if FileAccess.file_exists("res://export_presets.cfg"):
		var f := FileAccess.open("res://export_presets.cfg", FileAccess.READ)
		var txt := f.get_as_text() if f != null else ""
		if f != null: f.close()
		h.assert_contains(txt, "com.lanternbound.game", "export_presets.cfg configures com.lanternbound.game")
	h.assert_file_exists("res://MOBILE_EXPORT.md", "MOBILE_EXPORT.md exists")

func _t1_mob_07(h: Variant) -> void:
	var large_imports := [
		"res://assets/ch1/bg_aegean_panorama.png.import",
		"res://assets/ch2/bg_turkuaz_panorama.png.import",
		"res://assets/ch3/bg_cappadocia_panorama.png.import",
		"res://assets/ch3/ground_ochre.png.import",
		"res://assets/ch4/bg_storm_panorama.png.import",
		"res://assets/ch4/ground_storm_stone.png.import",
		"res://assets/ch5/bg_steppe_panorama.png.import",
		"res://assets/ch5/ground_rail_ballast.png.import",
		"res://assets/ch5/train_locomotive.png.import",
		"res://assets/ch6/bg_festival_panorama.png.import",
		"res://assets/ch6/mid_stone_town.png.import",
		"res://assets/ch6/ground_cobble.png.import",
		"res://assets/ch6/grandpa_cottage.png.import",
		"res://assets/story/prologue_1_bedside.png.import",
		"res://assets/story/prologue_4_journey.png.import",
		"res://assets/story/story_ch1_mist.png.import",
		"res://assets/story/story_ch3_gale.png.import",
		"res://assets/story/story_ch4_tempest.png.import",
		"res://assets/story/story_ch5_echo.png.import",
		"res://assets/story/story_ch6_memorial.png.import",
	]
	for p in large_imports:
		h.assert_file_exists(p, ".import exists: %s" % p)
		var f := FileAccess.open(p, FileAccess.READ)
		var txt := f.get_as_text() if f != null else ""
		if f != null: f.close()
		h.assert_contains(txt, "compress/mode=1", "%s must use lossy WebP compress/mode=1 (v0.12 size pass)" % p)
		h.assert_contains(txt, "mipmaps/generate=true", "%s must enable mipmaps/generate=true (F20)" % p)

func _t1_mob_08(h: Variant) -> void:
	var f := FileAccess.open("res://scripts/player/defne_controller.gd", FileAccess.READ)
	var src := f.get_as_text() if f != null else ""
	if f != null: f.close()
	h.assert_false(src.contains("Image.create(128, 128"), "DefneController must replace 16K pixel loop with GradientTexture2D (F6)")
	h.assert_true(src.contains("GradientTexture2D"), "DefneController must use GradientTexture2D for glow texture (F6)")
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	await h.enter_chapter_via_ui(0)
	var lights = h.find_nodes_of_type(h.get_world(), "PointLight2D")
	h.assert_le(float(lights.size()), 8.0, "ChapterWorld PointLight2D count kept bounded <= 8 (F20)")

func _t1_perf_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var m = h.get_main()
	# Allow staggered 2-per-frame GPU texture warmup queue to finish during title/chapter entry
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I for GPU warmup check")
	var drained: bool = await h.wait_until(func(): return (m.get("_warmup_queue") as Array).is_empty(), 3.0)
	h.assert_true(drained, "Staggered GPU texture warmup queue drains smoothly")
	var cache: Dictionary = m.get("_warm_tex_cache")
	h.assert_ge(float(cache.size()), 12.0, "Warm texture cache populated across Ch I & battle assets (got %d)" % cache.size())
	h.assert_true(cache.has("res://assets/ch1/defne_hero.png"), "Battle hero portrait pre-warmed")
	await h.step_frames(16)
	var encs: Array = h.get_chapters()[0].get("encounters", [])
	h.assert_false(encs.is_empty(), "Ch I has encounters")
	m.call("_on_encounter_triggered", encs[0])
	await h.step_frames(14)
	var metrics: Dictionary = m.get("perf_metrics")
	var setup_ms := float(metrics.get("last_chapter_setup_ms", 999.0))
	var post_load_ms := float(metrics.get("post_load_max_frame_ms", 999.0))
	var bat_open_ms := float(metrics.get("first_battle_open_ms", 999.0))
	var post_bat_ms := float(metrics.get("post_battle_max_frame_ms", 999.0))
	print("[PERF_WARMUP] warmed=%d setup_ms=%.2f post_load_max_ms=%.2f battle_open_ms=%.2f post_battle_max_ms=%.2f" % [
		cache.size(), setup_ms, post_load_ms, bat_open_ms, post_bat_ms
	])
	h.assert_lt(bat_open_ms, 100.0, "First battle open < 100ms after warmup (got %.2f ms)" % bat_open_ms)
	h.assert_lt(post_bat_ms, 100.0, "Post-battle frames < 100ms after warmup (got %.2f ms)" % post_bat_ms)
	h.assert_lt(post_load_ms, 100.0, "Post-load frames < 100ms after warmup (got %.2f ms)" % post_load_ms)

# ---------------------------------------------------------------------------
# Area 15: R1 Exploration Risk, Checkpoints, Knockouts, Whistle Cooldown & Bond Aura
# ---------------------------------------------------------------------------

func _t1_r1_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Challenge")
	var m = h.get_main()
	m.set("warmth", 25.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	var w_after := float(m.get("warmth"))
	h.assert_lt(w_after, 18.0, "Challenge mode removes 18.0 warmth floor (R1.1)")
	h.assert_le(absf(w_after - 11.0), 0.1, "Challenge bramble hit drops 25 -> 11")
	await h.step_physics(1.0)
	h.assert_le(float(m.get("warmth")), w_after + 0.05, "Challenge mode removes passive +1.4/s warmth regen (R1.1)")

func _t1_r1_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "story"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I in Story")
	var m = h.get_main()
	m.set("warmth", 25.0)
	m.call("_on_hazard_hit", "h1_b1", "bramble")
	h.assert_eq(float(m.get("warmth")), 18.0, "Story mode retains soft 18.0 warmth floor (R1.1)")
	await h.step_physics(1.0)
	h.assert_gt(float(m.get("warmth")), 18.5, "Story mode retains gentle warmth recovery (R1.1)")

func _t1_r1_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2, 3, 4], "current_chapter": 5})
	await h.boot_main()
	for idx in range(6):
		h.assert_true(await h.enter_chapter_via_ui(idx), "Enter Ch %d" % idx)
		var ch: Dictionary = h.get_main().get("chapter")
		var w = h.get_world()
		var cps: Array = ch.get("checkpoints", [])
		h.assert_true(cps.size() >= 2 and cps.size() <= 3, "Ch %d has 2-3 checkpoints" % idx)
		var cp_nodes: Dictionary = w.get("checkpoint_nodes")
		for cp in cps:
			var cpid := String(cp.get("id", ""))
			h.assert_true(cp_nodes.has(cpid), "Checkpoint node '%s' spawned" % cpid)
			w.call("mark_checkpoint_lit", cpid)
		var lights = h.find_nodes_of_type(w, "PointLight2D")
		var max_lights := 3.0 if idx == 0 else 8.0
		h.assert_le(float(lights.size()), max_lights, "PointLight2D count <= %d in Ch %d even with checkpoints lit" % [int(max_lights), idx])

func _t1_r1_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var hud = h.get_hud()
	var ch: Dictionary = m.get("chapter")
	var cp1_x: float = h.get_checkpoint_x(ch, 0)
	h.place_defne_at_world_x(cp1_x)
	await h.step_physics(0.1)
	h.assert_eq(String(m.get("active_checkpoint_id")), "ch1_cp1", "Checkpoint #1 lit on proximity")
	h.place_defne_at_world_x(cp1_x + 20.0)
	await h.step_frames(2)
	m.set("warmth", 10.0)
	m.call("_on_hazard_hit", "h1_b2", "bramble")
	var respawned: bool = await h.wait_until(func(): return not bool(m.get("_is_respawning")), 2.5)
	h.assert_true(respawned, "Knockout respawn completes cleanly")
	h.assert_eq(int(m.get("knockout_count")), 1, "knockout_count increments to 1")
	h.assert_eq(float(m.get("warmth")), 80.0, "Respawn restores warmth to 80.0")
	h.assert_le(absf(float(h.get_defne().call("get_progress_x")) - cp1_x), 2.5, "Defne respawns at active checkpoint #1")
	var ko_lbl = h.get_knockout_label(hud)
	h.assert_not_null(ko_lbl, "HUD knockout_lbl exists")
	if ko_lbl != null:
		h.assert_true(bool(ko_lbl.get("visible")), "knockout_lbl visible when knockout_count > 0")

func _t1_r1_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var hud = h.get_hud()
	var ch: Dictionary = m.get("chapter")
	var cd_bar = h.get_whistle_cooldown_indicator(hud)
	h.assert_not_null(cd_bar, "HUD whistle_cd_bar exists")
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_gt(float(m.get("whistle_cooldown")), 3.0, "Whistle sets ~3.5s cooldown")
	if cd_bar != null:
		h.assert_true(bool(cd_bar.get("visible")), "whistle_cd_bar visible during cooldown")
		h.assert_gt(float(cd_bar.get("value")), 0.5, "whistle_cd_bar reflects active cooldown")
	await h.step_physics(0.5)
	h.place_defne_at_world_x(h.get_hazard_x(ch, "h1_b1") - 3.0)
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_false((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle blocked while on cooldown")
	h.assert_eq(String(hud.get("toast_lbl").get("text")), h.tr_text("whistle.cooldown"), "Blocked whistle surfaces cooldown toast")
	await h.wait_whistle_ready()
	if cd_bar != null:
		h.assert_false(bool(cd_bar.get("visible")), "whistle_cd_bar hides when ready")
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_true((m.get("cleared_hazards") as Array).has("h1_b1"), "Whistle succeeds after 3.5s cooldown")

func _t1_r1_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var m = h.get_main()
	var defne = h.get_defne()
	var poyraz = h.get_poyraz()
	m.set("bond", 35.0)
	h.place_defne_at_world_x(10.0)
	await h.step_physics(0.1)
	h.assert_false(bool(defne.get("bond_aura_active")), "Defne aura off at bond=35")
	h.assert_false(bool(poyraz.get("bond_aura_active")), "Poyraz aura off at bond=35")
	var glow: PointLight2D = defne.get("lantern_glow")
	var base_e := glow.energy if glow != null else 1.15
	h.press_action("move_right")
	await h.step_physics(0.6)
	h.release_action("move_right")
	var dx_low := float(defne.get("position").x) - 10.0 * 64.0

	h.place_defne_at_world_x(10.0)
	m.set("bond", 80.0)
	await h.step_physics(0.1)
	h.assert_true(bool(defne.get("bond_aura_active")), "Defne aura active at bond >= 75")
	h.assert_true(bool(poyraz.get("bond_aura_active")), "Poyraz aura active at bond >= 75")
	if glow != null:
		h.assert_gt(glow.energy, base_e + 0.25, "Lantern glow brighter at bond >= 75")
	h.press_action("move_right")
	await h.step_physics(0.6)
	h.release_action("move_right")
	var dx_high := float(defne.get("position").x) - 10.0 * 64.0
	h.assert_ge(dx_high, dx_low * 1.07, "High bond aura grants +10% horizontal speed")

# ---------------------------------------------------------------------------
# Area 16: R2 Extended Chapters I-VI Mechanics & Puzzles
# ---------------------------------------------------------------------------

func _t1_r2_01(h: Variant) -> void:
	var chapters: Array = h.get_chapters()
	h.assert_eq(chapters.size(), 6, "6 chapters defined")
	for ch in chapters:
		var cid := String(ch.get("id", ""))
		var length := float(ch.get("length", 0.0))
		h.assert_ge(length, 215.0, "%s length >= 215" % cid)
		h.assert_le(length, 390.0, "%s length <= 390" % cid)
		var encs: Array = ch.get("encounters", [])
		h.assert_ge(float(encs.size()), 2.0, "%s has >= 2 encounters" % cid)
		h.assert_false((h.get_skirmish_encounter(ch) as Dictionary).is_empty(), "%s has skirmish encounter" % cid)
		h.assert_false((h.get_boss_encounter(ch) as Dictionary).is_empty(), "%s has boss encounter" % cid)
		var has_secret := false
		for mom in ch.get("moments", []):
			if String(mom.get("kind", "")) == "secret":
				has_secret = true
		h.assert_true(has_secret, "%s has ch*_secret hidden memory" % cid)

func _t1_r2_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var w = h.get_world()
	var hud = h.get_hud()
	var ch: Dictionary = h.get_main().get("chapter")
	var hz_nodes: Dictionary = w.get("hazard_nodes")
	h.assert_true(hz_nodes.has("h1_p1"), "Patrolling hazard h1_p1 spawned")
	var p1_x0 := float((hz_nodes["h1_p1"] as Node2D).position.x)
	await h.step_physics(0.45)
	var p1_x1 := float((hz_nodes["h1_p1"] as Node2D).position.x)
	h.assert_gt(absf(p1_x1 - p1_x0), 2.0, "Patrolling rolling_stone moves over time")
	h.assert_ge(float((ch.get("ledges", []) as Array).size()), 5.0, "Ch I has multi-tier stone step ledges")
	var sw: Dictionary = (ch.get("switches", []) as Array)[0]
	var gate_x := float(sw.get("gate_x", 114.0))
	h.assert_true(bool(w.call("is_gate_blocking", gate_x)), "Gate blocks before switch activation")
	h.place_defne_at_world_x(float(sw.get("x", 100.0)))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	# The Ch I gate is opened by Poyraz, who runs to the lever: give him a moment.
	await h.wait_until(func(): return not bool(w.call("is_gate_blocking", gate_x)), 3.0)
	h.assert_false(bool(w.call("is_gate_blocking", gate_x)), "Switch opens stone gate")
	h.assert_eq(String(hud.get("toast_lbl").get("text")), h.tr_text("toast.gate_opened"), "Gate opened toast shown")

func _t1_r2_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 1, "completed_chapters": [0]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II")
	var m = h.get_main()
	var w = h.get_world()
	var hud = h.get_hud()
	var defne = h.get_defne()
	var ch: Dictionary = m.get("chapter")
	var btn_jump = hud.get("btn_jump")
	h.assert_true(bool(btn_jump.get("visible")), "btn_jump visible in boat mode for Wave-Hop")
	var r1_x: float = h.get_hazard_x(ch, "h2_r1")
	h.place_defne_at_world_x(r1_x - 2.0)
	h.press_action("move_right")
	await h.tap_action("jump", 3)
	await h.step_physics(0.15)
	h.assert_ge(float(defne.call("get_height_above_sea")), 28.0, "Wave-Hop lifts boat >= 28px above sea")
	await h.step_physics(0.4)
	h.release_action("move_right")
	h.assert_eq(float(m.get("warmth")), 100.0, "Wave-Hop clears jumpable reef with 0 warmth loss")
	h.assert_ne(float(w.call("get_current_push_at", 112.0)), 0.0, "Ch II has active moving current zone")
	await h.tap_action("whistle", 2)
	await h.wait_whistle_ready()
	await h.tap_action("whistle", 2)
	await h.step_frames(2)
	h.assert_ge(int(w.get("_dolphin_chain_count")), 2, "Chained whistle activates dolphin escort chain")

func _t1_r2_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 2, "completed_chapters": [0, 1]})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(2), "Enter Ch III")
	var m = h.get_main()
	var w = h.get_world()
	var defne = h.get_defne()
	var ch: Dictionary = m.get("chapter")
	var th: Dictionary = (ch.get("thermals", []) as Array)[0]
	var th_x := float(th.get("x", 46.0))
	h.assert_gt(float(w.call("get_thermal_lift_at", th_x)), 0.0, "Thermal updraft active at column center")
	defne.set("altitude", 0.35)
	h.place_defne_at_world_x(th_x)
	await h.step_physics(0.5)
	h.assert_gt(float(defne.get("altitude")), 0.42, "Thermal updraft lifts balloon altitude")
	var ring: Dictionary = h.get_collectible(ch, "c3_w1")
	defne.set("altitude", 0.25)
	h.place_defne_at_world_x(float(ring.get("x", 30.0)))
	await h.step_physics(0.2)
	h.assert_gt(float(defne.get("wind_boost_timer")), 0.0, "windRing triggers speed boost")
	var g1_x: float = h.get_hazard_x(ch, "h3_g1")
	defne.set("altitude", 0.12)
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(g1_x)
	await h.step_physics(0.25)
	h.assert_lt(float(m.get("warmth")), 100.0, "Storm corridor gustCloud damages balloon outside safe band")

func _t1_r2_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 3, "completed_chapters": [0, 1, 2], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(3), "Enter Ch IV")
	var m = h.get_main()
	var w = h.get_world()
	var defne = h.get_defne()
	var ch: Dictionary = m.get("chapter")
	# Advance _lodos_timer into warning phase (calm_end=3.4..5.4) and active phase (5.4..8.0)
	w.set("_lodos_timer", 3.5)
	h.place_defne_at_world_x(60.0)
	await h.step_physics(0.1)
	var st_warn: Dictionary = w.call("get_lodos_state")
	h.assert_true(bool(st_warn.get("warning", false)), "Lodos warning phase surfaces before gust")
	# Active exposed
	w.set("_lodos_timer", 5.8)
	await h.step_physics(0.1)
	var st_act: Dictionary = w.call("get_lodos_state")
	h.assert_true(bool(st_act.get("active", false)), "Lodos active phase engaged")
	h.assert_lt(float(defne.get("external_push_x")), -50.0, "Exposed Defne receives Lodos pushback")
	# Behind shelter wall
	var sh_x := float(((ch.get("shelter_walls", []) as Array)[0] as Dictionary).get("x", 42.0))
	h.place_defne_at_world_x(sh_x)
	await h.step_physics(0.1)
	var st_sh: Dictionary = w.call("get_lodos_state")
	h.assert_true(bool(st_sh.get("sheltered", false)), "Stone shelter wall shelters Defne")
	h.assert_eq(float(defne.get("external_push_x")), 0.0, "Sheltered Defne takes 0 Lodos push")
	# Brace via whistle outside shelter
	h.place_defne_at_world_x(60.0)
	await h.step_frames(1)
	await h.tap_action("whistle", 2)
	await h.step_physics(0.1)
	h.assert_gt(float(m.get("brace_timer")), 0.0, "Poyraz whistle activates brace_timer during Lodos")
	h.assert_eq(float(defne.get("external_push_x")), 0.0, "Braced Defne takes 0 Lodos push")

func _t1_r2_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 4, "completed_chapters": [0, 1, 2, 3], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(4), "Enter Ch V")
	var m = h.get_main()
	var w = h.get_world()
	var ch: Dictionary = m.get("chapter")
	var gap: Dictionary = (ch.get("gaps", []) as Array)[0]
	var gap_mid := (float(gap.get("x_start", 22.8)) + float(gap.get("x_end", 25.4))) * 0.5
	h.assert_true(bool(w.call("is_in_gap", gap_mid)), "is_in_gap true over carriage gap")
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(gap_mid)
	await h.step_physics(0.55)
	h.assert_lt(float(m.get("warmth")), 100.0, "Falling into carriage gap deals warmth damage")
	# Steam vent active check
	var sv: Dictionary = (ch.get("steam_vents", []) as Array)[0]
	var sv_list: Array = w.get("steam_vent_nodes")
	m.set("warmth", 100.0)
	m.set("hit_cooldown", 0.0)
	(sv_list[0] as Dictionary)["timer"] = float(sv.get("period", 4.2)) - 0.3
	(sv_list[0] as Dictionary)["hit_cd"] = 0.0
	h.place_defne_at_world_x(float(sv.get("x", 50.0)))
	await h.step_physics(0.15)
	h.assert_lt(float(m.get("warmth")), 100.0, "Active steam vent damages Defne")
	# Dark tunnel visibility narrows at low warmth
	var tz: Dictionary = (ch.get("dark_tunnels", []) as Array)[0]
	var tz_mid := (float(tz.get("x_start", 88.0)) + float(tz.get("x_end", 128.0))) * 0.5
	m.set("warmth", 100.0)
	h.place_defne_at_world_x(tz_mid)
	await h.step_frames(2)
	var trect: ColorRect = w.get("_tunnel_rect")
	h.assert_true(trect != null and trect.visible, "Dark tunnel mask visible inside tunnel")
	var r_high := float((trect.material as ShaderMaterial).get_shader_parameter("cone_radius"))
	m.set("warmth", 25.0)
	await h.step_frames(2)
	var r_low := float((trect.material as ShaderMaterial).get_shader_parameter("cone_radius"))
	h.assert_lt(r_low, r_high - 0.1, "Low warmth narrows dark tunnel visibility cone")

func _t1_r2_07(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "current_chapter": 5, "completed_chapters": [0, 1, 2, 3, 4], "full_unlocked": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(5), "Enter Ch VI")
	var m = h.get_main()
	var w = h.get_world()
	var hud = h.get_hud()
	var ch: Dictionary = m.get("chapter")
	var sp_nodes: Dictionary = w.get("hazard_nodes")
	var sp0 := float((sp_nodes["h6_sp1"] as Node2D).position.x)
	await h.step_physics(0.35)
	h.assert_gt(absf(float((sp_nodes["h6_sp1"] as Node2D).position.x) - sp0), 2.0, "Shadow spark patrols")
	# Wrong ritual order check
	h.place_defne_at_world_x(h.get_moment_x(ch, "ch6_lantern3"))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_eq(String(hud.get("toast_lbl").get("text")), h.tr_text("toast.ritual_wrong"), "Out-of-order ritual lantern triggers ritual_wrong toast")
	h.assert_eq(int(m.get("ritual_step")), 0, "Wrong ritual resets ritual_step to 0")
	# Valid ritual order
	for lid in ch.get("ritual_order", []):
		h.place_defne_at_world_x(h.get_moment_x(ch, String(lid)))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
	h.assert_eq(int(m.get("ritual_step")), 4, "Valid ritual order completes all 4 lanterns")
	h.assert_ge((w.get("canvas_mod") as CanvasModulate).color.r, 0.95, "Completed ritual clears creeping night shadow")

func _t1_r2_08(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var ch0: Dictionary = h.get_main().get("chapter")
	var s1_x: float = h.get_moment_x(ch0, "ch1_secret")
	var top_ledge: Dictionary = (ch0.get("ledges", []) as Array)[4]
	var ground_y := float(h.get_chapters_data().call("ground_pixel_y", "zeytinlik", s1_x))
	h.get_defne().set("position", Vector2(s1_x * 64.0, ground_y - float(top_ledge.get("h", 2.95)) * 64.0 - 12.0))
	await h.step_frames(2)
	await h.tap_action("interact", 2)
	await h.step_frames(2)
	h.assert_true(bool(gs.call("has_moment", "zeytinlik", "ch1_secret")), "ch1_secret discovered on upper bonus ledge")
	h.tap_control(hud.get("btn_journal"))
	await h.step_frames(2)
	var jtxt := ""
	for sub in h.find_nodes_of_type(hud.get("modal_list"), "Label"):
		jtxt += (sub as Label).text + "\n"
	h.assert_contains(jtxt, h.tr_text("moment.ch1_secret.title"), "Journal displays discovered ch1_secret memory")

# ---------------------------------------------------------------------------
# Area 17: R3 Skill-Based Combat, Active Parry & Spirit Mechanics
# ---------------------------------------------------------------------------

func _t1_r3_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	var boss: Dictionary = h.get_boss_encounter(ch0) # atk 8..14
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var bond0 := int(battle.get("bond_charges"))
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var ehp_pre_parry := [0]
	var saw_parry: bool = await h.wait_until(func():
		if bool(battle.get("_parry_window_active")):
			ehp_pre_parry[0] = int(battle.get("enemy_hp"))
			return true
		return int(battle.get("state")) == 0
	, 2.5)
	h.assert_true(saw_parry and bool(battle.get("_parry_window_active")), "Parry window opens during enemy attack")
	h.assert_true(bool(battle.get("parry_panel").get("visible")), "parry_panel visible during window")
	await h.send_key_press(KEY_SPACE)
	var settled: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 3.5)
	h.assert_true(settled, "Turn resolves cleanly after parry")
	h.assert_true(bool(battle.get("_parry_succeeded")), "Parry recorded as succeeded")
	h.assert_le(int(battle.get("_last_enemy_dmg")), 6, "Parry reduces mist dmg 8..14 by 60% to <= 6")
	h.assert_eq(int(battle.get("bond_charges")), mini(3, bond0 + 2), "Beam (+1) + Parry (+1) grants bond charge")
	h.assert_le(int(battle.get("enemy_hp")), maxi(0, ehp_pre_parry[0] - 6), "Counter-spark deals 6..10 damage to enemy")

func _t1_r3_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	var boss: Dictionary = h.get_boss_encounter(ch0)
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	var t0 := Time.get_ticks_msec()
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	h.tap_control(battle.get("timing_btn"))
	# Early SPACE before parry window opens (during player attack animation)
	await h.send_key_press(KEY_SPACE)
	var resolved: bool = await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 4.0)
	var elapsed_ms := Time.get_ticks_msec() - t0
	h.assert_true(resolved, "Unparried turn resolves cleanly")
	h.assert_le(float(elapsed_ms), 4000.0, "Turn resolves within <= 4.0s budget")
	h.assert_false(bool(battle.get("_parry_succeeded")), "No parry bonus without timely input")
	h.assert_ge(int(battle.get("_last_enemy_dmg")), 8, "Full unparried enemy damage applied")

func _t1_r3_03(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch1: Dictionary = h.get_chapters()[1]
	var boss: Dictionary = h.get_boss_encounter(ch1) # enc_ch2_squall, armor_regen
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch1["bg"]))
	await h.step_frames(2)
	# Turn 1 + Turn 2 (even turn, enemy_shield == 0 -> armor_regen!)
	for _t in range(2):
		h.tap_control(battle.get("actions_grid").get_child(0))
		await h.step_frames(2)
		battle.set("timing_pos", 0.5)
		h.tap_control(battle.get("timing_btn"))
		h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0, 4.0), "Squall turn resolves")
	h.assert_eq(int(battle.get("enemy_shield")), 6, "Ch II Boss armor_regen grants 6 shield on even turn")
	h.assert_contains(String(battle.get("log_lbl").get("text")), h.tr_text("battle.mech.armor_regen"), "armor_regen battle log displayed")

func _t1_r3_04(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch2: Dictionary = h.get_chapters()[2]
	var boss: Dictionary = h.get_boss_encounter(ch2) # enc_ch3_gale, accel_bar
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch2["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_physics(0.06)
	var p0 := float(battle.get("timing_pos"))
	var t0 := float(battle.get("timing_elapsed"))
	await h.step_physics(0.14)
	var p1 := float(battle.get("timing_pos"))
	var t1 := float(battle.get("timing_elapsed"))
	var spd_early := (p1 - p0) / maxf(0.01, t1 - t0)
	await h.step_physics(0.10)
	var p2 := float(battle.get("timing_pos"))
	var t2 := float(battle.get("timing_elapsed"))
	await h.step_physics(0.14)
	var p3 := float(battle.get("timing_pos"))
	var t3 := float(battle.get("timing_elapsed"))
	var spd_late := (p3 - p2) / maxf(0.01, t3 - t2)
	h.assert_gt(spd_late, spd_early * 1.05, "Ch III accel_bar accelerates timing cursor over timing_elapsed")

func _t1_r3_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch3: Dictionary = h.get_chapters()[3]
	var boss: Dictionary = h.get_boss_encounter(ch3) # enc_ch4_tempest, double_strike
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch3["bg"]))
	await h.step_frames(2)
	h.assert_contains(String(battle.get("mech_badge_lbl").get("text")), h.tr_text("battle.mech.double_strike"), "double_strike badge shown")
	h.tap_control(battle.get("actions_grid").get_child(0))
	await h.step_frames(2)
	h.tap_control(battle.get("timing_btn"))
	var parry_windows := 0
	var prev_active := false
	var t_start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_start < 4000:
		var cur_active := bool(battle.get("_parry_window_active"))
		if cur_active and not prev_active:
			parry_windows += 1
		prev_active = cur_active
		if int(battle.get("state")) == 0 or int(battle.get("state")) == 3:
			break
		await h.tree.process_frame
	h.assert_eq(parry_windows, 2, "double_strike opens 2 sequential parryable hit windows in one turn")

func _t1_r3_06(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch5: Dictionary = h.get_chapters()[5]
	var boss: Dictionary = h.get_boss_encounter(ch5) # enc_ch6_night, phase2_enrage, max_hp=130
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch5["bg"]))
	await h.step_frames(2)
	h.assert_false(bool(battle.get("_phase2_triggered")), "Phase 2 inactive at start")
	battle.set("enemy_hp", 70)
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam 16..20 -> <= 54 <= 65
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	h.assert_true(await h.wait_until(func(): return int(battle.get("state")) == 0 or int(battle.get("state")) == 3, 4.0), "Turn resolves after Phase 2 threshold")
	h.assert_true(bool(battle.get("_phase2_triggered")), "Phase 2 Enrage triggers at <= 50% HP")
	h.assert_contains(String(battle.get("mech_badge_lbl").get("text")), h.tr_text("battle.mech.phase2"), "Phase 2 badge updated")

# ---------------------------------------------------------------------------
# Area 18: R4 Difficulty Selector, Golden Lantern Stars & I18n
# ---------------------------------------------------------------------------

func _t1_r4_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	h.assert_eq(String(gs.get("difficulty")), "challenge", "Default difficulty is challenge")
	var btn = h.get_title_difficulty_button(hud)
	h.assert_not_null(btn, "Title difficulty button exists")
	if btn != null:
		h.assert_contains(String(btn.get("text")), h.tr_text("diff.challenge"), "Title shows Challenge label initially")
		h.tap_control(btn)
		await h.step_frames(2)
		h.assert_eq(String(gs.get("difficulty")), "story", "Tapping Title difficulty switches to story")
		h.assert_contains(String(btn.get("text")), h.tr_text("diff.story"), "Title updates to Story label")
		h.assert_eq(String(hud.get("title_diff_desc_lbl").get("text")), h.tr_text("diff.desc.story"), "Title difficulty description updated")

func _t1_r4_02(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var hud = h.get_hud()
	h.tap_control(h.get_pause_button(hud))
	await h.step_frames(2)
	var pbtn = h.get_pause_difficulty_button(hud)
	h.assert_not_null(pbtn, "Pause difficulty button exists")
	if pbtn != null:
		h.tap_control(pbtn)
		await h.step_frames(2)
		h.assert_eq(String(h.get_game_state().get("difficulty")), "story", "Pause toggle switches to story")
		h.assert_contains(String(pbtn.get("text")), h.tr_text("diff.story"), "Pause button shows Story")
	await h.boot_main()
	h.assert_eq(String(h.get_game_state().get("difficulty")), "story", "Difficulty persists across reboot")
	var tbtn = h.get_title_difficulty_button(h.get_hud())
	if tbtn != null:
		h.assert_contains(String(tbtn.get("text")), h.tr_text("diff.story"), "Rebooted Title reflects persisted Story mode")

func _t1_r4_03(h: Variant) -> void:
	h.write_raw_save(JSON.stringify({
		"difficulty": "ultra",
		"chapter_stars": {"zeytinlik": 99, "turkuaz": -3, "perivadisi": "bad"},
	}))
	var gs = h.get_game_state()
	gs.call("load_data")
	await h.boot_main()
	h.assert_eq(String(gs.get("difficulty")), "story", "Corrupt difficulty defaults to story (cozy default)")
	h.assert_eq(int(gs.call("get_chapter_stars", "zeytinlik")), 3, "Over-max stars clamp to 3")
	h.assert_eq(int(gs.call("get_chapter_stars", "turkuaz")), 0, "Negative stars clamp to 0")
	h.assert_eq(int(gs.call("get_chapter_stars", "perivadisi")), 0, "Non-numeric stars ignored/default to 0")

func _t1_r4_04(h: Variant) -> void:
	# (a) KO=1, partial lights -> 1 star
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I (1-star run)")
	var m = h.get_main()
	var gs = h.get_game_state()
	var ch0: Dictionary = m.get("chapter")
	m.set("knockout_count", 1)
	h.assert_true(await h.defeat_all_chapter_encounters(ch0), "Clear encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_eq(int(gs.call("get_chapter_stars", "zeytinlik")), 1, "KO=1 + partial lights -> 1 star")

	# (b) KO=0, partial lights -> 2 stars
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I (2-star run)")
	m = h.get_main()
	gs = h.get_game_state()
	ch0 = m.get("chapter")
	h.assert_true(await h.defeat_all_chapter_encounters(ch0), "Clear encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_eq(int(gs.call("get_chapter_stars", "zeytinlik")), 2, "KO=0 + partial lights -> 2 stars")

	# (c) KO=0, all moments + >=75% lights -> 3 stars
	h.reset_clean_save({"prologue_seen": true})
	await h.boot_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I (3-star run)")
	m = h.get_main()
	gs = h.get_game_state()
	ch0 = m.get("chapter")
	for mom in ch0.get("moments", []):
		gs.call("mark_moment", "zeytinlik", String(mom.get("id", "")))
	for col in ch0.get("collectibles", []):
		gs.call("mark_light", "zeytinlik", String(col.get("id", "")))
	h.assert_true(await h.defeat_all_chapter_encounters(ch0), "Clear encounters")
	h.place_defne_at_world_x(h.get_chapter_end_x(ch0))
	await h.step_frames(3)
	h.assert_eq(int(gs.call("get_chapter_stars", "zeytinlik")), 3, "KO=0 + all moments + lights -> 3 stars")

func _t1_r4_05(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "completed_chapters": [0], "chapter_stars": {"zeytinlik": 3}})
	await h.boot_main()
	var hud = h.get_hud()
	var ch0: Dictionary = h.get_chapters()[0]
	hud.call("show_end_banner", ch0, 3, {"lights": 11, "total_lights": 11, "moments": 4, "total_moments": 4, "knockouts": 0})
	await h.step_frames(2)
	var stars_lbl: Label = hud.get("end_stars_lbl")
	h.assert_not_null(stars_lbl, "end_stars_lbl exists")
	if stars_lbl != null:
		h.assert_true(stars_lbl.visible, "end_stars_lbl visible")
		h.assert_contains(stars_lbl.text, "★★★", "End Banner shows 3 golden stars")
		h.assert_ge(float(stars_lbl.get_theme_font_size("font_size")), 16.0, "end_stars_lbl font_size >= 16")
	hud.call("hide_end_banner")
	h.tap_control(hud.get("title_btn_atlas"))
	await h.step_frames(2)
	var mlist: Node = hud.get("modal_list")
	var star_node := mlist.get_child(0).get_node_or_null("StarLbl") as Label
	h.assert_not_null(star_node, "Atlas row displays StarLbl")
	if star_node != null:
		h.assert_eq(star_node.text, "★★★", "Atlas displays 3 golden stars")
		h.assert_ge(float(star_node.get_theme_font_size("font_size")), 16.0, "Atlas StarLbl font_size >= 16")

func _t1_r4_06(h: Variant) -> void:
	var i18n = h.get_i18n()
	var tr_d: Dictionary = i18n.get("TR")
	var en_d: Dictionary = i18n.get("EN")
	var required_keys := [
		"diff.label", "diff.challenge", "diff.story", "diff.desc.challenge", "diff.desc.story",
		"stars.summary", "stars.criteria.clear", "stars.criteria.collect", "stars.criteria.nodown", "stars.criteria.ko_count", "atlas.stars",
		"checkpoint.lit", "checkpoint.respawn", "whistle.cooldown", "bond.aura", "hud.knockouts",
		"battle.parry_prompt", "battle.parry_success", "battle.parry_miss",
		"battle.mech.armor_regen", "battle.mech.accel_bar", "battle.mech.double_strike", "battle.mech.phase2",
		"prompt.switch", "prompt.scent", "prompt.wavehop", "prompt.brace",
		"hint.ch1_puzzle", "hint.ch2_wavehop", "hint.ch3_thermal", "hint.ch4_lodos", "hint.ch5_tunnel", "hint.ch6_ritual",
		"toast.gate_opened", "toast.gate_locked", "toast.ritual_step", "toast.ritual_wrong", "toast.skirmish_win", "toast.wind_boost",
		"enc.ch1_skirmish.name", "enc.ch2_skirmish.name", "enc.ch3_skirmish.name", "enc.ch4_skirmish.name", "enc.ch5_skirmish.name", "enc.ch6_skirmish.name",
		"moment.ch1_secret.title", "moment.ch1_secret.text", "moment.ch2_secret.title", "moment.ch2_secret.text",
		"moment.ch3_secret.title", "moment.ch3_secret.text", "moment.ch4_secret.title", "moment.ch4_secret.text",
		"moment.ch5_secret.title", "moment.ch5_secret.text", "moment.ch6_secret.title", "moment.ch6_secret.text",
	]
	for k in required_keys:
		h.assert_true(tr_d.has(k) and String(tr_d[k]) != "", "TR has non-empty '%s'" % k)
		h.assert_true(en_d.has(k) and String(en_d[k]) != "", "EN has non-empty '%s'" % k)
	h.reset_clean_save({"prologue_seen": true, "lang": "tr"})
	await h.boot_main()
	var hud = h.get_hud()
	var tbtn = h.get_title_difficulty_button(hud)
	h.assert_contains(String(tbtn.get("text")), "Macera", "Title difficulty starts TR")
	h.tap_control(hud.get("btn_lang"))
	await h.step_frames(2)
	h.assert_contains(String(tbtn.get("text")), "Challenge", "Title difficulty live-refreshes to EN")

func _send_joy_btn(h: Variant, btn_idx: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = btn_idx
	ev.pressed = true
	Input.parse_input_event(ev)
	await h.step_frames(1)
	var rel := InputEventJoypadButton.new()
	rel.button_index = btn_idx
	rel.pressed = false
	Input.parse_input_event(rel)
	await h.step_frames(1)

func _t1_inp_01(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "lang": "en"})
	await h.boot_main()
	var gs = h.get_game_state()
	var hud = h.get_hud()
	var m = h.get_main()
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I")
	var ch0: Dictionary = m.get("chapter")

	# InputMap separation contract: Space = jump, NOT interact; E & JOY_X = interact
	var ev_space := InputEventKey.new()
	ev_space.keycode = KEY_SPACE
	h.assert_true(ev_space.is_action("jump"), "Space must match jump")
	h.assert_false(ev_space.is_action("interact"), "Space must NOT match interact")
	var ev_e := InputEventKey.new()
	ev_e.keycode = KEY_E
	h.assert_true(ev_e.is_action("interact"), "E must match interact")
	var ev_jx := InputEventJoypadButton.new()
	ev_jx.button_index = JOY_BUTTON_X
	h.assert_true(ev_jx.is_action("interact"), "JOY_BUTTON_X must match interact")
	var ev_ja := InputEventJoypadButton.new()
	ev_ja.button_index = JOY_BUTTON_A
	h.assert_true(ev_ja.is_action("jump"), "JOY_BUTTON_A must match jump")
	var ev_jy := InputEventJoypadButton.new()
	ev_jy.button_index = JOY_BUTTON_Y
	h.assert_true(ev_jy.is_action("whistle"), "JOY_BUTTON_Y must match whistle")
	var ev_jstart := InputEventJoypadButton.new()
	ev_jstart.button_index = JOY_BUTTON_START
	h.assert_true(ev_jstart.is_action("pause"), "JOY_BUTTON_START must match pause")

	# Standing near ch1_embers: Space jumps instead of interacting; E interacts cleanly
	h.place_defne_at_world_x(h.get_moment_x(ch0, "ch1_embers"))
	await h.step_frames(2)
	await h.send_key_press(KEY_SPACE)
	await h.step_physics(0.08)
	h.assert_false(bool(gs.call("has_moment", "zeytinlik", "ch1_embers")), "Space jumped instead of collecting moment")
	await h.step_physics(0.95)
	await h.send_key_press(KEY_E)
	await h.step_frames(2)
	h.assert_true(bool(gs.call("has_moment", "zeytinlik", "ch1_embers")), "E collects ch1_embers moment")

	# Dynamic device hint detection (keyboard -> gamepad -> touch -> keyboard)
	hud.call("show_onboarding_hint", "walk", 20.0)
	await h.step_frames(1)
	var hint_lbl: Label = hud.get("hint_lbl")
	h.assert_contains(hint_lbl.text, "Space", "Keyboard walk hint mentions Space")
	await _send_joy_btn(h, JOY_BUTTON_DPAD_RIGHT)
	h.assert_eq(String(gs.get("last_input_device")), "gamepad", "Joypad switches device to gamepad")
	h.assert_eq(hint_lbl.text, h.tr_text("hint.walk.gamepad"), "Hint switches live to gamepad glyphs")
	await h.tap_screen_pos(Vector2(640, 360), true)
	h.assert_eq(String(gs.get("last_input_device")), "touch", "Touch switches device to touch")
	h.assert_eq(hint_lbl.text, h.tr_text("hint.walk.touch"), "Hint switches live to touch controls")
	await h.send_key_press(KEY_D)
	h.assert_eq(String(gs.get("last_input_device")), "keyboard", "Key switches device back to keyboard")

	# Pause menu focus style & 0.42s initial / 0.12s repeat timing
	hud.call("open_pause")
	await h.step_frames(2)
	var vp: Viewport = (m as Node).get_viewport()
	var f0 = vp.gui_get_focus_owner()
	h.assert_eq(f0, hud.get("btn_pause_resume"), "Pause opens with focus on Resume")
	h.assert_true((f0 as Control).has_theme_stylebox_override("focus"), "Button has amber focus stylebox")
	hud.call("step_focus_hold", "down", 0.0)
	h.assert_eq(vp.gui_get_focus_owner(), hud.get("btn_pause_restart"), "Initial direction press moves focus to Restart")
	hud.call("step_focus_hold", "down", 0.30)
	h.assert_eq(vp.gui_get_focus_owner(), hud.get("btn_pause_restart"), "Before 0.42s hold delay, focus does not repeat")
	hud.call("step_focus_hold", "down", 0.15)
	h.assert_eq(vp.gui_get_focus_owner(), hud.get("btn_pause_difficulty"), "Past 0.42s delay, focus repeats to Difficulty")
	hud.call("step_focus_hold", "down", 0.12)
	h.assert_eq(vp.gui_get_focus_owner(), hud.get("btn_pause_sound"), "Subsequent 0.12s repeat advances focus to Sound")
	hud.call("step_focus_hold", "", 0.0)
	await _send_joy_btn(h, JOY_BUTTON_START)
	await h.step_frames(2)
	h.assert_false(bool(hud.get("pause_panel").get("visible")), "JOY_BUTTON_START toggles pause closed")

func _t1_cmb_hitstop(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "difficulty": "challenge"})
	await h.boot_main()
	var battle = h.get_battle()
	var ch0: Dictionary = h.get_chapters()[0]
	var boss: Dictionary = h.get_boss_encounter(ch0)
	battle.call("start_encounter", boss, 100.0, 35.0, String(ch0["bg"]))
	await h.step_frames(2)
	h.tap_control(battle.get("actions_grid").get_child(0)) # beam
	await h.step_frames(2)
	battle.set("timing_pos", 0.5)
	h.tap_control(battle.get("timing_btn"))
	var entered_hs: bool = await h.wait_until(func(): return bool(battle.get("_in_hit_stop")), 2.0)
	h.assert_true(entered_hs, "Heavy beam impact enters real _in_hit_stop window")
	var enemy_actor: Control = battle.get("enemy_actor")
	var vfx_layer: Control = battle.get("vfx_layer")
	var frozen_pos := enemy_actor.position
	var frozen_scale := enemy_actor.scale
	await h.step_frames(1)
	if bool(battle.get("_in_hit_stop")):
		h.assert_eq(enemy_actor.position, frozen_pos, "Enemy actor position frozen during hit-stop")
		h.assert_eq(enemy_actor.scale, frozen_scale, "Enemy actor scale frozen during hit-stop")
	h.assert_gt(vfx_layer.get_child_count(), 0, "Impact burst VFX spawn cleanly during hit-stop")
	var exited_hs: bool = await h.wait_until(func(): return not bool(battle.get("_in_hit_stop")), 1.5)
	h.assert_true(exited_hs, "Hit-stop releases after impact freeze window")
	var recoiled: bool = await h.wait_until(func(): return enemy_actor.position.x > frozen_pos.x + 2.0, 0.8)
	h.assert_true(recoiled, "Enemy recoils backward right after hit-stop ends")

	# World hazard hit-stop check
	battle.set("visible", false)
	await h.step_frames(2)
	h.assert_true(await h.enter_chapter_via_ui(0), "Enter Ch I for hazard hit-stop check")
	var w = h.get_world()
	var d = h.get_defne()
	w.call("trigger_hit_stop", 0.08)
	h.assert_true(bool(d.get("hit_stop_frozen")), "World trigger_hit_stop freezes Defne physics")
	var world_exited: bool = await h.wait_until(func(): return not bool(d.get("hit_stop_frozen")), 1.0)
	h.assert_true(world_exited, "World hit-stop unfreezes Defne cleanly")

func _t1_vis_contrast(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2, 3, 4]})
	await h.boot_main()
	var m = h.get_main()
	var w = h.get_world()
	var expected_ids := {3: "fenerburnu", 5: "taskasaba"}
	for ch_idx in [3, 5]:
		m.call("_load_and_play", ch_idx)
		await h.step_frames(3)
		h.assert_eq(String(m.get("chapter").get("id", "")), String(expected_ids[ch_idx]), "Loaded chapter %s" % expected_ids[ch_idx])
		var rim_lines := 0
		var ledge_rims := 0
		for n in h.find_nodes_of_type(w, "Line2D"):
			var nm := String((n as Node).name)
			if nm == "WalkableRimLine":
				rim_lines += 1
			elif nm == "LedgeRimLine":
				ledge_rims += 1
		h.assert_gt(rim_lines, 0, "Ch idx %d has WalkableRimLine(s)" % ch_idx)
		h.assert_gt(ledge_rims, 0, "Ch idx %d has LedgeRimLine(s)" % ch_idx)
		var haz_glows := 0
		for sp in h.find_nodes_of_type(w, "Sprite2D"):
			if String((sp as Node).name) == "HazardRimGlow":
				haz_glows += 1
		h.assert_gt(haz_glows, 0, "Ch idx %d spawns additive HazardRimGlow sprites" % ch_idx)
		var pls: int = h.find_nodes_of_type(w, "PointLight2D").size()
		h.assert_le(float(pls), 8.0, "Ch idx %d stays within PointLight2D <= 8 budget (actual=%d)" % [ch_idx, pls])
		var bg_s: Node2D = w.get("bg_strip")
		var d = h.get_defne()
		h.assert_not_null(d.get("visual_root").get_node_or_null("SilhouetteRim"), "Defne has additive SilhouetteRim")
		if bg_s != null:
			var bg_luma := 0.2126 * bg_s.modulate.r + 0.7152 * bg_s.modulate.g + 0.0722 * bg_s.modulate.b
			h.assert_lt(bg_luma, 0.85, "Ch idx %d darkens background layer for foreground separation (bg_luma=%.3f)" % [ch_idx, bg_luma])

func _measure_cam_jitter(h: Variant, mode_idx: int, setup_fn: Callable, hold_action: String) -> Dictionary:
	var m = h.get_main()
	m.call("_load_and_play", mode_idx)
	await h.step_frames(3)
	var d = h.get_defne()
	var cam: Camera2D = h.get_world().get("camera")
	h.assert_false(cam.position_smoothing_enabled, "Camera avoids double smoothing")
	setup_fn.call(d, cam)
	if hold_action != "":
		h.press_action(hold_action)
	for _s in range(6):
		await h.tree.physics_frame
		await h.tree.process_frame
	var prev_pos := cam.position
	var prev_dx_sign := 0
	var prev_dy_sign := 0
	var x_rev := 0
	var y_rev := 0
	var min_y := prev_pos.y
	var max_y := prev_pos.y
	for _f in range(120):
		if hold_action == "" and mode_idx == 2:
			d.set("altitude", 0.78)
		await h.tree.physics_frame
		await h.tree.process_frame
		var cur := cam.position
		var dx := cur.x - prev_pos.x
		var dy := cur.y - prev_pos.y
		if absf(dx) > 0.005:
			var sx := 1 if dx > 0.0 else -1
			if prev_dx_sign != 0 and sx != prev_dx_sign:
				x_rev += 1
			prev_dx_sign = sx
		if absf(dy) > 0.005:
			var sy := 1 if dy > 0.0 else -1
			if prev_dy_sign != 0 and sy != prev_dy_sign:
				y_rev += 1
			prev_dy_sign = sy
		min_y = minf(min_y, cur.y)
		max_y = maxf(max_y, cur.y)
		prev_pos = cur
	if hold_action != "":
		h.release_action(hold_action)
	return {"x_rev": x_rev, "y_rev": y_rev, "y_span": max_y - min_y}

func _t1_cam_jitter(h: Variant) -> void:
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2]})
	await h.boot_main()

	# 1. Ch I Walk (flat stretch)
	var m_walk := await _measure_cam_jitter(h, 0, func(d, cam):
		h.place_defne_at_world_x(6.0)
		cam.position = d.position + Vector2(130.0, -120.0)
	, "move_right")
	print("[CAM_JITTER] mode=walk x_rev=%d y_rev=%d y_span=%.3f" % [m_walk["x_rev"], m_walk["y_rev"], m_walk["y_span"]])
	h.assert_eq(int(m_walk["x_rev"]), 0, "Walk camera has 0 X reversals")
	h.assert_le(int(m_walk["y_rev"]), 2, "Walk camera has <= 2 Y reversals")

	# 2. Ch II Boat (wave-bob decoupled from Y)
	var m_boat := await _measure_cam_jitter(h, 1, func(d, cam):
		h.place_defne_at_world_x(8.0)
		cam.position = Vector2(d.position.x + 130.0, (float(h.get_chapters_data().GROUND_BASE_Y) - 10.0) - 120.0)
	, "move_right")
	print("[CAM_JITTER] mode=boat x_rev=%d y_rev=%d y_span=%.3f" % [m_boat["x_rev"], m_boat["y_rev"], m_boat["y_span"]])
	h.assert_eq(int(m_boat["x_rev"]), 0, "Boat camera has 0 X reversals")
	h.assert_eq(int(m_boat["y_rev"]), 0, "Boat camera has 0 Y reversals")
	h.assert_lt(float(m_boat["y_span"]), 1.0, "Boat wave bobbing decoupled from camera Y (span < 1px)")

	# 3. Ch III Balloon (steady high wind stream)
	var m_bal := await _measure_cam_jitter(h, 2, func(d, cam):
		d.set("altitude", 0.78)
		h.place_defne_at_world_x(10.0)
		cam.position = d.position + Vector2(130.0, -120.0)
	, "")
	print("[CAM_JITTER] mode=balloon x_rev=%d y_rev=%d y_span=%.3f" % [m_bal["x_rev"], m_bal["y_rev"], m_bal["y_span"]])
	h.assert_eq(int(m_bal["x_rev"]), 0, "Balloon camera has 0 X reversals")
	h.assert_le(int(m_bal["y_rev"]), 2, "Balloon camera has <= 2 Y reversals")

func _t1_reg_audit_08(h: Variant) -> void:
	# (a) Ch II 2nd-entry replay with discovered buoys -> mission_done resets to 0 & buoys remain interactive up to 3/3
	h.reset_clean_save({
		"prologue_seen": true,
		"full_unlocked": true,
		"current_chapter": 1,
		"completed_chapters": [0, 1],
		"discovered_moments": {"turkuaz": ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"]},
	})
	await h.boot_main()
	var m = h.get_main()
	var gs = h.get_game_state()
	h.assert_true(await h.enter_chapter_via_ui(1), "Enter Ch II on 2nd playthrough")
	h.assert_eq(int(m.get("mission_done")), 0, "2nd-entry Ch II starts with mission_done=0")
	var ch2: Dictionary = m.get("chapter")
	var lit_count := 0
	for bid in ["ch2_buoy1", "ch2_buoy2", "ch2_buoy3"]:
		h.place_defne_at_world_x(h.get_moment_x(ch2, bid))
		await h.step_frames(2)
		await h.tap_action("interact", 2)
		await h.step_frames(2)
		lit_count += 1
		h.assert_eq(int(m.get("mission_done")), lit_count, "2nd-entry buoy %s increments mission_done to %d" % [bid, lit_count])

	# (b) Ch I 100% digSpot collection (c1_d1 & c1_d2)
	m.call("_load_and_play", 0)
	await h.step_frames(3)
	var ch1: Dictionary = m.get("chapter")
	for did in ["c1_d1", "c1_d2"]:
		var dx := float(h.get_collectible(ch1, did).get("x", 0.0))
		h.place_defne_at_world_x(dx - 0.5)
		await h.step_frames(2)
		await h.tap_action("whistle", 3)
		await h.step_physics(0.75)
		h.assert_true(bool(gs.call("has_light", "zeytinlik", did)), "digSpot %s collected 100%%" % did)
		await h.wait_whistle_ready()

	# (c) Ch III max-altitude (0.95) boss encounter trigger (no fly-over bypass)
	m.call("_load_and_play", 2)
	await h.step_frames(3)
	var ch3: Dictionary = m.get("chapter")
	var d3 = h.get_defne()
	d3.set("altitude", 0.95)
	h.place_defne_at_world_x(h.get_encounter_x(ch3, "enc_ch3_gale"))
	var battle = h.get_battle()
	h.assert_true(await h.wait_until(func(): return bool(battle.get("visible")), 1.5), "Ch III max-altitude triggers enc_ch3_gale boss")
	battle.set("visible", false)
	await h.step_frames(2)

	# (d) Ch IV & Ch VI unlit final lanterns (ch4_fresnel / ch6_home) block chapter completion until lit
	h.reset_clean_save({"prologue_seen": true, "full_unlocked": true, "completed_chapters": [0, 1, 2, 3, 4]})
	await h.boot_main()
	m = h.get_main()
	for gate_cfg in [[3, "ch4_fresnel"], [5, "ch6_home"]]:
		var cidx := int(gate_cfg[0])
		var final_id := String(gate_cfg[1])
		m.call("_load_and_play", cidx)
		await h.step_frames(3)
		var chx: Dictionary = m.get("chapter")
		h.assert_true(await h.defeat_all_chapter_encounters(chx, true), "Clear all encounters for chapter idx %d" % cidx)
		for mid_v in chx.get("required_moments", []):
			var mid := String(mid_v)
			if mid == final_id:
				continue
			h.place_defne_at_world_x(h.get_moment_x(chx, mid))
			await h.step_frames(2)
			await h.tap_action("interact", 2)
			await h.step_frames(2)
			await h.dismiss_storybook_if_open()
		h.place_defne_at_world_x(h.get_chapter_end_x(chx))
		await h.step_frames(3)
		h.assert_false(bool(m.get("chapter_ended")), "Chapter idx %d blocked when %s is unlit" % [cidx, final_id])
		await h.light_required_moments(chx)
		h.place_defne_at_world_x(h.get_chapter_end_x(chx))
		await h.step_frames(3)
		h.assert_true(bool(m.get("chapter_ended")), "Chapter idx %d completes once %s is lit" % [cidx, final_id])

