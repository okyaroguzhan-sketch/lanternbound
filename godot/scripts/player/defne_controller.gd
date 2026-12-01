class_name DefneController
extends CharacterBody2D

signal jumped
signal double_jumped
signal footstep
signal oar_pulled
signal oar_stroke(combo: int)

const SPEED := 270.0
const JUMP_VELOCITY := -620.0
# Second jump in mid-air (Poyraz gives Defne a boost). Slightly weaker than the ground jump.
const DOUBLE_JUMP_VELOCITY := -560.0
var double_jump_enabled: bool = true
var air_jumps_left: int = 1
const GRAVITY := 1420.0
const HIP_Y := -75.0
const TORSO_BASE_Y := -75.0
const HEAD_BASE_Y := -99.0
const SCARF_BASE_Y := -104.0
const ARM_BASE_Y := -92.0

var mode: String = "walk"
var chapter_id: String = "zeytinlik"
var chapter_length: float = 145.0
var facing: int = 1
var paused: bool = false
var hit_stop_frozen: bool = false
var step_accum: float = 0.0
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
# Landing squash (adapted from GDQuest's platformer Skin): short squash when touching down.
var _squash_t: float = 0.0
var lantern_raised := true
# Fluid motion (visual only): smoothed turn, lean, stretch/squash, spring-driven scarf.
var _vis_face := 1.0
var _prev_vx := 0.0
var _lean := 0.0
var _stretch_t := 0.0
var _scarf_ang := 0.0
var _scarf_vel := 0.0
var _idle_look_t := 0.0
var _dust_cd := 0.0
var _raise_t := 1.0
var _was_airborne := false
var _air_peak_vy := 0.0
var walk_cycle: float = 0.0
var oar_phase: float = 0.0
var altitude: float = 0.45
var anim_time: float = 0.0
var bond_aura_active: bool = false
var bond_level: float = 35.0
var external_push_x: float = 0.0
var external_lift: float = 0.0
var wind_boost_timer: float = 0.0
var wind_boost_mult: float = 1.0
var boat_hop_y: float = 0.0
var boat_hop_vy: float = 0.0
# Rhythm rowing: tapping forward in a steady tempo (0.32-0.85 s apart) builds a stroke combo
# that adds glide on top of the classic hold-to-row speed.
const STROKE_MIN_GAP := 0.32
const STROKE_MAX_GAP := 0.85
var stroke_combo: int = 0
var stroke_glide: float = 0.0
var _stroke_timer: float = 9.0

var visual_root: Node2D
var _aura_halo: Sprite2D
var body_col: CollisionShape2D
var _glow_tex: Texture2D
var leg_back: Sprite2D
var leg_front: Sprite2D
var torso: Sprite2D
var scarf: Sprite2D
var head: Sprite2D
var arm: Sprite2D
var lantern: Sprite2D
var lantern_glow: PointLight2D

var boat_sprite: Sprite2D
var balloon_sprite: Sprite2D

func _ready() -> void:
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 12.0

	body_col = CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 22.0
	cap.height = 98.0
	body_col.shape = cap
	body_col.position = Vector2(0, -52.0)
	add_child(body_col)

	visual_root = Node2D.new()
	add_child(visual_root)

func setup_chapter(ch: Dictionary) -> void:
	chapter_id = String(ch["id"])
	mode = String(ch["mode"])
	chapter_length = float(ch["length"])
	facing = 1
	velocity = Vector2.ZERO
	altitude = 0.45
	boat_hop_y = 0.0
	boat_hop_vy = 0.0
	stroke_combo = 0
	stroke_glide = 0.0
	_stroke_timer = 9.0
	external_push_x = 0.0
	external_lift = 0.0
	wind_boost_timer = 0.0
	wind_boost_mult = 1.0
	paused = false
	hit_stop_frozen = false
	if visual_root != null:
		visual_root.scale = Vector2.ONE
		visual_root.position = Vector2.ZERO
	_rebuild_visuals()

	var start_x := 64.0
	if mode == "boat":
		position = Vector2(start_x, ChaptersData.GROUND_BASE_Y - 10.0)
	elif mode == "balloon":
		position = Vector2(start_x, ChaptersData.ground_pixel_y(chapter_id, 1.0) - (130.0 + altitude * 310.0))
	else:
		position = Vector2(start_x, ChaptersData.ground_pixel_y(chapter_id, 1.0) - 4.0)

func _rebuild_visuals() -> void:
	if visual_root != null:
		visual_root.scale = Vector2.ONE
	for c in visual_root.get_children():
		visual_root.remove_child(c)
		c.queue_free()
	leg_back = null
	leg_front = null
	torso = null
	scarf = null
	head = null
	arm = null
	lantern = null
	lantern_glow = null
	boat_sprite = null
	balloon_sprite = null
	_aura_halo = null

	if body_col != null and body_col.shape is CapsuleShape2D:
		var cap := body_col.shape as CapsuleShape2D
		if mode == "balloon":
			cap.radius = 50.0
			cap.height = 210.0
			body_col.position = Vector2(0, -110.0)
		else:
			cap.radius = 22.0
			cap.height = 98.0
			body_col.position = Vector2(0, -52.0)

	_aura_halo = Sprite2D.new()
	_aura_halo.name = "BondAuraHalo"
	_aura_halo.texture = _make_glow_texture()
	var amat := CanvasItemMaterial.new()
	amat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_aura_halo.material = amat
	_aura_halo.z_index = -1
	_aura_halo.visible = bond_aura_active
	visual_root.add_child(_aura_halo)

	if mode == "boat":
		_aura_halo.position = Vector2(0.0, -48.0)
		_aura_halo.scale = Vector2(2.2, 1.5)
		_aura_halo.modulate = Color("#ffd970", 0.55)
		boat_sprite = Sprite2D.new()
		boat_sprite.texture = load("res://assets/ch2/sandal_boat.png")
		boat_sprite.scale = Vector2(0.24, 0.24)
		boat_sprite.position = Vector2(0, -48)
		visual_root.add_child(boat_sprite)
		return

	if mode == "balloon":
		_aura_halo.position = Vector2(0.0, -110.0)
		_aura_halo.scale = Vector2(2.8, 2.8)
		_aura_halo.modulate = Color("#ffd970", 0.55)
		balloon_sprite = Sprite2D.new()
		balloon_sprite.texture = load("res://assets/ch3/hero_balloon.png")
		balloon_sprite.scale = Vector2(0.24, 0.24)
		balloon_sprite.position = Vector2(0, -110)
		visual_root.add_child(balloon_sprite)
		return

	_aura_halo.position = Vector2(0.0, -68.0)
	_aura_halo.scale = Vector2(1.9, 1.9)
	_aura_halo.modulate = Color("#ffd970", 0.34)

	# Oddmar multi-part skeletal rig (anatomical joint pivots, boot sole aligned to body_col bottom)
	var s := 0.165
	leg_back = _part("res://assets/ch1/rig/defne_leg.png", s, Vector2(-5.0, HIP_Y), Color(0.8, 0.72, 0.65), Vector2(25.0, 192.0))
	leg_front = _part("res://assets/ch1/rig/defne_leg.png", s, Vector2(5.0, HIP_Y), Color.WHITE, Vector2(25.0, 192.0))
	scarf = _part("res://assets/ch1/rig/defne_scarf.png", s * 0.85, Vector2(-2.0, SCARF_BASE_Y), Color.WHITE, Vector2(-199.0, 17.5))
	torso = _part("res://assets/ch1/rig/defne_torso.png", s, Vector2(0.0, TORSO_BASE_Y))
	head = _part("res://assets/ch1/rig/defne_head.png", s * 0.95, Vector2(4.0, HEAD_BASE_Y), Color.WHITE, Vector2(-10.5, -184.5))
	arm = _part("res://assets/ch1/rig/defne_arm.png", s * 0.75, Vector2(8.0, ARM_BASE_Y), Color.WHITE, Vector2(174.0, 50.0))
	lantern = _part("res://assets/ch1/rig/defne_lantern.png", 0.78 / 0.75, Vector2(342.4, 27.8), Color.WHITE, Vector2(0.0, 232.0))
	lantern.show_behind_parent = true

	var gtex := _make_glow_texture()
	lantern_glow = PointLight2D.new()
	lantern_glow.texture = gtex
	lantern_glow.position = Vector2(0.0, 268.0)
	lantern_glow.color = Color("#ffe27a") if bond_aura_active else Color("#ffcb66")
	lantern_glow.energy = 1.65 if bond_aura_active else 1.15
	lantern_glow.texture_scale = 3.35 if bond_aura_active else 2.6
	lantern.add_child(lantern_glow)

	var sil_rim := Sprite2D.new()
	sil_rim.name = "SilhouetteRim"
	sil_rim.texture = gtex
	var srmat := CanvasItemMaterial.new()
	srmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sil_rim.material = srmat
	sil_rim.z_index = -1
	sil_rim.position = Vector2(0.0, -58.0)
	sil_rim.scale = Vector2(1.35, 1.55)
	sil_rim.modulate = Color("#ffe6a8", 0.34)
	visual_root.add_child(sil_rim)

	visual_root.add_child(leg_back)
	visual_root.add_child(scarf)
	visual_root.add_child(leg_front)
	visual_root.add_child(torso)
	visual_root.add_child(head)
	visual_root.add_child(arm)
	arm.add_child(lantern)

func _part(path: String, sc: float, pos: Vector2, tint := Color.WHITE, pivot_offset := Vector2.ZERO) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = load(path)
	sp.scale = Vector2(sc, sc)
	sp.offset = pivot_offset
	sp.position = pos
	sp.modulate = tint
	return sp

func _make_glow_texture() -> Texture2D:
	if _glow_tex != null:
		return _glow_tex
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.9, 0.65, 1.0))
	grad.set_color(1, Color(1.0, 0.9, 0.65, 0.0))
	grad.add_point(0.5, Color(1.0, 0.9, 0.65, 0.25))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 128
	gt.height = 128
	_glow_tex = gt
	return _glow_tex

func get_progress_x() -> float:
	return clampf(position.x / ChaptersData.WORLD_SCALE, 0.0, chapter_length)

func get_height_above_sea() -> float:
	return maxf(0.0, -boat_hop_y)

func set_bond_aura(active: bool) -> void:
	bond_aura_active = active
	if _aura_halo != null and is_instance_valid(_aura_halo):
		_aura_halo.visible = active
	if lantern_glow != null and is_instance_valid(lantern_glow):
		lantern_glow.energy = (1.65 if active else 1.15) if lantern_raised else (0.95 if active else 0.6)
		lantern_glow.texture_scale = (3.35 if active else 2.6) if lantern_raised else (1.9 if active else 1.5)
		lantern_glow.color = Color("#ffe27a") if active else Color("#ffcb66")

func set_bond_level(bond_val: float) -> void:
	bond_level = bond_val
	set_bond_aura(bond_val >= 75.0)

func apply_wind_boost(mult: float = 1.45, dur: float = 2.2) -> void:
	wind_boost_mult = maxf(1.0, mult)
	wind_boost_timer = maxf(wind_boost_timer, dur)

func _update_aura_visual() -> void:
	if _aura_halo == null or not is_instance_valid(_aura_halo):
		return
	_aura_halo.visible = bond_aura_active
	if not bond_aura_active:
		return
	var pulse := 1.0 + sin(anim_time * 3.8) * 0.08
	if mode == "boat":
		_aura_halo.scale = Vector2(2.2 * pulse, 1.5 * pulse)
		_aura_halo.modulate = Color("#ffd970", 0.48 + sin(anim_time * 4.4) * 0.12)
	elif mode == "balloon":
		_aura_halo.scale = Vector2(2.8 * pulse, 2.8 * pulse)
		_aura_halo.modulate = Color("#ffd970", 0.48 + sin(anim_time * 4.4) * 0.12)
	else:
		_aura_halo.scale = Vector2(1.9 * pulse, 1.9 * pulse)
		_aura_halo.modulate = Color("#ffd970", 0.30 + sin(anim_time * 4.4) * 0.08)

# A press just before touching down should be a buffered ground jump, not the air jump.
func _about_to_land() -> bool:
	return velocity.y > 0.0 and test_move(global_transform, Vector2(0.0, 34.0))

func _physics_process(delta: float) -> void:
	if hit_stop_frozen:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("move_up"):
			jump_buffer_timer = 0.15
		return
	anim_time += delta
	if paused:
		velocity = Vector2.ZERO
		return

	if wind_boost_timer > 0.0:
		wind_boost_timer = maxf(0.0, wind_boost_timer - delta)
		if wind_boost_timer <= 0.0:
			wind_boost_mult = 1.0

	_update_aura_visual()
	var speed_mult := 1.10 if bond_aura_active else 1.0
	var max_px := chapter_length * ChaptersData.WORLD_SCALE

	if mode == "boat":
		var dir := Input.get_axis("move_left", "move_right")
		_stroke_timer += delta
		if Input.is_action_just_pressed("move_right"):
			if _stroke_timer >= STROKE_MIN_GAP and _stroke_timer <= STROKE_MAX_GAP:
				stroke_combo = mini(stroke_combo + 1, 4)
			elif _stroke_timer < STROKE_MIN_GAP:
				stroke_combo = maxi(stroke_combo - 1, 0)
			else:
				stroke_combo = 1
			_stroke_timer = 0.0
			stroke_glide = 0.9
			emit_signal("oar_stroke", stroke_combo)
		elif _stroke_timer > STROKE_MAX_GAP + 0.4 and not Input.is_action_pressed("move_right"):
			stroke_combo = 0
		stroke_glide = maxf(0.0, stroke_glide - delta)
		if stroke_glide > 0.0 and stroke_combo >= 2 and dir <= 0.1:
			# Between rhythmic taps the boat keeps gliding instead of stopping.
			velocity.x = move_toward(velocity.x, (200.0 + 30.0 * float(stroke_combo)) * speed_mult, 320.0 * delta)
		if absf(dir) > 0.1:
			facing = 1 if dir > 0.0 else -1
			var prev_s := sin(oar_phase)
			oar_phase += delta * 4.8 * facing
			if prev_s <= 0.0 and sin(oar_phase) > 0.0:
				emit_signal("oar_pulled")
			var rhythm_mult := 1.0 + 0.08 * float(stroke_combo) if dir > 0.0 else 1.0
			velocity.x = move_toward(velocity.x, dir * 245.0 * speed_mult * rhythm_mult * (1.0 + maxf(0.0, sin(oar_phase)) * 0.35), 420.0 * delta)
		elif not (stroke_glide > 0.0 and stroke_combo >= 2):
			velocity.x = move_toward(velocity.x, 0.0, 180.0 * delta)

		# Wave-Hop / Oar Burst on jump or move_up (including buffered press across hit-stop) when on/near water
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("move_up"):
			jump_buffer_timer = 0.15
		else:
			jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
		if jump_buffer_timer > 0.0 and boat_hop_y >= -4.0:
			jump_buffer_timer = 0.0
			boat_hop_vy = -440.0
			boat_hop_y = minf(boat_hop_y, -1.0)
			if absf(dir) > 0.1:
				velocity.x = dir * maxf(absf(velocity.x), 305.0 * speed_mult)
			else:
				velocity.x += float(facing) * 110.0 * speed_mult
			emit_signal("jumped")

		if boat_hop_y < 0.0 or boat_hop_vy < 0.0:
			boat_hop_vy += 1100.0 * delta
			boat_hop_y += boat_hop_vy * delta
			if boat_hop_y >= 0.0:
				boat_hop_y = 0.0
				boat_hop_vy = 0.0

		var sea_clearance := maxf(0.0, -boat_hop_y)
		var eff_push := external_push_x * (0.15 if sea_clearance > 18.0 else 1.0)
		position.x = clampf(position.x + (velocity.x + eff_push) * delta, 32.0, max_px)
		var wave_y := sin(position.x * 0.015 + anim_time * 2.4) * 7.0
		position.y = ChaptersData.GROUND_BASE_Y - 10.0 + wave_y + boat_hop_y
		visual_root.scale.x = facing
		if boat_sprite:
			var hop_tilt := clampf(boat_hop_vy * 0.00035 * float(facing), -0.18, 0.18) if sea_clearance > 1.0 else 0.0
			boat_sprite.rotation = cos(position.x * 0.015 + anim_time * 2.4) * 0.04 + (sin(oar_phase) * 0.025 * float(facing) if absf(dir) > 0.1 else 0.0) + hop_tilt
			boat_sprite.position.y = -48.0 + (absf(sin(oar_phase)) * -1.5 if absf(dir) > 0.1 else 0.0)
		return

	if mode == "balloon":
		var v_in := Input.get_axis("move_down", "move_up")
		if Input.is_action_pressed("jump") and not Input.is_action_pressed("move_down"):
			v_in = 1.0
		altitude = clampf(altitude + (v_in * 0.32 + external_lift - 0.04) * delta, 0.08, 0.95)
		var wind_vx := 0.0 if altitude < 0.34 else (-85.0 if altitude < 0.64 else 310.0)
		var boost_mult := wind_boost_mult if wind_boost_timer > 0.0 else 1.0
		var eff_wind := wind_vx * (speed_mult if wind_vx > 0.0 else 1.0)
		if wind_boost_timer > 0.0:
			eff_wind = (wind_vx * speed_mult * boost_mult) if wind_vx > 0.0 else (wind_vx + 160.0)
		var h_in := Input.get_axis("move_left", "move_right")
		velocity.x = move_toward(velocity.x, eff_wind + h_in * 115.0 * speed_mult * boost_mult, 260.0 * boost_mult * delta)
		position.x = clampf(position.x + velocity.x * delta, 64.0, max_px)
		var target_y := ChaptersData.ground_pixel_y(chapter_id, get_progress_x()) - (130.0 + altitude * 310.0)
		position.y = lerpf(position.y, target_y, 5.0 * delta)
		if balloon_sprite:
			balloon_sprite.rotation = sin(anim_time * 1.4) * 0.03
		return

	# True Godot CharacterBody2D platforming physics!
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		coyote_timer = maxf(0.0, coyote_timer - delta)
	else:
		coyote_timer = 0.15
		air_jumps_left = 1

	var jump_pressed_now := Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("move_up")
	if jump_pressed_now:
		jump_buffer_timer = 0.15
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	var dir := Input.get_axis("move_left", "move_right")
	if absf(dir) > 0.1:
		facing = 1 if dir > 0.0 else -1

	var target_vx := dir * SPEED * speed_mult + external_push_x
	var accel := 1650.0 if is_on_floor() else 900.0
	velocity.x = move_toward(velocity.x, target_vx, accel * delta)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		if absf(dir) > 0.1 and absf(velocity.x) < 280.0 * speed_mult and absf(external_push_x) < 10.0:
			velocity.x = dir * 280.0 * speed_mult
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		_stretch_t = 0.12
		_spawn_dust(-1.0)
		emit_signal("jumped")
	elif jump_pressed_now and double_jump_enabled and air_jumps_left > 0 and not is_on_floor() and coyote_timer <= 0.0 and not _about_to_land():
		air_jumps_left -= 1
		velocity.y = DOUBLE_JUMP_VELOCITY
		if absf(dir) > 0.1:
			velocity.x = dir * maxf(absf(velocity.x), 260.0 * speed_mult)
		jump_buffer_timer = 0.0
		_stretch_t = 0.10
		emit_signal("double_jumped")

	move_and_slide()
	_ledge_assist(dir)
	position.x = clampf(position.x, 24.0, max_px)

	# Landing squash: stronger after a long fall.
	if not is_on_floor():
		_was_airborne = true
		_air_peak_vy = maxf(_air_peak_vy, velocity.y)
	elif _was_airborne:
		_was_airborne = false
		if _air_peak_vy > 380.0:
			_squash_t = 0.14
			_spawn_dust(0.0)
		_air_peak_vy = 0.0
	_squash_t = maxf(0.0, _squash_t - delta)
	_stretch_t = maxf(0.0, _stretch_t - delta)
	_dust_cd = maxf(0.0, _dust_cd - delta)
	var sq := _squash_t / 0.14
	var st := _stretch_t / 0.12
	# Turning: the body flips over ~0.12 s instead of snapping; a hard reversal at speed kicks up dust.
	var face_f := float(facing)
	if signf(_vis_face) != signf(face_f) and absf(velocity.x) > 160.0 and is_on_floor() and _dust_cd <= 0.0:
		_spawn_dust(-face_f)
	_vis_face = move_toward(_vis_face, face_f, delta * 16.0)
	var face_scale := signf(_vis_face) * maxf(0.25, absf(_vis_face)) if _vis_face != 0.0 else face_f * 0.25
	# Lean into acceleration and speed.
	var accel_x := (velocity.x - _prev_vx) / maxf(delta, 0.001)
	_prev_vx = velocity.x
	var lean_target := clampf(velocity.x / SPEED, -1.2, 1.2) * 0.05 + clampf(accel_x * 0.00004, -0.06, 0.06)
	_lean = lerpf(_lean, lean_target if is_on_floor() else lean_target * 0.4, 10.0 * delta)
	# Animate Oddmar multi-part rig
	visual_root.scale = Vector2(face_scale * (1.0 + 0.10 * sq - 0.07 * st), 1.0 - 0.12 * sq + 0.10 * st)
	visual_root.rotation = _lean
	if mode == "train" and is_on_floor():
		visual_root.position.y = sin(anim_time * 11.5) * 1.0
	else:
		visual_root.position.y = 0.0
	var moving := absf(velocity.x) > 15.0
	var airborne := not is_on_floor()
	if moving and not airborne:
		walk_cycle += delta * (absf(velocity.x) * 0.042)
		step_accum += absf(velocity.x) * delta
		if step_accum > 88.0:
			step_accum = 0.0
			emit_signal("footstep")
	var bob_y := (absf(sin(walk_cycle * 2.0)) * -3.5) if (moving and not airborne) else ((-2.0 if velocity.y < 0.0 else 1.5) if airborne else sin(anim_time * 2.2) * 1.4)
	if leg_front and leg_back:
		var stride := clampf(absf(velocity.x) / SPEED, 0.35, 1.0) * 0.6
		if moving and not airborne:
			var swing := sin(walk_cycle) * stride
			leg_front.rotation = swing
			leg_back.rotation = -swing
		elif airborne:
			# Tuck the legs while rising, reach down when falling.
			var tuck := -0.55 if velocity.y < 0.0 else 0.15
			leg_front.rotation = lerpf(leg_front.rotation, tuck, 14.0 * delta)
			if velocity.y >= 0.0:
				leg_front.rotation = maxf(leg_front.rotation, 0.05)
			leg_back.rotation = lerpf(leg_back.rotation, 0.45 if velocity.y < 0.0 else -0.1, 12.0 * delta)
		else:
			leg_front.rotation = lerpf(leg_front.rotation, 0.0, 10.0 * delta)
			leg_back.rotation = lerpf(leg_back.rotation, 0.0, 10.0 * delta)
	if torso:
		# Gentle breathing while standing.
		torso.position.y = TORSO_BASE_Y + bob_y + ((sin(anim_time * 2.1) * 0.8) if not moving and not airborne else 0.0)
		torso.rotation = lerpf(torso.rotation, (0.04 if moving else 0.0) + clampf(velocity.y * 0.00012, -0.06, 0.06), 12.0 * delta)
	if head:
		head.position.y = HEAD_BASE_Y + bob_y * 0.9
		var target_head_rot := (0.04 + sin(walk_cycle * 2.0 - 0.5) * 0.045) if (moving and not airborne) else (clampf(velocity.y * 0.00018, -0.08, 0.08) if airborne else sin(anim_time * 2.0) * 0.025)
		# Standing still for a while: she looks around (down at Poyraz, up at the sky).
		if not moving and not airborne:
			_idle_look_t += delta
			if _idle_look_t > 3.0:
				target_head_rot += 0.10 * sin((_idle_look_t - 3.0) * 0.9)
		else:
			_idle_look_t = 0.0
		head.rotation = lerpf(head.rotation, target_head_rot, 14.0 * delta)
	if scarf:
		scarf.position.y = SCARF_BASE_Y + bob_y * 0.9
		var train_breeze := (0.12 + sin(anim_time * 9.0) * 0.06) if mode == "train" else 0.0
		var scarf_target := ((0.22 + sin(anim_time * 7.5) * 0.12) if moving else (clampf(velocity.y * 0.0005, -0.10, 0.35) + sin(anim_time * 5.0) * 0.08 if airborne else 0.05 + sin(anim_time * 3.0) * 0.05)) + train_breeze
		# Spring: the scarf trails behind changes of speed and settles with a little overshoot.
		_scarf_vel += ((scarf_target + absf(accel_x) * 0.00003) - _scarf_ang) * 90.0 * delta
		_scarf_vel *= exp(-7.0 * delta)
		_scarf_ang += _scarf_vel * delta
		scarf.rotation = _scarf_ang
	if arm:
		arm.position.y = ARM_BASE_Y + bob_y * 0.85
		var target_arm_rot := (-0.08 + sin(walk_cycle) * 0.18) if (moving and not airborne) else ((-0.22 if velocity.y < 0.0 else 0.14) if airborne else sin(anim_time * 2.2) * 0.04)
		# Raised lantern: the arm lifts the lantern high in front of her.
		_raise_t = move_toward(_raise_t, 1.0 if lantern_raised else 0.0, delta * 5.0)
		target_arm_rot = lerpf(target_arm_rot, -0.95 + sin(anim_time * 2.4) * 0.04, _raise_t)
		arm.rotation = lerpf(arm.rotation, target_arm_rot, 14.0 * delta)
		if lantern:
			var lantern_pendulum := (sin(walk_cycle - 0.55) * 0.14) if (moving and not airborne) else (clampf(-velocity.x * 0.0004 * float(facing), -0.20, 0.20) if airborne else sin(anim_time * 2.6) * 0.05)
			lantern.rotation = -arm.rotation + lantern_pendulum
	elif lantern:
		lantern.rotation = sin(walk_cycle) * 0.18 if moving else sin(anim_time * 2.8) * 0.06

# Ledge assist (adapted from GDQuest's Ledge state): if Eylül jumps against a ledge and her
# feet are just below its top, lift her onto it instead of letting her slide down.
# Makes near-miss jumps forgiving on touch screens.
func _ledge_assist(dir: float) -> void:
	if is_on_floor() or not is_on_wall() or absf(dir) < 0.1 or velocity.y < -180.0:
		return
	var side := 1.0 if dir > 0.0 else -1.0
	for lift in [10.0, 20.0, 30.0]:
		var t := global_transform.translated(Vector2(0.0, -lift))
		if not test_move(t, Vector2(side * 6.0, 0.0)):
			position.y -= lift
			position.x += side * 6.0
			velocity.y = minf(velocity.y, 0.0)
			return

# Lowered lantern: small warm glow. Raised: wide bright light that reveals hidden things.
func set_lantern_raised(v: bool) -> void:
	lantern_raised = v
	if lantern_glow != null and is_instance_valid(lantern_glow):
		var tw := create_tween().set_parallel(true)
		tw.tween_property(lantern_glow, "energy", (1.65 if bond_aura_active else 1.15) if v else (0.95 if bond_aura_active else 0.6), 0.35)
		tw.tween_property(lantern_glow, "texture_scale", (3.35 if bond_aura_active else 2.6) if v else (1.9 if bond_aura_active else 1.5), 0.35)

# Little dust puff at her feet (jump take-off, hard landing, skid).
func _spawn_dust(dirx: float) -> void:
	_dust_cd = 0.25
	var w := get_parent()
	if w == null or not w.has_method("_spawn_one_shot_burst"):
		return
	w._spawn_one_shot_burst(global_position + Vector2(dirx * 10.0, -4.0), Color("#d9c3a0"), 7)
