class_name PoyrazCompanion
extends Node2D

var chapter_id: String = "zeytinlik"
var mode: String = "walk"
var facing: int = 1
var vel_x: float = 0.0
var walk_cycle: float = 0.0
var bark_timer: float = 0.0
var jump_offset: float = 0.0
var dash_target_x: float = -1.0
var dig_target_x: float = -1.0
var dig_timer: float = 0.0
var idle_time: float = 0.0
var move_blend: float = 0.0
var vault_y: float = 0.0
var vault_vy: float = 0.0
var vault_cd: float = 0.0
var recoil_cd: float = 0.0
var _bob_y: float = 0.0
var _land_squash: float = 0.0
var _vaulted_hazards: Dictionary = {}

var visual_root: Node2D
var aura_halo: Sprite2D
var bond_aura_active: bool = false
var dog_mesh: MeshInstance2D
var dog_mat: ShaderMaterial
var shadow_poly: Polygon2D

func _ready() -> void:
	shadow_poly = Polygon2D.new()
	var spts := PackedVector2Array()
	for k in range(16):
		var a := float(k) / 16.0 * TAU
		spts.append(Vector2(cos(a) * 42.0, sin(a) * 9.0))
	shadow_poly.polygon = spts
	shadow_poly.color = Color(0.05, 0.03, 0.02, 0.38)
	shadow_poly.position = Vector2(0, 2.0)
	add_child(shadow_poly)

	visual_root = Node2D.new()
	add_child(visual_root)

	var tex: Texture2D = load("res://assets/ch1/poyraz_hero.png")
	var w := float(tex.get_width())
	var h := float(tex.get_height())

	# Subdivided 12x10 grid so tail, 4 legs, and chest bend smoothly on one cohesive sprite
	var cols := 12
	var rows := 10
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()

	for r in range(rows):
		var v0 := float(r) / float(rows)
		var v1 := float(r + 1) / float(rows)
		var y0 := -h * (1.0 - v0)
		var y1 := -h * (1.0 - v1)
		for c in range(cols):
			var u0 := float(c) / float(cols)
			var u1 := float(c + 1) / float(cols)
			var x0 := (u0 - 0.5) * w
			var x1 := (u1 - 0.5) * w

			verts.append(Vector2(x0, y0)); uvs.append(Vector2(u0, v0))
			verts.append(Vector2(x1, y0)); uvs.append(Vector2(u1, v0))
			verts.append(Vector2(x1, y1)); uvs.append(Vector2(u1, v1))

			verts.append(Vector2(x0, y0)); uvs.append(Vector2(u0, v0))
			verts.append(Vector2(x1, y1)); uvs.append(Vector2(u1, v1))
			verts.append(Vector2(x0, y1)); uvs.append(Vector2(u0, v1))

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var amesh := ArrayMesh.new()
	amesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float walk_phase = 0.0;
uniform float move_blend = 0.0;
uniform float wag_amp = 0.25;
void vertex() {
	float tail_m = (1.0 - smoothstep(0.18, 0.36, UV.x)) * (1.0 - smoothstep(0.32, 0.54, UV.y));
	VERTEX.y += sin(TIME * 7.5 + wag_amp * 4.0) * (18.0 + wag_amp * 22.0) * tail_m;
	VERTEX.x += cos(TIME * 7.5) * (10.0 + wag_amp * 14.0) * tail_m;

	float leg_m = smoothstep(0.56, 0.92, UV.y);
	float front_side = smoothstep(0.42, 0.58, UV.x) * 2.0 - 1.0;
	VERTEX.x += sin(walk_phase) * 34.0 * move_blend * leg_m * front_side;
	VERTEX.y -= max(0.0, cos(walk_phase * front_side)) * 18.0 * move_blend * leg_m;

	float head_m = smoothstep(0.45, 0.72, UV.x) * (1.0 - smoothstep(0.45, 0.75, UV.y));
	VERTEX.y += sin(TIME * 3.0) * (6.0 * (1.0 - move_blend * 0.4)) * head_m;
}
"""
	dog_mat = ShaderMaterial.new()
	dog_mat.shader = sh

	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.9, 0.65, 1.0))
	grad.set_color(1, Color(1.0, 0.9, 0.65, 0.0))
	grad.add_point(0.5, Color(1.0, 0.9, 0.65, 0.28))
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(0.5, 0.0)
	gtex.width = 128
	gtex.height = 128

	aura_halo = Sprite2D.new()
	aura_halo.name = "BondAuraHalo"
	aura_halo.texture = gtex
	var amat := CanvasItemMaterial.new()
	amat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	aura_halo.material = amat
	aura_halo.z_index = -1
	aura_halo.position = Vector2(0.0, -38.0)
	aura_halo.scale = Vector2(1.45, 1.15)
	aura_halo.modulate = Color("#ffd970", 0.5)
	aura_halo.visible = false
	visual_root.add_child(aura_halo)

	dog_mesh = MeshInstance2D.new()
	dog_mesh.mesh = amesh
	dog_mesh.texture = tex
	dog_mesh.material = dog_mat
	dog_mesh.scale = Vector2(0.175, 0.175)
	dog_mesh.position = Vector2(0, 4.0)
	visual_root.add_child(dog_mesh)

func set_bond_aura(active: bool) -> void:
	bond_aura_active = active
	if aura_halo != null and is_instance_valid(aura_halo):
		aura_halo.visible = active and visible

func set_bond_level(bond_val: float) -> void:
	set_bond_aura(bond_val >= 75.0)

func setup_chapter(ch: Dictionary, start_pos: Vector2) -> void:
	chapter_id = String(ch["id"])
	mode = String(ch["mode"])
	visible = (mode != "boat" and mode != "balloon")
	global_position = start_pos + Vector2(-82, 0)
	dash_target_x = -1.0
	dig_target_x = -1.0
	dig_timer = 0.0
	bark_timer = 0.0
	jump_offset = 0.0
	vault_y = 0.0
	vault_vy = 0.0
	vault_cd = 0.0
	recoil_cd = 0.0
	_bob_y = 0.0
	_land_squash = 0.0
	_vaulted_hazards.clear()
	move_blend = 0.0
	if aura_halo != null and is_instance_valid(aura_halo):
		aura_halo.visible = bond_aura_active and visible

func dash_clear(target_px: float) -> void:
	if not visible:
		return
	dash_target_x = target_px
	bark_timer = 0.85
	jump_offset = -38.0

func bark() -> void:
	if not visible:
		return
	bark_timer = 0.5
	jump_offset = -24.0

func dig_at(target_px) -> void:
	if not visible:
		return
	dig_target_x = target_px.x if target_px is Vector2 else float(target_px)
	dig_timer = 0.0
	bark_timer = 0.75
	jump_offset = -16.0

func update_companion(delta: float, defne: DefneController, world: Node = null) -> void:
	if not visible:
		return
	idle_time += delta
	bark_timer = maxf(0.0, bark_timer - delta)
	dig_timer = maxf(0.0, dig_timer - delta)
	vault_cd = maxf(0.0, vault_cd - delta)
	recoil_cd = maxf(0.0, recoil_cd - delta)
	_land_squash = maxf(0.0, _land_squash - delta * 6.5)
	jump_offset = move_toward(jump_offset, 0.0, 180.0 * delta)

	var defne_gy := ChaptersData.ground_pixel_y(chapter_id, defne.position.x / ChaptersData.WORLD_SCALE)
	var defne_on_elevated := (world != null and defne.is_on_floor() and defne.position.y < defne_gy - 18.0)
	var follow_offset := 42.0 if defne_on_elevated else 82.0
	var target_x := defne.position.x - float(defne.facing) * follow_offset
	var max_spd := 290.0
	if dash_target_x > 0.0:
		target_x = dash_target_x
		max_spd = 480.0
		if absf(target_x - position.x) < 28.0:
			dash_target_x = -1.0
	elif dig_target_x > 0.0:
		target_x = dig_target_x
		max_spd = 460.0
		if absf(target_x - position.x) < 24.0:
			dig_target_x = -1.0
			dig_timer = 0.55
			bark_timer = 0.65
			jump_offset = -12.0

	var diff := target_x - position.x
	if absf(diff) > 12.0:
		vel_x = clampf(diff * 4.0, -max_spd, max_spd)
		position.x += vel_x * delta
		facing = 1 if vel_x >= 0.0 else -1
		walk_cycle += delta * (8.5 + absf(vel_x) * 0.03)
	else:
		vel_x = move_toward(vel_x, 0.0, 600.0 * delta)

	# Interactive world awareness: vault hazards, leap ravines, follow onto ledges, recoil from boulders
	var ch_dict: Dictionary = {}
	if world != null and world.get("chapter") is Dictionary:
		ch_dict = world.get("chapter")
	var base_gy := ChaptersData.ground_pixel_y(chapter_id, position.x / ChaptersData.WORLD_SCALE)
	if defne_on_elevated and absf(position.x - defne.position.x) < 78.0:
		base_gy = defne.position.y

	if world != null and dash_target_x < 0.0:
		var hz_nodes = world.get("hazard_nodes")
		var hz_meta = world.get("hazard_meta")
		if hz_nodes is Dictionary:
			for hid in hz_nodes.keys():
				var hn = hz_nodes[hid]
				if hn == null or not is_instance_valid(hn) or not (hn is Node2D):
					continue
				var hn2 := hn as Node2D
				if not hn2.visible:
					_vaulted_hazards.erase(hid)
					continue
				var hdx := hn2.position.x - position.x
				var abs_dx := absf(hdx)
				if abs_dx > 130.0 or absf(vel_x) > 40.0:
					_vaulted_hazards.erase(hid)
				var h_kind := ""
				if hz_meta is Dictionary and hz_meta.has(hid):
					h_kind = String(hz_meta[hid].get("kind", ""))
				if h_kind == "rolling_stone" and abs_dx < 34.0 and vault_y > -28.0 and recoil_cd <= 0.0:
					recoil_cd = 1.4
					var push_dir := -1.0 if hdx >= 0.0 else 1.0
					position.x += push_dir * 48.0
					vault_vy = -260.0
					bark()
					if Audio != null and Audio.has_method("play_bark"):
						Audio.play_bark()
				elif h_kind != "rolling_stone" and vault_y >= -2.0 and vault_cd <= 0.0 and not _vaulted_hazards.has(hid):
					if (abs_dx <= 105.0 and signf(hdx) == float(facing)) or (abs_dx <= 52.0 and absf(vel_x) > 18.0):
						vault_vy = -340.0
						vault_cd = 0.80
						_vaulted_hazards[hid] = true

		var gaps = ch_dict.get("gaps", [])
		if gaps is Array and vault_y >= -2.0 and vault_cd <= 0.0:
			var px_u := position.x / ChaptersData.WORLD_SCALE
			var ahead_u := (position.x + 42.0 * float(facing)) / ChaptersData.WORLD_SCALE
			for g in gaps:
				if g is Dictionary:
					var gs := float(g.get("x_start", 0.0))
					var ge := float(g.get("x_end", 0.0))
					if (px_u >= gs - 0.35 and px_u <= ge + 0.35) or (absf(vel_x) > 15.0 and ahead_u >= gs - 0.25 and ahead_u <= ge + 0.25):
						vault_vy = -375.0
						vault_cd = 0.75
						break

	if vault_y < 0.0 or vault_vy < 0.0:
		vault_vy += 1950.0 * delta
		vault_y += vault_vy * delta
		if vault_y >= 0.0:
			if vault_vy > 120.0:
				_land_squash = 1.0
			vault_y = 0.0
			vault_vy = 0.0
		else:
			vault_y = clampf(vault_y, -110.0, 0.0)

	position.y = lerpf(position.y, base_gy + jump_offset, 14.0 * delta)

	var moving := absf(vel_x) > 16.0
	if moving:
		move_blend = move_toward(move_blend, 1.0, 6.0 * delta)
		_bob_y = -absf(sin(walk_cycle)) * 4.5
		visual_root.rotation = lerpf(visual_root.rotation, -0.04 if dash_target_x > 0.0 else (-0.12 if vault_y < -8.0 else 0.02 * sin(walk_cycle)), 10.0 * delta)
	elif dig_timer > 0.0:
		walk_cycle += delta * 24.0
		move_blend = move_toward(move_blend, 0.85, 10.0 * delta)
		_bob_y = absf(sin(walk_cycle * 0.5)) * 2.2
		visual_root.rotation = lerpf(visual_root.rotation, 0.24 + sin(dig_timer * 34.0) * 0.14, 14.0 * delta)
	else:
		move_blend = move_toward(move_blend, 0.0, 6.0 * delta)
		_bob_y = lerpf(_bob_y, 0.0, 12.0 * delta)
		visual_root.rotation = lerpf(visual_root.rotation, sin(bark_timer * 20.0) * 0.06 if bark_timer > 0.0 else 0.0, 10.0 * delta)

	visual_root.position.y = _bob_y + vault_y

	if shadow_poly != null and is_instance_valid(shadow_poly):
		var sh_scale := clampf(1.0 + vault_y / 140.0, 0.42, 1.0)
		shadow_poly.scale = Vector2(sh_scale, sh_scale)
		shadow_poly.color.a = clampf(0.38 * sh_scale, 0.12, 0.38)

	var target_scale_y := 1.0 - _land_squash * 0.14
	var target_scale_x := float(facing) * (1.0 + _land_squash * 0.10)
	if bark_timer > 0.0 and _land_squash <= 0.1:
		target_scale_y = 1.06
	visual_root.scale.x = lerpf(visual_root.scale.x, target_scale_x, 16.0 * delta) if signf(visual_root.scale.x) == float(facing) else target_scale_x
	visual_root.scale.y = lerpf(visual_root.scale.y, target_scale_y, 16.0 * delta)

	if dog_mat:
		dog_mat.set_shader_parameter("walk_phase", walk_cycle)
		dog_mat.set_shader_parameter("move_blend", move_blend)
		dog_mat.set_shader_parameter("wag_amp", 0.95 if (bark_timer > 0.0 or dig_timer > 0.0) else 0.28)
	if aura_halo != null and is_instance_valid(aura_halo):
		aura_halo.visible = bond_aura_active and visible
		if aura_halo.visible:
			var pulse := 1.0 + sin(idle_time * 3.8) * 0.08
			aura_halo.scale = Vector2(1.45 * pulse, 1.15 * pulse)
			aura_halo.modulate = Color("#ffd970", 0.44 + sin(idle_time * 4.5) * 0.12)
