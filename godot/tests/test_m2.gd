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

func _ready() -> void:
	_snapshot_save()
	_reset_game_state()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	_assert(main.world != null and main.world.defne != null and main.hud != null, "T0 Main scene instantiated cleanly")

	await _test_f7_defne_rig_pivots_and_anim(main)
	await _test_f8_ch2_boat_no_double_oar(main)
	await _test_f9_ledge_visual_collision_alignment(main)
	await _test_f10_companion_consistency(main)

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
	print("M2 TEST SUMMARY: %d checks, %d failures" % [checks, failures])
	get_tree().call_deferred("quit", 0 if failures == 0 else 1)

func _test_f7_defne_rig_pivots_and_anim(main: Node) -> void:
	print("--- F7: Defne Rig Pivots & Limb Animation ---")
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame

	var d: DefneController = main.world.defne
	_assert(d.leg_back != null and d.leg_front != null and d.scarf != null and d.torso != null and d.head != null and d.arm != null and d.lantern != null, "F7.1 All rig parts present in walk mode")
	_assert(d.leg_back.offset == Vector2(25.0, 192.0) and d.leg_front.offset == Vector2(25.0, 192.0), "F7.2 leg_back/leg_front use hip offset (25, 192)")
	_assert(is_equal_approx(d.leg_front.position.y, -75.0) and is_equal_approx(d.leg_back.position.y, -75.0), "F7.3 hip position.y == -75.0")

	var cap := d.body_col.shape as CapsuleShape2D
	var col_bottom := d.body_col.position.y + cap.height * 0.5
	var sole_y := d.leg_front.position.y + (507.0 - 64.0) * 0.165
	_assert(absf(sole_y - col_bottom) <= 2.0, "F7.4 boot sole (%.2f) aligns within <= 2px of body_col bottom (%.2f)" % [sole_y, col_bottom])

	_assert(d.scarf.offset == Vector2(-199.0, 17.5), "F7.5 scarf uses neck knot offset (-199, 17.5)")
	_assert(d.head.offset == Vector2(-10.5, -184.5), "F7.6 head uses neck collar offset (-10.5, -184.5)")
	_assert(d.arm.offset == Vector2(174.0, 50.0), "F7.7 arm uses shoulder offset (174, 50)")
	_assert(d.lantern.get_parent() == d.arm, "F7.8 lantern is direct child of arm")
	_assert(d.lantern.show_behind_parent, "F7.9 lantern.show_behind_parent == true")
	_assert(is_equal_approx(d.lantern.scale.x, 0.78 / 0.75) and d.lantern.offset == Vector2(0.0, 232.0), "F7.10 lantern scale 1.04 and ring offset (0, 232)")
	_assert(d.lantern.position.distance_to(Vector2(342.4, 27.8)) < 0.5, "F7.11 lantern sits at hand grip (342.4, 27.8) in arm space")
	_assert(d.lantern_glow != null and d.lantern_glow.get_parent() == d.lantern and d.lantern_glow.position == Vector2(0.0, 268.0), "F7.12 lantern_glow centered on candle flame (0, 268)")

	# Walk animation test
	var arm_r0 := d.arm.rotation
	var head_r0 := d.head.rotation
	Input.action_press("move_right")
	for _i in range(34):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(absf(d.leg_front.rotation) > 0.05 and is_equal_approx(d.leg_front.rotation, -d.leg_back.rotation), "F7.13 legs swing opposite while walking")
	_assert(absf(d.arm.rotation - arm_r0) > 0.01, "F7.14 arm animates while walking")
	_assert(absf(d.head.rotation - head_r0) > 0.005, "F7.15 head animates while walking")
	_assert(d.scarf.rotation > 0.05, "F7.16 scarf lifts upward (+rotation) when moving")
	_assert(absf(d.lantern.rotation - (-d.arm.rotation)) < 0.25, "F7.17 lantern counter-rotates with pendulum swing under arm")

	# Facing flip test
	Input.action_press("move_left")
	for _i in range(14):
		await get_tree().physics_frame
	Input.action_release("move_left")
	_assert(d.facing == -1 and is_equal_approx(d.visual_root.scale.x, -1.0), "F7.18 facing left mirrors visual_root.scale.x == -1")
	_assert(d.lantern.global_position.distance_to(d.arm.to_global(Vector2(342.4, 27.8))) < 0.5, "F7.18a facing left keeps lantern attached to arm grip")
	_assert(d.lantern_glow.global_position.y > d.lantern.global_position.y + 15.0, "F7.18b facing left keeps lantern_glow below lantern")
	var scarf_tip_left := d.scarf.to_global(Vector2(d.scarf.offset.x - float(d.scarf.texture.get_width()) * 0.5, d.scarf.offset.y))
	_assert(d.scarf.rotation > 0.05 and scarf_tip_left.y < d.scarf.global_position.y, "F7.18c facing left keeps scarf lifting upward")

	# Jump / fall animation test
	Input.action_press("jump")
	for _i in range(4):
		await get_tree().physics_frame
	Input.action_release("jump")
	_assert(not d.is_on_floor() and d.velocity.y < 0.0 and d.leg_front.rotation < 0.0, "F7.19 jump pose raises front leg")
	for _i in range(40):
		await get_tree().physics_frame
		if d.velocity.y > 60.0 and not d.is_on_floor():
			break
	if not d.is_on_floor() and d.velocity.y > 0.0:
		_assert(d.leg_front.rotation > 0.0, "F7.20 fall pose extends front leg downward")
	else:
		_assert(false, "F7.20 fall pose check reached falling state")

	# Regression: switching an existing DefneController from walk/boat (facing=-1) into balloon resets visual_root.scale
	var chs := ChaptersData.get_all()
	d.setup_chapter(chs[0])
	Input.action_press("move_left")
	for _i in range(10):
		await get_tree().physics_frame
	Input.action_release("move_left")
	_assert(d.facing == -1 and is_equal_approx(d.visual_root.scale.x, -1.0), "F7.21a walk facing=-1 preconditions visual_root.scale.x == -1")
	d.setup_chapter(chs[2])
	for _i in range(5):
		await get_tree().physics_frame
	_assert(d.mode == "balloon" and d.facing == 1 and d.visual_root.scale == Vector2.ONE, "F7.21b walk(facing=-1) -> balloon resets facing=1 and visual_root.scale=Vector2.ONE")

	d.setup_chapter(chs[1])
	Input.action_press("move_left")
	for _i in range(15):
		await get_tree().physics_frame
	Input.action_release("move_left")
	_assert(d.facing == -1 and is_equal_approx(d.visual_root.scale.x, -1.0), "F7.21c boat facing=-1 preconditions visual_root.scale.x == -1")
	d.setup_chapter(chs[2])
	for _i in range(5):
		await get_tree().physics_frame
	_assert(d.mode == "balloon" and d.facing == 1 and d.visual_root.scale == Vector2.ONE, "F7.21d boat(facing=-1) -> balloon resets facing=1 and visual_root.scale=Vector2.ONE")

	# Stale visual reference cleanup check across mode transitions
	main._setup_chapter(1, false)
	await get_tree().process_frame
	_assert(main.world.defne.leg_back == null and main.world.defne.arm == null and main.world.defne.lantern == null, "F7.22 _rebuild_visuals resets land rig refs to null in boat mode")

func _test_f8_ch2_boat_no_double_oar(main: Node) -> void:
	print("--- F8: Ch II Double Polygon2D Oar Removal ---")
	_reset_game_state()
	main._setup_chapter(1, false)
	await get_tree().process_frame

	var d: DefneController = main.world.defne
	_assert(d.get("boat_oar") == null, "F8.1 defne.get('boat_oar') is null")
	var poly_count := 0
	for c in d.visual_root.get_children():
		if c is Polygon2D:
			poly_count += 1
	_assert(poly_count == 0, "F8.2 zero Polygon2D nodes under visual_root in boat mode")
	_assert(d.boat_sprite != null, "F8.3 sandal_boat Sprite2D present")

	var oar_count := [0]
	d.oar_pulled.connect(func(): oar_count[0] += 1)
	Input.action_press("move_right")
	for _i in range(55):
		await get_tree().physics_frame
	Input.action_release("move_right")
	_assert(oar_count[0] > 0, "F8.4 rowing emits oar_pulled signal")
	_assert(d.get_progress_x() > 1.2, "F8.5 boat advances cleanly")
	_assert(absf(d.boat_sprite.rotation) > 0.0001, "F8.6 boat_sprite maintains bob/tilt rotation")

func _test_f9_ledge_visual_collision_alignment(main: Node) -> void:
	print("--- F9: Ledge Visual/Collision Alignment ---")
	_reset_game_state()
	GameState.full_unlocked = true

	for ch_idx in [0, 3, 4, 5]:
		main._setup_chapter(ch_idx, false)
		await get_tree().process_frame
		var ch: Dictionary = main.chapter
		var ch_id := String(ch["id"])
		var ledges: Array = ch["ledges"]
		_assert(ledges.size() > 0, "F9.0 %s has ledges" % ch_id)

		for l in ledges:
			if bool(l.get("lantern_reveal", false)):
				continue  # lantern planks are solid only in the raised lantern's light
			var wx := float(l["x"])
			var h_u := float(l["h"])
			var tex_path := String(l.get("tex", "res://assets/ch1/stone_wall.png"))
			var expected_body_y := ChaptersData.ground_pixel_y(ch_id, wx) - h_u * ChaptersData.WORLD_SCALE
			var target_px := wx * ChaptersData.WORLD_SCALE
			var ledge_cs: CollisionShape2D = null
			var ledge_sprites: Array[Sprite2D] = []

			for node in main.world.get_children():
				if node is StaticBody2D and absf(node.position.x - target_px) < 10.0 and absf(node.position.y - expected_body_y) < 12.0:
					var has_oneway := false
					for sub in node.get_children():
						if sub is CollisionShape2D and (sub as CollisionShape2D).one_way_collision and (sub as CollisionShape2D).shape is RectangleShape2D:
							has_oneway = true
							ledge_cs = sub as CollisionShape2D
					if has_oneway:
						for sub in node.get_children():
							if sub is Sprite2D and (sub as Sprite2D).texture != null and String((sub as Sprite2D).texture.resource_path) == tex_path:
								ledge_sprites.append(sub as Sprite2D)

			_assert(ledge_cs != null, "F9.1 %s ledge x=%.1f h=%.2f has one-way CollisionShape2D" % [ch_id, wx, h_u])
			_assert(ledge_sprites.size() == (0 if tex_path == "" else 1), "F9.2 %s ledge x=%.1f h=%.2f has exactly 1 %s Sprite2D (actual=%d)" % [ch_id, wx, h_u, tex_path.get_file(), ledge_sprites.size()])

			if ledge_cs != null and ledge_sprites.size() == 1:
				var body := ledge_cs.get_parent() as StaticBody2D
				var rect := ledge_cs.shape as RectangleShape2D
				var sp := ledge_sprites[0]
				var col_top_y := body.global_position.y + ledge_cs.position.y - rect.size.y * 0.5
				var col_w := rect.size.x
				var vis_top_y := sp.global_position.y - float(sp.texture.get_height()) * absf(sp.scale.y) * 0.5
				var vis_w := float(sp.texture.get_width()) * absf(sp.scale.x)

				_assert(absf(vis_top_y - col_top_y) <= 2.01, "F9.3 %s x=%.1f top delta <= 2px (actual=%.4f)" % [ch_id, wx, absf(vis_top_y - col_top_y)])
				_assert(absf(vis_w - col_w) <= 2.01, "F9.4 %s x=%.1f width delta <= 2px (actual=%.4f)" % [ch_id, wx, absf(vis_w - col_w)])

				# Jump reachability (< 135.35 px max jump rise from ground OR from a lower tier ledge within horizontal jump reach)
				var rise_l := ChaptersData.ground_pixel_y(ch_id, wx - 4.0) - col_top_y
				var rise_r := ChaptersData.ground_pixel_y(ch_id, wx + 4.0) - col_top_y
				var ground_ok := rise_l < 135.35 and rise_r < 135.35
				var tier_ok := false
				var best_step := INF
				for l2 in ledges:
					var wx2 := float(l2["x"])
					var h2 := float(l2["h"])
					if absf(wx2 - wx) > 0.1 and absf(wx2 - wx) <= 8.0 and h2 < h_u:
						var low_top_y := ChaptersData.ground_pixel_y(ch_id, wx2) - h2 * ChaptersData.WORLD_SCALE - 10.0
						var step_rise := low_top_y - col_top_y
						best_step = minf(best_step, step_rise)
						if step_rise > 0.0 and step_rise < 135.35:
							tier_ok = true
				_assert(ground_ok or tier_ok, "F9.5 %s x=%.1f h=%.2f jump reachable from ground (L=%.1f R=%.1f) or lower ledge (step=%.1f)" % [ch_id, wx, h_u, rise_l, rise_r, best_step])

				# Defne standing test on ledge surface
				var d: DefneController = main.world.defne
				d.position = Vector2(target_px, col_top_y - 2.0)
				d.velocity = Vector2(0.0, 20.0)
				for _f in range(10):
					await get_tree().physics_frame
				_assert(d.is_on_floor(), "F9.6 %s x=%.1f Defne stands on_floor on stone top" % [ch_id, wx])
				_assert(absf(d.position.y - (col_top_y + 3.0)) <= 2.0, "F9.7 %s x=%.1f Defne y=%.2f rests on col_top+3=%.2f" % [ch_id, wx, d.position.y, col_top_y + 3.0])

func _test_f10_companion_consistency(main: Node) -> void:
	print("--- F10: Ch II & III Companion Consistency & Land Preservation ---")
	for k in ["action.dolphin", "toast.dolphin", "action.wind_lantern", "toast.wind_lantern"]:
		_assert(I18n.TR.has(k) and I18n.EN.has(k), "F10.1 I18n TR & EN contain " + k)

	# Ch II: Boat -> Dolphin
	_reset_game_state()
	main._setup_chapter(1, false)
	await get_tree().process_frame
	_assert(not main.world.poyraz.visible, "F10.2 Poyraz hidden in Ch II boat mode")
	_assert(main.hud.btn_whistle.text == "🐬", "F10.3 HUD whistle button shows dolphin icon in Ch II")

	# Guard check on hidden Poyraz
	main.world.poyraz.dash_clear(400.0)
	main.world.poyraz.bark()
	main.world.poyraz.dig_at(400.0)
	_assert(main.world.poyraz.dash_target_x < 0.0 and is_equal_approx(main.world.poyraz.bark_timer, 0.0) and main.world.poyraz.dig_target_x < 0.0,
		"F10.4 Hidden Poyraz ignores dash_clear/bark/dig_at")

	var hz2: Dictionary = main.chapter["hazards"][0]
	var hz2_id := String(hz2["id"])
	main.world.defne.position.x = (float(hz2["x"]) - 3.0) * ChaptersData.WORLD_SCALE
	var b0: float = main.bond
	await _tap_action("whistle")
	await get_tree().process_frame
	_assert(main.cleared_hazards.has(hz2_id), "F10.5 Dolphin whistle clears %s in Ch II" % hz2_id)
	_assert(is_equal_approx(main.bond, b0 + 15.0), "F10.6 Dolphin clear adds +15 bond")
	_assert(main.hud.toast_lbl.text == I18n.tr_text("toast.dolphin"), "F10.7 Ch II shows toast.dolphin")
	_assert(main.world.get_node_or_null("DolphinCompanionFX") != null, "F10.8 DolphinCompanionFX spawned under ChapterWorld")

	# Mid-tween load_chapter safety
	main._setup_chapter(1, false)
	await get_tree().process_frame
	_assert(main.world.get_node_or_null("DolphinCompanionFX") == null, "F10.9 Mid-tween reload cleans DolphinCompanionFX cleanly")

	# Ch III: Balloon -> Wind Lantern
	_reset_game_state()
	main._setup_chapter(2, false)
	await get_tree().process_frame
	_assert(not main.world.poyraz.visible, "F10.10 Poyraz hidden in Ch III balloon mode")
	_assert(main.hud.btn_whistle.text == "🏮", "F10.11 HUD whistle button shows wind lantern icon in Ch III")

	var hz3: Dictionary = main.chapter["hazards"][0]
	var hz3_id := String(hz3["id"])
	main.world.defne.position.x = (float(hz3["x"]) - 3.0) * ChaptersData.WORLD_SCALE
	var b3: float = main.bond
	await _tap_action("whistle")
	await get_tree().process_frame
	_assert(main.cleared_hazards.has(hz3_id), "F10.12 Wind Lantern whistle clears %s in Ch III" % hz3_id)
	_assert(is_equal_approx(main.bond, b3 + 15.0), "F10.13 Wind Lantern clear adds +15 bond")
	_assert(main.hud.toast_lbl.text == I18n.tr_text("toast.wind_lantern"), "F10.14 Ch III shows toast.wind_lantern")
	_assert(main.world.get_node_or_null("WindLanternFX") != null, "F10.15 WindLanternFX spawned under ChapterWorld")

	main._setup_chapter(2, false)
	await get_tree().process_frame
	_assert(main.world.get_node_or_null("WindLanternFX") == null, "F10.16 Mid-tween reload cleans WindLanternFX cleanly")

	# Land mode preservation check (Ch I)
	_reset_game_state()
	main._setup_chapter(0, false)
	await get_tree().process_frame
	_assert(main.world.poyraz.visible and main.hud.btn_whistle.text == "🐾", "F10.17 Land mode restores Poyraz and paw icon")
	_assert(main.world.poyraz.dog_mesh.texture.resource_path == "res://assets/ch1/poyraz_hero.png", "F10.18 Protected poyraz_hero.png preserved")
	_assert((main.world.poyraz.dog_mesh.mesh as ArrayMesh).surface_get_array_len(0) == 720, "F10.19 Protected 12x10 ArrayMesh 720 vertices preserved")
