extends Node

var failures: int = 0
var checks: int = 0
var _had_save: bool = false
var _saved_bytes: PackedByteArray = PackedByteArray()

class MockGPBilling extends RefCounted:
	var acknowledged_tokens: Array[String] = []
	var queried_kinds: Array[String] = []
	func acknowledgePurchase(token: String) -> void:
		acknowledged_tokens.append(token)
	func queryPurchases(kind: String) -> void:
		queried_kinds.append(kind)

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

func _reset_clean() -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)
	GameState.current_chapter = 0
	GameState.completed_chapters.clear()
	GameState.discovered_moments = {}
	GameState.collected_lights = {}
	GameState.full_unlocked = false
	GameState.muted = true
	GameState.lang = "tr"
	GameState.prologue_seen = true
	GameState.tutorial_seen = true
	GameState.difficulty = "challenge"
	GameState.chapter_stars = {}
	GameState.amber_sparks = 0
	GameState.upgrades = {"flame": 0, "poyraz": 0, "shield": 0}
	GameState.unlocked_seals.assign(["sharp_dawn", "poyraz_guard"])
	GameState.equipped_seals.clear()
	GameState.storm_mode = false
	Audio.set_muted(true)
	Audio.set_paused(false)
	StoreService.reset_for_test()

func _send_touch(index: int, pressed: bool, pos: Vector2) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.pressed = pressed
	ev.position = get_tree().root.get_final_transform() * pos
	Input.parse_input_event(ev)

func _touch_center(tsb: TouchScreenButton) -> Vector2:
	if tsb.texture_normal != null and tsb.shape_centered:
		return tsb.global_position + tsb.texture_normal.get_size() * tsb.global_scale * 0.5
	return tsb.global_position

func _tap_action(action_name: String, frames: int = 2) -> void:
	Input.action_press(action_name)
	for _i in range(frames):
		await get_tree().process_frame
	Input.action_release(action_name)
	await get_tree().process_frame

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

func _wait_battle_choose_or_end(battle: BattleOverlay, timeout_sec: float = 5.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_sec * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if not battle.visible:
			return true
		if battle.state == BattleOverlay.BattleState.CHOOSE or battle.state == BattleOverlay.BattleState.ENDED:
			return true
		await get_tree().process_frame
	return battle.state == BattleOverlay.BattleState.CHOOSE or battle.state == BattleOverlay.BattleState.ENDED

func _get_boss_encounter(ch: Dictionary) -> Dictionary:
	for enc in ch.get("encounters", []):
		if bool(enc.get("is_boss", false)):
			return enc
	var encs: Array = ch.get("encounters", [])
	return encs.back() if not encs.is_empty() else {}

func _get_skirmish_encounter(ch: Dictionary) -> Dictionary:
	for enc in ch.get("encounters", []):
		if not bool(enc.get("is_boss", true)):
			return enc
	return {}

func _ready() -> void:
	_snapshot_save()
	_reset_clean()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	await _t5_adv_01_touch_bleed_through(main)
	await _t5_adv_02_gamestate_inner_type_corruption(main)
	await _t5_adv_03_battle_music_ambient(main)
	await _t5_adv_04_store_pending_and_price_ui(main)
	await _t5_adv_05_modal_same_frame_children(main)
	await _t5_adv_06_boss_diversity_and_ai_curves(main)
	await _t5_adv_07_multi_retry_and_shelter_stall(main)
	await _t5_adv_08_battle_coroutine_cancellation(main)
	await _t5_adv_09_coyote_buffer_and_all_ledges(main)
	await _t5_adv_10_balloon_simultaneous_inputs_and_clamps(main)
	await _t5_adv_11_exhaustive_data_i18n_slides(main)
	await _t5_adv_12_pet_prompt_whistle_priority_and_warn_throttle(main)
	await _t5_adv_13_lights_budget_and_train_sea_wrap(main)
	await _t5_adv_14_multi_viewport_hud_stress(main)
	await _t5_adv_15_poyraz_preservation_and_imports(main)
	await _t5_adv_16_back_stack_and_lifecycle(main)
	await _t5_adv_17_ch1_runtime_puzzle_and_patrols(main)
	await _t5_adv_18_ch2_whirlpools_and_waves(main)
	await _t5_adv_19_ch4_debris_and_brace(main)
	await _t5_adv_20_ch3_ch5_ch6_edge_transitions(main)
	await _t5_adv_21_combat_parry_echo_and_races(main)
	await _t5_adv_22_stars_boundary_hud_5vp_and_ui_edges(main)
	await _t5_adv_23_ch1_overhaul_depth(main)
	await _t5_adv_24_ch1_sprint2_polish(main)
	await _t5_adv_25_seals_storm_locks_phase3(main)
	await _t5_adv_26_ch2_to_ch6_expansion(main)

	if is_instance_valid(main):
		if main.get_parent():
			main.get_parent().remove_child(main)
		main.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_assert(orphans == 0, "Tier 5 teardown leaves 0 orphan nodes (actual=%d)" % orphans)
	_restore_save()
	print("TIER 5 ADVERSARIAL SUMMARY: %d checks, %d failures" % [checks, failures])
	get_tree().call_deferred("quit", 0 if failures == 0 and orphans == 0 else 1)

# ---------------------------------------------------------------------------
# T5_ADV_01: TouchScreenButton bleed-through behind ALL blocking overlays
# ---------------------------------------------------------------------------
func _t5_adv_01_touch_bleed_through(main: Node) -> void:
	print("--- T5_ADV_01: TouchScreenButton Bleed-Through & Overlay Lifecycle ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var hud: HudOverlay = main.hud
	var pr := _touch_center(hud.btn_right)
	var pj := _touch_center(hud.btn_jump)
	_assert(hud.mobile_pad.visible, "T5_ADV_01.0 mobile_pad visible during active gameplay")

	# TitlePanel
	hud.set_title_visible(true)
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01a Title hides mobile_pad")
	_send_touch(0, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01b Title blocks TouchScreenButton move_right")
	_send_touch(0, false, pr)
	main._setup_chapter(0, false)
	await get_tree().process_frame
	_assert(hud.mobile_pad.visible, "T5_ADV_01c Gameplay restores mobile_pad")

	# PausePanel + hold touch across close_pause
	main.hud.update_hud(5.0, float(main.chapter["length"]), 100.0, 35.0, "mission", 0, 1, "prompt.embers")
	hud.open_pause()
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible and not hud.interact_btn.visible, "T5_ADV_01d Pause hides mobile_pad & interact_btn")
	_send_touch(0, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01e Pause blocks TouchScreenButton move_right")
	var x_pre_pause: float = main.world.defne.position.x
	hud.close_pause()
	for _i in range(3):
		await get_tree().physics_frame
	_assert(not Input.is_action_pressed("move_right") and absf(main.world.defne.position.x - x_pre_pause) < 0.5, "T5_ADV_01f Held touch across close_pause does not move Defne")
	_send_touch(0, false, pr)
	_assert(hud.mobile_pad.visible, "T5_ADV_01g mobile_pad restored after close_pause")

	# StorybookOverlay + hold touch across _close()
	main.world.defne.paused = true
	var sb_slides: Array[Dictionary] = [{"id": "story_ch1_mist", "title_key": "story.ch1.mist.title", "text_key": "story.ch1.mist.text"}]
	main.storybook.show_slides(sb_slides)
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01h Storybook hides mobile_pad")
	_send_touch(1, true, pr)
	_send_touch(2, true, pj)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "T5_ADV_01i Storybook blocks move_right & jump TouchScreenButtons")
	var x_pre_sb: float = main.world.defne.position.x
	main.storybook._close()
	main.world.defne.paused = false
	for _i in range(3):
		await get_tree().physics_frame
	_assert(not Input.is_action_pressed("move_right") and absf(main.world.defne.position.x - x_pre_sb) < 0.5, "T5_ADV_01j Storybook blocks TouchScreenButton bleed across _close()")
	_send_touch(1, false, pr)
	_send_touch(2, false, pj)

	# ModalBackdrop (Atlas & Journal)
	hud._open_atlas()
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01k Atlas hides mobile_pad")
	_send_touch(0, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01l Atlas blocks TouchScreenButton")
	_send_touch(0, false, pr)
	hud._close_modal()
	await get_tree().process_frame
	_assert(hud.mobile_pad.visible, "T5_ADV_01m Closing Atlas restores mobile_pad")

	# IapPanel
	hud.open_iap()
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01n IAP hides mobile_pad")
	_send_touch(0, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01o IAP blocks TouchScreenButton")
	_send_touch(0, false, pr)
	hud.close_iap()
	await get_tree().process_frame
	_assert(hud.mobile_pad.visible, "T5_ADV_01p Closing IAP restores mobile_pad")

	# EndPanel
	hud.show_end_banner(main.chapter)
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01q EndPanel hides mobile_pad")
	_send_touch(0, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01r EndPanel blocks TouchScreenButton")
	_send_touch(0, false, pr)
	hud.hide_end_banner()
	await get_tree().process_frame
	_assert(hud.mobile_pad.visible, "T5_ADV_01s Hiding EndPanel restores mobile_pad")

	# BattleOverlay
	main._on_encounter_triggered(main.chapter["encounters"][0])
	await get_tree().process_frame
	_assert(not hud.mobile_pad.visible, "T5_ADV_01t BattleOverlay hides mobile_pad")
	_send_touch(2, true, pr)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("move_right"), "T5_ADV_01u BattleOverlay blocks TouchScreenButton move_right")
	_send_touch(2, false, pr)
	main.battle.visible = false
	main.world.defne.paused = false
	await get_tree().process_frame
	_assert(hud.mobile_pad.visible, "T5_ADV_01v Closing Battle restores mobile_pad")

# ---------------------------------------------------------------------------
# T5_ADV_02: GameState.load_data() inner save type sanitization + Journal guard
# ---------------------------------------------------------------------------
func _t5_adv_02_gamestate_inner_type_corruption(main: Node) -> void:
	print("--- T5_ADV_02: GameState Inner Save Type Sanitization ---")
	var f := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"current_chapter": 1,
		"completed_chapters": [0, 0, -1, 6, "bad", 1],
		"discovered_moments": {"zeytinlik": "bad_string", "turkuaz": 42, "perivadisi": ["ch3_tea", 123, "ch3_tea"]},
		"collected_lights": {"zeytinlik": 999},
	}))
	f.close()
	GameState.load_data()
	_assert(GameState.completed_chapters == [0, 1], "T5_ADV_02a completed_chapters sanitized & deduplicated")
	_assert(GameState.discovered_moments.get("zeytinlik", null) is Array and (GameState.discovered_moments["zeytinlik"] as Array).is_empty(), "T5_ADV_02b discovered_moments['zeytinlik'] sanitized to []")
	_assert(GameState.discovered_moments.get("turkuaz", null) is Array and (GameState.discovered_moments["turkuaz"] as Array).is_empty(), "T5_ADV_02c discovered_moments['turkuaz'] sanitized to []")
	_assert(GameState.discovered_moments.get("perivadisi", []) == ["ch3_tea"], "T5_ADV_02d discovered_moments['perivadisi'] keeps valid unique Strings only")
	_assert(GameState.collected_lights.get("zeytinlik", null) is Array and (GameState.collected_lights["zeytinlik"] as Array).is_empty(), "T5_ADV_02e collected_lights['zeytinlik'] sanitized to []")
	_assert(not GameState.has_moment("zeytinlik", "ch1_embers"), "T5_ADV_02f has_moment safe after malformed inner value")
	_assert(not GameState.has_light("zeytinlik", "c1_f1"), "T5_ADV_02g has_light safe after malformed inner value")

	# Also test runtime corruption resilience in has_moment/mark_moment/has_light/mark_light/_render_journal
	GameState.discovered_moments["zeytinlik"] = "runtime_corrupt"
	GameState.collected_lights["zeytinlik"] = 777
	_assert(not GameState.has_moment("zeytinlik", "ch1_embers"), "T5_ADV_02h has_moment safe on runtime corrupt value")
	_assert(not GameState.has_light("zeytinlik", "c1_f1"), "T5_ADV_02i has_light safe on runtime corrupt value")
	main.hud._open_journal()
	await get_tree().process_frame
	_assert(main.hud.modal_backdrop.visible, "T5_ADV_02j Journal opens cleanly with 0 SCRIPT ERRORs")
	var jtxt := ""
	for c in main.hud.modal_list.get_children():
		if c is Label:
			jtxt += (c as Label).text + "\n"
	var exp_zero_str := "0/%d" % (ChaptersData.get_all()[0]["collectibles"] as Array).size()
	_assert(jtxt.contains(exp_zero_str), "T5_ADV_02k Journal renders %s for corrupted Ch I lights" % exp_zero_str)
	main.hud._close_modal()
	_assert(GameState.mark_moment("zeytinlik", "ch1_embers") and GameState.has_moment("zeytinlik", "ch1_embers"), "T5_ADV_02l mark_moment recovers cleanly")
	_assert(GameState.mark_light("zeytinlik", "c1_f1") and GameState.has_light("zeytinlik", "c1_f1"), "T5_ADV_02m mark_light recovers cleanly")

# ---------------------------------------------------------------------------
# T5_ADV_03: Battle music ambient ("battle") trigger & restore
# ---------------------------------------------------------------------------
func _t5_adv_03_battle_music_ambient(main: Node) -> void:
	print("--- T5_ADV_03: Battle Music Ambient Switching ---")
	_reset_clean()
	var deadline := Time.get_ticks_msec() + 1500
	while not Audio._tree_ticked and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	GameState.muted = false
	Audio.set_muted(false)
	main._setup_chapter(0, false)
	await get_tree().process_frame
	_assert(Audio._current_ambient_id == "zeytinlik", "T5_ADV_03a Ch I ambient active pre-battle")
	var boss_enc: Dictionary = _get_boss_encounter(main.chapter)
	main._on_encounter_triggered(boss_enc)
	await get_tree().process_frame
	_assert(Audio._current_ambient_id == "battle", "T5_ADV_03b Battle music ambient active during encounter")
	_assert(Audio._music_player.stream == Audio._ambient_bank.get("battle", null), "T5_ADV_03c _music_player.stream switched to music_battle.wav")
	_assert(not Audio._ambient_player.playing, "T5_ADV_03d Chapter ambient paused/stopped during battle")
	main._on_battle_won(boss_enc, 90)
	await get_tree().process_frame
	if main.storybook.visible:
		main.storybook._close()
	await get_tree().process_frame
	_assert(Audio._current_ambient_id == "zeytinlik", "T5_ADV_03e Chapter ambient restored after battle")
	_assert(Audio._ambient_player.stream == Audio._ambient_bank.get("zeytinlik", null), "T5_ADV_03f _ambient_player.stream restored to ambient_zeytinlik.wav")
	GameState.muted = true
	Audio.set_muted(true)

# ---------------------------------------------------------------------------
# T5_ADV_04: StoreService PENDING purchase, restore ack, startup silence & price UI
# ---------------------------------------------------------------------------
func _t5_adv_04_store_pending_and_price_ui(main: Node) -> void:
	print("--- T5_ADV_04: StoreService PENDING, Restore Ack & Price UI ---")
	_reset_clean()
	var mock_gp := MockGPBilling.new()
	StoreService._billing_plugin = mock_gp
	StoreService._billing_kind = "google_play"

	# 1. Google Play PENDING purchase (state == 2) must NOT unlock or acknowledge
	StoreService._pending_purchase = true
	StoreService._on_gp_purchases_updated([{"sku": StoreService.PRODUCT_ID, "purchase_state": 2, "is_acknowledged": false, "purchase_token": "tok_pending"}])
	_assert(not GameState.full_unlocked, "T5_ADV_04a Google Play PENDING purchase (state=2) does NOT unlock")
	_assert(mock_gp.acknowledged_tokens.is_empty(), "T5_ADV_04b PENDING purchase (state=2) is NOT acknowledged")
	_assert(StoreService._pending_purchase, "T5_ADV_04c _pending_purchase remains true while PENDING")

	# 2. Startup _on_gp_connected query with empty purchases must NOT emit restore_completed(false)
	var unprompted_restore := [false]
	var conn_cb := func(_ok, _k): unprompted_restore[0] = true
	StoreService.restore_completed.connect(conn_cb)
	StoreService._restore_requested = false
	StoreService._on_gp_connected()
	StoreService._on_gp_query_purchases({"status": 0, "purchases": []})
	_assert(mock_gp.queried_kinds == ["inapp"], "T5_ADV_04d _on_gp_connected queries inapp purchases")
	_assert(not unprompted_restore[0], "T5_ADV_04e Startup query with empty purchases does NOT emit unprompted restore_completed(false)")

	# 3. Query with PENDING (state=2) must NOT unlock or ack
	StoreService._on_gp_query_purchases({"status": 0, "purchases": [{"sku": StoreService.PRODUCT_ID, "purchase_state": 2, "is_acknowledged": false, "purchase_token": "tok_q_pending"}]})
	_assert(not GameState.full_unlocked and mock_gp.acknowledged_tokens.is_empty(), "T5_ADV_04f Query with PENDING (state=2) does NOT unlock or ack")

	# 4. User-requested restore with empty purchases DOES emit restore_completed(false, iap.restoreEmpty)
	var req_restore := [false, true, ""]
	var req_cb := func(ok, k): req_restore[0] = true; req_restore[1] = ok; req_restore[2] = k
	StoreService.restore_completed.disconnect(conn_cb)
	StoreService.restore_completed.connect(req_cb, CONNECT_ONE_SHOT)
	StoreService.restore_purchases()
	StoreService._on_gp_query_purchases({"status": 0, "purchases": []})
	_assert(req_restore[0] and not req_restore[1] and req_restore[2] == "iap.restoreEmpty", "T5_ADV_04g Explicit restore_purchases emits iap.restoreEmpty when empty")

	# 5. Restoring unacknowledged PURCHASED (state=1) unlocks AND acknowledges
	StoreService._on_gp_query_purchases({"status": 0, "purchases": [{"sku": StoreService.PRODUCT_ID, "purchase_state": 1, "is_acknowledged": false, "purchase_token": "tok_restored"}]})
	_assert(GameState.full_unlocked and mock_gp.acknowledged_tokens == ["tok_restored"], "T5_ADV_04h Restored PURCHASED (state=1) unlocks and acknowledges")

	StoreService._billing_plugin = null
	StoreService._billing_kind = ""
	StoreService.reset_for_test()
	GameState.full_unlocked = false

	# 6. Native price display in HudOverlay
	StoreService._native_price = "$9.99"
	main.hud.open_iap()
	await get_tree().process_frame
	_assert(main.hud.btn_iap_buy.text.contains("$9.99"), "T5_ADV_04i IAP buy button displays native StoreService price")
	I18n.set_language("en")
	await get_tree().process_frame
	_assert(main.hud.btn_iap_buy.text.contains("$9.99"), "T5_ADV_04j IAP buy button keeps native price across live EN refresh")
	StoreService.reset_for_test()
	main.hud._refresh_iap_strings()
	_assert(main.hud.btn_iap_buy.text == I18n.tr_text("iap.buy"), "T5_ADV_04k IAP buy button reverts to default localized text when _native_price == ''")
	main.hud.close_iap()

# ---------------------------------------------------------------------------
# T5_ADV_05: Same-frame stale children in Journal, Atlas & Battle vfx_layer
# ---------------------------------------------------------------------------
func _t5_adv_05_modal_same_frame_children(main: Node) -> void:
	print("--- T5_ADV_05: Same-Frame Re-Render Stale Children ---")
	_reset_clean()
	main.hud._open_journal()
	var c0: int = main.hud.modal_list.get_child_count()
	main.hud._render_journal()
	var c1: int = main.hud.modal_list.get_child_count()
	_assert(c1 == c0 and c0 > 0, "T5_ADV_05a Journal same-frame re-render does not duplicate children (%d vs %d)" % [c1, c0])
	I18n.toggle_language()
	var c2: int = main.hud.modal_list.get_child_count()
	_assert(c2 == c0, "T5_ADV_05b Journal live language toggle in same frame does not duplicate children (%d vs %d)" % [c2, c0])
	main.hud._close_modal()

	main.hud._open_atlas()
	var a0: int = main.hud.modal_list.get_child_count()
	main.hud._render_atlas()
	var a1: int = main.hud.modal_list.get_child_count()
	_assert(a1 == a0 and a0 >= 6, "T5_ADV_05c Atlas same-frame re-render stays exact (%d vs %d)" % [a1, a0])
	main.hud._close_modal()

	var ch0: Dictionary = ChaptersData.get_all()[0]
	main.battle.start_encounter(ch0["encounters"][0], 100.0, 35.0, String(ch0["bg"]))
	var dummy_vfx := Control.new()
	main.battle.vfx_layer.add_child(dummy_vfx)
	_assert(main.battle.vfx_layer.get_child_count() == 1, "T5_ADV_05d Battle vfx_layer holds active VFX child")
	main.battle.start_encounter(ch0["encounters"][0], 100.0, 35.0, String(ch0["bg"]))
	_assert(main.battle.vfx_layer.get_child_count() == 0, "T5_ADV_05e Battle start_encounter clears vfx_layer synchronously in same frame")
	main.battle.visible = false
	await get_tree().process_frame

# ---------------------------------------------------------------------------
# T5_ADV_06: All 6 bosses sprites, timing speeds, shield power, AI curves & victory
# ---------------------------------------------------------------------------
func _t5_adv_06_boss_diversity_and_ai_curves(main: Node) -> void:
	print("--- T5_ADV_06: All 6 Bosses Diversity, Speeds, Shields & AI Curves ---")
	_reset_clean()
	var chs := ChaptersData.get_all()
	var seen_sprites := {}
	var expected_speeds := [1.12, 1.18, 1.24, 1.28, 1.32, 1.36]
	var expected_shields := [10, 12, 13, 15, 16, 18]
	var battle: BattleOverlay = main.battle

	for idx in range(chs.size()):
		var ch: Dictionary = chs[idx]
		var enc: Dictionary = _get_boss_encounter(ch)
		battle.start_encounter(enc, 100.0, 35.0, String(ch["bg"]))
		await get_tree().process_frame
		var sp_path := battle.spirit_img.texture.resource_path if battle.spirit_img.texture != null else ""
		seen_sprites[sp_path] = true
		_assert(sp_path == String(enc["sprite"]), "T5_ADV_06.%d Boss %s uses sprite %s" % [idx + 1, enc["id"], enc["sprite"]])
		_assert(is_equal_approx(battle._timing_speed, expected_speeds[idx]), "T5_ADV_06.%d Boss %s _timing_speed == %.2f" % [idx + 1, enc["id"], expected_speeds[idx]])
		_assert(battle._shield_power == expected_shields[idx], "T5_ADV_06.%d Boss %s _shield_power == %d" % [idx + 1, enc["id"], expected_shields[idx]])
		_assert(battle.next_intent == "attack", "T5_ADV_06.%d Boss %s opening next_intent == attack" % [idx + 1, enc["id"]])
		var sk_enc: Dictionary = _get_skirmish_encounter(ch)
		if not sk_enc.is_empty():
			battle.start_encounter(sk_enc, 100.0, 35.0, String(ch["bg"]))
			await get_tree().process_frame
			_assert(is_equal_approx(battle._timing_speed, 1.08) and battle._shield_power == 8, "T5_ADV_06.%db Skirmish %s uses 1.08 speed & 8 shield" % [idx + 1, sk_enc["id"]])

	_assert(seen_sprites.size() == 6, "T5_ADV_06.7 All 6 bosses have 6 unique spirit_*.png textures")

	# Check hp_ratio <= 0.5 heavy cadence on enc_ch3_gale and enc_ch6_night
	var enc_gale: Dictionary = _get_boss_encounter(chs[2])
	battle.start_encounter(enc_gale, 100.0, 35.0, String(chs[2]["bg"]))
	battle.enemy_hp = int(battle.enemy_max_hp * 0.4)
	_assert(battle._choose_next_intent(2, false) == "heavy" and battle._choose_next_intent(4, false) == "heavy", "T5_ADV_06.8 enc_ch3_gale low-HP heavy cadence on even turns")

	var enc_night: Dictionary = _get_boss_encounter(chs[5])
	battle.start_encounter(enc_night, 100.0, 35.0, String(chs[5]["bg"]))
	battle.enemy_hp = int(battle.enemy_max_hp * 0.4)
	_assert(battle._choose_next_intent(2, false) == "heavy" and battle._choose_next_intent(4, false) == "heavy", "T5_ADV_06.9 enc_ch6_night low-HP heavy cadence on even turns")

	# Full victory transition via battle_won signal
	var won_flag := [false]
	var won_cb := func(_e, _w): won_flag[0] = true
	battle.battle_won.connect(won_cb, CONNECT_ONE_SHOT)
	battle.start_encounter(_get_boss_encounter(chs[0]), 100.0, 100.0, String(chs[0]["bg"]))
	battle.enemy_hp = 1
	battle.enemy_shield = 0
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	var ended_ok := await _wait_battle_choose_or_end(battle, 5.0)
	_assert(ended_ok and battle.state == BattleOverlay.BattleState.ENDED and battle.btn_continue.visible, "T5_ADV_06.10 Boss defeat enters ENDED with btn_continue visible")
	battle.btn_continue.emit_signal("pressed")
	await get_tree().process_frame
	if main.storybook.visible:
		main.storybook._close()
	await get_tree().process_frame
	_assert(won_flag[0] and not battle.visible, "T5_ADV_06.11 btn_continue emits battle_won and hides BattleOverlay")

# ---------------------------------------------------------------------------
# T5_ADV_07: Multi-retry consistency & 8-turn shelter stall bound
# ---------------------------------------------------------------------------
func _t5_adv_07_multi_retry_and_shelter_stall(main: Node) -> void:
	print("--- T5_ADV_07: Multi-Retry & 8-Turn Shelter Stall Bound ---")
	_reset_clean()
	var ch3: Dictionary = ChaptersData.get_all()[3]
	var enc: Dictionary = _get_boss_encounter(ch3)
	var battle: BattleOverlay = main.battle
	battle.start_encounter(enc, 60.0, 20.0, String(ch3["bg"]))
	await get_tree().process_frame

	# 2 consecutive defeats + retries must preserve entry_warmth/bond (72 each time)
	for r_idx in range(2):
		battle.player_hp = 0
		battle.state = BattleOverlay.BattleState.ENDED
		battle.actions_grid.visible = false
		battle.result_box.visible = true
		battle.btn_continue.visible = false
		battle.btn_retry.visible = true
		battle.btn_retry.emit_signal("pressed")
		await get_tree().process_frame
		_assert(battle.player_hp == 72 and battle.state == BattleOverlay.BattleState.CHOOSE, "T5_ADV_07.%d Retry %d restores player_hp == 72" % [r_idx + 1, r_idx + 1])

	# 8-turn shelter spam must net-lose HP (SHELTER_HEALS = [14, 7, 3, 0])
	for t_i in range(8):
		if battle.state != BattleOverlay.BattleState.CHOOSE:
			break
		battle._on_action("shelter")
		await _wait_battle_choose_or_end(battle, 5.0)
	_assert(battle.shelter_streak == 8, "T5_ADV_07.3 shelter_streak reached 8")
	_assert(battle.player_hp < 72, "T5_ADV_07.4 8-turn shelter spam net-loses HP (< 72, actual=%d)" % battle.player_hp)
	battle.visible = false

# ---------------------------------------------------------------------------
# T5_ADV_08: BattleOverlay._execute_player_turn() async coroutine cancellation
# ---------------------------------------------------------------------------
func _t5_adv_08_battle_coroutine_cancellation(main: Node) -> void:
	print("--- T5_ADV_08: Battle Async Coroutine Cancellation ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var ch0: Dictionary = main.chapter
	var battle: BattleOverlay = main.battle

	# Case A: Close battle mid-ANIMATING
	battle.start_encounter(ch0["encounters"][0], 100.0, 35.0, String(ch0["bg"]))
	await get_tree().process_frame
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	_assert(battle.state == BattleOverlay.BattleState.ANIMATING, "T5_ADV_08a Entered ANIMATING state")
	await get_tree().process_frame
	battle.visible = false
	main.world.defne.paused = false
	await get_tree().create_timer(0.8).timeout
	_assert(not main.world.defne.paused, "T5_ADV_08b Mid-await battle hide does not corrupt defne.paused")

	# Case B: Re-start encounter mid-ANIMATING after hiding
	battle.start_encounter(ch0["encounters"][0], 100.0, 35.0, String(ch0["bg"]))
	await get_tree().process_frame
	battle._on_action("bark")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	await get_tree().process_frame
	battle.visible = false
	await get_tree().process_frame
	battle.start_encounter(ch0["encounters"][0], 95.0, 35.0, String(ch0["bg"]))
	await get_tree().create_timer(0.8).timeout
	_assert(battle.state == BattleOverlay.BattleState.CHOOSE and battle.player_hp == 95, "T5_ADV_08c Restart after cancelled coroutine stays in clean CHOOSE state")
	battle.visible = false

# ---------------------------------------------------------------------------
# T5_ADV_09: Coyote time, jump buffer, and all 7 one-way ledges
# ---------------------------------------------------------------------------
func _t5_adv_09_coyote_buffer_and_all_ledges(main: Node) -> void:
	print("--- T5_ADV_09: Coyote Time, Jump Buffer & All 7 One-Way Ledges ---")
	_reset_clean()
	GameState.full_unlocked = true
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var defne: DefneController = main.world.defne
	var jump_count := [0]
	defne.jumped.connect(func(): jump_count[0] += 1)

	# 1. Jump buffer: press jump 4 frames before landing
	var gy := ChaptersData.ground_pixel_y("zeytinlik", 10.0)
	defne.position = Vector2(10.0 * ChaptersData.WORLD_SCALE, gy - 42.0)
	defne.velocity = Vector2(0.0, 320.0)
	for _i in range(4):
		await get_tree().physics_frame
	jump_count[0] = 0
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	for _i in range(15):
		await get_tree().physics_frame
		if jump_count[0] > 0:
			break
	_assert(jump_count[0] >= 1, "T5_ADV_09a Jump buffer pressed before landing triggers jumped")

	# 2. Coyote time: walk off ledge edge and jump within 4 frames (< 0.15s)
	var first_ledge: Dictionary = main.chapter["ledges"][0]
	var l0_x := float(first_ledge["x"])
	var l0_body_y := ChaptersData.ground_pixel_y("zeytinlik", l0_x) - float(first_ledge["h"]) * ChaptersData.WORLD_SCALE
	var ledge_cs: CollisionShape2D = null
	for node in main.world.get_children():
		if node is StaticBody2D and absf(node.position.x - l0_x * ChaptersData.WORLD_SCALE) < 12.0 and absf(node.position.y - l0_body_y) < 12.0:
			for sub in node.get_children():
				if sub is CollisionShape2D and (sub as CollisionShape2D).one_way_collision:
					ledge_cs = sub as CollisionShape2D
					break
	_assert(ledge_cs != null, "T5_ADV_09b Found Ch I ledge x=%.1f" % l0_x)
	if ledge_cs != null:
		var body := ledge_cs.get_parent() as StaticBody2D
		var rect := ledge_cs.shape as RectangleShape2D
		var col_top := body.global_position.y + ledge_cs.position.y - rect.size.y * 0.5
		defne.position = Vector2(l0_x * ChaptersData.WORLD_SCALE, col_top - 2.0)
		defne.velocity = Vector2(0.0, 20.0)
		for _i in range(6):
			await get_tree().physics_frame
		_assert(defne.is_on_floor(), "T5_ADV_09c Defne grounded on ledge before coyote test")
		# Step off edge (clear 22px capsule radius so Defne is genuinely airborne)
		defne.position = Vector2(l0_x * ChaptersData.WORLD_SCALE + rect.size.x * 0.5 + 28.0, col_top - 1.0)
		defne.velocity = Vector2(0.0, 10.0)
		for _i in range(4):
			await get_tree().physics_frame
		_assert(not defne.is_on_floor() and defne.coyote_timer > 0.0, "T5_ADV_09d Defne airborne with active coyote_timer 4 frames off ledge")
		jump_count[0] = 0
		Input.action_press("jump")
		await get_tree().physics_frame
		Input.action_release("jump")
		await get_tree().physics_frame
		_assert(jump_count[0] >= 1 and defne.velocity.y < -400.0, "T5_ADV_09e Coyote jump fires within 0.15s window")

	# 3. Pass upward through ALL one-way ledges across Ch I, IV, V, VI (ground Tier 1 + chained Tier 2+)
	var total_ledges := 0
	var expected_total_ledges := 0
	for ch_idx in [0, 3, 4, 5]:
		main._setup_chapter(ch_idx, false)
		await get_tree().process_frame
		var d: DefneController = main.world.defne
		var ch_id := String(main.chapter["id"])
		var ch_ledges: Array = main.chapter["ledges"]
		expected_total_ledges += ch_ledges.size()
		for l in ch_ledges:
			total_ledges += 1
			var lx := float(l["x"])
			var lh := float(l["h"])
			var l_px := lx * ChaptersData.WORLD_SCALE
			var exp_body_y := ChaptersData.ground_pixel_y(ch_id, lx) - lh * ChaptersData.WORLD_SCALE
			var l_cs: CollisionShape2D = null
			var l_sp: Sprite2D = null
			for node in main.world.get_children():
				if node is StaticBody2D and absf(node.position.x - l_px) < 12.0 and absf(node.position.y - exp_body_y) < 12.0:
					var has_oneway := false
					for sub in node.get_children():
						if sub is CollisionShape2D and (sub as CollisionShape2D).one_way_collision:
							has_oneway = true
							l_cs = sub as CollisionShape2D
					if has_oneway:
						for sub in node.get_children():
							if sub is Sprite2D:
								l_sp = sub as Sprite2D
								break
			# Invisible ledges (tex "") are branches inside painted trees: collider only, no sprite.
			var invisible_ledge := String(l.get("tex", "x")) == ""
			_assert(l_cs != null and (l_sp != null or invisible_ledge), "T5_ADV_09f %s ledge x=%.1f h=%.2f has collider & sprite" % [ch_id, lx, lh])
			if l_cs != null and l_sp != null:
				var l_body := l_cs.get_parent() as StaticBody2D
				var l_rect := l_cs.shape as RectangleShape2D
				var c_top := l_body.global_position.y + l_cs.position.y - l_rect.size.y * 0.5
				var v_top := l_sp.global_position.y - float(l_sp.texture.get_height()) * absf(l_sp.scale.y) * 0.5
				_assert(absf(v_top - c_top) <= 8.0, "T5_ADV_09g %s x=%.1f h=%.2f vis_top vs col_top <= 8px (%.2f)" % [ch_id, lx, lh, absf(v_top - c_top)])

				var g_y := ChaptersData.ground_pixel_y(ch_id, lx)
				var in_gap := {}
				for g in main.chapter.get("gaps", []):
					var gs := float(g.get("x_start", 0.0))
					var ge := float(g.get("x_end", 0.0))
					if lx >= gs - 0.5 and lx <= ge + 0.5:
						in_gap = g
						break
				if not in_gap.is_empty() and g_y - c_top < 135.35:
					var gs := float(in_gap["x_start"])
					var ge := float(in_gap["x_end"])
					var rim_x := (gs - 0.9) if (lx - gs) <= (ge - lx) else (ge + 0.9)
					var dir_s := 1.0 if lx > rim_x else -1.0
					if absf(lx - rim_x) > 4.2:
						for l2 in ch_ledges:
							var lx2 := float(l2["x"])
							if absf(lx2 - lx) > 0.2 and absf(lx2 - lx) <= 4.2 and float(l2["h"]) <= lh + 0.2:
								rim_x = lx2
								dir_s = 1.0 if lx > lx2 else -1.0
								break
					d.position = Vector2(rim_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(ch_id, rim_x) - (float(lh) * 0.2 if absf(rim_x - gs) > 1.2 and absf(rim_x - ge) > 1.2 else 2.0))
					if d.position.y > ChaptersData.ground_pixel_y(ch_id, rim_x) - 2.0:
						d.position.y = ChaptersData.ground_pixel_y(ch_id, rim_x) - 2.0
					for l2 in ch_ledges:
						if is_equal_approx(float(l2["x"]), rim_x):
							d.position.y = ChaptersData.ground_pixel_y(ch_id, rim_x) - float(l2["h"]) * ChaptersData.WORLD_SCALE - 14.0
							break
					d.velocity = Vector2.ZERO
					for _i in range(6):
						await get_tree().physics_frame
					var mv := "move_right" if dir_s > 0.0 else "move_left"
					Input.action_press(mv)
					Input.action_press("jump")
					await get_tree().physics_frame
					Input.action_release("jump")
					var landed_gap := false
					for _i in range(60):
						await get_tree().physics_frame
						if d.is_on_floor() and absf(d.position.y - c_top) <= 8.0 and absf(d.position.x - l_px) <= l_rect.size.x * 0.55:
							landed_gap = true
							break
					Input.action_release(mv)
					_assert(landed_gap, "T5_ADV_09h %s x=%.1f Defne jumps upward through one-way ledge and lands cleanly (y=%.1f top=%.1f)" % [ch_id, lx, d.position.y, c_top])
				elif g_y - c_top < 135.35:
					# Tier 1: Jump up from ground directly beneath ledge
					d.position = Vector2(l_px, g_y - 2.0)
					d.velocity = Vector2.ZERO
					for _i in range(6):
						await get_tree().physics_frame
					Input.action_press("jump")
					await get_tree().physics_frame
					Input.action_release("jump")
					var passed_above := false
					for _i in range(55):
						await get_tree().physics_frame
						if d.position.y < c_top - 4.0:
							passed_above = true
						if passed_above and d.is_on_floor() and d.position.y <= c_top + 8.0:
							break
					_assert(passed_above and d.is_on_floor() and absf(d.position.y - c_top) <= 8.0, "T5_ADV_09h %s x=%.1f Defne jumps upward through one-way ledge and lands cleanly (y=%.1f top=%.1f)" % [ch_id, lx, d.position.y, c_top])
				else:
					# Tier 2+: Find supporting lower ledge within jump reach and jump from its edge
					var low_ledge := {}
					var low_top := 0.0
					for l2 in ch_ledges:
						var lx2 := float(l2["x"])
						var lh2 := float(l2["h"])
						if absf(lx2 - lx) > 0.1 and absf(lx2 - lx) <= 8.0 and lh2 < lh:
							var cand_top := ChaptersData.ground_pixel_y(ch_id, lx2) - lh2 * ChaptersData.WORLD_SCALE - 10.0
							if cand_top - c_top > 0.0 and cand_top - c_top < 135.35:
								low_ledge = l2
								low_top = cand_top
								break
					_assert(not low_ledge.is_empty(), "T5_ADV_09h0 %s Tier-2 ledge x=%.1f has reachable lower ledge" % [ch_id, lx])
					if not low_ledge.is_empty():
						var low_x := float(low_ledge["x"])
						var low_w := float(low_ledge.get("w", 6.0))
						var dir_sign := 1.0 if lx > low_x else -1.0
						var start_x := (low_x + dir_sign * (low_w * 0.42)) * ChaptersData.WORLD_SCALE
						d.position = Vector2(start_x, low_top - 2.0)
						d.velocity = Vector2.ZERO
						for _i in range(6):
							await get_tree().physics_frame
						var move_act := "move_right" if dir_sign > 0.0 else "move_left"
						Input.action_press(move_act)
						Input.action_press("jump")
						await get_tree().physics_frame
						Input.action_release("jump")
						var passed_above2 := false
						for _i in range(55):
							await get_tree().physics_frame
							if d.position.y < c_top - 4.0:
								passed_above2 = true
							if passed_above2 and d.is_on_floor() and d.position.y <= c_top + 8.0 and absf(d.position.x - l_px) <= l_rect.size.x * 0.5:
								break
						Input.action_release(move_act)
						_assert(passed_above2 and d.is_on_floor() and absf(d.position.y - c_top) <= 8.0, "T5_ADV_09h %s x=%.1f Tier-2 ledge reachable from lower ledge (y=%.1f top=%.1f)" % [ch_id, lx, d.position.y, c_top])
	_assert(total_ledges == expected_total_ledges and total_ledges > 7, "T5_ADV_09i Verified all %d ledges across Ch I/IV/V/VI (actual=%d)" % [expected_total_ledges, total_ledges])

# ---------------------------------------------------------------------------
# T5_ADV_10: Balloon simultaneous opposing inputs & altitude clamps
# ---------------------------------------------------------------------------
func _t5_adv_10_balloon_simultaneous_inputs_and_clamps(main: Node) -> void:
	print("--- T5_ADV_10: Balloon Simultaneous Inputs & Altitude Clamps ---")
	_reset_clean()
	main._setup_chapter(2, false)
	await get_tree().process_frame
	var defne: DefneController = main.world.defne

	# move_up + move_down simultaneously -> net v_in = 0, passive -0.04*delta drift only
	defne.altitude = 0.50
	Input.action_press("move_up")
	Input.action_press("move_down")
	for _i in range(30):
		await get_tree().physics_frame
	Input.action_release("move_up")
	Input.action_release("move_down")
	_assert(defne.altitude < 0.50 and defne.altitude >= 0.46, "T5_ADV_10a move_up+move_down yields passive drift only (alt=%.3f)" % defne.altitude)

	# jump + move_down simultaneously -> move_down takes priority
	defne.altitude = 0.50
	Input.action_press("jump")
	Input.action_press("move_down")
	for _i in range(30):
		await get_tree().physics_frame
	Input.action_release("jump")
	Input.action_release("move_down")
	_assert(defne.altitude <= 0.36, "T5_ADV_10b jump+move_down yields net descent (alt=%.3f)" % defne.altitude)

	# Upper clamp 0.95 & lower clamp 0.08
	defne.altitude = 0.90
	Input.action_press("move_up")
	for _i in range(45):
		await get_tree().physics_frame
	Input.action_release("move_up")
	_assert(is_equal_approx(defne.altitude, 0.95), "T5_ADV_10c Balloon upper altitude clamps strictly at 0.95 (actual=%.3f)" % defne.altitude)

	defne.altitude = 0.14
	Input.action_press("move_down")
	for _i in range(45):
		await get_tree().physics_frame
	Input.action_release("move_down")
	_assert(is_equal_approx(defne.altitude, 0.08), "T5_ADV_10d Balloon lower altitude clamps strictly at 0.08 (actual=%.3f)" % defne.altitude)

# ---------------------------------------------------------------------------
# T5_ADV_11: Exhaustive 21 moments, 24 captions, 32 collectibles, 13 slides, I18n
# ---------------------------------------------------------------------------
func _t5_adv_11_exhaustive_data_i18n_slides(main: Node) -> void:
	print("--- T5_ADV_11: Exhaustive Data, Captions, Moments, Collectibles, I18n & Slides ---")
	_reset_clean()
	GameState.full_unlocked = true
	var chs := ChaptersData.get_all()
	var total_caps := 0
	var total_moms := 0
	var total_cols := 0
	var seen_slides := {}
	var missing_keys: Array[String] = []

	for idx in range(chs.size()):
		var ch: Dictionary = chs[idx]
		for k_field in ["title_key", "subtitle_key", "mission_key", "end_caption_key"]:
			var k := String(ch.get(k_field, ""))
			if not I18n.TR.has(k) or not I18n.EN.has(k) or String(I18n.TR[k]) == "" or String(I18n.EN[k]) == "":
				missing_keys.append(k)

		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var cid := String(ch["id"])

		# Collectibles reachability (verified at spawn x=1.0 before sweeping Defne through captions/moments)
		for col in ch.get("collectibles", []):
			total_cols += 1
			var col_id := String(col["id"])
			var has_col: bool = main.world.collectible_nodes.has(col_id)
			_assert(has_col, "T5_ADV_11.col %s spawned" % col_id)
			if has_col and String(col["kind"]) != "digSpot":
				var cnode: Node2D = main.world.collectible_nodes[col_id]
				_assert(cnode.position.x >= 0.0 and cnode.position.x <= float(ch["length"]) * ChaptersData.WORLD_SCALE, "T5_ADV_11.col %s within chapter length" % col_id)

		# Captions
		for cap in ch.get("captions", []):
			total_caps += 1
			var ck := String(cap.get("text_key", ""))
			if not I18n.TR.has(ck) or not I18n.EN.has(ck):
				missing_keys.append(ck)
			var cap_x := float(cap["at"]) + 0.2
			main.world.defne.position = Vector2(cap_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(cid, cap_x) - 4.0)
			await get_tree().process_frame
			if main.battle.visible:
				main.battle.visible = false
				main.world.defne.paused = false
			_assert(main.triggered_captions.has(ck) and (main.hud.caption_lbl.text == I18n.tr_text(ck) or main.hud._pending_caption == I18n.tr_text(ck)), "T5_ADV_11.cap %s triggers cleanly (or waits behind a story card)" % ck)

		# Moments (handle Ch VI ritual_order for festivalLanterns)
		var ordered_moments: Array = []
		var ritual_order: Array = ch.get("ritual_order", [])
		if not ritual_order.is_empty():
			for rid_v in ritual_order:
				for m in ch.get("moments", []):
					if String(m["id"]) == String(rid_v):
						ordered_moments.append(m)
						break
			for m in ch.get("moments", []):
				if not ritual_order.has(String(m["id"])):
					ordered_moments.append(m)
		else:
			ordered_moments = ch.get("moments", [])

		for m in ordered_moments:
			total_moms += 1
			for mf in ["label_key", "caption_key"]:
				var mk := String(m.get(mf, ""))
				if not I18n.TR.has(mk) or not I18n.EN.has(mk):
					missing_keys.append(mk)
			if m.has("slide_id"):
				var sid := String(m["slide_id"])
				var spath: String = main.storybook._slide_path(sid)
				seen_slides[sid] = spath
				for sf in ["title_key", "story_text_key"]:
					var sk := String(m.get(sf, ""))
					if not I18n.TR.has(sk) or not I18n.EN.has(sk):
						missing_keys.append(sk)
			var mx := float(m["at"])
			main.world.defne.position = Vector2(mx * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(cid, mx) - 4.0 - ((float(m["min_h"]) + 0.6) * ChaptersData.WORLD_SCALE if m.has("min_h") else 0.0))
			main._on_interact()
			if main.storybook.visible:
				main.storybook._close()
			_assert(GameState.has_moment(cid, String(m["id"])), "T5_ADV_11.mom %s discoverable" % String(m["id"]))

		# Encounters
		for enc in ch.get("encounters", []):
			for ef in ["name_key", "desc_key", "title_key", "victory_key"]:
				var ek := String(enc.get(ef, ""))
				if not I18n.TR.has(ek) or not I18n.EN.has(ek):
					missing_keys.append(ek)
			var esid := String(enc.get("victory_slide_id", enc.get("slide_id", "")))
			if esid != "":
				seen_slides[esid] = main.storybook._slide_path(esid)

	# Also include prologue_1..4 slides
	for p_i in range(1, 5):
		var psid := "prologue_%d" % p_i
		seen_slides[psid] = main.storybook._slide_path(psid)

	var unique_paths := {}
	for sid in seen_slides.keys():
		var p := String(seen_slides[sid])
		_assert(FileAccess.file_exists(p) and p.begins_with("res://assets/story/"), "T5_ADV_11.slide %s resolves to dedicated %s" % [sid, p])
		unique_paths[p] = true

	_assert(total_caps >= 24, "T5_ADV_11.tot_caps >= 24 (actual=%d)" % total_caps)
	_assert(total_moms >= 27, "T5_ADV_11.tot_moms >= 27 (actual=%d)" % total_moms)
	_assert(total_cols > 32, "T5_ADV_11.tot_cols > 32 (actual=%d)" % total_cols)
	_assert(seen_slides.size() >= 13 and unique_paths.size() == seen_slides.size(), "T5_ADV_11.tot_slides >= 13 unique PNGs (%d/%d)" % [seen_slides.size(), unique_paths.size()])
	_assert(missing_keys.is_empty(), "T5_ADV_11.i18n zero missing TR/EN keys (%s)" % str(missing_keys))

# ---------------------------------------------------------------------------
# T5_ADV_12: Idle prompt.pet, whistle dig-vs-hazard priority & end_warn_cd throttle
# ---------------------------------------------------------------------------
func _t5_adv_12_pet_prompt_whistle_priority_and_warn_throttle(main: Node) -> void:
	print("--- T5_ADV_12: Idle prompt.pet, Whistle Priority & End Warning Throttle ---")
	_reset_clean()
	GameState.full_unlocked = true
	main._setup_chapter(0, false)
	await get_tree().process_frame

	# 1. Idle prompt.pet after > 1.4s near Poyraz
	main.bond = 35.0
	main.pet_cooldown = 0.0
	main.idle_time = 0.0
	main.world.defne.position.x = 5.0 * ChaptersData.WORLD_SCALE
	main.world.poyraz.position = main.world.defne.position + Vector2(-40.0, 0.0)
	main._process(1.6)
	_assert(main.hud.interact_btn.visible and main.hud.interact_btn.text == I18n.tr_text("prompt.pet"), "T5_ADV_12a Idle > 1.4s near Poyraz shows prompt.pet")

	# 2. Whistle priority: closer c1_d2 prioritized over hazards (whistle_cooldown == 0.0 here)
	var d2_x := 94.0
	for col in main.chapter["collectibles"]:
		if String(col["id"]) == "c1_d2":
			d2_x = float(col["x"])
			break
	var test_x := d2_x - 2.0
	main.world.defne.position = Vector2(test_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", test_x) - 4.0)
	await get_tree().process_frame
	await _tap_action("whistle", 2)
	_assert(GameState.has_light("zeytinlik", "c1_d2") and main.cleared_hazards.is_empty(), "T5_ADV_12b Whistle picks closer c1_d2 over hazards")

	# 3. End warning toast: encounterRequired + 4s throttle
	main.end_warn_cd = 0.0
	main.hud.toast_lbl.visible = false
	main.world.defne.position.x = (float(main.chapter["length"]) - 0.8) * ChaptersData.WORLD_SCALE
	await get_tree().process_frame
	_assert(not main.chapter_ended and main.hud.toast_lbl.visible and main.hud.toast_lbl.text == I18n.tr_text("toast.encounterRequired"), "T5_ADV_12c End without encounters shows toast.encounterRequired")
	_assert(main.end_warn_cd > 3.5, "T5_ADV_12d end_warn_cd set (~4.0s)")
	main.hud.toast_lbl.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not main.hud.toast_lbl.visible, "T5_ADV_12e end_warn_cd throttles repeated toast")

	# 4. lanternRequired in Ch IV after all encounters defeated without ch4_fresnel
	main._setup_chapter(3, false)
	await get_tree().process_frame
	for enc in main.chapter["encounters"]:
		main._on_battle_won(enc, 90)
		if main.storybook.visible:
			main.storybook._close()
	main.end_warn_cd = 0.0
	main.hud.toast_lbl.visible = false
	main.world.defne.position.x = (float(main.chapter["length"]) - 0.8) * ChaptersData.WORLD_SCALE
	await get_tree().process_frame
	_assert(not main.chapter_ended and main.hud.toast_lbl.text == I18n.tr_text("toast.lanternRequired"), "T5_ADV_12f End with all encounters defeated but missing ch4_fresnel shows toast.lanternRequired")

# ---------------------------------------------------------------------------
# T5_ADV_13: PointLight2D budget across Ch I-VI & long-run train/sea wrap
# ---------------------------------------------------------------------------
func _t5_adv_13_lights_budget_and_train_sea_wrap(main: Node) -> void:
	print("--- T5_ADV_13: PointLight2D Budget & Train/Sea Wrap Stability ---")
	_reset_clean()
	GameState.full_unlocked = true
	for idx in range(6):
		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var pls := _count_point_lights(main.world)
		_assert(pls <= 8, "T5_ADV_13.%d Ch %d PointLight2D <= 8 (actual=%d)" % [idx + 1, idx + 1, pls])

	# Ch V train wrap 400 steps (20s simulated)
	main._setup_chapter(4, false)
	await get_tree().process_frame
	var w: ChapterWorld = main.world
	for _i in range(400):
		w.update_train_visuals(0.05)
	var bounds_ok := true
	for sl in w.train_sleepers:
		if is_nan(sl.position.x) or is_inf(sl.position.x) or sl.position.x < w._train_track_min_x - 1.0 or sl.position.x > w._train_track_max_x + 1.0:
			bounds_ok = false
			break
	for pole in w.train_poles:
		if is_nan(pole.position.x) or is_inf(pole.position.x) or pole.position.x < w._train_track_min_x - 1.0 or pole.position.x > w._train_track_max_x + 1.0:
			bounds_ok = false
			break
	_assert(bounds_ok and w.train_sleepers.size() > 0 and w.train_poles.size() > 0, "T5_ADV_13.7 Ch V 400-step train sleepers & poles stay bounded & finite")

	# Ch II sea waves & fish 200 frames
	main._setup_chapter(1, false)
	await get_tree().process_frame
	for _i in range(200):
		w._process(0.05)
	var sea_ok := true
	for sw in w.sea_wave_front:
		if is_nan(sw.position.x) or is_nan(sw.position.y):
			sea_ok = false
			break
	for fa in w.fish_actors:
		var fn: Node2D = fa["node"]
		if is_nan(fn.position.x) or is_nan(fn.position.y):
			sea_ok = false
			break
	_assert(sea_ok and w.sea_wave_front.size() > 0 and w.fish_actors.size() > 0, "T5_ADV_13.8 Ch II 200-step sea waves & fish positions remain finite")

# ---------------------------------------------------------------------------
# T5_ADV_14: Multi-viewport HUD stress & font >= 16px
# ---------------------------------------------------------------------------
func _t5_adv_14_multi_viewport_hud_stress(main: Node) -> void:
	print("--- T5_ADV_14: Multi-Viewport HUD Stress & >=16px Font Audit ---")
	_reset_clean()
	var hud: HudOverlay = main.hud
	var win := get_tree().root.get_window()
	var orig_sz := win.size

	var configs := [
		{"name": "390x844_notch", "win": Vector2i(390, 844), "safe": Rect2i(0, 44, 390, 760), "scr": Vector2i(390, 844)},
		{"name": "640x360_safe", "win": Vector2i(1280, 720), "safe": Rect2i(320, 180, 640, 360), "scr": Vector2i(1280, 720)},
		{"name": "844x390_notch", "win": Vector2i(844, 390), "safe": Rect2i(44, 0, 756, 368), "scr": Vector2i(844, 390)},
	]

	var hud_errs: Array[String] = []
	for cfg in configs:
		win.size = cfg["win"]
		await get_tree().process_frame
		await get_tree().process_frame
		main._setup_chapter(2, false) # Ch III with wind_gauge
		await get_tree().process_frame
		var ch: Dictionary = main.chapter
		hud.update_hud(15.0, float(ch["length"]), 80.0, 50.0, I18n.tr_text(String(ch["mission_key"])), 1, 2, "prompt.waveBalloon", 0.5, 2)
		hud.show_onboarding_hint("balloon", 30.0)
		hud.show_toast(I18n.tr_text("toast.hazardHit"))
		hud.show_caption(I18n.tr_text("ch3.cap1"))
		hud.apply_safe_area_rect(cfg["safe"], cfg["scr"])
		await get_tree().process_frame
		await get_tree().process_frame

		var safe_r := hud.safe_root.get_global_rect()
		if hud.knockout_lbl != null and hud.knockout_lbl.visible:
			var kr := hud.knockout_lbl.get_global_rect()
			if kr.position.x < safe_r.position.x - 1.5 or kr.position.y < safe_r.position.y - 1.5 or kr.end.x > safe_r.end.x + 1.5 or kr.end.y > safe_r.end.y + 1.5:
				hud_errs.append("%s knockout_lbl outside safe" % cfg["name"])
		if hud.whistle_cd_bar != null and hud.whistle_cd_bar.visible:
			var wr := hud.whistle_cd_bar.get_global_rect()
			if wr.position.x < safe_r.position.x - 1.5 or wr.position.y < safe_r.position.y - 1.5 or wr.end.x > safe_r.end.x + 1.5 or wr.end.y > safe_r.end.y + 1.5:
				hud_errs.append("%s whistle_cd_bar outside safe" % cfg["name"])
		var rects: Array[Dictionary] = []
		for pair in [
			["hud_panel", hud.hud_panel], ["top_right_box", hud.top_right_box],
			["wind_gauge", hud.wind_gauge], ["hint_panel", hud.hint_panel],
			["toast_lbl", hud.toast_lbl], ["caption_lbl", hud.caption_lbl],
			["interact_btn", hud.interact_btn],
		]:
			var ctrl := pair[1] as Control
			if ctrl != null and ctrl.visible:
				rects.append({"name": String(pair[0]), "rect": ctrl.get_global_rect()})
		for b in [hud.btn_left, hud.btn_right, hud.btn_whistle, hud.btn_down, hud.btn_jump]:
			if b != null and b.visible:
				var sz: Vector2 = b.texture_normal.get_size() * b.global_scale
				rects.append({"name": b.name, "rect": Rect2(b.global_position, sz)})
		for item in rects:
			var r: Rect2 = item["rect"]
			if r.position.x < safe_r.position.x - 1.5 or r.position.y < safe_r.position.y - 1.5 or r.end.x > safe_r.end.x + 1.5 or r.end.y > safe_r.end.y + 1.5:
				hud_errs.append("%s %s outside safe" % [cfg["name"], item["name"]])
		for i in range(rects.size()):
			for j in range(i + 1, rects.size()):
				if (rects[i]["rect"] as Rect2).intersects(rects[j]["rect"] as Rect2):
					hud_errs.append("%s %s intersects %s" % [cfg["name"], rects[i]["name"], rects[j]["name"]])

		# Modals containment
		hud.open_pause()
		await get_tree().process_frame
		var pr := hud.pause_panel.get_global_rect()
		if pr.position.x < safe_r.position.x - 1.5 or pr.end.x > safe_r.end.x + 1.5 or pr.end.y > safe_r.end.y + 1.5:
			hud_errs.append("%s pause_panel outside safe" % cfg["name"])
		hud.close_pause()

		hud.open_iap()
		await get_tree().process_frame
		var ir := hud.iap_panel.get_global_rect()
		if ir.position.x < safe_r.position.x - 1.5 or ir.end.x > safe_r.end.x + 1.5 or ir.end.y > safe_r.end.y + 1.5:
			hud_errs.append("%s iap_panel outside safe" % cfg["name"])
		hud.close_iap()

		hud._open_journal()
		await get_tree().process_frame
		var jr := hud._modal_card.get_global_rect()
		if jr.position.x < safe_r.position.x - 1.5 or jr.end.x > safe_r.end.x + 1.5 or jr.end.y > safe_r.end.y + 1.5:
			hud_errs.append("%s _modal_card outside safe" % cfg["name"])
		hud._close_modal()

		hud.show_end_banner(ch, 2, {"lights": 5, "total_lights": (ch["collectibles"] as Array).size(), "moments": 3, "total_moments": (ch["moments"] as Array).size(), "knockouts": 2})
		await get_tree().process_frame
		var er := hud.end_panel.get_global_rect()
		if er.position.x < safe_r.position.x - 1.5 or er.end.x > safe_r.end.x + 1.5 or er.end.y > safe_r.end.y + 1.5:
			hud_errs.append("%s end_panel outside safe" % cfg["name"])
		hud.hide_end_banner()

	win.size = orig_sz
	hud._has_safe_override = false
	hud.apply_safe_area_rect(Rect2i(0, 0, 1280, 720), Vector2i(1280, 720))
	await get_tree().process_frame

	if not hud_errs.is_empty():
		for e in hud_errs.slice(0, 8):
			print("  [T5_ADV_14_ERR] ", e)
	_assert(hud_errs.is_empty(), "T5_ADV_14a Zero HUD overlaps or modal escapes across 390x844 / 640x360 / 844x390 (errs=%d)" % hud_errs.size())

	var min_fs := 999
	for ctrl in _find_controls_with_font_override(hud) + _find_controls_with_font_override(main.battle):
		min_fs = mini(min_fs, int(ctrl.get_theme_font_size("font_size")))
	_assert(min_fs >= 16, "T5_ADV_14b All HUD & Battle font overrides >= 16px (min=%d)" % min_fs)

# ---------------------------------------------------------------------------
# T5_ADV_15: Protected poyraz_hero.png 12x10 ArrayMesh, Shader & .import check
# ---------------------------------------------------------------------------
func _t5_adv_15_poyraz_preservation_and_imports(main: Node) -> void:
	print("--- T5_ADV_15: Protected poyraz_hero.png 12x10 Mesh & .import Integrity ---")
	_reset_clean()
	GameState.full_unlocked = true
	for idx in [0, 1, 2, 3, 4, 5, 0]:
		main._setup_chapter(idx, false)
		await get_tree().process_frame
		var poy: PoyrazCompanion = main.world.poyraz
		var expect_vis: bool = idx in [0, 3, 4, 5]
		_assert(poy.visible == expect_vis, "T5_ADV_15.%d Poyraz visibility=%s in ch %d" % [idx + 1, str(expect_vis), idx])
		if expect_vis:
			_assert(poy.dog_mesh.texture.resource_path == "res://assets/ch1/poyraz_hero.png", "T5_ADV_15.tex ch=%d uses poyraz_hero.png" % idx)
			_assert(poy.dog_mesh.texture.get_width() == 640 and poy.dog_mesh.texture.get_height() == 501, "T5_ADV_15.dim ch=%d poyraz_hero.png 640x501" % idx)
			var am := poy.dog_mesh.mesh as ArrayMesh
			_assert(am != null and am.surface_get_array_len(0) == 720, "T5_ADV_15.mesh ch=%d 12x10 ArrayMesh 720 verts" % idx)
			var sc := poy.dog_mat.shader.code if poy.dog_mat != null and poy.dog_mat.shader != null else ""
			_assert(sc.contains("tail_m") and sc.contains("leg_m") and sc.contains("front_side") and sc.contains("head_m"), "T5_ADV_15.sh ch=%d UV vertex masks intact" % idx)

	# State transitions on Ch I
	var poy0: PoyrazCompanion = main.world.poyraz
	poy0.bark()
	poy0.update_companion(0.05, main.world.defne)
	_assert(float(poy0.dog_mat.get_shader_parameter("wag_amp")) >= 0.9, "T5_ADV_15.bark wag_amp >= 0.9")
	poy0.dig_at(poy0.position.x + 120.0)
	for _i in range(15):
		poy0.update_companion(0.05, main.world.defne)
	_assert(poy0.dig_timer > 0.0 or float(poy0.dog_mat.get_shader_parameter("move_blend")) > 0.0, "T5_ADV_15.dig dig_at drives dig_timer/move_blend")
	poy0.dash_clear(poy0.position.x + 180.0)
	poy0.update_companion(0.05, main.world.defne)
	_assert(float(poy0.dog_mat.get_shader_parameter("move_blend")) > 0.0, "T5_ADV_15.dash dash_clear drives move_blend")

	# .import checks
	for lossy_p in [
		"res://assets/ch1/bg_aegean_panorama.png.import",
		"res://assets/ch6/bg_festival_panorama.png.import",
		"res://assets/story/story_ch1_mist.png.import",
	]:
		var txt := FileAccess.get_file_as_string(lossy_p)
		_assert(txt.contains("compress/mode=1") and txt.contains("mipmaps/generate=true"), "T5_ADV_15.imp_lossy " + lossy_p)
	for lossless_p in [
		"res://assets/ch1/poyraz_hero.png.import",
		"res://assets/ch1/rig/defne_head.png.import",
		"res://assets/ch1/rig/defne_arm.png.import",
	]:
		var txt := FileAccess.get_file_as_string(lossless_p)
		_assert(txt.contains("compress/mode=0"), "T5_ADV_15.imp_lossless " + lossless_p)

# ---------------------------------------------------------------------------
# T5_ADV_16: GO_BACK_REQUEST stack & APPLICATION_PAUSED/RESUMED lifecycle
# ---------------------------------------------------------------------------
func _t5_adv_16_back_stack_and_lifecycle(main: Node) -> void:
	print("--- T5_ADV_16: Back Stack Precedence & Background Lifecycle ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var hud: HudOverlay = main.hud

	# 1. Precedence: open pause -> open iap? Or test iap -> modal -> pause -> gameplay
	hud.open_pause()
	hud._open_atlas()
	hud.open_iap()
	await get_tree().process_frame
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(not hud.iap_panel.visible and hud.modal_backdrop.visible and hud.pause_panel.visible, "T5_ADV_16a GO_BACK closes IAP first")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(not hud.modal_backdrop.visible and hud.pause_panel.visible, "T5_ADV_16b GO_BACK closes Modal second")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(not hud.pause_panel.visible and not main.world.defne.paused, "T5_ADV_16c GO_BACK closes Pause third & resumes gameplay")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	_assert(hud.pause_panel.visible and main.world.defne.paused, "T5_ADV_16d GO_BACK opens Pause from active gameplay")
	hud.close_pause()

	# 2. GO_BACK ignored on Title, Battle, Storybook, and chapter_ended
	main._on_back_to_title()
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_assert(not hud.pause_panel.visible, "T5_ADV_16e GO_BACK ignored on Title")

	main._setup_chapter(0, false)
	await get_tree().process_frame
	main._on_encounter_triggered(main.chapter["encounters"][0])
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_assert(not hud.pause_panel.visible and main.battle.visible, "T5_ADV_16f GO_BACK ignored during Battle")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_assert(main.world.defne.paused, "T5_ADV_16g APPLICATION_RESUMED keeps defne.paused == true behind Battle")
	main.battle.visible = false
	main.world.defne.paused = false

	main.world.defne.paused = true
	var sb_slides2: Array[Dictionary] = [{"id": "story_ch1_mist", "title_key": "story.ch1.mist.title", "text_key": "story.ch1.mist.text"}]
	main.storybook.show_slides(sb_slides2)
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_assert(not hud.pause_panel.visible and main.storybook.visible, "T5_ADV_16h GO_BACK ignored during Storybook")
	main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_assert(main.world.defne.paused, "T5_ADV_16i APPLICATION_RESUMED keeps defne.paused == true behind Storybook")
	main.storybook._close()
	main.world.defne.paused = false

	main.chapter_ended = true
	main.world.defne.paused = true
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_assert(not hud.pause_panel.visible, "T5_ADV_16j GO_BACK ignored when chapter_ended == true")
	main.chapter_ended = false
	main.world.defne.paused = false

# ---------------------------------------------------------------------------
# T5_ADV_17 (Group 1): Ch I clue_x scent, physical StaticBody2D gate, h1_p1/h1_p2
# ---------------------------------------------------------------------------
func _t5_adv_17_ch1_runtime_puzzle_and_patrols(main: Node) -> void:
	print("--- T5_ADV_17: Ch I Scent Clue, Physical Gate & Patrol Hazards ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var w: ChapterWorld = main.world
	var defne: DefneController = w.defne
	var hud: HudOverlay = main.hud
	var ch0: Dictionary = main.chapter
	var sw: Dictionary = (ch0["switches"] as Array)[0]
	var clue_x := float(sw.get("clue_x", 88.5))
	var gate_x := float(sw.get("gate_x", 114.0))

	# 1. Uncollected c1_d2 must NOT shadow clue_x -> prompt.scent & hint.ch1_puzzle
	defne.position = Vector2(clue_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", clue_x) - 4.0)
	defne.velocity = Vector2.ZERO
	for _i in range(3):
		await get_tree().process_frame
	_assert(hud._last_prompt_key == "prompt.scent" and hud.interact_btn.visible, "T5_ADV_17a clue_x=%.1f sets prompt.scent without digSpot shadowing" % clue_x)
	await _tap_action("interact", 2)
	_assert(hud.caption_lbl.visible and hud.caption_lbl.text == I18n.tr_text("hint.ch1_puzzle"), "T5_ADV_17b interact at clue_x displays hint.ch1_puzzle")

	# 2. Physical StaticBody2D gate blocks walking & jumping before sw_ch1_1
	main._gate_warn_cd = 0.0
	hud.toast_lbl.visible = false
	var start_wx := gate_x - 3.0
	defne.position = Vector2(start_wx * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", start_wx) - 4.0)
	defne.velocity = Vector2.ZERO
	for _i in range(4):
		await get_tree().physics_frame
	Input.action_press("move_right")
	for _i in range(35):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(defne.get_progress_x() < gate_x, "T5_ADV_17c Closed StaticBody2D gate blocks walking past gate_x=%.1f (px=%.2f)" % [gate_x, defne.get_progress_x()])
	_assert(hud.toast_lbl.visible and hud.toast_lbl.text == I18n.tr_text("toast.gate_locked"), "T5_ADV_17d Closed gate triggers toast.gate_locked")

	# Jumping into closed gate still blocked
	defne.position = Vector2((gate_x - 2.0) * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", gate_x - 2.0) - 4.0)
	defne.velocity = Vector2.ZERO
	for _i in range(4):
		await get_tree().physics_frame
	Input.action_press("move_right")
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	for _i in range(30):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(defne.get_progress_x() < gate_x, "T5_ADV_17e Closed StaticBody2D gate blocks jumping over gate_x=%.1f (px=%.2f)" % [gate_x, defne.get_progress_x()])

	# Activate switch -> gate opens -> walking passes gate_x
	w.activate_switch(String(sw["id"]))
	await get_tree().physics_frame
	Input.action_press("move_right")
	for _i in range(40):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(defne.get_progress_x() > gate_x, "T5_ADV_17f Open gate allows walking past gate_x=%.1f (px=%.2f)" % [gate_x, defne.get_progress_x()])

	# 3. h1_p1 (rolling_stone) & h1_p2 (bramble_patrol) move & deal overlap damage
	for hid in ["h1_p1", "h1_p2"]:
		var area: Area2D = w.hazard_nodes.get(hid, null)
		_assert(area != null, "T5_ADV_17g %s exists in hazard_nodes" % hid)
		if area != null:
			var x0 := area.position.x
			for _i in range(20):
				await get_tree().physics_frame
			var x1 := area.position.x
			_assert(absf(x1 - x0) > 1.0, "T5_ADV_17h %s moves over time (dx=%.2f)" % [hid, absf(x1 - x0)])
			main.warmth = 100.0
			main.hit_cooldown = 0.0
			defne.velocity = Vector2.ZERO
			defne.position = area.position + Vector2(0.0, 12.0)
			for _i in range(4):
				await get_tree().physics_frame
			_assert(main.warmth < 100.0 and is_equal_approx(main.warmth, 86.0), "T5_ADV_17i %s overlap deals Challenge damage (100 -> %.1f)" % [hid, main.warmth])

# ---------------------------------------------------------------------------
# T5_ADV_18 (Group 2): Ch II h2_wp1/h2_wp2 moving whirlpools & h2_w1 Wave-Hop
# ---------------------------------------------------------------------------
func _t5_adv_18_ch2_whirlpools_and_waves(main: Node) -> void:
	print("--- T5_ADV_18: Ch II Moving Whirlpools & Wave-Hop Clearance ---")
	_reset_clean()
	main._setup_chapter(1, false)
	await get_tree().process_frame
	var w: ChapterWorld = main.world
	var defne: DefneController = w.defne

	# 1. h2_wp1 & h2_wp2 patrol horizontally
	for hid in ["h2_wp1", "h2_wp2"]:
		var area: Area2D = w.hazard_nodes.get(hid, null)
		_assert(area != null, "T5_ADV_18a %s spawned" % hid)
		if area != null:
			var x0 := area.position.x
			for _i in range(20):
				await get_tree().physics_frame
			var x1 := area.position.x
			_assert(absf(x1 - x0) > 1.0, "T5_ADV_18b %s patrols horizontally (dx=%.2f)" % [hid, absf(x1 - x0)])

	# 2. Sea-level contact deals damage; Wave-Hop (jump) clears all three at warmth==100.0
	for hid in ["h2_w1", "h2_wp1", "h2_wp2"]:
		var area: Area2D = w.hazard_nodes.get(hid, null)
		if area == null:
			continue
		# Sea-level contact
		main.warmth = 100.0
		main.hit_cooldown = 0.0
		defne.boat_hop_y = 0.0
		defne.boat_hop_vy = 0.0
		defne.velocity = Vector2.ZERO
		defne.position = Vector2(area.position.x, ChaptersData.GROUND_BASE_Y - 10.0)
		for _i in range(4):
			await get_tree().physics_frame
		_assert(is_equal_approx(main.warmth, 86.0), "T5_ADV_18c Sea-level contact with %s drops warmth (100 -> %.1f)" % [hid, main.warmth])

		# Wave-Hop clear: wait until moving whirlpool is near right turnaround (or static wave_crest), then hop over
		var hz_base_px := area.position.x
		for hz in main.chapter.get("hazards", []):
			if String(hz.get("id", "")) == hid:
				hz_base_px = float(hz.get("x", 0.0)) * ChaptersData.WORLD_SCALE
				break
		if hid != "h2_w1":
			for _w in range(240):
				var px0 := area.position.x
				await get_tree().physics_frame
				if area.position.x >= hz_base_px and absf(area.position.x - px0) < 3.0:
					break
		main.warmth = 100.0
		main.hit_cooldown = 0.0
		defne.boat_hop_y = 0.0
		defne.boat_hop_vy = 0.0
		defne.velocity = Vector2.ZERO
		defne.position = Vector2(area.position.x - 95.0, ChaptersData.GROUND_BASE_Y - 10.0)
		Input.action_press("move_right")
		Input.action_press("jump")
		await get_tree().physics_frame
		Input.action_release("jump")
		for _i in range(42):
			await get_tree().physics_frame
			if defne.position.x > area.position.x + 24.0:
				break
		Input.action_release("move_right")
		_assert(is_equal_approx(main.warmth, 100.0) and defne.position.x > area.position.x - 10.0, "T5_ADV_18d Wave-Hop clears %s cleanly (warmth=%.1f)" % [hid, main.warmth])

# ---------------------------------------------------------------------------
# T5_ADV_19 (Group 3): Ch IV dz4_1..3 debris telegraph/hit/brace & interact brace
# ---------------------------------------------------------------------------
func _t5_adv_19_ch4_debris_and_brace(main: Node) -> void:
	print("--- T5_ADV_19: Ch IV Debris Telegraph/Avoid & Interact Brace ---")
	_reset_clean()
	GameState.full_unlocked = true
	main._setup_chapter(3, false)
	await get_tree().process_frame
	var w: ChapterWorld = main.world
	var defne: DefneController = w.defne
	var hud: HudOverlay = main.hud

	_assert(w.debris_nodes.size() >= 3, "T5_ADV_19a Ch IV has >= 3 debris zones (actual=%d)" % w.debris_nodes.size())
	var dz0: Dictionary = w.debris_nodes[0]
	var dz_x := float(dz0["x"])
	var dz_period := float(dz0["period"])
	var dz_ring: Polygon2D = dz0["ring"]

	# 1. Warning telegraph ring.color.a > 0 before period
	main.warmth = 100.0
	main.hit_cooldown = 0.0
	main.brace_timer = 0.0
	w._lodos_timer = 0.0
	defne.position = Vector2(dz_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("fenerburnu", dz_x) - 2.0)
	dz0["timer"] = dz_period - 0.5
	dz0["flash"] = 0.0
	w.update_dynamic_hazards(0.05, dz_x, 0.0, false)
	_assert(dz_ring.color.a > 0.05, "T5_ADV_19b dz4_1 pulses warning ring before period (a=%.2f)" % dz_ring.color.a)

	# 2. Exposed ground Defne takes damage when timer crosses period
	dz0["timer"] = dz_period - 0.04
	dz0["flash"] = 0.0
	w.update_dynamic_hazards(0.08, dz_x, 0.0, false)
	_assert(is_equal_approx(main.warmth, 86.0), "T5_ADV_19c Exposed ground Defne hit by dz4_1 (100 -> %.1f)" % main.warmth)

	# 3. brace_timer > 0 & sheltered avoid debris damage
	main.warmth = 100.0
	main.hit_cooldown = 0.0
	dz0["timer"] = dz_period - 0.04
	dz0["flash"] = 0.0
	w.update_dynamic_hazards(0.08, dz_x, 0.0, true)
	_assert(is_equal_approx(main.warmth, 100.0), "T5_ADV_19d Braced Defne avoids dz4_1 damage (warmth=%.1f)" % main.warmth)

	var dz_sh: Dictionary = w.debris_nodes[1]
	var sh1: Dictionary = w.shelter_nodes[0]
	var orig_sh_x := float(sh1["x"])
	sh1["x"] = float(dz_sh["x"])
	dz_sh["timer"] = float(dz_sh["period"]) - 0.04
	dz_sh["flash"] = 0.0
	w.update_dynamic_hazards(0.08, float(dz_sh["x"]), 0.0, false)
	sh1["x"] = orig_sh_x
	_assert(is_equal_approx(main.warmth, 100.0), "T5_ADV_19e Sheltered Defne avoids debris damage (warmth=%.1f)" % main.warmth)

	# 4. interact while prompt.brace active during Lodos warning/active
	var unsheltered_x := 22.0
	defne.position = Vector2(unsheltered_x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("fenerburnu", unsheltered_x) - 2.0)
	defne.velocity = Vector2.ZERO
	main.brace_timer = 0.0
	var lodos_period := float(w._lodos_cfg.get("period", 8.0))
	w._lodos_timer = lodos_period - 0.6
	await get_tree().process_frame
	_assert(hud._last_prompt_key == "prompt.brace" and hud.interact_btn.visible, "T5_ADV_19f Lodos active unsheltered sets prompt.brace")
	_assert(absf(defne.external_push_x) > 10.0, "T5_ADV_19g Unbraced active Lodos applies external_push_x (%.1f)" % defne.external_push_x)
	await _tap_action("interact", 2)
	await get_tree().process_frame
	_assert(main.brace_timer > 1.5, "T5_ADV_19h interact sets brace_timer > 0 (%.2f)" % main.brace_timer)
	_assert(is_equal_approx(defne.external_push_x, 0.0), "T5_ADV_19i Braced Defne zeroes external_push_x")
	_assert(hud.toast_lbl.visible and hud.toast_lbl.text == I18n.tr_text("prompt.brace"), "T5_ADV_19j interact brace shows prompt.brace toast")

# ---------------------------------------------------------------------------
# T5_ADV_20 (Group 4): Ch III KO altitude, Ch V gap/vent, Ch VI shadow/ritual/P2
# ---------------------------------------------------------------------------
func _t5_adv_20_ch3_ch5_ch6_edge_transitions(main: Node) -> void:
	print("--- T5_ADV_20: Ch III/V/VI Edge Transitions ---")
	_reset_clean()
	GameState.full_unlocked = true

	# 1. Ch III balloon KO respawn resets altitude to checkpoint altitude (0.45)
	main._setup_chapter(2, false)
	await get_tree().process_frame
	var cp1_x := float((main.chapter["checkpoints"] as Array)[0]["x"])
	main.world.defne.position.x = cp1_x * ChaptersData.WORLD_SCALE
	await get_tree().process_frame
	main.world.defne.altitude = 0.90
	main.warmth = 0.0
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
		if not main._is_respawning and main.knockout_count == 1 and is_equal_approx(main.warmth, 80.0):
			break
	_assert(main.knockout_count == 1 and is_equal_approx(main.warmth, 80.0), "T5_ADV_20a Ch III balloon KO respawns at warmth=80.0")
	_assert(absf(main.world.defne.altitude - 0.45) <= 0.01, "T5_ADV_20b Ch III balloon KO respawn resets altitude=0.45 (actual=%.3f)" % main.world.defne.altitude)

	# 2. Ch V gap fall KO (Challenge) vs 18.0 floor (Story) + inactive steam vent
	main._setup_chapter(4, false)
	await get_tree().process_frame
	var gap0: Dictionary = (main.chapter["gaps"] as Array)[0]
	var gap_mid_x := (float(gap0["x_start"]) + float(gap0["x_end"])) * 0.5
	main.warmth = 10.0
	main.knockout_count = 0
	main.world.defne.position = Vector2(gap_mid_x * ChaptersData.WORLD_SCALE, ChaptersData.GROUND_BASE_Y + 140.0)
	var deadline5 := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline5:
		await get_tree().process_frame
		if not main._is_respawning and main.knockout_count == 1 and is_equal_approx(main.warmth, 80.0):
			break
	_assert(main.knockout_count == 1 and is_equal_approx(main.warmth, 80.0), "T5_ADV_20c Ch V gap fall at warmth=10 triggers KO in Challenge")

	GameState.set_difficulty("story")
	main.warmth = 20.0
	main.knockout_count = 0
	main.world.defne.position = Vector2(gap_mid_x * ChaptersData.WORLD_SCALE, ChaptersData.GROUND_BASE_Y + 140.0)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(main.knockout_count == 0 and main.warmth >= 18.0 and main.warmth <= 18.2, "T5_ADV_20d Ch V gap fall in Story clamps warmth at 18.0 (actual=%.1f, ko=%d)" % [main.warmth, main.knockout_count])
	GameState.set_difficulty("challenge")

	var sv0: Dictionary = main.world.steam_vent_nodes[0]
	sv0["timer"] = 0.0
	sv0["active"] = false
	sv0["hit_cd"] = 0.0
	main.warmth = 100.0
	main.hit_cooldown = 0.0
	var sv_area: Area2D = sv0["area"]
	main.world.defne.position = Vector2(sv_area.position.x, ChaptersData.ground_pixel_y("doguekspresi", float(sv0["x"])) - 4.0)
	for _i in range(4):
		await get_tree().physics_frame
	_assert(is_equal_approx(main.warmth, 100.0), "T5_ADV_20e Inactive steam vent sv5_1 deals 0 damage (warmth=%.1f)" % main.warmth)

	# 3. Ch VI creeping shadow, mid-ritual wrong-step reset + recovery 1..4, Phase 2 overlay sync
	main._setup_chapter(5, false)
	await get_tree().process_frame
	var w6: ChapterWorld = main.world
	w6.festival_level = 0
	w6.set_creeping_shadow(0.0)
	var r_light: float = w6.canvas_mod.color.r
	w6.set_creeping_shadow(1.0)
	var r_dark: float = w6.canvas_mod.color.r
	_assert(r_dark < r_light - 0.15, "T5_ADV_20f Ch VI set_creeping_shadow darkens canvas_mod.color.r (%.3f -> %.3f)" % [r_light, r_dark])

	var ritual_order: Array = main.chapter["ritual_order"]
	var m_pos := {}
	for m in main.chapter["moments"]:
		m_pos[String(m["id"])] = float(m["at"])
	var l1_id := String(ritual_order[0])
	var l3_id := String(ritual_order[2])
	main.world.defne.position = Vector2(float(m_pos[l1_id]) * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("taskasaba", float(m_pos[l1_id])) - 4.0)
	main._on_interact()
	_assert(main.ritual_step == 1 and main.lit_moments.has(l1_id) and bool(w6.moment_visuals[l1_id]["lit"]), "T5_ADV_20g Ch VI ritual step 1 lights ch6_lantern1")
	main.world.defne.position = Vector2(float(m_pos[l3_id]) * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("taskasaba", float(m_pos[l3_id])) - 4.0)
	main._on_interact()
	_assert(main.ritual_step == 0 and w6.festival_level == 0 and not main.lit_moments.has(l1_id) and not bool(w6.moment_visuals[l1_id]["lit"]), "T5_ADV_20h Mid-ritual wrong step resets ritual_step, festival_level, lit_moments & moment_visuals")
	for rid_v in ritual_order:
		var rid := String(rid_v)
		main.world.defne.position = Vector2(float(m_pos[rid]) * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("taskasaba", float(m_pos[rid])) - 4.0)
		main._on_interact()
	_assert(main.ritual_step == 4 and main.lit_moments.size() >= 4, "T5_ADV_20i Ch VI ritual recovers cleanly 1..4 (step=%d)" % main.ritual_step)

	var night_enc: Dictionary = _get_boss_encounter(main.chapter)
	main._on_encounter_triggered(night_enc)
	await get_tree().process_frame
	main.battle._phase2_triggered = true
	await get_tree().process_frame
	_assert(w6._phase2_active and w6._phase2_overlay.visible, "T5_ADV_20j enc_ch6_night Phase 2 toggles world._phase2_active & _phase2_overlay")
	main.battle.visible = false
	main.world.defne.paused = false
	await get_tree().process_frame
	_assert(not w6._phase2_active and not w6._phase2_overlay.visible, "T5_ADV_20k Hiding battle clears world._phase2_active & _phase2_overlay")

# ---------------------------------------------------------------------------
# T5_ADV_21 (Group 5): BattleOverlay mobile parry, echo_mimic, timing auto & races
# ---------------------------------------------------------------------------
func _t5_adv_21_combat_parry_echo_and_races(main: Node) -> void:
	print("--- T5_ADV_21: Combat Mobile Parry, Echo Mimic & Async Races ---")
	_reset_clean()
	GameState.full_unlocked = true
	var battle: BattleOverlay = main.battle
	var chs := ChaptersData.get_all()
	var ch0: Dictionary = chs[0]
	var win := get_tree().root.get_window()
	var orig_sz := win.size

	# 1. parry_btn.pressed triggers _parry_succeeded & -60% damage
	seed(42)
	battle.start_encounter({"id": "enc_test_parry", "is_boss": true, "mechanic": "mist", "max_hp": 100, "atk_min": 20, "atk_max": 20, "name_key": "spirit.ch1.name", "desc_key": "spirit.ch1.desc"}, 100.0, 35.0, String(ch0["bg"]))
	await get_tree().process_frame
	battle._on_action("shelter")
	var pw_wait := Time.get_ticks_msec() + 2500
	while not battle._parry_window_active and Time.get_ticks_msec() < pw_wait:
		await get_tree().process_frame
	_assert(battle._parry_window_active and battle.parry_btn.visible, "T5_ADV_21a parry_btn visible during active parry window")
	battle.parry_btn.emit_signal("pressed")
	_assert(battle._parry_succeeded, "T5_ADV_21b parry_btn.pressed sets _parry_succeeded == true")
	await _wait_battle_choose_or_end(battle, 4.0)
	_assert(battle._last_enemy_dmg == 2, "T5_ADV_21c Shelter (0.35x) + Parry (0.35x) reduces 20 dmg to 2 (%d)" % battle._last_enemy_dmg)

	# 2. InputEventScreenTouch on arena_stage at 1280x720 AND 390x844
	for vp_sz in [Vector2i(1280, 720), Vector2i(390, 844)]:
		win.size = vp_sz
		await get_tree().process_frame
		await get_tree().process_frame
		battle.start_encounter(_get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
		await get_tree().process_frame
		battle._on_action("shelter")
		var w_end := Time.get_ticks_msec() + 2500
		while not battle._parry_window_active and Time.get_ticks_msec() < w_end:
			await get_tree().process_frame
		var touch_pos: Vector2 = battle.arena_stage.get_global_rect().get_center()
		var ev_p := InputEventScreenTouch.new()
		ev_p.index = 0
		ev_p.pressed = true
		ev_p.position = get_tree().root.get_final_transform() * touch_pos
		Input.parse_input_event(ev_p)
		var ev_r := InputEventScreenTouch.new()
		ev_r.index = 0
		ev_r.pressed = false
		ev_r.position = ev_p.position
		Input.parse_input_event(ev_r)
		await get_tree().process_frame
		_assert(battle._parry_succeeded, "T5_ADV_21d InputEventScreenTouch on arena_stage parries at %s" % str(vp_sz))
		await _wait_battle_choose_or_end(battle, 4.0)
	win.size = orig_sz
	await get_tree().process_frame

	# 3. echo_mimic repeat: +5 shield & 1.20x _echo_empowered dmg
	var enc_echo := _get_boss_encounter(chs[4]).duplicate(true)
	enc_echo["atk_min"] = 20
	enc_echo["atk_max"] = 20
	battle.start_encounter(enc_echo, 100.0, 35.0, String(chs[4]["bg"]))
	await get_tree().process_frame
	battle.set("enemy_shield", 0)
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	await _wait_battle_choose_or_end(battle, 4.0)
	var t1_dmg := battle._last_enemy_dmg
	battle.enemy_shield = 0
	battle.next_intent = "attack"
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.5
	battle._confirm_timing()
	await _wait_battle_choose_or_end(battle, 4.0)
	_assert(battle._echo_empowered and battle.enemy_shield >= 5 and battle._last_enemy_dmg > t1_dmg, "T5_ADV_21e echo_mimic repeat grants +5 shield (%d) & 1.20x dmg (%d -> %d)" % [battle.enemy_shield, t1_dmg, battle._last_enemy_dmg])

	# 4. timing_elapsed >= 2.2s auto-confirm
	battle.start_encounter(_get_boss_encounter(ch0), 100.0, 35.0, String(ch0["bg"]))
	await get_tree().process_frame
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_elapsed = 2.19
	battle._process(0.05)
	_assert(battle.state != BattleOverlay.BattleState.TIMING, "T5_ADV_21f timing_elapsed >= 2.2s auto-confirms timing")
	battle.visible = false
	await get_tree().process_frame

	# 5. Parry counter-spark triggers phase2_enrage at <= 50% HP
	var enc_night := _get_boss_encounter(chs[5])
	battle.start_encounter(enc_night, 100.0, 35.0, String(chs[5]["bg"]))
	await get_tree().process_frame
	battle.enemy_hp = int(battle.enemy_max_hp * 0.5) + 3
	battle.enemy_shield = 0
	battle._on_action("shelter")
	var w_p2 := Time.get_ticks_msec() + 2500
	while not battle._parry_window_active and Time.get_ticks_msec() < w_p2:
		await get_tree().process_frame
	battle.parry_btn.emit_signal("pressed")
	await _wait_battle_choose_or_end(battle, 4.0)
	_assert(battle._phase2_triggered and battle.enemy_hp <= int(battle.enemy_max_hp * 0.5), "T5_ADV_21g Parry counter-spark triggers phase2_enrage (hp=%d)" % battle.enemy_hp)

	# 6. Mid-Phase-2 hide cleanup (0 orphans)
	battle.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) == 0, "T5_ADV_21h Mid-Phase-2 hide leaves 0 orphan nodes")

	# 7. Lethal parry enters ENDED with btn_retry.visible
	battle.start_encounter(_get_boss_encounter(ch0), 60.0, 35.0, String(ch0["bg"]))
	await get_tree().process_frame
	battle.player_hp = 2
	battle._on_action("beam")
	await get_tree().process_frame
	battle.timing_pos = 0.0
	battle._confirm_timing()
	var w_lp := Time.get_ticks_msec() + 2500
	while not battle._parry_window_active and Time.get_ticks_msec() < w_lp:
		await get_tree().process_frame
	battle.parry_btn.emit_signal("pressed")
	await _wait_battle_choose_or_end(battle, 4.0)
	_assert(battle.player_hp == 0 and battle.state == BattleOverlay.BattleState.ENDED and battle.btn_retry.visible and not battle.btn_continue.visible, "T5_ADV_21i Lethal parry enters ENDED with btn_retry visible")

	# 8. Counter-spark killing double_strike boss on Hit 1 skips Hit 2 & enters ENDED with btn_continue
	var enc_ds := _get_boss_encounter(chs[3])
	battle.start_encounter(enc_ds, 100.0, 35.0, String(chs[3]["bg"]))
	await get_tree().process_frame
	battle.enemy_hp = 2
	battle.enemy_shield = 0
	battle._on_action("shelter")
	var w_ds := Time.get_ticks_msec() + 2500
	while not battle._parry_window_active and Time.get_ticks_msec() < w_ds:
		await get_tree().process_frame
	battle.parry_btn.emit_signal("pressed")
	await _wait_battle_choose_or_end(battle, 4.0)
	_assert(battle.enemy_hp == 0 and battle.state == BattleOverlay.BattleState.ENDED and battle.btn_continue.visible and not battle.btn_retry.visible, "T5_ADV_21j Counter-spark kill on double_strike Hit 1 enters ENDED with btn_continue")
	battle.visible = false
	await get_tree().process_frame

# ---------------------------------------------------------------------------
# T5_ADV_22 (Group 6): Ch III 75% star boundary, 5-VP R1-R4 HUD + btn_pause, UI edges
# ---------------------------------------------------------------------------
func _t5_adv_22_stars_boundary_hud_5vp_and_ui_edges(main: Node) -> void:
	print("--- T5_ADV_22: Ch III 75% Stars Boundary, 5-Viewport R1-R4 HUD & UI Edges ---")
	_reset_clean()
	GameState.full_unlocked = true
	var ch3: Dictionary = ChaptersData.get_all()[2]
	var cols: Array = ch3["collectibles"]
	var moms: Array = ch3["moments"]
	_assert(cols.size() == 8, "T5_ADV_22a Ch III has 8 collectibles for 75% boundary check")

	# 1. Ch III 75% collectible star boundary (5/8->2, 6/8->3, 6/8+KO1->2, 8/8 miss 1 moment->2)
	var cases := [
		{"l": 5, "miss_m": 0, "ko": 0, "exp": 2, "tag": "5/8+all+KO0"},
		{"l": 6, "miss_m": 0, "ko": 0, "exp": 3, "tag": "6/8+all+KO0"},
		{"l": 6, "miss_m": 0, "ko": 1, "exp": 2, "tag": "6/8+all+KO1"},
		{"l": 8, "miss_m": 1, "ko": 0, "exp": 2, "tag": "8/8+miss1m+KO0"},
	]
	for c in cases:
		_reset_clean()
		GameState.full_unlocked = true
		main._setup_chapter(2, false)
		await get_tree().process_frame
		for enc in ch3["encounters"]:
			main.defeated_encounters.append(String(enc["id"]))
		for i in range(int(c["l"])):
			GameState.mark_light("perivadisi", String(cols[i]["id"]))
		for j in range(moms.size() - int(c["miss_m"])):
			var mid := String(moms[j]["id"])
			main.lit_moments.append(mid)
			GameState.mark_moment("perivadisi", mid)
		main.knockout_count = int(c["ko"])
		main.world.defne.position.x = (float(ch3["length"]) - 0.5) * ChaptersData.WORLD_SCALE
		await get_tree().process_frame
		var got_stars := GameState.get_chapter_stars("perivadisi")
		_assert(got_stars == int(c["exp"]), "T5_ADV_22b Ch III %s -> %d★ (got=%d)" % [c["tag"], int(c["exp"]), got_stars])
		main.hud.hide_end_banner()

	# 2. _on_store_purchase_completed(true, ...) preserves end_stars_lbl & refreshes btn_end_next
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	main.hud.show_end_banner(main.chapter, 3, {"lights": 11, "total_lights": 11, "moments": 4, "total_moments": 4, "knockouts": 0})
	await get_tree().process_frame
	var pre_stars_txt: String = main.hud.end_stars_lbl.text
	GameState.full_unlocked = true
	main._on_store_purchase_completed(true, "iap.success")
	await get_tree().process_frame
	_assert(main.hud.end_panel.visible and main.hud.end_stars_lbl.text == pre_stars_txt and pre_stars_txt.contains("3/3"), "T5_ADV_22c Store purchase preserves end_stars_lbl (%s)" % pre_stars_txt)
	_assert(not main.hud.btn_end_next.text.contains("🔒"), "T5_ADV_22d Store purchase unlocks btn_end_next (%s)" % main.hud.btn_end_next.text)
	main.hud.hide_end_banner()

	# 3. _on_toggle_difficulty() preserves hud._last_prompt_key while paused
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	main.world.defne.position = Vector2(13.5 * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", 13.5) - 4.0)
	await get_tree().process_frame
	_assert(main.hud._last_prompt_key == "prompt.embers", "T5_ADV_22e Standing at embers sets prompt.embers")
	main.hud.open_pause()
	await get_tree().process_frame
	main._on_toggle_difficulty()
	await get_tree().process_frame
	_assert(main.hud._last_prompt_key == "prompt.embers", "T5_ADV_22f _on_toggle_difficulty preserves _last_prompt_key while paused")
	main.hud.close_pause()
	_assert(main.hud.interact_btn.visible and main.hud.interact_btn.text == I18n.tr_text("prompt.embers"), "T5_ADV_22g Closing pause immediately shows preserved interact_btn")

	# 4. 5-viewport R1-R4 HUD + btn_pause >= 44x44 + zero overlap/safe area containment
	var hud: HudOverlay = main.hud
	var win := get_tree().root.get_window()
	var orig_sz := win.size
	var vps := [
		{"name": "1280x720", "win": Vector2i(1280, 720), "safe": Rect2i(0, 0, 1280, 720), "scr": Vector2i(1280, 720)},
		{"name": "1920x1080", "win": Vector2i(1920, 1080), "safe": Rect2i(0, 0, 1920, 1080), "scr": Vector2i(1920, 1080)},
		{"name": "390x844_notch", "win": Vector2i(390, 844), "safe": Rect2i(0, 44, 390, 760), "scr": Vector2i(390, 844)},
		{"name": "844x390_notch", "win": Vector2i(844, 390), "safe": Rect2i(44, 0, 756, 368), "scr": Vector2i(844, 390)},
		{"name": "768x1024", "win": Vector2i(768, 1024), "safe": Rect2i(0, 24, 768, 1000), "scr": Vector2i(768, 1024)},
	]
	var errs: Array[String] = []
	for lang in ["tr", "en"]:
		I18n.set_language(lang)
		for vp in vps:
			win.size = vp["win"]
			await get_tree().process_frame
			await get_tree().process_frame
			main._setup_chapter(2, false)
			await get_tree().process_frame
			var ch: Dictionary = main.chapter
			hud.update_hud(15.0, float(ch["length"]), 80.0, 50.0, I18n.tr_text(String(ch["mission_key"])), 1, 2, "prompt.waveBalloon", 0.5, 2)
			hud.show_onboarding_hint("balloon", 30.0)
			hud.show_toast(I18n.tr_text("toast.hazardHit"))
			hud.show_caption(I18n.tr_text("ch3.cap1"))
			hud.apply_safe_area_rect(vp["safe"], vp["scr"])
			await get_tree().process_frame
			await get_tree().process_frame

			if hud.btn_pause.size.x < 43.5 or hud.btn_pause.size.y < 43.5:
				errs.append("%s/%s btn_pause size %s < 44x44" % [vp["name"], lang, str(hud.btn_pause.size)])
			var safe_r := hud.safe_root.get_global_rect()
			var rects: Array[Dictionary] = []
			for pair in [
				["hud_panel", hud.hud_panel], ["top_right_box", hud.top_right_box],
				["wind_gauge", hud.wind_gauge], ["hint_panel", hud.hint_panel],
				["toast_lbl", hud.toast_lbl], ["caption_lbl", hud.caption_lbl],
				["interact_btn", hud.interact_btn],
			]:
				var ctrl := pair[1] as Control
				if ctrl != null and ctrl.visible:
					rects.append({"name": String(pair[0]), "rect": ctrl.get_global_rect()})
			for b in [hud.btn_left, hud.btn_right, hud.btn_whistle, hud.btn_down, hud.btn_jump]:
				if b != null and b.visible:
					rects.append({"name": b.name, "rect": Rect2(b.global_position, b.texture_normal.get_size() * b.global_scale)})
			for item in rects:
				var r: Rect2 = item["rect"]
				if r.position.x < safe_r.position.x - 1.5 or r.position.y < safe_r.position.y - 1.5 or r.end.x > safe_r.end.x + 1.5 or r.end.y > safe_r.end.y + 1.5:
					errs.append("%s/%s %s outside safe" % [vp["name"], lang, item["name"]])
			for i in range(rects.size()):
				for j in range(i + 1, rects.size()):
					if (rects[i]["rect"] as Rect2).intersects(rects[j]["rect"] as Rect2):
						errs.append("%s/%s %s intersects %s" % [vp["name"], lang, rects[i]["name"], rects[j]["name"]])

			hud.open_pause()
			await get_tree().process_frame
			var pr := hud.pause_panel.get_global_rect()
			if pr.position.x < safe_r.position.x - 1.5 or pr.end.x > safe_r.end.x + 1.5 or pr.end.y > safe_r.end.y + 1.5:
				errs.append("%s/%s pause_panel outside safe" % [vp["name"], lang])
			hud.close_pause()

			hud.show_end_banner(ch, 2, {"lights": 5, "total_lights": 8, "moments": 3, "total_moments": 4, "knockouts": 1})
			await get_tree().process_frame
			var er := hud.end_panel.get_global_rect()
			if er.position.x < safe_r.position.x - 1.5 or er.end.x > safe_r.end.x + 1.5 or er.end.y > safe_r.end.y + 1.5:
				errs.append("%s/%s end_panel outside safe" % [vp["name"], lang])
			hud.hide_end_banner()

	I18n.set_language("tr")
	win.size = orig_sz
	hud._has_safe_override = false
	hud.apply_safe_area_rect(Rect2i(0, 0, 1280, 720), Vector2i(1280, 720))
	await get_tree().process_frame
	if not errs.is_empty():
		for e in errs.slice(0, 10):
			print("  [T5_ADV_22_ERR] ", e)
	_assert(errs.is_empty(), "T5_ADV_22h All 5 viewports x TR/EN pass R1-R4 HUD, btn_pause>=44x44 & modals (errs=%d)" % errs.size())

# ---------------------------------------------------------------------------
# T5_ADV_23: Ch I Overhaul — 7 Sprites, Crumble Bridges, Poyraz Physics, Risk Shrines, Upgrades & Boss Phase 2
# ---------------------------------------------------------------------------
func _t5_adv_23_ch1_overhaul_depth(main: Node) -> void:
	print("--- T5_ADV_23: Ch I Overhaul Sprites, Bridges, Poyraz, Shrines, Upgrades & Combat ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	# 1. All 7 new Chapter I Oddmar PNG textures load non-zero
	for asset_name in ["wood_platform", "crumble_bridge", "rolling_boulder", "ancient_switch", "ancient_gate", "shrine_altar", "spirit_stalker"]:
		var tex: Texture2D = load("res://assets/ch1/%s.png" % asset_name)
		_assert(tex != null and tex.get_width() > 0 and tex.get_height() > 0, "T5_ADV_23a Ch I sprite loads: %s.png" % asset_name)

	var w: ChapterWorld = main.world
	var defne: DefneController = w.defne
	var hud: HudOverlay = main.hud
	var ch: Dictionary = main.chapter
	_assert(float(ch.get("length", 0.0)) >= 320.0, "T5_ADV_23b Ch I length expanded >= 320 (actual=%.1f)" % float(ch.get("length", 0.0)))
	# v0.17 redesign: four purposeful ravines (crumble bridge, double jump, long bridge, altar jump).
	_assert((ch.get("gaps", []) as Array).size() >= 4, "T5_ADV_23c Ch I has >= 4 ravines")
	_assert((ch.get("encounters", []) as Array).size() >= 3, "T5_ADV_23d Ch I has >= 3 encounters")
	_assert(w.crumble_bridges.size() >= 3 and w.risk_shrine_nodes.size() >= 2, "T5_ADV_23e Ch I spawned >= 3 crumble bridges and >= 2 risk shrines")

	# 2. Crumble bridge state transition: idle -> shaking -> broken -> idle
	var cb: Dictionary = w.crumble_bridges[0]
	var cb_body: StaticBody2D = cb["body"]
	var cb_shape: CollisionShape2D = cb["shape"]
	_assert(String(cb["state"]) == "idle" and not cb_shape.disabled, "T5_ADV_23f Crumble bridge starts idle with collision enabled")
	defne.position = cb_body.position + Vector2(0.0, -14.0)
	defne.velocity = Vector2.ZERO
	for _i in range(12):
		await get_tree().physics_frame
		if String(cb["state"]) == "shaking":
			break
	_assert(String(cb["state"]) == "shaking", "T5_ADV_23g Stepping onto crumble bridge starts shaking (state=%s)" % String(cb["state"]))
	defne.position.y -= 90.0
	for _i in range(54): # ~0.90s at 60fps -> broken
		await get_tree().physics_frame
	_assert(String(cb["state"]) == "broken" and cb_shape.disabled, "T5_ADV_23h Crumble bridge breaks after fuse timer")
	for _i in range(195): # ~3.25s -> reform
		await get_tree().physics_frame
	_assert(String(cb["state"]) == "idle" and not cb_shape.disabled, "T5_ADV_23i Crumble bridge reforms cleanly after collapse")

	# 3. Poyraz hazard vaulting + boulder recoil
	var poy: PoyrazCompanion = w.poyraz
	var h1_b1_x := float((ch["hazards"][0] as Dictionary)["x"]) * ChaptersData.WORLD_SCALE
	poy.vault_y = 0.0
	poy.vault_vy = 0.0
	poy.recoil_cd = 0.0
	poy.facing = 1
	poy.position = Vector2(h1_b1_x - 64.0, ChaptersData.ground_pixel_y("zeytinlik", (h1_b1_x - 64.0) / ChaptersData.WORLD_SCALE))
	defne.position = poy.position + Vector2(82.0, 0.0)
	poy.update_companion(0.016, defne, w)
	_assert(poy.vault_y < 0.0 or poy.vault_vy < 0.0, "T5_ADV_23j Poyraz vaults upward approaching hazard")

	var stone_area: Area2D = w.hazard_nodes.get("h1_p1", null)
	_assert(stone_area != null, "T5_ADV_23k rolling_stone h1_p1 spawned")
	if stone_area != null:
		poy.vault_y = 0.0
		poy.vault_vy = 0.0
		poy.recoil_cd = 0.0
		poy.position = stone_area.position + Vector2(-18.0, 0.0)
		var x_before_recoil := poy.position.x
		poy.update_companion(0.016, defne, w)
		_assert(poy.recoil_cd > 0.0 and absf(poy.position.x - x_before_recoil) >= 35.0, "T5_ADV_23l Idle Poyraz recoils away from rolling_stone boulder")

	# 4. Risk Shrine + Ember Streak multiplier + Ravine fall recovery
	main.ember_streak = 3
	GameState.amber_sparks = 0
	w.emit_signal("risk_shrine_claimed", "shrine_ch1_1", 3)
	await get_tree().process_frame
	_assert(main.ember_streak == 4 and GameState.amber_sparks == 6, "T5_ADV_23m Risk Shrine awards streak-multiplied sparks (3 * 2x = 6)")

	var gap0: Dictionary = ch["gaps"][0]
	var gs := float(gap0["x_start"])
	var gmid := (gs + float(gap0["x_end"])) * 0.5
	main.warmth = 90.0
	main.hit_cooldown = 0.0
	defne.position = Vector2(gmid * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y("zeytinlik", gs) + 170.0)
	defne.velocity = Vector2(0.0, 220.0)
	for _i in range(4):
		await get_tree().physics_frame
	_assert(main.ember_streak == 0 and defne.get_progress_x() < gs and main.warmth < 90.0, "T5_ADV_23n Ravine fall resets ember_streak, deals warmth penalty, and respawns Defne before gap")

	# 5. Campfire Upgrades persistence & modal lifecycle + Battle scaling + Glancing Blow + Boss Phase 2
	GameState.add_amber_sparks(20)
	var bought_f := GameState.buy_upgrade("flame")
	var bought_s := GameState.buy_upgrade("shield")
	GameState.upgrades = {}
	GameState.load_data()
	_assert(bought_f and bought_s and GameState.get_upgrade_level("flame") == 1 and GameState.get_upgrade_level("shield") == 1, "T5_ADV_23o Campfire upgrades deduct sparks and persist cleanly")

	defne.paused = false
	hud.open_campfire_upgrades()
	await get_tree().process_frame
	_assert(hud.modal_backdrop.visible and defne.paused, "T5_ADV_23p Opening Fener Ocagi upgrade modal pauses Defne")
	hud._close_modal()
	await get_tree().process_frame
	_assert(not hud.modal_backdrop.visible and not defne.paused, "T5_ADV_23q Closing upgrade modal unpauses Defne")

	var boss_enc: Dictionary = ch["encounters"][2]
	main.battle.start_encounter(boss_enc, 100.0, 60.0, String(ch["bg"]))
	await get_tree().process_frame
	_assert(main.battle.player_max_hp == 112 and main.battle._active_mechanic == "phase2_enrage", "T5_ADV_23r Shield upgrade boosts battle max_hp to 112 and Ch I Boss uses phase2_enrage")
	main.battle.pending_action = "beam"
	main.battle.state = BattleOverlay.BattleState.TIMING
	main.battle.timing_pos = 0.25
	main.battle.enemy_shield = 0
	var hp_before_glance: int = main.battle.enemy_hp
	main.battle._confirm_timing()
	await get_tree().create_timer(0.65).timeout
	var glance_dmg: int = hp_before_glance - main.battle.enemy_hp
	_assert(glance_dmg >= 11 and glance_dmg <= 18, "T5_ADV_23s Challenge glancing timing applies 0.75x Glancing Blow (dmg=%d)" % glance_dmg)

	if await _wait_battle_choose_or_end(main.battle, 3.0):
		main.battle._phase2_triggered = false
		main.battle.enemy_hp = int(main.battle.enemy_max_hp * 0.4)
		await main.battle._check_phase2_enrage(main.battle._encounter_seq)
		_assert(main.battle._phase2_triggered, "T5_ADV_23t Ch I Mist Boss triggers Phase 2 Enrage at <= 50% HP")

	main.battle.visible = false
	main.battle._cleanup_transient_state()
	main.world.defne.paused = false

# ---------------------------------------------------------------------------
# T5_ADV_24: Sprint 2 Polish — Thorn Wisp, No Ravine Blue Box, Poyraz Weight, True Miss, Story Cards & Word Captions
# ---------------------------------------------------------------------------
func _t5_adv_24_ch1_sprint2_polish(main: Node) -> void:
	print("--- T5_ADV_24: Thorn Wisp, No Ravine Blue Box, Poyraz Weight, True Miss, Story Cards & Word Captions ---")
	_reset_clean()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	var w: ChapterWorld = main.world
	var defne: DefneController = w.defne
	var hud: HudOverlay = main.hud
	var ch: Dictionary = main.chapter

	# 1. thorn_wisp.png & bramble_patrol visual + hover motion
	var wtex: Texture2D = load("res://assets/ch1/thorn_wisp.png")
	_assert(wtex != null and wtex.get_width() > 0, "T5_ADV_24a.1 thorn_wisp.png loads non-zero")
	var p2_area: Area2D = w.hazard_nodes.get("h1_p2", null)
	var p2_uses_wisp := false
	if p2_area != null:
		for c in p2_area.get_children():
			if c is Sprite2D and (c as Sprite2D).texture != null and String((c as Sprite2D).texture.resource_path).ends_with("thorn_wisp.png"):
				p2_uses_wisp = true
	_assert(p2_uses_wisp, "T5_ADV_24a.2 h1_p2 bramble_patrol renders with thorn_wisp.png")

	# 2. Zero flat blue/grey abyss or mist_band polygons under ravines
	var bad_blue_rects := 0
	for c in w.get_children():
		if c is Polygon2D:
			var col: Color = (c as Polygon2D).color
			if col.is_equal_approx(Color(0.06, 0.08, 0.14, 0.88)) or col.is_equal_approx(Color(0.55, 0.64, 0.78, 0.28)):
				bad_blue_rects += 1
	_assert(bad_blue_rects == 0, "T5_ADV_24b Zero blocky blue/grey abyss/mist_band polygons in world (actual=%d)" % bad_blue_rects)

	# 3. Poyraz stability over 120 idle frames near hazard (no sky-floating or infinite pogo-sticking)
	var poy: PoyrazCompanion = w.poyraz
	var h1_b1_x := float((ch["hazards"][0] as Dictionary)["x"]) * ChaptersData.WORLD_SCALE
	poy.vault_y = 0.0
	poy.vault_vy = 0.0
	poy.vault_cd = 0.0
	poy._bob_y = 0.0
	defne.position = Vector2(h1_b1_x + 48.0, ChaptersData.ground_pixel_y("zeytinlik", (h1_b1_x + 48.0) / ChaptersData.WORLD_SCALE))
	poy.position = defne.position + Vector2(-42.0, 0.0)
	var min_vis_y := 0.0
	for _i in range(120):
		poy.update_companion(0.016, defne, w)
		min_vis_y = minf(min_vis_y, poy.visual_root.position.y)
	_assert(min_vis_y >= -115.0 and absf(poy.visual_root.position.y) < 12.0, "T5_ADV_24c Poyraz stays bounded and settles grounded after 120 idle frames (min_y=%.1f, end_y=%.1f)" % [min_vis_y, poy.visual_root.position.y])

	# 4. Challenge true MISS vs Story Glancing blow
	GameState.set_difficulty("challenge")
	var sk_enc: Dictionary = ch["encounters"][0]
	main.battle.start_encounter(sk_enc, 100.0, 35.0, String(ch["bg"]))
	await get_tree().process_frame
	main.battle.enemy_shield = 0
	var hp_miss0: int = main.battle.enemy_hp
	var bond_miss0: int = main.battle.bond_charges
	main.battle.pending_action = "beam"
	main.battle.state = BattleOverlay.BattleState.TIMING
	main.battle.timing_pos = 0.0
	main.battle._confirm_timing()
	await _wait_battle_choose_or_end(main.battle, 3.5)
	_assert(main.battle.enemy_hp == hp_miss0 and main.battle.bond_charges == bond_miss0, "T5_ADV_24d.1 Challenge timing_pos=0.0 triggers true MISS (0 dmg, 0 bond)")

	GameState.set_difficulty("story")
	main.battle.start_encounter(sk_enc, 100.0, 35.0, String(ch["bg"]))
	await get_tree().process_frame
	main.battle.enemy_shield = 0
	var hp_st0: int = main.battle.enemy_hp
	main.battle.pending_action = "beam"
	main.battle.state = BattleOverlay.BattleState.TIMING
	main.battle.timing_pos = 0.0
	main.battle._confirm_timing()
	await _wait_battle_choose_or_end(main.battle, 3.5)
	_assert(main.battle.enemy_hp < hp_st0, "T5_ADV_24d.2 Story timing_pos=0.0 still deals forgiving glancing damage")
	GameState.set_difficulty("challenge")
	main.battle.visible = false
	main.battle._cleanup_transient_state()
	defne.paused = false

	# 5. Story Card non-blocking display & fonts >= 16px
	hud.show_story_card("ch1_embers", "res://assets/ch1/campfire.png", "card.ch1_embers.title", "card.ch1_embers.body", 5.0)
	await get_tree().process_frame
	var safe_r := hud.safe_root.get_global_rect()
	var sc_r := hud.story_card_panel.get_global_rect()
	var sc_fonts_ok := true
	for ctrl in _find_controls_with_font_override(hud.story_card_panel):
		if int(ctrl.get_theme_font_size("font_size")) < 16:
			sc_fonts_ok = false
	_assert(hud.story_card_panel.visible and not defne.paused and safe_r.encloses(sc_r.grow(-2.0)) and sc_fonts_ok, "T5_ADV_24e Story Card displays inside safe_root without pausing Defne and fonts >= 16px")
	hud.hide_story_card()
	await get_tree().process_frame

	# 6. Dissolving word-by-word caption animation & clean word cleanup
	hud.show_caption(I18n.tr_text("ch1.cap1"))
	await get_tree().process_frame
	var word_count := hud.caption_words_box.get_child_count()
	_assert(hud.caption_lbl.visible and word_count >= 5, "T5_ADV_24f.1 show_caption creates word-by-word labels (%d)" % word_count)
	hud.caption_timer = 0.02
	hud._process(0.05)
	await get_tree().process_frame
	_assert(not hud.caption_lbl.visible and hud.caption_words_box.get_child_count() == 0, "T5_ADV_24f.2 Caption expiration frees all word nodes cleanly")

# ---------------------------------------------------------------------------
# T5_ADV_25: 8 Fener Muhurleri (Seals), Storm Mode, Lock-Break Stun & Ch.VI 3-Phase Boss
# ---------------------------------------------------------------------------
func _t5_adv_25_seals_storm_locks_phase3(main: Node) -> void:
	print("--- T5_ADV_25: Seals, Storm Mode, Lock-Break Stun & Ch.VI Phase 3 ---")
	_reset_clean()

	_assert(GameState.SEAL_CATALOG.size() == 8, "T5_ADV_25a SEAL_CATALOG has 8 distinct seals")
	GameState.add_amber_sparks(50)
	_assert(GameState.buy_seal("steady_flame") and GameState.has_unlocked_seal("steady_flame"), "T5_ADV_25b buy_seal unlocks steady_flame")
	_assert(GameState.toggle_equip_seal("sharp_dawn") and GameState.toggle_equip_seal("steady_flame"), "T5_ADV_25c Two seals equip up to base slot limit")
	_assert(not GameState.toggle_equip_seal("poyraz_guard") and GameState.equipped_seals.size() == 2, "T5_ADV_25d 3rd seal blocked when base slots (2) full")

	GameState.set_storm_mode(true)
	_assert(GameState.storm_mode and (GameState.difficulty == "challenge" or GameState.difficulty == "story"), "T5_ADV_25e storm_mode toggles independently without mutating difficulty")
	GameState.equipped_seals.clear()
	GameState.storm_mode = false
	GameState.load_data()
	_assert(GameState.has_equipped_seal("sharp_dawn") and GameState.has_equipped_seal("steady_flame") and GameState.storm_mode, "T5_ADV_25f Seals & storm_mode persist across save/load roundtrip")

	GameState.full_unlocked = true
	main._setup_chapter(5, false)
	await get_tree().process_frame
	var ch6: Dictionary = main.chapter
	var boss6: Dictionary = ch6["encounters"][2]
	GameState.unlock_seal("keeper_resolve")
	GameState.equipped_seals.assign(["keeper_resolve"])
	GameState.set_storm_mode(true)
	main.battle.start_encounter(boss6, 100.0, 20.0, String(ch6["bg"]))
	await get_tree().process_frame
	var expected_storm_hp := int(round(float(int(boss6["max_hp"])) * 1.20))
	_assert(main.battle.enemy_max_hp == expected_storm_hp and main.battle.bond_charges == 3, "T5_ADV_25g Storm Mode scales enc_ch6_night HP to %d and keeper_resolve grants 3 bond charges" % expected_storm_hp)

	main.battle.enemy_locks.assign(["beam", "bark"])
	main.battle.enemy_stunned = false
	main.battle._try_break_lock("beam")
	_assert(main.battle.enemy_locks.size() == 1 and not main.battle.enemy_stunned, "T5_ADV_25h.1 First matching lock break leaves 1 lock")
	main.battle._try_break_lock("bark")
	_assert(main.battle.enemy_locks.is_empty() and main.battle.enemy_stunned, "T5_ADV_25h.2 Breaking final lock sets enemy_stunned=true")

	var hp_before_stun: int = main.battle.player_hp
	await main.battle._execute_enemy_turn(false, false, 1.0, main.battle._encounter_seq)
	_assert(main.battle.player_hp == hp_before_stun and not main.battle.enemy_stunned, "T5_ADV_25i Stunned enemy skips attack turn with 0 player damage")

	main.battle._phase2_triggered = true
	main.battle._phase3_triggered = false
	main.battle.enemy_hp = int(float(main.battle.enemy_max_hp) * 0.20)
	await main.battle._check_phase2_enrage(main.battle._encounter_seq)
	_assert(main.battle._phase3_triggered and main.battle.enemy_locks.size() == 3, "T5_ADV_25j enc_ch6_night triggers Phase 3 Dawn Core <= 25%% HP with 3 locks")

	main.battle.visible = false
	main.battle._cleanup_transient_state()
	main.world.defne.paused = false
	GameState.set_storm_mode(false)
	GameState.equipped_seals.clear()

# ---------------------------------------------------------------------------
# T5_ADV_26: Ch.II-VI Master Expansion — 13 Sprites, Physics, Lengths, Encounters & i18n
# ---------------------------------------------------------------------------
func _t5_adv_26_ch2_to_ch6_expansion(main: Node) -> void:
	print("--- T5_ADV_26: Ch.II-VI Expansion Assets, Physics, Encounters & i18n ---")
	_reset_clean()
	GameState.full_unlocked = true
	GameState.completed_chapters = [0, 1, 2, 3, 4, 5]

	var new_sprites := [
		"res://assets/ch2/sea_lighthouse_buoy.png",
		"res://assets/ch2/coastal_cliff_base.png",
		"res://assets/ch2/stone_jetty.png",
		"res://assets/ch2/jellyfish_mine.png",
		"res://assets/ch3/balloon_beacon.png",
		"res://assets/ch3/sky_gate_arch.png",
		"res://assets/ch3/rock_falcon.png",
		"res://assets/ch4/tower_stair_platform.png",
		"res://assets/ch4/brass_gear_wheel.png",
		"res://assets/ch5/coal_tender_car.png",
		"res://assets/ch5/cargo_crate_platform.png",
		"res://assets/ch6/mosaic_stair_terrace.png",
		"res://assets/ch6/festival_arch_bridge.png",
	]
	for sp_path in new_sprites:
		var tex: Texture2D = load(sp_path)
		_assert(tex != null and tex.get_width() > 0 and tex.get_width() <= 512 and tex.get_height() <= 512, "T5_ADV_26a Sprite valid & <=512px: %s" % sp_path)

	for ch_idx in [1, 2, 3, 4, 5]:
		main._setup_chapter(ch_idx, false)
		await get_tree().process_frame
		var ch: Dictionary = main.chapter
		var cid := String(ch.get("id", ""))
		_assert(float(ch.get("length", 0.0)) >= 360.0, "T5_ADV_26b_%s length >= 360.0 (actual=%.1f)" % [cid, float(ch.get("length", 0.0))])
		_assert((ch.get("encounters", []) as Array).size() == 3, "T5_ADV_26c_%s has 3 encounters" % cid)
		var lights_n := _count_point_lights(main.world)
		_assert(lights_n <= 8, "T5_ADV_26d_%s PointLight2D budget <= 8 (actual=%d)" % [cid, lights_n])
		if ch_idx in [3, 4, 5]:
			var uses_ch1_wall := false
			for l in ch.get("ledges", []):
				if String(l.get("tex", "")).ends_with("ch1/stone_wall.png"):
					uses_ch1_wall = true
			_assert(not uses_ch1_wall, "T5_ADV_26e_%s replaces all ch1/stone_wall.png ledges" % cid)

	# Ch.III 8 collectibles + no low-alt autopilot + sky gates + falcons
	main._setup_chapter(2, false)
	await get_tree().process_frame
	_assert((main.chapter.get("collectibles", []) as Array).size() == 8, "T5_ADV_26f Ch.III keeps exact 8 collectibles")
	_assert(main.world.sky_gate_nodes.size() >= 3, "T5_ADV_26g Ch.III spawns >= 3 sky_gates")
	main.world.defne.altitude = 0.20
	main.world.defne.velocity = Vector2.ZERO
	main.world.defne.external_push_x = 0.0
	for _i in range(6):
		await get_tree().physics_frame
	_assert(absf(main.world.defne.velocity.x) < 1.0, "T5_ADV_26h Ch.III low altitude (0.20) has 0 autopilot forward velocity")

	# Ch.IV rotating brass gears
	main._setup_chapter(3, false)
	await get_tree().process_frame
	_assert(main.world.rotating_gears.size() >= 2, "T5_ADV_26i Ch.IV spawns rotating brass gears")
	var g0: Sprite2D = main.world.rotating_gears[0]["sprite"]
	var r0 := g0.rotation
	main.world._process(0.1)
	_assert(absf(g0.rotation - r0) > 0.01, "T5_ADV_26j Ch.IV brass gear rotates during _process")

	# Campfire modal fonts >= 16px & 100% TR/EN i18n parity
	main.hud.open_campfire_upgrades()
	await get_tree().process_frame
	var camp_fonts_ok := true
	for ctrl in _find_controls_with_font_override(main.hud.modal_backdrop):
		if int(ctrl.get_theme_font_size("font_size")) < 16:
			camp_fonts_ok = false
	_assert(camp_fonts_ok, "T5_ADV_26k Campfire Hearth with Seals & Storm Mode keeps all fonts >= 16px")
	main.hud._close_modal()
	await get_tree().process_frame

	var missing_i18n := 0
	for k in I18n.TR.keys():
		if not I18n.EN.has(k):
			missing_i18n += 1
	_assert(missing_i18n == 0, "T5_ADV_26l 100%% TR/EN i18n key parity (missing_in_en=%d)" % missing_i18n)



