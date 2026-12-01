extends Node

const WHISTLE_COOLDOWN := 3.5

var world: ChapterWorld
var hud: HudOverlay
var battle: BattleOverlay
var storybook: StorybookOverlay
var interior: InteriorOverlay
var lantern_raised := true
var _lantern_hint_shown := false
var _relic_hinted: Dictionary = {}
var _relic_intro_shown := false

var chapter: Dictionary
var warmth: float = 100.0
var bond: float = 35.0
var hit_cooldown: float = 0.0
var mission_done: int = 0
var mission_total: int = 1
var chapter_ended: bool = false
var defeated_encounters: Array[String] = []
var cleared_hazards: Array[String] = []
# Sea chapter: hazards Poyraz already warned about, and whether the rhythm tip was shown.
var _sea_warned: Array[String] = []
var _rhythm_tip_shown: bool = false
var lit_moments: Array[String] = []
var triggered_captions: Array[String] = []
var shown_story_cards: Dictionary = {}
var choice_flags: Dictionary = {}
var current_stage: int = 1
var chase_x: float = -9999.0
var chase_delay: float = 0.0
var active_checkpoint_id: String = ""
var active_checkpoint_x: float = 1.0
var lit_checkpoints: Array[String] = []
var knockout_count: int = 0
var ember_streak: int = 0
var whistle_cooldown: float = 0.0
var brace_timer: float = 0.0
var ritual_step: int = 0
var end_warn_cd: float = 0.0
var pet_cooldown: float = 0.0
var idle_time: float = 0.0
var _gate_warn_cd: float = 0.0
var _whistle_cd_toast_cd: float = 0.0
var _last_whistle_frame: int = -1
var _bond_aura_active: bool = false
var _is_respawning: bool = false
var _respawn_seq: int = 0
var _ko_fade_layer: CanvasLayer
var _ko_fade_rect: ColorRect
var _ko_tween: Tween
var _onboard_whistled: bool = false
var _onboard_jumped: bool = false
var _warmup_layer: CanvasLayer
var _warmup_slots: Array[TextureRect] = []
var _warmup_queue: Array[String] = []
var _warm_tex_cache: Dictionary = {}
var _measure_frames_left: int = 0
var _measure_target_key: String = ""
var _prev_tick_usec: int = 0
var perf_metrics: Dictionary = {
	"last_chapter_setup_ms": 0.0,
	"post_load_max_frame_ms": 0.0,
	"first_battle_open_ms": 0.0,
	"post_battle_max_frame_ms": 0.0,
	"warmup_textures_warmed": 0,
}

# Phones: the 1280x720 design shrinks to ~40 pt touch pads and ~9 pt text on a landscape
# iPhone. Scale the whole canvas up on small touch screens so controls and text stay readable.
const MOBILE_SHORT_SIDE_PT := 520.0
const MOBILE_MAX_UI_SCALE := 1.4

func _short_side_points() -> float:
	var win := DisplayServer.window_get_size()
	var short_px := float(mini(win.x, win.y))
	if short_px <= 0.0:
		return 9999.0
	if OS.has_feature("web"):
		var dpr := DisplayServer.screen_get_scale()
		return short_px / maxf(1.0, dpr)
	if OS.has_feature("mobile"):
		var dpi := float(DisplayServer.screen_get_dpi())
		return short_px / maxf(1.0, dpi / 160.0)
	return 9999.0

func _apply_mobile_ui_scale() -> void:
	if not DisplayServer.is_touchscreen_available():
		return
	var pts := _short_side_points()
	var f := 1.0
	if pts < MOBILE_SHORT_SIDE_PT:
		f = clampf(MOBILE_SHORT_SIDE_PT / pts, 1.0, MOBILE_MAX_UI_SCALE)
	var win := get_window()
	if win != null and absf(win.content_scale_factor - f) > 0.01:
		win.content_scale_factor = f

func _ready() -> void:
	LBStyle.install_symbol_fallback()
	_apply_mobile_ui_scale()
	if get_viewport() != null:
		get_viewport().size_changed.connect(_apply_mobile_ui_scale)
	_warmup_layer = CanvasLayer.new()
	_warmup_layer.name = "WarmupLayer"
	_warmup_layer.layer = -20
	add_child(_warmup_layer)
	for i in range(2):
		var slot := TextureRect.new()
		slot.name = "WarmupSlot_%d" % i
		slot.position = Vector2(float(i * 36), 0.0)
		slot.size = Vector2(32.0, 32.0)
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.modulate = Color(1.0, 1.0, 1.0, 0.01)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_warmup_layer.add_child(slot)
		_warmup_slots.append(slot)
	world = ChapterWorld.new()
	add_child(world)

	hud = HudOverlay.new()
	add_child(hud)

	battle = BattleOverlay.new()
	add_child(battle)

	storybook = StorybookOverlay.new()
	add_child(storybook)

	if not InputMap.has_action("lantern"):
		InputMap.add_action("lantern")
		var kq := InputEventKey.new()
		kq.physical_keycode = KEY_Q
		InputMap.action_add_event("lantern", kq)
		var jb := InputEventJoypadButton.new()
		jb.button_index = JOY_BUTTON_RIGHT_SHOULDER
		InputMap.action_add_event("lantern", jb)

	interior = InteriorOverlay.new()
	add_child(interior)
	interior.visibility_changed.connect(_sync_external_blocking)
	interior.relic_found.connect(_on_relic_picked)
	interior.closed.connect(func():
		if world != null and world.defne != null:
			world.defne.paused = _is_any_blocking_overlay_open()
	)

	world.collectible_picked.connect(_on_collectible_picked)
	world.hazard_hit.connect(_on_hazard_hit)
	world.encounter_triggered.connect(_on_encounter_triggered)
	world.risk_shrine_claimed.connect(_on_risk_shrine_claimed)
	world.relic_picked.connect(_on_relic_picked)
	world.trail_spark.connect(_on_trail_spark)

	battle.battle_won.connect(_on_battle_won)
	battle.visibility_changed.connect(_sync_external_blocking)
	storybook.visibility_changed.connect(_sync_external_blocking)
	storybook.finished.connect(func():
		if hud != null:
			hud.release_all_inputs()
		_sync_external_blocking()
	)

	hud.start_pressed.connect(_on_start_pressed)
	hud.watch_prologue_pressed.connect(_show_prologue)
	hud.select_chapter.connect(_load_and_play)
	hud.interact_pressed.connect(_on_interact)
	hud.whistle_pressed.connect(_trigger_whistle)
	hud.next_chapter_pressed.connect(_on_next_chapter)
	hud.restart_chapter_pressed.connect(func(): _load_and_play(int(chapter["index"])))
	hud.back_to_title_pressed.connect(_on_back_to_title)
	hud.unlock_full_pressed.connect(func(): hud.open_iap())
	hud.iap_purchase_pressed.connect(func(): StoreService.purchase_full_journey())
	hud.iap_restore_pressed.connect(func(): StoreService.restore_purchases())
	hud.toggle_lang_pressed.connect(func(): I18n.toggle_language())
	hud.toggle_mute_pressed.connect(_on_toggle_mute)
	hud.toggle_difficulty_pressed.connect(_on_toggle_difficulty)
	hud.pause_pressed.connect(_on_pause_opened)
	hud.resume_pressed.connect(_on_pause_resumed)
	hud.pause_restart_pressed.connect(func(): _load_and_play(int(chapter["index"])))
	hud.pause_home_pressed.connect(_on_back_to_title)
	hud.modal_state_changed.connect(_on_modal_state_changed)
	hud.choice_made.connect(_on_choice_made)
	hud.upgrade_purchased.connect(_on_upgrade_purchased)

	_ko_fade_layer = CanvasLayer.new()
	_ko_fade_layer.layer = 25
	add_child(_ko_fade_layer)
	_ko_fade_rect = ColorRect.new()
	_ko_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ko_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ko_fade_rect.color = Color(0.03, 0.04, 0.08, 0.0)
	_ko_fade_rect.visible = false
	_ko_fade_layer.add_child(_ko_fade_rect)

	StoreService.purchase_completed.connect(_on_store_purchase_completed)
	StoreService.restore_completed.connect(_on_store_restore_completed)

	_ensure_input_map()

	var all := ChaptersData.get_all()
	var idx := clampi(GameState.current_chapter, 0, all.size() - 1)
	_setup_chapter(idx, true)

func _ensure_input_map() -> void:
	var key_specs := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_W, KEY_UP, KEY_SPACE],
		"interact": [KEY_E],
		"whistle": [KEY_F],
		"pause": [KEY_ESCAPE, KEY_P],
	}
	for act in key_specs.keys():
		if not InputMap.has_action(act):
			InputMap.add_action(act)
		var existing_events := InputMap.action_get_events(act)
		for kc in key_specs[act]:
			var found := false
			for ev in existing_events:
				if ev is InputEventKey and (ev as InputEventKey).keycode == kc:
					found = true
					break
			if not found:
				var kev := InputEventKey.new()
				kev.keycode = kc
				InputMap.action_add_event(act, kev)
	# Ensure Space is never bound to interact (Goblin/desktop jump uses Space)
	if InputMap.has_action("interact"):
		for ev in InputMap.action_get_events("interact"):
			if ev is InputEventKey and (ev as InputEventKey).keycode == KEY_SPACE:
				InputMap.action_erase_event("interact", ev)

	var joy_btn_specs := {
		"move_left": [JOY_BUTTON_DPAD_LEFT],
		"move_right": [JOY_BUTTON_DPAD_RIGHT],
		"move_up": [JOY_BUTTON_DPAD_UP],
		"move_down": [JOY_BUTTON_DPAD_DOWN],
		"jump": [JOY_BUTTON_A],
		"interact": [JOY_BUTTON_X],
		"whistle": [JOY_BUTTON_Y],
		"pause": [JOY_BUTTON_START],
	}
	for act in joy_btn_specs.keys():
		var existing_events := InputMap.action_get_events(act)
		for btn_idx in joy_btn_specs[act]:
			var found := false
			for ev in existing_events:
				if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == btn_idx:
					found = true
					break
			if not found:
				var jev := InputEventJoypadButton.new()
				jev.button_index = btn_idx
				InputMap.action_add_event(act, jev)

	var joy_axis_specs := {
		"move_left": [JOY_AXIS_LEFT_X, -1.0],
		"move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_up": [JOY_AXIS_LEFT_Y, -1.0],
		"move_down": [JOY_AXIS_LEFT_Y, 1.0],
	}
	for act in joy_axis_specs.keys():
		var spec: Array = joy_axis_specs[act]
		var ax: int = int(spec[0])
		var ax_val: float = float(spec[1])
		var found := false
		for ev in InputMap.action_get_events(act):
			if ev is InputEventJoypadMotion and (ev as InputEventJoypadMotion).axis == ax and signf((ev as InputEventJoypadMotion).axis_value) == signf(ax_val):
				found = true
				break
		if not found:
			var mev := InputEventJoypadMotion.new()
			mev.axis = ax
			mev.axis_value = ax_val
			InputMap.action_add_event(act, mev)

func _unhandled_input(event: InputEvent) -> void:
	if GameState != null and GameState.has_method("detect_input_device"):
		GameState.detect_input_device(event)
	if hud == null:
		return
	var is_pause_press := event.is_action_pressed("pause")
	var is_joy_b := event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed and (event as InputEventJoypadButton).button_index == JOY_BUTTON_B
	if is_pause_press:
		if hud.iap_panel != null and hud.iap_panel.visible:
			hud.close_iap()
			get_viewport().set_input_as_handled()
		elif hud.modal_backdrop != null and hud.modal_backdrop.visible:
			hud._close_modal()
			get_viewport().set_input_as_handled()
		elif hud.pause_panel != null and hud.pause_panel.visible:
			hud.close_pause()
			get_viewport().set_input_as_handled()
		elif not hud.title_panel.visible and (battle == null or not battle.visible) and (storybook == null or not storybook.visible) and not chapter_ended:
			hud.open_pause()
			get_viewport().set_input_as_handled()
	elif is_joy_b or event.is_action_pressed("ui_cancel"):
		if hud.iap_panel != null and hud.iap_panel.visible:
			hud.close_iap()
			get_viewport().set_input_as_handled()
		elif hud.modal_backdrop != null and hud.modal_backdrop.visible:
			hud._close_modal()
			get_viewport().set_input_as_handled()
		elif hud.pause_panel != null and hud.pause_panel.visible:
			hud.close_pause()
			get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	_respawn_seq += 1
	if _ko_tween != null and is_instance_valid(_ko_tween):
		_ko_tween.kill()
		_ko_tween = null
	_warmup_queue.clear()
	_warm_tex_cache.clear()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if hud == null:
			return
		if hud.iap_panel != null and hud.iap_panel.visible:
			hud.close_iap()
		elif hud.modal_backdrop != null and hud.modal_backdrop.visible:
			hud._close_modal()
		elif hud.pause_panel != null and hud.pause_panel.visible:
			hud.close_pause()
		elif not hud.title_panel.visible and (battle == null or not battle.visible) and (storybook == null or not storybook.visible) and not chapter_ended:
			hud.open_pause()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		_pause_for_background()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if OS.has_feature("mobile"):
			_pause_for_background()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		var pause_open := hud != null and hud.pause_panel != null and hud.pause_panel.visible
		if not pause_open:
			Audio.set_paused(false)
		if world != null and world.defne != null:
			if not _is_any_blocking_overlay_open():
				world.defne.paused = false

func _is_any_blocking_overlay_open() -> bool:
	if hud != null:
		if hud.title_panel != null and hud.title_panel.visible:
			return true
		if hud.pause_panel != null and hud.pause_panel.visible:
			return true
		if hud.iap_panel != null and hud.iap_panel.visible:
			return true
		if hud.modal_backdrop != null and hud.modal_backdrop.visible:
			return true
		if hud.end_panel != null and hud.end_panel.visible:
			return true
	if battle != null and battle.visible:
		return true
	if storybook != null and storybook.visible:
		return true
	if interior != null and interior.visible:
		return true
	if _is_respawning:
		return true
	if chapter_ended:
		return true
	return false

func _sync_external_blocking() -> void:
	if hud == null:
		return
	var ext := (battle != null and battle.visible) or (storybook != null and storybook.visible) or (interior != null and interior.visible)
	hud.set_external_blocking(ext)

func _on_modal_state_changed(is_open: bool) -> void:
	if world == null or world.defne == null:
		return
	if is_open:
		if hud != null:
			hud.release_all_inputs()
		world.defne.paused = true
	else:
		world.defne.paused = _is_any_blocking_overlay_open()

func _pause_for_background() -> void:
	if hud != null:
		hud.release_all_inputs()
	if world != null and world.defne != null:
		world.defne.paused = true
	Audio.set_paused(true)

func _on_back_to_title() -> void:
	# Finishing the whole journey: play the short epilogue, then roll the credits.
	if chapter_ended and not chapter.is_empty() and int(chapter.get("index", 0)) == 5 and not _epilogue_playing:
		_play_epilogue()
		return
	hud.release_all_inputs()
	if world != null and world.defne != null:
		world.defne.paused = true
	Audio.set_paused(false)
	hud.set_title_visible(true)
	hud.refresh_strings(chapter)
	Audio.set_chapter_ambient("title")

var _epilogue_playing := false

func _play_epilogue() -> void:
	_epilogue_playing = true
	hud.release_all_inputs()
	if hud.has_method("hide_end_banner"):
		hud.hide_end_banner()
	var kind_n: int = GameState.kindness_count()
	var slides: Array[Dictionary] = [
		{"id": "story_ch6_memorial", "title_key": "epilogue.1.title", "text_key": "epilogue.1.text"},
		{"id": "story_ch6_night", "title_key": "epilogue.2.title", "text_key": "epilogue.2.kind" if kind_n >= 1 else "epilogue.2.text"},
		{"id": "epilogue_end", "title_key": "epilogue.3.title", "text_key": "epilogue.3.text", "letter": true},
	]
	storybook.show_slides(slides)
	storybook.finished.connect(func():
		_epilogue_playing = false
		hud.release_all_inputs()
		if world != null and world.defne != null:
			world.defne.paused = true
		hud.set_title_visible(true)
		hud.refresh_strings(chapter)
		Audio.set_chapter_ambient("title")
		if hud.has_method("_open_credits"):
			hud._open_credits()
	, CONNECT_ONE_SHOT)

func _on_toggle_mute() -> void:
	GameState.muted = not GameState.muted
	GameState.save_data()
	Audio.set_muted(GameState.muted)
	hud.refresh_strings(chapter)

func _on_toggle_difficulty() -> void:
	var next_mode := "story" if not GameState.is_story_mode() else "challenge"
	GameState.set_difficulty(next_mode)
	if hud != null:
		hud.refresh_strings(chapter)
		if world != null and world.defne != null and not chapter.is_empty():
			hud.update_hud(
				world.defne.get_progress_x(),
				float(chapter["length"]),
				warmth,
				bond,
				I18n.tr_text(String(chapter["mission_key"])),
				mission_done,
				mission_total,
				hud._last_prompt_key,
				clampf(whistle_cooldown / WHISTLE_COOLDOWN, 0.0, 1.0),
				knockout_count
			)

func _on_pause_opened() -> void:
	hud.release_all_inputs()
	if world != null and world.defne != null:
		world.defne.paused = true
	Audio.set_paused(true)

func _on_pause_resumed() -> void:
	if world != null and world.defne != null:
		world.defne.paused = _is_any_blocking_overlay_open()
	Audio.set_paused(false)

func _on_store_purchase_completed(success: bool, message_key: String) -> void:
	if success:
		hud.close_iap()
		hud.show_toast(I18n.tr_text(message_key))
		hud.refresh_strings(chapter)
		if hud.end_panel.visible:
			hud.show_end_banner(chapter)
	else:
		hud.show_iap_status(I18n.tr_text(message_key), false, message_key)

func _on_store_restore_completed(success: bool, message_key: String) -> void:
	if success:
		hud.close_iap()
		hud.show_toast(I18n.tr_text(message_key))
		hud.refresh_strings(chapter)
		if hud.end_panel.visible:
			hud.show_end_banner(chapter)
	else:
		hud.show_iap_status(I18n.tr_text(message_key), false, message_key)

func _queue_chapter_warmup(ch: Dictionary) -> void:
	var paths: Array[String] = ChapterWorld.get_chapter_preload_paths(ch)
	for p in paths:
		if not _warm_tex_cache.has(p) and not _warmup_queue.has(p):
			_warmup_queue.append(p)

func _step_texture_warmup() -> void:
	if _warmup_queue.is_empty():
		for slot in _warmup_slots:
			if is_instance_valid(slot) and slot.texture != null:
				slot.texture = null
		return
	var loaded_this_frame := 0
	for i in range(mini(2, _warmup_queue.size())):
		var path: String = String(_warmup_queue.pop_front())
		if not _warm_tex_cache.has(path) and ResourceLoader.exists(path):
			var tex := load(path)
			if tex is Texture2D:
				_warm_tex_cache[path] = tex
				perf_metrics["warmup_textures_warmed"] = _warm_tex_cache.size()
		if i < _warmup_slots.size() and is_instance_valid(_warmup_slots[i]):
			var cached = _warm_tex_cache.get(path, null)
			if cached is Texture2D:
				_warmup_slots[i].texture = cached
		loaded_this_frame += 1
	if battle != null and loaded_this_frame > 0 and battle.has_method("set_warm_texture_cache"):
		battle.set_warm_texture_cache(_warm_tex_cache)

func _setup_chapter(idx: int, in_title: bool, stage: int = 0) -> void:
	var t_setup_start := Time.get_ticks_usec()
	# A chapter load must never inherit a battle, story slide or paywall from the previous scene.
	if battle != null and battle.visible:
		battle.visible = false
	if storybook != null and storybook.visible:
		storybook.visible = false
	if hud != null and hud.has_method("close_iap"):
		hud.close_iap()
	_respawn_seq += 1
	if _ko_tween != null and is_instance_valid(_ko_tween):
		_ko_tween.kill()
		_ko_tween = null
	_is_respawning = false
	if _ko_fade_rect != null and is_instance_valid(_ko_fade_rect):
		_ko_fade_rect.color.a = 0.0
		_ko_fade_rect.visible = false

	var all := ChaptersData.get_all()
	var safe_idx := clampi(idx, 0, all.size() - 1)
	current_stage = stage if stage > 0 else GameState.next_stage_for(safe_idx)
	current_stage = clampi(current_stage, 1, GameState.stage_count_for(safe_idx))
	ChaptersData.active_stage = current_stage
	chapter = (ChaptersData.get_stage(safe_idx, current_stage) if current_stage > 1 else all[safe_idx]).duplicate(true)
	# Grandpa's belongings sit on a few firefly spots (the firefly hides until the relic is taken); some are inside houses.
	chapter["relics"] = RelicsData.relics_for(chapter)
	chapter["houses"] = RelicsData.houses_for(chapter)
	_relic_hinted.clear()
	_relic_intro_shown = false
	hud.set_relic_status(relic_found_count(), relic_total())
	if interior != null and interior.visible:
		interior.visible = false
	warmth = 100.0
	bond = 35.0
	hit_cooldown = 0.0
	pet_cooldown = 0.0
	whistle_cooldown = 0.0
	brace_timer = 0.0
	ritual_step = 0
	_gate_warn_cd = 0.0
	_whistle_cd_toast_cd = 0.0
	_last_whistle_frame = -1
	_bond_aura_active = false
	active_checkpoint_id = ""
	active_checkpoint_x = 1.0
	lit_checkpoints.clear()
	knockout_count = 0
	ember_streak = 0
	chapter_ended = false
	defeated_encounters.clear()
	cleared_hazards.clear()
	_sea_warned.clear()
	_rhythm_tip_shown = false
	_sneak_hint_shown = false
	_tide_hint_shown = false
	_hazard_toasts = 0
	lit_moments.clear()
	triggered_captions.clear()
	shown_story_cards.clear()
	choice_flags.clear()
	var chase_cfg: Dictionary = chapter.get("chase", {})
	chase_x = float(chase_cfg.get("start_x", -9999.0)) if not chase_cfg.is_empty() else -9999.0
	chase_delay = float(chase_cfg.get("delay", 2.5))
	_onboard_whistled = false
	_onboard_jumped = false
	_recompute_mission_progress()

	world.load_chapter(chapter)
	world.set_phase2_arena(false)
	# On foot the lantern starts lowered: the player raises it when it is needed.
	_lantern_hint_shown = false
	set_lantern(bool(chapter.get("lantern_default", String(chapter.get("mode", "")) != "walk")), false)
	if world.defne.has_signal("oar_stroke") and not world.defne.oar_stroke.is_connected(_on_oar_stroke):
		world.defne.oar_stroke.connect(_on_oar_stroke)
	world.defne.jumped.connect(func():
		Audio.play_jump()
		GameState.haptic(20)
		_onboard_jumped = true
		_check_onboarding_done()
	)
	if world.defne.has_signal("double_jumped"):
		world.defne.double_jumped.connect(func():
			Audio.play_jump()
			GameState.haptic(30)
			if world.has_method("spawn_boost_puff"):
				world.spawn_boost_puff(world.defne.position)
			if world.poyraz != null and world.poyraz.visible:
				world.poyraz.bark()
			if not _double_jump_tip_shown:
				_double_jump_tip_shown = true
				hud.show_toast(I18n.tr_text("toast.double_jump"))
		)
	world.defne.footstep.connect(func(): Audio.play_footstep())
	world.defne.paused = in_title
	_sync_bond_aura(false)

	Audio.set_muted(GameState.muted)
	Audio.set_paused(false)
	Audio.set_chapter_ambient("title" if in_title else String(chapter["id"]))

	hud.refresh_strings(chapter)
	hud.set_title_visible(in_title)
	hud.hide_end_banner()
	_sync_external_blocking()
	hud.update_wind_gauge(world.defne.altitude, String(chapter["mode"]))
	hud.update_hud(
		world.defne.get_progress_x(),
		float(chapter["length"]),
		warmth,
		bond,
		I18n.tr_text(String(chapter["mission_key"])),
		mission_done,
		mission_total,
		"",
		0.0,
		0
	)
	if not in_title and not GameState.tutorial_seen:
		hud.show_onboarding_hint(String(chapter["mode"]), 30.0)
	else:
		hud.hide_onboarding_hint()
	_queue_chapter_warmup(chapter)
	_step_texture_warmup()
	perf_metrics["last_chapter_setup_ms"] = float(Time.get_ticks_usec() - t_setup_start) / 1000.0
	perf_metrics["post_load_max_frame_ms"] = 0.0
	_measure_target_key = "post_load_max_frame_ms"
	_measure_frames_left = 15
	_prev_tick_usec = Time.get_ticks_usec()

func _sync_bond_aura(allow_toast: bool = true) -> void:
	var active_now := bond >= 75.0
	if world != null:
		if world.defne != null and is_instance_valid(world.defne):
			world.defne.set_bond_level(bond)
		if world.poyraz != null and is_instance_valid(world.poyraz):
			world.poyraz.set_bond_level(bond)
	if active_now != _bond_aura_active:
		_bond_aura_active = active_now
		if active_now and allow_toast and hud != null:
			hud.show_toast(I18n.tr_text("bond.aura"))

func _check_onboarding_done() -> void:
	if GameState.tutorial_seen:
		return
	if _onboard_whistled and _onboard_jumped:
		GameState.tutorial_seen = true
		GameState.save_data()
		hud.hide_onboarding_hint()

func _recompute_mission_progress() -> void:
	var req: Array = chapter.get("required_moments", [])
	var enc_arr: Array = chapter.get("encounters", [])
	mission_total = maxi(1, req.size() + enc_arr.size())
	var done := 0
	for mid in req:
		if lit_moments.has(String(mid)):
			done += 1
	for enc in enc_arr:
		if defeated_encounters.has(String(enc["id"])):
			done += 1
	mission_done = done

func _load_and_play(idx: int) -> void:
	var all := ChaptersData.get_all()
	var target: Dictionary = all[clampi(idx, 0, all.size() - 1)]
	if not GameState.is_chapter_unlocked(idx):
		# Not reached yet: tell the player to finish the previous chapter (never show the paywall here).
		hud.show_toast(I18n.tr_text("toast.chapter_locked"))
		return
	if not GameState.is_chapter_playable(idx, bool(target["free"])):
		hud.open_iap()
		return
	GameState.current_chapter = idx
	GameState.save_data()
	_setup_chapter(idx, false)

func _on_start_pressed() -> void:
	if not GameState.prologue_seen:
		_show_prologue(func():
			GameState.prologue_seen = true
			GameState.save_data()
			_load_and_play(GameState.current_chapter)
		)
	else:
		_load_and_play(GameState.current_chapter)

func _show_prologue(cb: Callable = Callable()) -> void:
	var slides: Array[Dictionary] = [
		# Three short beats so the player is walking within ~15 s: the story, the note, the road.
		# Opening beat: the close-up of Grandpa's hands and the lantern (owner's choice, 28.11).
		{"id": "prologue_2", "title_key": "prologue.1.title", "text_key": "prologue.short.1"},
		{"id": "prologue_note", "title_key": "prologue.3.title", "text_key": "prologue.3.text", "letter": true},
		{"id": "prologue_4", "title_key": "prologue.5.title", "text_key": "prologue.short.3"},
	]
	hud.release_all_inputs()
	world.defne.paused = true
	storybook.show_slides(slides)
	if cb.is_valid():
		storybook.finished.connect(cb, CONNECT_ONE_SHOT)
	else:
		storybook.finished.connect(func():
			if not hud.title_panel.visible:
				world.defne.paused = false
		, CONNECT_ONE_SHOT)

func _streak_multiplier() -> int:
	if ember_streak >= 6:
		return 3
	if ember_streak >= 3:
		return 2
	return 1

func _award_sparks(base_amount: int) -> int:
	var total := maxi(0, base_amount) * _streak_multiplier()
	if total > 0:
		GameState.add_amber_sparks(total)
	return total

func _on_upgrade_purchased(uid: String) -> void:
	var lvl := GameState.get_upgrade_level(uid)
	var upg_name := I18n.tr_text("camp.%s.name" % uid)
	if hud != null:
		hud.show_toast(I18n.tr_text("camp.bought") % [upg_name, lvl])
		if world != null and world.defne != null and not chapter.is_empty():
			hud.update_hud(
				world.defne.get_progress_x(),
				float(chapter["length"]),
				warmth,
				bond,
				I18n.tr_text(String(chapter["mission_key"])),
				mission_done,
				mission_total,
				hud._last_prompt_key,
				clampf(whistle_cooldown / WHISTLE_COOLDOWN, 0.0, 1.0),
				knockout_count,
				ember_streak
			)

func _on_risk_shrine_claimed(_shrine_id: String, bounty: int) -> void:
	ember_streak += 1
	var extra_greed := 1 if (GameState.has_method("has_equipped_seal") and GameState.has_equipped_seal("amber_greed")) else 0
	var gained := _award_sparks(bounty + extra_greed)
	warmth = minf(100.0, warmth + 18.0)
	bond = minf(100.0, bond + 12.0)
	_sync_bond_aura(true)
	Audio.play_collect()
	Audio.play_chime()
	GameState.haptic(28)
	if hud != null:
		hud.show_toast(I18n.tr_text("toast.shrine_claimed") % gained)

func _nearest_lit_checkpoint() -> String:
	if world == null or world.defne == null:
		return ""
	var px := world.defne.get_progress_x()
	for cp in chapter.get("checkpoints", []):
		var cp_id := String(cp.get("id", ""))
		if cp_id != "" and lit_checkpoints.has(cp_id) and absf(px - float(cp.get("x", 0.0))) <= 3.2:
			return cp_id
	return ""

func _on_collectible_picked(cid: String, kind: String) -> void:
	if GameState.mark_light(String(chapter["id"]), cid):
		ember_streak += 1
		var extra_greed := 1 if (GameState.has_method("has_equipped_seal") and GameState.has_equipped_seal("amber_greed")) else 0
		_award_sparks((2 if kind == "digSpot" else 1) + extra_greed)
		Audio.play_collect()
		GameState.haptic(22)
		var thermal_bonus := 8.0 if (kind == "windRing" and GameState.has_method("has_equipped_seal") and GameState.has_equipped_seal("thermal_spark")) else 0.0
		bond = minf(100.0, bond + (10.0 if kind == "digSpot" else 5.0))
		warmth = minf(100.0, warmth + 5.0 + thermal_bonus)
		_sync_bond_aura(true)
		if kind == "digSpot":
			hud.show_toast(I18n.tr_text("toast.keepsake"))
		elif kind == "windRing" and world != null and world.defne != null:
			world.defne.apply_wind_boost(1.45, 2.2)
			hud.show_toast(I18n.tr_text("toast.wind_boost"))

func _on_hazard_hit(hid: String, _kind: String) -> void:
	if cleared_hazards.has(hid) or hit_cooldown > 0.0 or world.defne == null or world.defne.paused or _is_respawning or chapter_ended:
		return
	ember_streak = 0
	var story := GameState.is_story_mode()
	var dmg := 14.0 * (0.6 if story else 1.0)
	if story:
		warmth = maxf(18.0, warmth - dmg)
	else:
		warmth = maxf(0.0, warmth - dmg)
	hit_cooldown = 1.4
	world.defne.velocity.x *= -0.35
	world.trigger_shake(0.35)
	Audio.play_bump()
	GameState.haptic(55)
	if warmth <= 0.0:
		_trigger_knockout_respawn()
	else:
		world.trigger_hit_stop(0.045)
		_hazard_toast()

# I-3 style chase: a wall of mist creeps after Defne; touching it costs a life (checkpoint respawn).
var _chase_tempo := 0.0
func _update_chase(delta: float, px: float) -> void:
	var cfg: Dictionary = chapter.get("chase", {})
	if cfg.is_empty() or world == null or world.defne == null:
		return
	if _is_respawning:
		chase_x = active_checkpoint_x - 13.0
		chase_delay = 2.2
	elif not (world.defne.paused or chapter_ended or (battle != null and battle.visible)):
		if chase_delay > 0.0:
			chase_delay -= delta
		else:
			var stop_x := float(cfg.get("stop_x", 1e9))
			# Tempo steps: the mist speeds up section by section, like a song getting faster.
			var spd := float(cfg.get("speed", 3.2))
			for t in cfg.get("tempo", []):
				if px >= float(t["x"]):
					spd = float(t["speed"])
			if spd > _chase_tempo + 0.01 and _chase_tempo > 0.0:
				hud.show_toast(I18n.tr_text("toast.chase_faster"))
				world.trigger_shake(0.2)
			_chase_tempo = spd
			chase_x = minf(stop_x - 4.0, chase_x + spd * delta)
			# Keep the pressure on: the mist never trails more than ~14 units behind.
			chase_x = maxf(chase_x, minf(px, stop_x) - 14.0)
			if px < stop_x and px - chase_x < 0.7:
				hud.show_toast(I18n.tr_text("toast.chase_caught"))
				_trigger_knockout_respawn()
	if world.has_method("set_chase_x"):
		world.set_chase_x(chase_x)

func _trigger_knockout_respawn() -> void:
	if _is_respawning or chapter_ended or world == null or world.defne == null:
		return
	_is_respawning = true
	ember_streak = 0
	var seq := _respawn_seq
	warmth = 0.0
	knockout_count += 1
	if hud != null:
		hud.release_all_inputs()
		hud.show_toast(I18n.tr_text("checkpoint.respawn"))
		hud.update_hud(
			world.defne.get_progress_x(),
			float(chapter["length"]),
			warmth,
			bond,
			I18n.tr_text(String(chapter["mission_key"])),
			mission_done,
			mission_total,
			"",
			clampf(whistle_cooldown / WHISTLE_COOLDOWN, 0.0, 1.0),
			knockout_count
		)
	world.defne.paused = true
	world.defne.velocity = Vector2.ZERO
	world.trigger_shake(0.45)

	if _ko_tween != null and is_instance_valid(_ko_tween):
		_ko_tween.kill()
	if _ko_fade_rect != null and is_instance_valid(_ko_fade_rect):
		_ko_fade_rect.color = Color(0.03, 0.04, 0.08, 0.0)
		_ko_fade_rect.visible = true
		_ko_tween = create_tween()
		_ko_tween.tween_property(_ko_fade_rect, "color:a", 0.72, 0.24)
		await _ko_tween.finished
	else:
		var tree := get_tree()
		if tree != null:
			await tree.create_timer(0.24).timeout

	if not is_inside_tree() or seq != _respawn_seq or world == null or not is_instance_valid(world.defne):
		return

	var spawn_pos: Vector2 = world.get_checkpoint_world_pos(active_checkpoint_id)
	world.defne.position = spawn_pos
	# Chase stages: push the mist well back behind the respawn point and give a breather.
	if chapter.has("chase"):
		chase_x = minf(chase_x, spawn_pos.x / ChaptersData.WORLD_SCALE - 13.0)
		chase_delay = 2.2
		if world.has_method("set_chase_x"):
			world.set_chase_x(chase_x)
	world.defne.velocity = Vector2.ZERO
	world.defne.boat_hop_y = 0.0
	world.defne.boat_hop_vy = 0.0
	world.defne.external_push_x = 0.0
	if String(chapter.get("mode", "")) == "balloon":
		var cp_alt := 0.45
		for cp in chapter.get("checkpoints", []):
			if String(cp.get("id", "")) == active_checkpoint_id:
				cp_alt = float(cp.get("altitude", 0.45))
				break
		world.defne.altitude = cp_alt
	if world.poyraz != null and is_instance_valid(world.poyraz) and world.poyraz.visible:
		world.poyraz.global_position = spawn_pos + Vector2(-82.0, 0.0)
		world.poyraz.dash_target_x = -1.0
		world.poyraz.dig_target_x = -1.0
		world.poyraz.vel_x = 0.0
	if world.camera != null and is_instance_valid(world.camera):
		world.camera.position = spawn_pos + Vector2(130.0 * world.defne.facing, -120.0)
		world.camera.reset_smoothing()

	warmth = 80.0
	hit_cooldown = 1.6
	brace_timer = 0.0

	if _ko_fade_rect != null and is_instance_valid(_ko_fade_rect):
		_ko_tween = create_tween()
		_ko_tween.tween_property(_ko_fade_rect, "color:a", 0.0, 0.22)
		await _ko_tween.finished
		if not is_inside_tree() or seq != _respawn_seq:
			return
		_ko_fade_rect.visible = false
		_ko_tween = null

	_is_respawning = false
	if hud != null:
		hud.release_all_inputs()
		hud.update_hud(
			world.defne.get_progress_x(),
			float(chapter["length"]),
			warmth,
			bond,
			I18n.tr_text(String(chapter["mission_key"])),
			mission_done,
			mission_total,
			"",
			clampf(whistle_cooldown / WHISTLE_COOLDOWN, 0.0, 1.0),
			knockout_count
		)
	if world != null and is_instance_valid(world.defne):
		world.defne.paused = _is_any_blocking_overlay_open()

func _on_encounter_triggered(enc: Dictionary) -> void:
	var eid := String(enc["id"])
	if defeated_encounters.has(eid) or world.defne.paused or _is_respawning:
		return
	# Sneak past a sleeping shadow: keep walking while its eyes are closed and you slip by
	# without a fight, arriving with a brighter lantern (small, gentle reward).
	if enc.has("sneak") and world.has_method("is_encounter_asleep") and world.is_encounter_asleep(eid) and absf(world.defne.velocity.x) > 150.0:
		var bonus_warmth := int(minf(100.0, warmth + 15.0))
		_on_battle_won(enc, bonus_warmth)
		hud.show_toast(I18n.tr_text("toast.sneak_pass"))
		return
	hud.release_all_inputs()
	world.defne.paused = true
	Audio.set_chapter_ambient("battle")
	var t_bat_start := Time.get_ticks_usec()
	if battle.has_method("set_warm_texture_cache"):
		battle.set_warm_texture_cache(_warm_tex_cache)
	var enc_run := enc
	var eff := _choice_effect_for(eid)
	if eff.has("hp_mult"):
		enc_run = enc.duplicate()
		enc_run["max_hp"] = maxi(10, int(round(float(enc.get("max_hp", 40)) * float(eff["hp_mult"]))))
		if eff.has("toast_key"):
			hud.show_toast(I18n.tr_text(String(eff["toast_key"])))
	battle.start_encounter(enc_run, warmth, bond, String(chapter["bg"]))
	perf_metrics["first_battle_open_ms"] = float(Time.get_ticks_usec() - t_bat_start) / 1000.0
	perf_metrics["post_battle_max_frame_ms"] = 0.0
	_measure_target_key = "post_battle_max_frame_ms"
	_measure_frames_left = 12
	_prev_tick_usec = Time.get_ticks_usec()
	_sync_external_blocking()

func _on_battle_won(enc: Dictionary, remaining_warmth: int) -> void:
	var eid := String(enc["id"])
	# The spirit's mist scatters where it stood: the path visibly clears.
	if world != null and world.has_method("_spawn_one_shot_burst") and enc.has("x"):
		var ex := float(enc["x"])
		world._spawn_one_shot_burst(Vector2(ex * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(String(chapter["id"]), ex) - 90.0), Color("#c4cde8"), 30)
	if not defeated_encounters.has(eid):
		defeated_encounters.append(eid)
	ember_streak += 1
	var greed := 1 if (GameState.has_method("has_equipped_seal") and GameState.has_equipped_seal("amber_greed")) else 0
	_award_sparks(3 + greed)
	if GameState.has_method("unlock_seal"):
		match eid:
			"enc_ch1_mist":
				GameState.unlock_seal("steady_flame")
			"enc_ch2_squall":
				GameState.unlock_seal("amber_greed")
			"enc_ch3_gale":
				GameState.unlock_seal("thermal_spark")
			"enc_ch4_tempest":
				GameState.unlock_seal("last_ember")
			"enc_ch5_echo":
				GameState.unlock_seal("echo_ward")
			"enc_ch6_night":
				GameState.unlock_seal("keeper_resolve")
	var shield_lvl := GameState.get_upgrade_level("shield") if GameState.has_method("get_upgrade_level") else 0
	warmth = maxf(float(remaining_warmth), minf(100.0, 78.0 + float(shield_lvl * 5)))
	bond = minf(100.0, bond + 25.0)
	_sync_bond_aura(true)
	_recompute_mission_progress()
	world.clear_encounter(eid)
	if String(chapter.get("mode", "")) == "festival":
		world.set_phase2_arena(false)
	Audio.play_chime()
	Audio.set_chapter_ambient(String(chapter["id"]))
	hud.release_all_inputs()
	var is_boss := bool(enc.get("is_boss", true))
	var slide_id := String(enc.get("victory_slide_id", enc.get("slide_id", "")))
	if is_boss and slide_id != "":
		storybook.show_slides([{
			"id": slide_id,
			"title_key": String(enc["title_key"]),
			"text_key": String(enc["victory_key"]),
		}])
		_sync_external_blocking()
		storybook.finished.connect(func():
			hud.release_all_inputs()
			_sync_external_blocking()
			world.defne.paused = _is_any_blocking_overlay_open()
		, CONNECT_ONE_SHOT)
	else:
		hud.show_toast(I18n.tr_text(String(enc.get("victory_key", "toast.skirmish_win"))))
		_sync_external_blocking()
		world.defne.paused = _is_any_blocking_overlay_open()

func _nearest_moment() -> Dictionary:
	var px := world.defne.get_progress_x()
	for m in chapter["moments"]:
		if not lit_moments.has(String(m["id"])):
			if absf(px - float(m["at"])) <= float(m["radius"]):
				# Some memories sit high up (tree canopy): Defne must actually be up there.
				if m.has("min_h"):
					var gy := ChaptersData.ground_pixel_y(String(chapter["id"]), px)
					if (gy - world.defne.position.y) / ChaptersData.WORLD_SCALE < float(m["min_h"]):
						continue
				return m
	return {}

func _nearest_choice() -> Dictionary:
	if world == null or world.defne == null:
		return {}
	var px := world.defne.get_progress_x()
	for c in chapter.get("choices", []):
		if c is Dictionary and not choice_flags.has(String(c["id"])) and absf(px - float(c["x"])) <= float(c.get("radius", 2.2)):
			return c
	return {}

func _on_choice_made(choice_id: String, option: String) -> void:
	if choice_flags.has(choice_id):
		return
	choice_flags[choice_id] = option
	GameState.record_choice(choice_id, option)
	for c in chapter.get("choices", []):
		if not (c is Dictionary) or String(c["id"]) != choice_id:
			continue
		var cost := float(c.get("opt_%s_warmth" % option, 0.0))
		warmth = clampf(warmth + cost, 5.0, 100.0)
		var eff: Dictionary = c.get("opt_%s_effect" % option, {})
		if eff.has("sneak_open") and world.has_method("set_sneak_open"):
			world.set_sneak_open(String(eff.get("encounter", "")), float(eff["sneak_open"]))
		if not eff.is_empty() and world.has_method("calm_encounter"):
			world.calm_encounter(String(eff.get("encounter", "")))
		if option == "a" and world.has_method("leave_ember_at"):
			world.leave_ember_at(float(c["x"]))
		var res_key := String(c.get("opt_%s_result_key" % option, ""))
		if res_key != "":
			hud.show_caption(I18n.tr_text(res_key))
		GameState.haptic(20)

func _choice_effect_for(eid: String) -> Dictionary:
	for c in chapter.get("choices", []):
		if not (c is Dictionary):
			continue
		var opt := String(choice_flags.get(String(c["id"]), ""))
		if opt == "":
			continue
		var eff: Dictionary = c.get("opt_%s_effect" % opt, {})
		if String(eff.get("encounter", "")) == eid:
			return eff
	return {}

func _nearest_dig_spot() -> Dictionary:
	if not world.poyraz.visible:
		return {}
	var px := world.defne.get_progress_x()
	var best: Dictionary = {}
	var best_d := 4.5001
	for col in chapter["collectibles"]:
		if String(col["kind"]) == "digSpot":
			var cid := String(col["id"])
			if world.collectible_nodes.has(cid):
				var d := absf(float(col["x"]) - px)
				if d <= 4.5 and d < best_d:
					best_d = d
					best = col
	return best

func _maybe_show_story_card(card_id: String, icon_path: String) -> void:
	if hud == null or shown_story_cards.has(card_id):
		return
	var title_key := "card.%s.title" % card_id
	var body_key := "card.%s.body" % card_id
	if I18n.tr_text(title_key) == title_key:
		return
	shown_story_cards[card_id] = true
	hud.show_story_card(card_id, icon_path, title_key, body_key)

func _trigger_dig_spot(spot: Dictionary) -> void:
	var cid := String(spot["id"])
	var tx := float(spot["x"]) * ChaptersData.WORLD_SCALE
	world.poyraz.dig_at(tx)
	world.dig_spot(cid)
	if cid == "c1_d1":
		_maybe_show_story_card("c1_d1", "res://assets/ch1/poyraz_hero.png")

func _nearest_switch() -> Dictionary:
	var px := world.defne.get_progress_x()
	for sw in chapter.get("switches", []):
		var sw_id := String(sw.get("id", ""))
		if world.switch_nodes.has(sw_id) and not bool(world.switch_nodes[sw_id].get("activated", false)):
			if absf(px - float(sw.get("x", 0.0))) <= float(sw.get("send_radius", 3.2)):
				return sw
	return {}

func _nearest_scent_clue() -> Dictionary:
	var px := world.defne.get_progress_x()
	for sw in chapter.get("switches", []):
		var sw_id := String(sw.get("id", ""))
		if world.switch_nodes.has(sw_id) and not bool(world.switch_nodes[sw_id].get("activated", false)):
			if sw.has("clue_x") and absf(px - float(sw["clue_x"])) <= 3.0:
				return sw
	return {}

func _reset_ch6_ritual(ritual_order: Array) -> void:
	ritual_step = 0
	world.festival_level = 0
	world.set_ritual_step(0)
	world._apply_festival_lighting()
	for rid_v in ritual_order:
		var rid := String(rid_v)
		lit_moments.erase(rid)
		if world.moment_visuals.has(rid):
			var entry: Dictionary = world.moment_visuals[rid]
			entry["lit"] = false
			var sp: Sprite2D = entry["sprite"]
			if is_instance_valid(sp):
				sp.modulate = Color(0.58, 0.62, 0.74, 1.0)
			var halo: Sprite2D = entry["halo"]
			if is_instance_valid(halo):
				halo.modulate = Color("#ffd466", 0.0)
			var fl: Dictionary = entry["light_entry"]
			fl["enabled"] = false
			fl["base"] = 0.0
			var pl: PointLight2D = fl["light"]
			if is_instance_valid(pl):
				pl.enabled = false
				pl.energy = 0.0

func _on_interact() -> void:
	if world.defne == null or world.defne.paused or chapter_ended or _is_respawning:
		return
	var house := _nearest_house()
	if not house.is_empty() and _nearest_moment().is_empty():
		_enter_house(house)
		return
	var m := _nearest_moment()
	if not m.is_empty():
		var cid := String(chapter["id"])
		var mid := String(m["id"])
		if String(m["kind"]) == "festivalLantern":
			var ritual_order: Array = chapter.get("ritual_order", [])
			if not ritual_order.is_empty():
				var expected_id := String(ritual_order[ritual_step]) if ritual_step < ritual_order.size() else ""
				if mid == expected_id:
					if not lit_moments.has(mid):
						lit_moments.append(mid)
					GameState.mark_moment(cid, mid)
					world.mark_moment_lit(mid)
					ritual_step += 1
					world.warm_festival()
					Audio.play_chime()
					GameState.haptic(28)
					hud.show_caption(I18n.tr_text(String(m["caption_key"])))
					hud.show_toast(I18n.tr_text("toast.ritual_step"))
					_recompute_mission_progress()
				else:
					_reset_ch6_ritual(ritual_order)
					Audio.play_bump()
					world.trigger_shake(0.25)
					hud.show_toast(I18n.tr_text("toast.ritual_wrong"))
					hud.show_caption(I18n.tr_text("hint.ch6_ritual"))
					_recompute_mission_progress()
				return
			else:
				world.warm_festival()

		if not lit_moments.has(mid):
			lit_moments.append(mid)
		GameState.mark_moment(cid, mid)
		world.mark_moment_lit(mid)
		Audio.play_chime()
		GameState.haptic(28)
		hud.show_caption(I18n.tr_text(String(m["caption_key"])))
		match mid:
			"ch1_embers":
				_maybe_show_story_card("ch1_embers", "res://assets/ch1/campfire.png")
			"ch1_bell":
				Audio.play_bell()
				_maybe_show_story_card("ch1_bell", "res://assets/ch1/shrine_altar.png")
			"ch1_secret":
				_maybe_show_story_card("ch1_secret", "res://assets/ch1/defne_hero.png")
			"ch1_milestone":
				_maybe_show_story_card("ch1_milestone", "res://assets/ch1/spirit_stalker.png")
			"ch2_buoy1":
				_maybe_show_story_card("ch2_buoy1", "res://assets/ch2/sea_lighthouse_buoy.png")
			"ch2_secret":
				_maybe_show_story_card("ch2_secret", "res://assets/ch2/defne_boat.png")
			"ch3_secret":
				_maybe_show_story_card("ch3_secret", "res://assets/ch3/balloon_beacon.png")
			"ch4_clockwork":
				_maybe_show_story_card("ch4_door", "res://assets/ch4/brass_gear_wheel.png")
			"ch4_fresnel":
				_maybe_show_story_card("ch4_fresnel", "res://assets/ch4/lighthouse_cutaway.png")
			"ch5_viaduct":
				_maybe_show_story_card("ch5_tunnel", "res://assets/ch5/train_carriage.png")
			"ch5_whistle":
				_maybe_show_story_card("ch5_whistle", "res://assets/ch5/coal_tender_car.png")
			"ch6_home":
				_maybe_show_story_card("ch6_home", "res://assets/ch6/grandpa_cottage.png")
		if String(m["kind"]) == "buoy" and String(chapter["mode"]) == "boat":
			warmth = minf(100.0, warmth + 10.0)
			hud.show_toast(I18n.tr_text("toast.buoyLit"))
		_recompute_mission_progress()
		if m.has("slide_id"):
			hud.release_all_inputs()
			world.defne.paused = true
			storybook.show_slides([{
				"id": String(m["slide_id"]),
				"title_key": String(m["title_key"]),
				"text_key": String(m["story_text_key"]),
			}])
			storybook.finished.connect(func(): world.defne.paused = _is_any_blocking_overlay_open(), CONNECT_ONE_SHOT)
		return

	var sw := _nearest_switch()
	if not sw.is_empty() and String(sw.get("by", "")) == "poyraz":
		_send_poyraz_to_switch(sw)
		return
	if not sw.is_empty():
		var sw_id := String(sw["id"])
		world.activate_switch(sw_id)
		Audio.play_chime()
		GameState.haptic(28)
		hud.show_toast(I18n.tr_text("toast.gate_opened"))
		if sw_id == "sw_ch1_1":
			_maybe_show_story_card("sw_ch1_1", "res://assets/ch1/ancient_switch.png")
		return

	var choice := _nearest_choice()
	if not choice.is_empty():
		hud.open_choice(choice)
		return

	var dig := _nearest_dig_spot()
	if not dig.is_empty():
		Audio.play_whistle()
		Audio.play_bark()
		GameState.haptic(25)
		_trigger_dig_spot(dig)
		return

	var clue := _nearest_scent_clue()
	if not clue.is_empty():
		if world.poyraz.visible:
			world.poyraz.bark()
		Audio.play_bark()
		hud.show_caption(I18n.tr_text("hint.ch1_puzzle"))
		return

	var camp_cp := _nearest_lit_checkpoint()
	if camp_cp != "" and hud != null:
		Audio.play_chime()
		hud.open_campfire_upgrades()
		return

	if String(chapter["mode"]) == "lighthouse":
		var lodos := world.get_lodos_state()
		if (bool(lodos.get("warning", false)) or bool(lodos.get("active", false))) and not bool(lodos.get("sheltered", false)):
			brace_timer = 2.8
			if world.poyraz.visible:
				world.poyraz.bark()
			Audio.play_chime()
			GameState.haptic(25)
			hud.show_toast(I18n.tr_text("prompt.brace"))
			return

	# Pet Poyraz when standing near!
	if pet_cooldown <= 0.0 and world.poyraz.visible and absf(world.defne.position.x - world.poyraz.position.x) < 160.0:
		world.poyraz.bark()
		Audio.play_chime()
		GameState.haptic(22)
		pet_cooldown = 10.0
		bond = minf(100.0, bond + 12.0)
		warmth = minf(100.0, warmth + 8.0)
		_sync_bond_aura(true)
		hud.show_toast(I18n.tr_text("toast.bondBoost"))

func _clear_world_hazard(hid: String) -> void:
	if not cleared_hazards.has(hid):
		cleared_hazards.append(hid)
	if world != null:
		world.clear_hazard(hid)
		if world.patrol_hazards is Array:
			for i in range(world.patrol_hazards.size() - 1, -1, -1):
				var entry = world.patrol_hazards[i]
				if entry is Dictionary and String(entry.get("id", "")) == hid:
					world.patrol_hazards.remove_at(i)

func _trigger_whistle() -> void:
	if world == null or world.defne == null or world.defne.paused or chapter_ended or _is_respawning:
		return
	var frame := Engine.get_process_frames()
	if _last_whistle_frame == frame:
		return
	_last_whistle_frame = frame

	if whistle_cooldown > 0.0:
		if _whistle_cd_toast_cd <= 0.0 and hud != null:
			_whistle_cd_toast_cd = 0.8
			hud.show_toast(I18n.tr_text("whistle.cooldown"))
		return

	whistle_cooldown = WHISTLE_COOLDOWN
	_onboard_whistled = true
	_check_onboarding_done()
	var mode := String(chapter["mode"])
	var px := world.defne.get_progress_x()
	var best_dig: Dictionary = {}
	var best_dig_d := 4.5001
	if world.poyraz.visible:
		for col in chapter["collectibles"]:
			if String(col["kind"]) == "digSpot":
				var cid := String(col["id"])
				if world.collectible_nodes.has(cid):
					var d := absf(float(col["x"]) - px)
					if d <= 4.5 and d < best_dig_d:
						best_dig_d = d
						best_dig = col

	var best_hz: Dictionary = {}
	var best_hz_x := 0.0
	var best_hz_d := 9.5
	for hz in chapter["hazards"]:
		var hid := String(hz["id"])
		if not cleared_hazards.has(hid):
			var hx := float(hz["x"])
			if world.hazard_nodes.has(hid) and is_instance_valid(world.hazard_nodes[hid]):
				hx = (world.hazard_nodes[hid] as Node2D).position.x / ChaptersData.WORLD_SCALE
			var d := absf(hx - px)
			if d < 9.5 and d < best_hz_d:
				best_hz_d = d
				best_hz = hz
				best_hz_x = hx

	if mode == "boat":
		Audio.play_whistle()
		Audio.play_collect()
		var tx: float = world.defne.position.x + float(world.defne.facing) * 180.0
		if not best_hz.is_empty():
			var hid := String(best_hz["id"])
			_clear_world_hazard(hid)
			tx = best_hz_x * ChaptersData.WORLD_SCALE
			bond = minf(100.0, bond + 15.0)
			warmth = minf(100.0, warmth + 6.0)
		world.summon_dolphin(tx)
		if world._dolphin_chain_count >= 2:
			bond = minf(100.0, bond + 5.0)
			warmth = minf(100.0, warmth + 4.0)
		hud.show_toast(I18n.tr_text("toast.dolphin"))
	elif mode == "balloon":
		Audio.play_charge()
		Audio.play_chime()
		var tx: float = world.defne.position.x + 220.0
		if not best_hz.is_empty():
			var hid := String(best_hz["id"])
			_clear_world_hazard(hid)
			tx = best_hz_x * ChaptersData.WORLD_SCALE
			bond = minf(100.0, bond + 15.0)
			warmth = minf(100.0, warmth + 6.0)
		world.trigger_wind_lantern(tx)
		hud.show_toast(I18n.tr_text("toast.wind_lantern"))
	else:
		Audio.play_whistle()
		Audio.play_bark()
		var lodos_braced := false
		if mode == "lighthouse":
			var lodos := world.get_lodos_state()
			if bool(lodos.get("warning", false)) or bool(lodos.get("active", false)):
				brace_timer = 2.8
				lodos_braced = true
		var sw := _nearest_switch()
		if not sw.is_empty() and String(sw.get("by", "")) == "poyraz":
			_send_poyraz_to_switch(sw)
		elif not sw.is_empty() and (best_dig.is_empty() or absf(float(sw["x"]) - px) <= best_dig_d):
			world.activate_switch(String(sw["id"]))
			Audio.play_chime()
			hud.show_toast(I18n.tr_text("toast.gate_opened"))
		elif not best_dig.is_empty() and (best_hz.is_empty() or best_dig_d <= best_hz_d):
			_trigger_dig_spot(best_dig)
		elif not best_hz.is_empty():
			var hid := String(best_hz["id"])
			_clear_world_hazard(hid)
			world.poyraz.dash_clear(best_hz_x * ChaptersData.WORLD_SCALE)
			ember_streak += 1
			_award_sparks(1)
			bond = minf(100.0, bond + 15.0)
			warmth = minf(100.0, warmth + 6.0)
			hud.show_toast(I18n.tr_text("toast.poyrazClear"))
		else:
			world.poyraz.bark()
			if lodos_braced:
				hud.show_toast(I18n.tr_text("prompt.brace"))
			else:
				_poyraz_scent(px)
	_sync_bond_aura(true)

# Poyraz's nose: with nothing to clear or dig, a whistle makes him sniff out the nearest
# hidden memory or uncollected light and point the way (ahead / behind, near / far).
func _poyraz_scent(px: float) -> void:
	var best_x := 0.0
	var best_d := 45.0
	var found := false
	for m in chapter.get("moments", []):
		if String(m.get("kind", "")) == "secret" and not lit_moments.has(String(m["id"])):
			var d := absf(float(m["at"]) - px)
			if d < best_d:
				best_d = d; best_x = float(m["at"]); found = true
	for col in chapter.get("collectibles", []):
		var cid := String(col["id"])
		if String(col.get("kind", "")) != "digSpot" and world.collectible_nodes.has(cid):
			var d := absf(float(col["x"]) - px)
			if d > 1.5 and d < best_d:
				best_d = d; best_x = float(col["x"]); found = true
	if not found:
		hud.show_caption(I18n.tr_text("scent.nothing"))
		return
	var dir_key := "scent.ahead" if best_x >= px else "scent.behind"
	var dist_key := "scent.near" if best_d < 16.0 else "scent.far"
	hud.show_caption("%s %s" % [I18n.tr_text(dir_key), I18n.tr_text(dist_key)])

func _on_next_chapter() -> void:
	var cur_idx := int(chapter["index"])
	if current_stage < GameState.stage_count_for(cur_idx):
		hud.hide_end_banner()
		_setup_chapter(cur_idx, false, current_stage + 1)
		return
	var next_idx := cur_idx + 1
	if next_idx < ChaptersData.get_all().size():
		_load_and_play(next_idx)
	else:
		hud.release_all_inputs()
		world.defne.paused = true
		hud.set_title_visible(true)
		Audio.set_chapter_ambient("title")

func _on_oar_stroke(combo: int) -> void:
	Audio.play_oar()
	if combo >= 3 and not _rhythm_tip_shown:
		_rhythm_tip_shown = true
		hud.show_toast(I18n.tr_text("toast.oar_rhythm"))

# Sea chapter: Poyraz sniffs the water and barks ~2 s before a reef, jellyfish or whirlpool.
func _sea_hazard_warning() -> void:
	if chapter.is_empty() or String(chapter.get("mode", "")) != "boat":
		return
	if world == null or world.defne == null or world.defne.paused or chapter_ended:
		return
	var dx: float = world.defne.position.x / ChaptersData.WORLD_SCALE
	for hz in chapter.get("hazards", []):
		var hid := String(hz.get("id", ""))
		if hid == "" or _sea_warned.has(hid) or cleared_hazards.has(hid):
			continue
		var ahead := float(hz.get("x", 0.0)) - dx
		if ahead > 0.5 and ahead < 6.5:
			_sea_warned.append(hid)
			Audio.play_bark()
			if world.poyraz != null and is_instance_valid(world.poyraz):
				world.poyraz.bark()
			if _sea_warned.size() == 1:
				hud.show_toast(I18n.tr_text("toast.poyraz_warn"))
			break

var _sneak_hint_shown: bool = false
var _tide_hint_shown: bool = false
var _hazard_toasts: int = 0
var _double_jump_tip_shown: bool = false

func _hazard_toast() -> void:
	# Explain the hit once or twice per chapter; after that the shake and sound say enough.
	if _hazard_toasts < 2:
		_hazard_toasts += 1
		hud.show_toast(I18n.tr_text("toast.hazardHit"))

func _sneak_hint() -> void:
	if _sneak_hint_shown or chapter.is_empty() or world == null or world.defne == null or world.defne.paused:
		return
	var dx: float = world.defne.position.x / ChaptersData.WORLD_SCALE
	for enc in chapter.get("encounters", []):
		if not enc.has("sneak") or defeated_encounters.has(String(enc["id"])):
			continue
		var ahead := float(enc.get("x", 0.0)) - dx
		if ahead > 1.0 and ahead < 9.0:
			_sneak_hint_shown = true
			hud.show_toast(I18n.tr_text("hint.sneak"))
			if world.poyraz != null and is_instance_valid(world.poyraz):
				world.poyraz.bark()
			return

func _process(delta: float) -> void:
	_sea_hazard_warning()
	_sneak_hint()
	_relic_hints()
	_lantern_tick(delta)
	var frame_now_usec := Time.get_ticks_usec()
	if _prev_tick_usec > 0 and _measure_frames_left > 0 and _measure_target_key != "":
		var frame_ms := float(frame_now_usec - _prev_tick_usec) / 1000.0
		if _measure_frames_left < 15:
			perf_metrics[_measure_target_key] = maxf(float(perf_metrics.get(_measure_target_key, 0.0)), frame_ms)
		_measure_frames_left -= 1
	_prev_tick_usec = frame_now_usec
	_step_texture_warmup()

	if world != null and not chapter.is_empty():
		var is_p2 := (battle != null and battle.visible and String(chapter.get("mode", "")) == "festival" and bool(battle.get("_phase2_triggered")))
		world.set_phase2_arena(is_p2)

	if world.defne == null or world.defne.paused:
		return
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	# Brief blink after a hit shows the safe (invulnerable) window.
	world.defne.modulate.a = (0.45 + 0.55 * float(int(hit_cooldown * 12.0) % 2)) if hit_cooldown > 0.3 else 1.0
	end_warn_cd = maxf(0.0, end_warn_cd - delta)
	pet_cooldown = maxf(0.0, pet_cooldown - delta)
	whistle_cooldown = maxf(0.0, whistle_cooldown - delta)
	brace_timer = maxf(0.0, brace_timer - delta)
	_gate_warn_cd = maxf(0.0, _gate_warn_cd - delta)
	_whistle_cd_toast_cd = maxf(0.0, _whistle_cd_toast_cd - delta)
	if absf(world.defne.velocity.x) < 15.0:
		idle_time += delta
	else:
		idle_time = 0.0

	if Input.is_action_just_pressed("jump"):
		_onboard_jumped = true
		_check_onboarding_done()

	if Input.is_action_just_pressed("interact"):
		_on_interact()

	if Input.is_action_just_pressed("whistle"):
		_trigger_whistle()

	if not _is_respawning and not chapter_ended and (battle == null or not battle.visible) and warmth <= 0.0:
		_trigger_knockout_respawn()
		return

	# Gentle warmth recovery ONLY in Story mode (R1.1)
	if GameState.is_story_mode() and warmth < 100.0:
		warmth = minf(100.0, warmth + delta * 1.4)

	var progress_x := world.defne.get_progress_x()
	var mode := String(chapter["mode"])
	var ch_id := String(chapter["id"])

	# R1.2 Checkpoints
	for cp in chapter.get("checkpoints", []):
		var cp_id := String(cp.get("id", ""))
		var cp_x := float(cp.get("x", 0.0))
		if cp_id != "" and not lit_checkpoints.has(cp_id) and absf(progress_x - cp_x) <= 3.5:
			lit_checkpoints.append(cp_id)
			active_checkpoint_id = cp_id
			active_checkpoint_x = cp_x
			world.mark_checkpoint_lit(cp_id)
			Audio.play_chime()
			var trail_key := "card.trail_%s.title" % cp_id
			if shown_story_cards.has("trail_" + cp_id) or I18n.tr_text(trail_key) == trail_key:
				hud.show_toast(I18n.tr_text("checkpoint.lit"))
			else:
				_maybe_show_story_card("trail_" + cp_id, "res://assets/ui/icons/icon_scroll.svg")

	# R2 Chapter mechanics
	var lodos_state: Dictionary = {}
	if mode == "walk" or mode == "festival":
		world.update_patrols(delta)
	if mode == "walk":
		if world.is_gate_blocking(progress_x) and _gate_warn_cd <= 0.0:
			_gate_warn_cd = 3.2
			hud.show_toast(I18n.tr_text("toast.gate_locked"))
			hud.show_caption(I18n.tr_text("hint.ch1_puzzle"))
	_update_chase(delta, progress_x)
	if mode == "boat":
		world.defne.external_push_x = world.get_current_push_at(progress_x)
		if not _tide_hint_shown and world.has_method("is_tide_calm_at") and world.external_tide_here(progress_x):
			_tide_hint_shown = true
			hud.show_caption(I18n.tr_text("hint.tide"))
	elif mode == "lighthouse":
		var defne_h := maxf(0.0, (ChaptersData.ground_pixel_y(ch_id, progress_x) - world.defne.position.y) / ChaptersData.WORLD_SCALE)
		world.update_dynamic_hazards(delta, progress_x, defne_h, brace_timer > 0.0)
		lodos_state = world.get_lodos_state()
		if bool(lodos_state.get("active", false)) and not bool(lodos_state.get("sheltered", false)) and brace_timer <= 0.0:
			var push_scale := 125.0 if GameState.is_story_mode() else 195.0
			world.defne.external_push_x = float(lodos_state.get("push_dir", -1.0)) * push_scale
		else:
			world.defne.external_push_x = 0.0
	else:
		world.defne.external_push_x = 0.0

	if mode == "balloon":
		world.defne.external_lift = world.get_thermal_lift_at(progress_x)
	else:
		world.defne.external_lift = 0.0

	if mode == "train":
		world.set_tunnel_warmth(warmth, progress_x)

	var gaps_arr: Array = chapter.get("gaps", [])
	if not gaps_arr.is_empty():
		var fell_gap := false
		var safe_wx := active_checkpoint_x
		if world.defne.position.y > ChaptersData.GROUND_BASE_Y + 115.0:
			fell_gap = true
		else:
			for g in gaps_arr:
				var xs := float(g.get("x_start", 0.0))
				var xe := float(g.get("x_end", 0.0))
				if progress_x >= xs - 0.5 and progress_x <= xe + 0.5:
					var rim_y := minf(ChaptersData.ground_pixel_y(ch_id, xs), ChaptersData.ground_pixel_y(ch_id, xe))
					if world.defne.position.y > rim_y + 145.0:
						fell_gap = true
						safe_wx = maxf(1.0, xs - 1.5)
						break
		if fell_gap:
			if safe_wx == active_checkpoint_x:
				for g in gaps_arr:
					var xs := float(g.get("x_start", 0.0))
					var xe := float(g.get("x_end", 0.0))
					if progress_x >= xs - 1.5 and progress_x <= xe + 1.5:
						safe_wx = maxf(1.0, xs - 1.5)
						break
			ember_streak = 0
			var story := GameState.is_story_mode()
			var gap_dmg := 10.8 if story else 18.0
			warmth = maxf(18.0, warmth - gap_dmg) if story else maxf(0.0, warmth - gap_dmg)
			Audio.play_bump()
			world.trigger_shake(0.35)
			GameState.haptic(55)
			if warmth <= 0.0:
				_trigger_knockout_respawn()
				return
			var safe_px := safe_wx * ChaptersData.WORLD_SCALE
			var safe_py := ChaptersData.ground_pixel_y(ch_id, safe_wx) - 4.0
			world.defne.position = Vector2(safe_px, safe_py)
			world.defne.velocity = Vector2.ZERO
			world.defne.external_push_x = 0.0
			hit_cooldown = 1.4
			if world.poyraz != null and is_instance_valid(world.poyraz) and world.poyraz.visible:
				world.poyraz.position = world.defne.position + Vector2(-82.0, 0.0)
			_hazard_toast()
			progress_x = world.defne.get_progress_x()

	if mode == "festival":
		world.set_creeping_shadow(clampf(progress_x / (float(chapter["length"]) * 0.85), 0.0, 1.0))
	elif world.has_method("set_palette_warmth"):
		world.set_palette_warmth(clampf(float(mission_done) / float(maxi(1, mission_total)), 0.0, 1.0))

	_sync_bond_aura(true)

	var m := _nearest_moment()
	var prompt := String(m["label_key"]) if not m.is_empty() else ""
	if prompt == "" and not _nearest_house().is_empty():
		prompt = "prompt.house"
	if prompt == "" and not _nearest_choice().is_empty():
		prompt = String(_nearest_choice().get("label_key", "prompt.choice"))
	if prompt == "" and not _nearest_switch().is_empty():
		prompt = "prompt.poyraz_task" if String(_nearest_switch().get("by", "")) == "poyraz" else "prompt.switch"
	if prompt == "" and not _nearest_dig_spot().is_empty():
		prompt = "prompt.dig"
	if prompt == "" and not _nearest_scent_clue().is_empty():
		prompt = "prompt.scent"
	if prompt == "" and _nearest_lit_checkpoint() != "":
		prompt = "prompt.camp_upgrade"
	if prompt == "" and mode == "lighthouse" and (bool(lodos_state.get("warning", false)) or bool(lodos_state.get("active", false))) and not bool(lodos_state.get("sheltered", false)) and brace_timer <= 0.0:
		prompt = "prompt.brace"
	if prompt == "" and world.poyraz.visible and idle_time > 2.5 and pet_cooldown <= 0.0 and bond < 70.0 and absf(world.defne.position.x - world.poyraz.position.x) < 130.0:
		prompt = "prompt.pet"

	hud.update_hud(
		progress_x,
		float(chapter["length"]),
		warmth,
		bond,
		I18n.tr_text(String(chapter["mission_key"])),
		mission_done,
		mission_total,
		prompt,
		clampf(whistle_cooldown / WHISTLE_COOLDOWN, 0.0, 1.0),
		knockout_count,
		ember_streak
	)
	if mode == "balloon":
		hud.update_wind_gauge(world.defne.altitude, "balloon")

	for cap in chapter.get("captions", []):
		var tk := String(cap.get("text_key", ""))
		if tk != "" and not triggered_captions.has(tk) and progress_x >= float(cap.get("at", 0.0)):
			triggered_captions.append(tk)
			hud.show_caption(I18n.tr_text(tk))
			break

	if not chapter_ended and progress_x >= float(chapter["length"]) - 1.5:
		var enc_arr: Array = chapter["encounters"]
		var enc_ok: bool = defeated_encounters.size() >= enc_arr.size()
		var req_moments: Array = chapter.get("required_moments", [])
		var moments_ok := true
		for mid in req_moments:
			if not lit_moments.has(String(mid)):
				moments_ok = false
				break
		if enc_ok and moments_ok:
			chapter_ended = true
			hud.release_all_inputs()
			world.defne.paused = true
			var collectibles_arr: Array = chapter.get("collectibles", [])
			var l_tot := collectibles_arr.size()
			var l_got := 0
			for col in collectibles_arr:
				if GameState.has_light(ch_id, String(col.get("id", ""))):
					l_got += 1
			var moments_arr: Array = chapter.get("moments", [])
			var m_tot := moments_arr.size()
			var m_got := 0
			for mom in moments_arr:
				var mom_id := String(mom.get("id", ""))
				if lit_moments.has(mom_id) or GameState.has_moment(ch_id, mom_id):
					m_got += 1
			var stars := 1
			if m_got >= m_tot and (l_tot == 0 or l_got * 4 >= l_tot * 3):
				stars += 1
			if knockout_count == 0:
				stars += 1
			var end_stats := {
				"lights": l_got,
				"total_lights": l_tot,
				"moments": m_got,
				"total_moments": m_tot,
				"knockouts": knockout_count,
			}
			var st_cnt := GameState.stage_count_for(int(chapter["index"]))
			GameState.mark_stage_completed(int(chapter["index"]), current_stage)
			if current_stage >= st_cnt:
				GameState.mark_chapter_completed(int(chapter["index"]))
			GameState.record_chapter_stars(ch_id if current_stage <= 1 else "%s_%d" % [ch_id, current_stage], stars)
			Audio.play_victory()
			hud.show_end_banner(chapter, stars, end_stats)
		elif end_warn_cd <= 0.0:
			end_warn_cd = 4.0
			hud.show_toast(I18n.tr_text("toast.encounterRequired" if not enc_ok else "toast.lanternRequired"))

# ---------------------------------------------------------------------------
# Grandpa's belongings (relics) and enterable houses
# ---------------------------------------------------------------------------
func _stage_key() -> String:
	return RelicsData.stage_key(chapter)

func relic_total() -> int:
	return (chapter.get("relics", []) as Array).size()

func relic_found_count() -> int:
	var n := 0
	for r in chapter.get("relics", []):
		if GameState.has_relic(_stage_key(), String(r["id"])):
			n += 1
	return n

func _relic_by_id(rid: String) -> Dictionary:
	for r in chapter.get("relics", []):
		if String(r["id"]) == rid:
			return r
	return {}

func _on_relic_picked(rid: String) -> void:
	var r := _relic_by_id(rid)
	if r.is_empty() or not GameState.mark_relic(_stage_key(), rid):
		return
	Audio.play_chime()
	GameState.haptic(40)
	bond = minf(100.0, bond + 8.0)
	warmth = minf(100.0, warmth + 10.0)
	_sync_bond_aura(true)
	if world != null and String(r.get("house", "")) != "":
		world.set_house_searched(String(r["house"]))
	hud.set_relic_status(relic_found_count(), relic_total())
	hud.show_toast(I18n.tr_text("relic.found") % [I18n.tr_text(String(r["name_key"])), relic_found_count(), relic_total()])

# Poyraz picks up a scent near an unfound belonging and tells the player where to look.
func _relic_hints() -> void:
	if world == null or world.defne == null or world.defne.paused or chapter_ended or chapter.is_empty():
		return
	var relics: Array = chapter.get("relics", [])
	if relics.is_empty():
		return
	var px := world.defne.get_progress_x()
	if not _relic_intro_shown and px > 3.0:
		_relic_intro_shown = true
		var left := relic_total() - relic_found_count()
		if left > 0 and px < 20.0:
			hud.show_toast(I18n.tr_text("relic.intro") % left)
		return
	for r in relics:
		var rid := String(r["id"])
		if _relic_hinted.has(rid) or GameState.has_relic(_stage_key(), rid) or String(r.get("house", "")) != "":
			continue
		if float(r["x"]) - px <= 10.0 and float(r["x"]) - px > -3.0:
			_relic_hinted[rid] = true
			hud.show_toast(I18n.tr_text(String(r["clue_key"])))
			return

func _nearest_house() -> Dictionary:
	if world == null or world.defne == null:
		return {}
	var px := world.defne.get_progress_x()
	for h in chapter.get("houses", []):
		if absf(px - float(h["x"])) <= 1.4:
			return h
	return {}

func _enter_house(h: Dictionary) -> void:
	var relic: Dictionary = {}
	for r in chapter.get("relics", []):
		if String(r.get("house", "")) == String(h["id"]):
			relic = r
	var found := relic.is_empty() or GameState.has_relic(_stage_key(), String(relic.get("id", "")))
	hud.release_all_inputs()
	world.defne.paused = true
	world.defne.velocity = Vector2.ZERO
	Audio.play_page_turn()
	interior.open(String(h.get("room", h["id"])), relic, found)

# ---------------------------------------------------------------------------
# Lantern: lowered by default on foot; raising it reveals hidden planks and relics,
# makes light-shy thorns shrink back, but slowly burns warmth. Lowered, warmth recovers a little.
# ---------------------------------------------------------------------------
func lantern_toggle_allowed() -> bool:
	return String(chapter.get("mode", "")) == "walk"

func set_lantern(v: bool, feedback: bool = true) -> void:
	lantern_raised = v
	if world != null:
		world.set_lantern_raised(v)
	if hud != null and hud.has_method("set_lantern_state"):
		hud.set_lantern_state(v, lantern_toggle_allowed())
	if feedback:
		if v:
			Audio.play_chime()
		else:
			Audio.play_page_turn()
		GameState.haptic(18)

func _lantern_tick(delta: float) -> void:
	if world == null or world.defne == null or chapter.is_empty():
		return
	if Input.is_action_just_pressed("lantern") and lantern_toggle_allowed() and not world.defne.paused and not chapter_ended:
		set_lantern(not lantern_raised)
	if world.defne.paused or chapter_ended or not lantern_toggle_allowed():
		return
	if lantern_raised:
		var floor_w := 20.0 if GameState.is_story_mode() else 8.0
		warmth = maxf(floor_w, warmth - 0.9 * delta) if warmth > floor_w else warmth
	elif warmth < 70.0 and GameState.is_story_mode():
		warmth = minf(70.0, warmth + 1.2 * delta)
	if not _lantern_hint_shown and not lantern_raised and chapter.has("lantern_hint_x") and world.defne.get_progress_x() >= float(chapter["lantern_hint_x"]):
		_lantern_hint_shown = true
		hud.show_caption(I18n.tr_text("hint.lantern"))

var _poyraz_task_busy := false

# Poyraz squeezes where Eylül cannot (under a gate, through a crack) and pulls the lever.
func _send_poyraz_to_switch(sw: Dictionary) -> void:
	if _poyraz_task_busy or world == null or world.poyraz == null:
		return
	if bool(sw.get("needs_lantern", false)) and not lantern_raised:
		hud.show_toast(I18n.tr_text("toast.poyraz_dark"))
		world.poyraz.bark()
		return
	_poyraz_task_busy = true
	var sw_id := String(sw["id"])
	var ch_id := String(chapter["id"])
	world.poyraz.dig_at(float(sw["x"]) * ChaptersData.WORLD_SCALE)
	world.poyraz.bark()
	Audio.play_bark()
	GameState.haptic(24)
	hud.show_toast(I18n.tr_text("toast.poyraz_task"))
	await get_tree().create_timer(1.6).timeout
	_poyraz_task_busy = false
	if world == null or chapter.is_empty() or String(chapter["id"]) != ch_id:
		return
	world.activate_switch(sw_id)
	Audio.play_chime()
	bond = minf(100.0, bond + 6.0)
	var msg_key := String(sw.get("done_key", "toast.gate_opened"))
	hud.show_toast(I18n.tr_text(msg_key))
	# Poyraz brings back something he found.
	for r in chapter.get("relics", []):
		if String(r.get("switch", "")) == sw_id:
			_on_relic_picked(String(r["id"]))
	# Held switches: Poyraz lets go after a while.
	var hold := float(sw.get("hold", 0.0))
	if hold > 0.0:
		_hold_switch(sw_id, hold, ch_id)
	if sw_id == "sw_ch1_1":
		_maybe_show_story_card("sw_ch1_1", "res://assets/ch1/ancient_switch.png")

var _note_step := 0
var _note_last_ms := -10000
func _on_trail_spark(done: bool) -> void:
	var now := Time.get_ticks_msec()
	_note_step = _note_step + 1 if now - _note_last_ms < 1400 else 0
	_note_last_ms = now
	Audio.play_note(_note_step)
	warmth = minf(100.0, warmth + 1.0)
	if done:
		bond = minf(100.0, bond + 5.0)
		_sync_bond_aura(true)
		hud.show_toast(I18n.tr_text("toast.trail_done"))

func _hold_switch(sw_id: String, hold: float, ch_id: String) -> void:
	await get_tree().create_timer(hold).timeout
	if world == null or chapter.is_empty() or String(chapter["id"]) != ch_id:
		return
	# Never shut a gate on top of Eylül: wait until she is clear of it.
	var gx := -1.0
	for sw in chapter.get("switches", []):
		if String(sw.get("id", "")) == sw_id:
			gx = float(sw.get("gate_x", -1.0))
	var guard := 0
	while gx >= 0.0 and absf(world.defne.position.x / ChaptersData.WORLD_SCALE - gx) < 1.6 and guard < 40:
		await get_tree().create_timer(0.25).timeout
		guard += 1
		if world == null or chapter.is_empty() or String(chapter["id"]) != ch_id:
			return
	world.deactivate_switch(sw_id)
	hud.show_toast(I18n.tr_text("toast.poyraz_let_go"))
