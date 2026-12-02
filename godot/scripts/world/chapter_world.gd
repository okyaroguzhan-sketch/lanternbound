class_name ChapterWorld
extends Node2D

signal moment_reached(moment_id: String)
signal collectible_picked(col_id: String, kind: String)
signal hazard_hit(hz_id: String, kind: String)
signal encounter_triggered(enc: Dictionary)
signal risk_shrine_claimed(shrine_id: String, bounty: int)
signal relic_picked(relic_id: String)

var chapter: Dictionary = {}
var defne: DefneController
var poyraz: PoyrazCompanion
var camera: Camera2D

var bg_canvas: CanvasLayer
var vignette_canvas: CanvasLayer
var bg_strip: Node2D
var mid_strip: Node2D
var cloud_nodes: Array[Sprite2D] = []
var sunbeams: Array[Dictionary] = []
var flicker_lights: Array[Dictionary] = []
var bg_tile_w: float = 1540.0
var mid_tile_w: float = 1350.0

var sea_wave_front: Array[Sprite2D] = []
var sea_wave_mid: Array[Sprite2D] = []
var fish_actors: Array[Dictionary] = []
var train_sleepers: Array[Polygon2D] = []
var train_poles: Array[Node2D] = []
var _train_track_min_x: float = -700.0
var _train_track_max_x: float = 11000.0
var _train_scroll_offset: float = 0.0

var hazard_nodes: Dictionary = {}
var hazard_meta: Dictionary = {}
var collectible_nodes: Dictionary = {}
var relic_nodes: Dictionary = {}
signal trail_spark(done: bool)
var trails: Array = []
var house_nodes: Dictionary = {}
var encounter_nodes: Dictionary = {}
# Sneakable shadows: {eid: {"sprite": Sprite2D, "period": float, "open": float}}.
# While a shadow's eyes are closed Defne can slip past it if she keeps walking.
var sneak_encounters: Dictionary = {}
# Foreground props (z >= 10) that turn see-through when Defne walks behind them.
var fg_occluders: Array[Sprite2D] = []
var moment_visuals: Dictionary = {}

# M3 world state
var checkpoint_nodes: Dictionary = {}
var switch_nodes: Dictionary = {}
var gate_nodes: Dictionary = {}
var thermal_nodes: Array[Dictionary] = []
var shelter_nodes: Array[Dictionary] = []
var debris_nodes: Array[Dictionary] = []
var steam_vent_nodes: Array[Dictionary] = []
var patrol_hazards: Array[Dictionary] = []
var current_zones: Array[Dictionary] = []
var tunnel_zones: Array[Dictionary] = []
var crumble_bridges: Array[Dictionary] = []
var risk_shrine_nodes: Dictionary = {}
var ritual_lantern_visuals: Dictionary = {}
var sky_gate_nodes: Array[Dictionary] = []
var rotating_gears: Array[Dictionary] = []
var camera_zones: Array[Dictionary] = []
var _base_cam_zoom: Vector2 = Vector2.ONE

var _lodos_cfg: Dictionary = {}
var _lodos_timer: float = 0.0
var _lodos_state: Dictionary = {"active": false, "warning": false, "push_dir": -1.0, "sheltered": false}
var _lodos_layer: CanvasLayer
var _lodos_streaks: Node2D
var _lodos_streaks_list: Array[Line2D] = []

var _tunnel_layer: CanvasLayer
var _tunnel_rect: ColorRect
var _tunnel_warmth: float = 100.0
var _tunnel_blend: float = 0.0

var _creeping_shadow: float = 0.0
var _ritual_order: Array = []
var _ritual_step: int = 0
var _phase2_active: bool = false
var _phase2_overlay: ColorRect
var _dolphin_chain_count: int = 0
var _dolphin_chain_timer: float = 0.0
var _steam_ticked_this_frame: bool = false
var _patrols_ticked_this_frame: bool = false
var _patrols_ticked_frame: int = -1

var canvas_mod: CanvasModulate
var lantern_ledges: Array = []
# Raised lantern: reveals hidden planks, makes light-shy thorns shrink back, shows lantern-only relics.
var lantern_raised := true
# Platforms that appear only while a switch is active (Poyraz holding a rope).
var switch_ledges: Array = []
# Short camera "look" at a point (e.g. the gate a switch opened), then back to Defne.
var _cam_focus_x: float = 0.0
var _cam_focus_t: float = 0.0
var _chase_root: Node2D = null
var shake_timer: float = 0.0
var hit_stop_timer: float = 0.0
var festival_level: int = 0
var festival_lantern_total: int = 4
var time_sec: float = 0.0

var _wind_shader: Shader
var _flame_shader: Shader
var _grass_shader: Shader
var _ochre_shader: Shader
var _storm_stone_shader: Shader
var _rail_ballast_shader: Shader
var _cobble_shader: Shader
var _tunnel_mask_shader: Shader
var _sea_water_shader: Shader
var _light_tex: Texture2D

func _ensure_shaders() -> void:
	if _wind_shader == null:
		_wind_shader = Shader.new()
		_wind_shader.code = """
shader_type canvas_item;
uniform float amp = 12.0;
uniform float speed = 1.65;
uniform float phase = 0.0;
void vertex() {
	float bend = clamp(1.0 - UV.y, 0.0, 1.0);
	VERTEX.x += sin(TIME * speed + phase + UV.y * 2.2) * amp * bend * bend;
}
"""
	if _flame_shader == null:
		_flame_shader = Shader.new()
		_flame_shader.code = """
shader_type canvas_item;
uniform float amp = 7.5;
uniform float phase = 0.0;
void vertex() {
	float top = clamp(1.0 - UV.y, 0.0, 1.0);
	float mask = smoothstep(0.30, 0.85, top);
	VERTEX.x += sin(TIME * 6.5 + phase + UV.y * 6.0) * amp * mask;
	VERTEX.y += cos(TIME * 8.2 + phase) * (amp * 0.45) * mask;
}
"""
	if _grass_shader == null:
		_grass_shader = Shader.new()
		_grass_shader.code = """
shader_type canvas_item;
uniform float amp = 5.5;
void vertex() {
	float top_mask = 1.0 - smoothstep(0.16, 0.36, UV.y);
	VERTEX.x += sin(TIME * 2.2 + VERTEX.x * 0.028) * amp * top_mask;
}
"""
	if _ochre_shader == null:
		_ochre_shader = Shader.new()
		_ochre_shader.code = """
shader_type canvas_item;
uniform float amp = 3.0;
void vertex() {
	float top_mask = 1.0 - smoothstep(0.16, 0.30, UV.y);
	VERTEX.x += sin(TIME * 1.75 + VERTEX.x * 0.022) * amp * top_mask;
}
"""
	if _sea_water_shader == null:
		_sea_water_shader = Shader.new()
		_sea_water_shader.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	float depth = clamp(uv.y, 0.0, 1.0);
	vec3 shallow = vec3(0.09, 0.48, 0.56);
	vec3 deep = vec3(0.03, 0.18, 0.25);
	vec3 col = mix(shallow, deep, pow(depth, 0.78));
	float w1 = sin(uv.x * 26.0 + TIME * 1.9 + sin(uv.y * 8.0 + TIME * 0.9));
	float w2 = cos(uv.x * 41.0 - TIME * 1.3 + uv.y * 14.0);
	float caustic = smoothstep(0.68, 0.98, 0.5 * (w1 + w2)) * (1.0 - depth * 0.65);
	col += vec3(0.14, 0.42, 0.46) * caustic;
	float surf = smoothstep(0.09, 0.0, depth + sin(uv.x * 32.0 + TIME * 2.4) * 0.022);
	col = mix(col, vec3(0.62, 0.93, 0.96), surf * 0.48);
	COLOR = vec4(col, 1.0);
}
"""
	if _storm_stone_shader == null:
		_storm_stone_shader = Shader.new()
		_storm_stone_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float wet_band = smoothstep(0.20, 0.25, UV.y) * (1.0 - smoothstep(0.27, 0.35, UV.y));
	float sheen = 0.5 + 0.5 * sin(TIME * 3.0 + UV.x * 16.0);
	tex.rgb += vec3(0.06, 0.09, 0.13) * wet_band * sheen * tex.a;
	COLOR = tex * COLOR;
}
"""
	if _rail_ballast_shader == null:
		_rail_ballast_shader = Shader.new()
		_rail_ballast_shader.code = """
shader_type canvas_item;
uniform float scroll_speed = 0.55;
void fragment() {
	vec2 suv = vec2(fract(UV.x + TIME * scroll_speed), UV.y);
	vec4 tex = texture(TEXTURE, suv);
	float rail_glint = smoothstep(0.21, 0.24, UV.y) * (1.0 - smoothstep(0.26, 0.31, UV.y));
	float shimmer = max(0.0, sin(TIME * 4.2 + suv.x * 18.0));
	tex.rgb += vec3(0.09, 0.08, 0.06) * rail_glint * shimmer * tex.a;
	COLOR = tex * COLOR;
}
"""
	if _cobble_shader == null:
		_cobble_shader = Shader.new()
		_cobble_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float rim = smoothstep(0.20, 0.25, UV.y) * (1.0 - smoothstep(0.28, 0.36, UV.y));
	float glow = 0.55 + 0.45 * sin(TIME * 1.8 + UV.x * 10.0);
	tex.rgb += vec3(0.06, 0.045, 0.02) * rim * glow * tex.a;
	COLOR = tex * COLOR;
}
"""
	if _tunnel_mask_shader == null:
		_tunnel_mask_shader = Shader.new()
		_tunnel_mask_shader.code = """
shader_type canvas_item;
uniform vec2 lantern_uv = vec2(0.5, 0.55);
uniform float cone_radius = 0.34;
uniform float aspect = 1.777;
uniform float darkness = 0.0;
void fragment() {
	vec2 d = UV - lantern_uv;
	d.x *= aspect;
	float dist = length(d);
	float mask = smoothstep(cone_radius * 0.48, cone_radius, dist);
	COLOR = vec4(0.025, 0.03, 0.055, mask * darkness * 0.92);
}
"""
	if _light_tex == null:
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		grad.add_point(0.45, Color(1.0, 1.0, 1.0, 0.38))
		var gt := GradientTexture2D.new()
		gt.gradient = grad
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		gt.width = 128
		gt.height = 128
		_light_tex = gt

static func get_chapter_preload_paths(ch: Dictionary) -> Array[String]:
	var paths: Array[String] = []
	var seen: Dictionary = {}
	var add_p := func(p: String) -> void:
		if p != "" and not seen.has(p) and ResourceLoader.exists(p):
			seen[p] = true
			paths.append(p)

	add_p.call(String(ch.get("bg", "")))
	add_p.call(String(ch.get("mid", "")))
	var gtex := String(ch.get("ground_tex", ""))
	add_p.call(gtex if gtex != "" else "res://assets/ch1/ground_tile.png")
	add_p.call("res://assets/shared/cloud_painted.png")
	add_p.call("res://assets/ch1/defne_hero.png")
	add_p.call("res://assets/ch1/poyraz_hero.png")
	add_p.call("res://assets/ch1/campfire.png")

	var mode := String(ch.get("mode", "walk"))
	if mode == "boat":
		add_p.call("res://assets/ch2/sandal_boat.png")
		add_p.call("res://assets/ch2/sea_waves_band.png")
		add_p.call("res://assets/ch2/sea_fish.png")
		add_p.call("res://assets/ch2/sea_lighthouse_buoy.png")
	elif mode == "balloon":
		add_p.call("res://assets/ch3/hero_balloon.png")
		add_p.call("res://assets/ch3/balloon_beacon.png")
	else:
		for rp in ["defne_leg.png", "defne_scarf.png", "defne_torso.png", "defne_head.png", "defne_arm.png", "defne_lantern.png"]:
			add_p.call("res://assets/ch1/rig/" + rp)
		if mode == "walk":
			add_p.call("res://assets/ch1/shrine_altar.png")
			add_p.call("res://assets/ch1/ancient_switch.png")

	for p in ch.get("props", []):
		if p is Dictionary:
			add_p.call(String((p as Dictionary).get("tex", "")))
	for l in ch.get("ledges", []):
		if l is Dictionary:
			add_p.call(String((l as Dictionary).get("tex", "res://assets/ch1/stone_wall.png")))
	for hz in ch.get("hazards", []):
		if hz is Dictionary:
			match String((hz as Dictionary).get("kind", "")):
				"bramble": add_p.call("res://assets/ch1/bramble_thorn.png")
				"bramble_patrol": add_p.call("res://assets/ch1/thorn_wisp.png")
				"rolling_stone": add_p.call("res://assets/ch1/rolling_boulder.png")
				"reef": add_p.call("res://assets/ch2/reef_rock.png")
				"wave_crest", "whirlpool": add_p.call("res://assets/ch2/sea_waves_band.png")
				"jellyfish_mine": add_p.call("res://assets/ch2/jellyfish_mine.png")
				"rock_falcon": add_p.call("res://assets/ch3/rock_falcon.png")
	for enc in ch.get("encounters", []):
		if enc is Dictionary:
			add_p.call(String((enc as Dictionary).get("sprite", "res://assets/spirits/spirit_mist.png")))
	return paths

func clear() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	cloud_nodes.clear()
	lantern_ledges.clear()
	switch_ledges.clear()
	_chase_root = null
	sunbeams.clear()
	flicker_lights.clear()
	sea_wave_front.clear()
	sea_wave_mid.clear()
	fish_actors.clear()
	train_sleepers.clear()
	train_poles.clear()
	hazard_nodes.clear()
	hazard_meta.clear()
	collectible_nodes.clear()
	relic_nodes.clear()
	trails.clear()
	house_nodes.clear()
	encounter_nodes.clear()
	sneak_encounters.clear()
	fg_occluders.clear()
	moment_visuals.clear()
	checkpoint_nodes.clear()
	switch_nodes.clear()
	gate_nodes.clear()
	thermal_nodes.clear()
	shelter_nodes.clear()
	debris_nodes.clear()
	steam_vent_nodes.clear()
	patrol_hazards.clear()
	current_zones.clear()
	tunnel_zones.clear()
	crumble_bridges.clear()
	risk_shrine_nodes.clear()
	ritual_lantern_visuals.clear()
	sky_gate_nodes.clear()
	rotating_gears.clear()
	camera_zones.clear()
	_base_cam_zoom = Vector2.ONE
	_lodos_streaks_list.clear()

	defne = null
	poyraz = null
	camera = null
	canvas_mod = null
	bg_strip = null
	mid_strip = null
	bg_canvas = null
	vignette_canvas = null
	_lodos_layer = null
	_lodos_streaks = null
	_tunnel_layer = null
	_tunnel_rect = null
	_phase2_overlay = null

	_lodos_cfg = {}
	_lodos_timer = 0.0
	_lodos_state = {"active": false, "warning": false, "push_dir": -1.0, "sheltered": false}
	_tunnel_warmth = 100.0
	_tunnel_blend = 0.0
	_creeping_shadow = 0.0
	_ritual_order = []
	_ritual_step = 0
	_phase2_active = false
	_dolphin_chain_count = 0
	_dolphin_chain_timer = 0.0
	_steam_ticked_this_frame = false
	_patrols_ticked_this_frame = false
	_patrols_ticked_frame = -1
	festival_level = 0
	festival_lantern_total = 4
	_train_scroll_offset = 0.0
	shake_timer = 0.0
	hit_stop_timer = 0.0

func _exit_tree() -> void:
	if get_tree() != null and get_tree().node_added.is_connected(_on_any_node_added):
		get_tree().node_added.disconnect(_on_any_node_added)
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_update_camera_zoom):
		vp.size_changed.disconnect(_update_camera_zoom)
	clear()

func load_chapter(ch: Dictionary) -> void:
	_ensure_shaders()
	clear()
	for rid in _reflections:
		var rn: Variant = (_reflections[rid] as Dictionary).get("node")
		if is_instance_valid(rn):
			(rn as Node).queue_free()
	_reflections.clear()
	_reflections_built = false
	chapter = ch

	var ch_id := String(ch["id"])
	var mode := String(ch["mode"])
	var length_u := float(ch["length"])
	var fl_count := 0
	for m in ch.get("moments", []):
		if String(m.get("kind", "")) == "festivalLantern":
			fl_count += 1
	festival_lantern_total = maxi(1, fl_count)
	_ritual_order = (ch.get("ritual_order", []) as Array).duplicate()
	camera_zones.clear()
	for cz in ch.get("camera_zones", []):
		if cz is Dictionary:
			camera_zones.append((cz as Dictionary).duplicate(true))

	if ch.has("lodos"):
		_lodos_cfg = (ch["lodos"] as Dictionary).duplicate()
	elif mode == "lighthouse":
		_lodos_cfg = {"period": 8.0, "warn_dur": 2.0, "active_dur": 2.6, "push_dir": -1.0}

	# Soft atmospheric tint
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = Color("#9ea6c4") if mode == "festival" else (Color("#b8c4d8") if mode == "lighthouse" else Color.WHITE)
	if ch.has("canvas_tint"):
		canvas_mod.color = ch["canvas_tint"]
	add_child(canvas_mod)

	# 1 & 2. Viewport-locked Parallax Sky + Horizon Haze + Sunbeams + Midground Hills
	_build_sky_parallax(ch)

	# 3. Ground collision polygon & UV-mapped biome terrain ribbon (or Aegean Sea)
	if mode == "boat":
		_build_sea_layers(length_u)
	else:
		_build_terrain_ribbon(ch)
		if mode == "train":
			_build_train_layers(length_u)

	# 4. One-way Stone Ledges
	for l in ch.get("ledges", []):
		_build_ledge(ch_id, l)

	# 5. Grounded & Living Props (wind sway, fire embers, lantern glow)
	for p in ch.get("props", []):
		_spawn_prop(ch_id, p)

	# 5b. Checkpoints (0 new PointLight2D!)
	for cp in ch.get("checkpoints", []):
		_spawn_checkpoint(ch_id, mode, cp)

	# 5b-2. High-Route Risk Shrines
	for rs in ch.get("risk_shrines", []):
		_spawn_risk_shrine(ch_id, rs)

	# 5c. Chapter-specific mechanics
	for sw in ch.get("switches", []):
		_spawn_switch_and_gate(ch_id, sw)
	for cur in ch.get("currents", []):
		_spawn_current(cur)
	for th in ch.get("thermals", []):
		_spawn_thermal(ch_id, th)
	for sg in ch.get("sky_gates", []):
		_spawn_sky_gate(ch_id, sg)
	for sh in ch.get("shelter_walls", []):
		_spawn_shelter(ch_id, sh)
	for dz in ch.get("debris_zones", []):
		_spawn_debris_zone(ch_id, dz)
	for sv in ch.get("steam_vents", []):
		_spawn_steam_vent(ch_id, sv)

	var tunnels: Array = ch.get("dark_tunnels", [])
	if not tunnels.is_empty():
		_build_dark_tunnels(ch_id, tunnels)

	if not _lodos_cfg.is_empty():
		_build_lodos_overlay()

	# 6. Collectibles
	for col in ch.get("collectibles", []):
		if not GameState.has_light(ch_id, String(col["id"])):
			_spawn_collectible(ch_id, col)

	# 6b. Grandpa's belongings and enterable houses
	var skey := RelicsData.stage_key(ch)
	for r in ch.get("relics", []):
		if String(r.get("house", "")) == "" and String(r.get("switch", "")) == "" and not GameState.has_relic(skey, String(r["id"])):
			_spawn_relic(ch_id, r)
			var under := String(r.get("replace", ""))
			if collectible_nodes.has(under) and is_instance_valid(collectible_nodes[under]):
				(collectible_nodes[under] as Node2D).visible = false
	for h in ch.get("houses", []):
		_spawn_house_door(ch_id, h)
	for t in ch.get("trails", []):
		_spawn_trail(ch_id, t)

	# 7. Living Hazards (static + patrolling + jumpable)
	for hz in ch.get("hazards", []):
		_spawn_hazard(ch_id, hz)

	# 8. Spirit Encounters
	for enc in ch.get("encounters", []):
		_spawn_encounter(ch_id, enc)

	# 9. Characters + Camera
	defne = DefneController.new()
	defne.z_index = 10
	add_child(defne)
	defne.setup_chapter(ch)

	poyraz = PoyrazCompanion.new()
	poyraz.z_index = 9
	add_child(poyraz)
	poyraz.setup_chapter(ch, defne.position)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.limit_bottom = 860
	# Never show past the painted world: the terrain ribbon starts at x = -10 units.
	camera.limit_left = int(-9.0 * ChaptersData.WORLD_SCALE)
	camera.limit_right = int((length_u + 15.0) * ChaptersData.WORLD_SCALE)
	var init_cam_y := (ChaptersData.GROUND_BASE_Y - 10.0 + defne.boat_hop_y) if mode == "boat" else defne.position.y
	camera.position = Vector2(defne.position.x + 130.0 * defne.facing, init_cam_y - 120.0)
	add_child(camera)
	camera.make_current()
	_update_camera_zoom()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_update_camera_zoom):
		get_viewport().size_changed.connect(_update_camera_zoom)

	# 10. Layered Foreground Atmosphere (fireflies/dust + drifting olive leaves/rain)
	var motes := CPUParticles2D.new()
	motes.amount = 42
	motes.lifetime = 3.5 if mode == "lighthouse" else 5.5
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(740, 340)
	motes.gravity = Vector2(-180, 900) if mode == "lighthouse" else Vector2(12, -20)
	motes.scale_amount_min = 3.0
	motes.scale_amount_max = 6.2
	motes.color = Color("#9eb8d9", 0.72) if mode == "lighthouse" else Color("#ffe288", 0.72)
	motes.position = Vector2(0, -110)
	motes.z_index = 25
	camera.add_child(motes)

	if mode != "lighthouse":
		var leaves := CPUParticles2D.new()
		leaves.amount = 14
		leaves.lifetime = 6.5
		leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		leaves.emission_rect_extents = Vector2(720, 260)
		leaves.direction = Vector2(-1.0, 0.35)
		leaves.spread = 22.0
		leaves.initial_velocity_min = 38.0
		leaves.initial_velocity_max = 75.0
		leaves.gravity = Vector2(-18, 12)
		leaves.angular_velocity_min = -90.0
		leaves.angular_velocity_max = 90.0
		leaves.scale_amount_min = 4.0
		leaves.scale_amount_max = 7.5
		leaves.color = Color("#e3f2b6", 0.45) if mode == "walk" else Color("#ffe0a6", 0.48)
		leaves.position = Vector2(180, -180)
		leaves.z_index = 26
		camera.add_child(leaves)

	# 11. Subtle Storybook Edge Vignette Framing (4 edge strips, zero center-screen overdraw)
	vignette_canvas = CanvasLayer.new()
	vignette_canvas.layer = 5
	add_child(vignette_canvas)
	_build_vignette_edges(vignette_canvas)

	if mode == "festival":
		_phase2_overlay = ColorRect.new()
		_phase2_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		_phase2_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_phase2_overlay.color = Color(0.28, 0.08, 0.34, 0.0)
		_phase2_overlay.visible = false
		vignette_canvas.add_child(_phase2_overlay)

func _make_edge_gradient(from_uv: Vector2, to_uv: Vector2, col_start: Color, col_end: Color, w: int, h: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, col_start)
	g.set_color(1, col_end)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_LINEAR
	gt.fill_from = from_uv
	gt.fill_to = to_uv
	gt.width = w
	gt.height = h
	return gt

func _build_vignette_edges(parent_layer: CanvasLayer) -> void:
	var edge_dark := Color(0.06, 0.035, 0.03, 0.34)
	var edge_clear := Color(0.08, 0.05, 0.04, 0.0)
	var top_tex := _make_edge_gradient(Vector2(0.5, 0.0), Vector2(0.5, 1.0), edge_dark, edge_clear, 8, 64)
	var bot_tex := _make_edge_gradient(Vector2(0.5, 1.0), Vector2(0.5, 0.0), edge_dark, edge_clear, 8, 64)
	var left_tex := _make_edge_gradient(Vector2(0.0, 0.5), Vector2(1.0, 0.5), edge_dark, edge_clear, 64, 8)
	var right_tex := _make_edge_gradient(Vector2(1.0, 0.5), Vector2(0.0, 0.5), edge_dark, edge_clear, 64, 8)

	var specs := [
		{"tex": top_tex, "al": 0.0, "at": 0.0, "ar": 1.0, "ab": 0.14},
		{"tex": bot_tex, "al": 0.0, "at": 0.86, "ar": 1.0, "ab": 1.0},
		{"tex": left_tex, "al": 0.0, "at": 0.0, "ar": 0.10, "ab": 1.0},
		{"tex": right_tex, "al": 0.90, "at": 0.0, "ar": 1.0, "ab": 1.0},
	]
	for sp_cfg in specs:
		var tr := TextureRect.new()
		tr.anchor_left = float(sp_cfg["al"])
		tr.anchor_top = float(sp_cfg["at"])
		tr.anchor_right = float(sp_cfg["ar"])
		tr.anchor_bottom = float(sp_cfg["ab"])
		tr.offset_left = 0.0
		tr.offset_top = 0.0
		tr.offset_right = 0.0
		tr.offset_bottom = 0.0
		tr.texture = sp_cfg["tex"]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent_layer.add_child(tr)

func _update_camera_zoom() -> void:
	if not is_instance_valid(camera) or not is_inside_tree():
		return
	var vp := get_viewport()
	if vp == null:
		return
	var vis_sz := vp.get_visible_rect().size
	var win_sz := DisplayServer.window_get_size()
	var is_portrait := vis_sz.y > vis_sz.x or win_sz.y > win_sz.x
	var is_compact := OS.has_feature("mobile") or vis_sz.x <= 800.0 or win_sz.x <= 800
	_base_cam_zoom = Vector2(1.15, 1.15) if (is_portrait or is_compact) else Vector2(1.0, 1.0)
	camera.zoom = _base_cam_zoom

func _build_sky_parallax(ch: Dictionary) -> void:
	bg_canvas = CanvasLayer.new()
	bg_canvas.layer = -10
	bg_canvas.follow_viewport_enabled = false
	add_child(bg_canvas)

	var grad := Gradient.new()
	grad.set_color(0, ch["sky_top"])
	grad.set_color(1, ch["sky_bot"])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 64
	gtex.height = 512

	var sky_rect := TextureRect.new()
	sky_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky_rect.texture = gtex
	sky_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_canvas.add_child(sky_rect)

	var bg_path := String(ch["bg"])
	if bg_path != "":
		var bg_tex: Texture2D = load(bg_path)
		var sc := maxf(1.12, 840.0 / float(bg_tex.get_height()))
		bg_tile_w = float(bg_tex.get_width()) * sc
		bg_strip = Node2D.new()
		var base_bg_tint: Color = ch["bg_tint"]
		if String(ch["mode"]) == "lighthouse":
			bg_strip.modulate = base_bg_tint * Color(0.68, 0.72, 0.80, 1.0)
		elif String(ch["mode"]) == "festival":
			bg_strip.modulate = base_bg_tint * Color(0.74, 0.78, 0.92, 1.0)
		else:
			bg_strip.modulate = base_bg_tint
		bg_canvas.add_child(bg_strip)
		for i in range(4):
			var sp := Sprite2D.new()
			sp.texture = bg_tex
			sp.centered = false
			sp.flip_h = (i % 2 == 1)
			sp.scale = Vector2(sc, sc)
			sp.position = Vector2(float(i) * bg_tile_w, -45.0)
			bg_strip.add_child(sp)

	# Warm Atmospheric Horizon Mist between far hills and midground (constrained band)
	var hgrad := Gradient.new()
	hgrad.set_color(0, Color(1, 0.9, 0.78, 0.0))
	hgrad.set_color(1, Color(1, 0.9, 0.78, 0.0))
	hgrad.add_point(0.52, Color(ch["sky_bot"].r, ch["sky_bot"].g, ch["sky_bot"].b, 0.24))
	var htex := GradientTexture2D.new()
	htex.gradient = hgrad
	htex.fill_from = Vector2(0.5, 0.0)
	htex.fill_to = Vector2(0.5, 1.0)
	htex.width = 64
	htex.height = 256
	var haze := TextureRect.new()
	haze.anchor_left = 0.0
	haze.anchor_right = 1.0
	haze.anchor_top = 0.22
	haze.anchor_bottom = 0.78
	haze.offset_left = 0.0
	haze.offset_top = 0.0
	haze.offset_right = 0.0
	haze.offset_bottom = 0.0
	haze.texture = htex
	haze.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_canvas.add_child(haze)

	# Diagonal Sunbeams / God Rays
	var mode := String(ch["mode"])
	var beam_col: Color = Color("#9fc4ff", 0.08) if mode == "lighthouse" else (Color("#ffcf78", 0.14) if mode != "festival" else Color("#ffd285", 0.10))
	var bgrad := Gradient.new()
	bgrad.set_color(0, Color(beam_col.r, beam_col.g, beam_col.b, 0.0))
	bgrad.set_color(1, Color(beam_col.r, beam_col.g, beam_col.b, 0.0))
	bgrad.add_point(0.5, beam_col)
	var btex := GradientTexture2D.new()
	btex.gradient = bgrad
	btex.fill_from = Vector2(0.0, 0.5)
	btex.fill_to = Vector2(1.0, 0.5)
	btex.width = 128
	btex.height = 64
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	for i in range(4):
		var ray := TextureRect.new()
		ray.texture = btex
		ray.material = add_mat
		ray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ray.size = Vector2(210.0 + float(i % 2) * 70.0, 1100.0)
		ray.position = Vector2(180.0 + float(i) * 320.0, -180.0)
		ray.rotation = deg_to_rad(-21.0)
		bg_canvas.add_child(ray)
		sunbeams.append({
			"node": ray,
			"base_a": 0.85,
			"phase": float(i) * 1.35,
		})

	var cloud_tex: Texture2D = load("res://assets/shared/cloud_painted.png")
	for i in range(6):
		var cl := Sprite2D.new()
		cl.texture = cloud_tex
		var csc := 0.44 + float(i % 3) * 0.11
		cl.scale = Vector2(csc, csc)
		cl.position = Vector2(float(i) * 460.0 + 120.0, 95.0 + float(i % 3) * 48.0)
		cl.modulate = _cloud_tint_for(ch)
		bg_canvas.add_child(cl)
		cloud_nodes.append(cl)

	var mid_path := String(ch["mid"])
	if mid_path != "":
		var mid_tex: Texture2D = load(mid_path)
		var msc := maxf(0.98, 760.0 / float(mid_tex.get_height()))
		mid_tile_w = float(mid_tex.get_width()) * msc
		mid_strip = Node2D.new()
		if String(ch["id"]) == "taskasaba":
			mid_strip.modulate = Color("#70789e")
		elif String(ch["id"]) == "fenerburnu":
			mid_strip.modulate = Color(0.72, 0.76, 0.86, 0.92)
		else:
			mid_strip.modulate = Color.WHITE
		bg_canvas.add_child(mid_strip)
		for i in range(4):
			var mh := Sprite2D.new()
			mh.texture = mid_tex
			mh.centered = false
			mh.flip_h = (i % 2 == 1)
			mh.scale = Vector2(msc, msc)
			mh.position = Vector2(float(i) * mid_tile_w, 35.0)
			mid_strip.add_child(mh)

func _compute_solid_segments(start_x: float, end_x: float, gaps: Array) -> Array[Vector2]:
	var sorted_gaps: Array = []
	for g in gaps:
		var gs := float(g.get("x_start", 0.0))
		var ge := float(g.get("x_end", 0.0))
		if ge > gs:
			sorted_gaps.append({"x_start": gs, "x_end": ge})
	sorted_gaps.sort_custom(func(a, b): return float(a["x_start"]) < float(b["x_start"]))

	var segs: Array[Vector2] = []
	var cur := start_x
	for g in sorted_gaps:
		var gs := maxf(cur, float(g["x_start"]))
		var ge := minf(end_x, float(g["x_end"]))
		if gs > cur + 0.05:
			segs.append(Vector2(cur, gs))
		cur = maxf(cur, ge)
	if end_x > cur + 0.05:
		segs.append(Vector2(cur, end_x))
	return segs

# Gaps used to show the sky straight through the ground. Give every gap a dark earthen
# ravine: shadowed walls that fade into a deep, misty bottom.
func _build_ravines(ch_id: String, gaps: Array, shader_mode: String) -> void:
	var deep := Color("#120b07")
	if shader_mode == "storm_stone":
		deep = Color("#0c1018")
	elif shader_mode == "cobble":
		deep = Color("#121018")
	for g in gaps:
		if not (g is Dictionary):
			continue
		var xa := float(g["x_start"]) * ChaptersData.WORLD_SCALE
		var xb := float(g["x_end"]) * ChaptersData.WORLD_SCALE
		var ya := ChaptersData.ground_pixel_y(ch_id, float(g["x_start"]))
		var yb := ChaptersData.ground_pixel_y(ch_id, float(g["x_end"]))
		var lip := minf(ya, yb) + 18.0
		var root := Node2D.new()
		root.z_index = 0
		add_child(root)
		# Painted ravine: warm earth fading into darkness, layered rock strata, ragged
		# soil walls with stones and hanging roots, grass overhanging the lip.
		var rng := RandomNumberGenerator.new()
		rng.seed = int(xa) * 7 + 13
		var soil := Color("#5e3a20") if shader_mode != "storm_stone" else Color("#3e4250")
		var fill := Polygon2D.new()
		fill.polygon = PackedVector2Array([Vector2(xa, lip - 10.0), Vector2(xb, lip - 10.0), Vector2(xb, 1400.0), Vector2(xa, 1400.0)])
		fill.vertex_colors = PackedColorArray([soil.darkened(0.35), soil.darkened(0.35), deep, deep])
		root.add_child(fill)
		var depth_grad := Polygon2D.new()
		depth_grad.polygon = PackedVector2Array([Vector2(xa, lip + 40.0), Vector2(xb, lip + 40.0), Vector2(xb, lip + 260.0), Vector2(xa, lip + 260.0)])
		depth_grad.vertex_colors = PackedColorArray([Color(deep, 0.0), Color(deep, 0.0), Color(deep, 1.0), Color(deep, 1.0)])
		root.add_child(depth_grad)
		# Strata bands (back wall of the ravine).
		for k in range(3):
			var sy := lip + 30.0 + float(k) * 46.0
			var band := Polygon2D.new()
			var pts := PackedVector2Array()
			var steps := 10
			for n in range(steps + 1):
				pts.append(Vector2(lerpf(xa, xb, float(n) / steps), sy + rng.randf_range(-7.0, 7.0)))
			for n in range(steps, -1, -1):
				pts.append(Vector2(lerpf(xa, xb, float(n) / steps), sy + 18.0 + rng.randf_range(-5.0, 5.0)))
			band.polygon = pts
			band.color = Color(soil.lightened(0.08 - 0.05 * k), 0.55 - 0.15 * k)
			root.add_child(band)
		# Ragged side walls covering the terrain's straight cut.
		for side in [0, 1]:
			var wx := xa if side == 0 else xb
			var dirx := 1.0 if side == 0 else -1.0
			var wy := ya if side == 0 else yb
			var wall := Polygon2D.new()
			var wp := PackedVector2Array([Vector2(wx - dirx * 6.0, wy - 4.0)])
			var yy := wy - 4.0
			while yy < wy + 330.0:
				yy += rng.randf_range(18.0, 34.0)
				wp.append(Vector2(wx + dirx * rng.randf_range(16.0, 38.0), yy))
			wp.append(Vector2(wx - dirx * 6.0, yy))
			wall.polygon = wp
			wall.vertex_colors = PackedColorArray()
			var cols := PackedColorArray()
			for q in wp:
				var t := clampf((q.y - wy) / 300.0, 0.0, 1.0)
				cols.append(soil.lerp(deep, t * 0.9))
			wall.vertex_colors = cols
			wall.z_index = 2
			root.add_child(wall)
			var rim := Line2D.new()
			for q in range(1, wp.size() - 1):
				rim.add_point(wp[q])
			rim.width = 3.0
			rim.default_color = Color(0.12, 0.07, 0.04, 0.7)
			rim.z_index = 2
			root.add_child(rim)
			# Stones bedded in the wall.
			for n in range(3):
				var st := _make_circle_poly(rng.randf_range(5.0, 9.0), Color("#8a7a66").darkened(rng.randf_range(0.0, 0.3)), 9)
				st.position = Vector2(wx + dirx * rng.randf_range(6.0, 16.0), wy + rng.randf_range(20.0, 120.0))
				st.z_index = 2
				root.add_child(st)
			# Roots dangling from the lip.
			for n in range(2):
				var root_line := Line2D.new()
				var rx := wx + dirx * rng.randf_range(10.0, 40.0)
				var ry := wy + 6.0
				var length := rng.randf_range(40.0, 90.0)
				for m in range(6):
					root_line.add_point(Vector2(rx + sin(float(m) * 1.3 + rx) * 4.0, ry + length * float(m) / 5.0))
				root_line.width = 2.5
				root_line.default_color = Color("#3b2414")
				root_line.z_index = 3
				root.add_child(root_line)
			# Grass hanging over the edge.
			var tuft := Polygon2D.new()
			var tp := PackedVector2Array()
			for n in range(7):
				var tx := wx + dirx * (float(n) * 6.0 - 4.0)
				tp.append(Vector2(tx, wy - 2.0))
				tp.append(Vector2(tx + dirx * 3.0, wy + rng.randf_range(10.0, 22.0)))
			tp.append(Vector2(wx + dirx * 40.0, wy - 2.0))
			tuft.polygon = tp
			tuft.color = Color("#5d7a2e") if shader_mode != "storm_stone" else Color("#4a5a3a")
			tuft.z_index = 3
			root.add_child(tuft)
		# Faint mist pooling at the bottom.
		var mist := Polygon2D.new()
		var my := lip + 170.0
		mist.polygon = PackedVector2Array([Vector2(xa, my), Vector2(xb, my), Vector2(xb, my + 70.0), Vector2(xa, my + 70.0)])
		mist.vertex_colors = PackedColorArray([Color("#8fa0c8", 0.0), Color("#8fa0c8", 0.0), Color("#8fa0c8", 0.25), Color("#8fa0c8", 0.25)])
		root.add_child(mist)

func _build_terrain_ribbon(ch: Dictionary) -> void:
	var ch_id := String(ch["id"])
	var mode := String(ch.get("mode", "walk"))
	var length_u := float(ch["length"])
	var tint: Color = ch["ground_tint"]
	var shader_mode := String(ch.get("ground_shader_mode", "grass"))
	var ground_tex_path := String(ch.get("ground_tex", "res://assets/ch1/ground_tile.png"))
	if ground_tex_path == "":
		ground_tex_path = "res://assets/ch1/ground_tile.png"

	var ground_tex: Texture2D = load(ground_tex_path)
	var step := 2.0
	var start_x := -10.0
	var end_x := length_u + 16.0
	var start_px := start_x * ChaptersData.WORLD_SCALE
	var segments := _compute_solid_segments(start_x, end_x, ch.get("gaps", []))
	if mode != "train":
		_build_ravines(ch_id, ch.get("gaps", []), shader_mode)

	var earth_base := Color("#24160d")
	if shader_mode == "ochre":
		earth_base = Color("#3a2114")
	elif shader_mode == "storm_stone":
		earth_base = Color("#18202c")
	elif shader_mode == "rail_ballast":
		earth_base = Color("#241b15")
	elif shader_mode == "cobble":
		earth_base = Color("#242029")

	for seg in segments:
		var seg_a := seg.x
		var seg_b := seg.y
		var pts := PackedVector2Array()
		var x := seg_a
		while x < seg_b:
			pts.append(Vector2(x * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(ch_id, x)))
			x += step
		pts.append(Vector2(seg_b * ChaptersData.WORLD_SCALE, ChaptersData.ground_pixel_y(ch_id, seg_b)))

		var body := StaticBody2D.new()
		add_child(body)
		var col_poly := CollisionPolygon2D.new()
		var poly := PackedVector2Array()
		for p in pts:
			poly.append(p)
		poly.append(Vector2(seg_b * ChaptersData.WORLD_SCALE, 1400.0))
		poly.append(Vector2(seg_a * ChaptersData.WORLD_SCALE, 1400.0))
		col_poly.polygon = poly
		body.add_child(col_poly)

		var earth_poly := PackedVector2Array()
		var lean_a := 84.0 if (mode != "train" and seg_a > start_x + 0.5) else 0.0
		var lean_b := 84.0 if (mode != "train" and seg_b < end_x - 0.5) else 0.0
		for p in pts:
			earth_poly.append(Vector2(p.x, p.y + 235.0))
		earth_poly.append(Vector2(pts[pts.size() - 1].x + lean_b, pts[pts.size() - 1].y + 299.0))
		earth_poly.append(Vector2(seg_b * ChaptersData.WORLD_SCALE + lean_b, 1400.0))
		earth_poly.append(Vector2(seg_a * ChaptersData.WORLD_SCALE - lean_a, 1400.0))
		earth_poly.append(Vector2(pts[0].x - lean_a, pts[0].y + 299.0))
		var earth_fill := Polygon2D.new()
		earth_fill.polygon = earth_poly
		earth_fill.color = earth_base.lerp(tint.darkened(0.68), 0.30)
		earth_fill.z_index = 1
		add_child(earth_fill)

		var verts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var tile_px := 760.0
		for i in range(pts.size() - 1):
			var p0 := pts[i]
			var p1 := pts[i + 1]
			var u0 := (p0.x - start_px) / tile_px
			var u1 := (p1.x - start_px) / tile_px

			var t0 := Vector2(p0.x, p0.y - 56.0)
			var t1 := Vector2(p1.x, p1.y - 56.0)
			var b0 := Vector2(p0.x, p0.y + 300.0)
			var b1 := Vector2(p1.x, p1.y + 300.0)

			verts.append(t0); uvs.append(Vector2(u0, 0.16))
			verts.append(t1); uvs.append(Vector2(u1, 0.16))
			verts.append(b1); uvs.append(Vector2(u1, 0.99))

			verts.append(t0); uvs.append(Vector2(u0, 0.16))
			verts.append(b1); uvs.append(Vector2(u1, 0.99))
			verts.append(b0); uvs.append(Vector2(u0, 0.99))

		# Where a segment meets a ravine, let the soil wall lean into the gap (a V-shaped
		# chasm with textured rock faces instead of a straight vertical cut).
		if mode != "train":
			for end_i in [0, 1]:
				var ex := seg_a if end_i == 0 else seg_b
				if ex <= start_x + 0.5 or ex >= end_x - 0.5:
					continue
				var dirx := -1.0 if end_i == 0 else 1.0
				var ep := pts[0] if end_i == 0 else pts[pts.size() - 1]
				var top := Vector2(ep.x, ep.y + 6.0)
				var bot := Vector2(ep.x, ep.y + 300.0)
				var lean := Vector2(ep.x + dirx * 84.0, ep.y + 300.0)
				var ue := (ep.x - start_px) / tile_px
				var ul := (lean.x - start_px) / tile_px
				verts.append(top); uvs.append(Vector2(ue, 0.30))
				verts.append(bot); uvs.append(Vector2(ue, 0.99))
				verts.append(lean); uvs.append(Vector2(ul, 0.99))

		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_TEX_UV] = uvs

		var amesh := ArrayMesh.new()
		amesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

		var mesh_inst := MeshInstance2D.new()
		mesh_inst.mesh = amesh
		mesh_inst.texture = ground_tex
		mesh_inst.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED if shader_mode == "rail_ballast" else CanvasItem.TEXTURE_REPEAT_MIRROR
		mesh_inst.modulate = tint
		mesh_inst.z_index = 2
		var gmat := ShaderMaterial.new()
		match shader_mode:
			"ochre":
				gmat.shader = _ochre_shader
			"storm_stone":
				gmat.shader = _storm_stone_shader
			"rail_ballast":
				gmat.shader = _rail_ballast_shader
			"cobble":
				gmat.shader = _cobble_shader
			_:
				gmat.shader = _grass_shader
		mesh_inst.material = gmat
		add_child(mesh_inst)

		var shadow_pts := PackedVector2Array()
		for p in pts:
			shadow_pts.append(Vector2(p.x, p.y + 2.0))
		var shadow_line := Line2D.new()
		shadow_line.points = shadow_pts
		shadow_line.width = 4.0
		shadow_line.default_color = Color(0.06, 0.04, 0.02, 0.24)
		shadow_line.z_index = 3
		add_child(shadow_line)

		var rim_pts := PackedVector2Array()
		for p in pts:
			rim_pts.append(Vector2(p.x, p.y - 2.0))
		var rim_line := Line2D.new()
		rim_line.name = "WalkableRimLine"
		rim_line.points = rim_pts
		rim_line.width = 2.0 if (ch_id == "fenerburnu" or ch_id == "taskasaba") else 1.5
		if ch_id == "fenerburnu":
			rim_line.default_color = Color("#bfe0ff", 0.46)
		elif ch_id == "taskasaba":
			rim_line.default_color = Color("#ffdca0", 0.50)
		else:
			rim_line.default_color = Color("#ffe8b8", 0.25)
		rim_line.z_index = 4
		add_child(rim_line)

		if mode == "train":
			for edge_x_raw in [seg_a, seg_b]:
				var edge_x := float(edge_x_raw)
				if edge_x > start_x + 0.5 and edge_x < end_x - 0.5:
					var epx := edge_x * ChaptersData.WORLD_SCALE
					var epy := ChaptersData.ground_pixel_y(ch_id, edge_x)
					var trim := Polygon2D.new()
					trim.polygon = PackedVector2Array([
						Vector2(-8, -8), Vector2(8, -8), Vector2(10, 44), Vector2(-10, 44)
					])
					trim.color = Color("#8f7858")
					trim.position = Vector2(epx, epy)
					trim.z_index = 5
					add_child(trim)

	# Soft drifting ravine mist motes (no blocky abyss/mist rectangles over painted hillside)
	var ch_gaps: Array = ch.get("gaps", [])
	if mode != "train" and not ch_gaps.is_empty():
		for g in ch_gaps:
			var gs := float(g.get("x_start", 0.0))
			var ge := float(g.get("x_end", 0.0))
			if ge <= gs:
				continue
			var lx := gs * ChaptersData.WORLD_SCALE
			var rx := ge * ChaptersData.WORLD_SCALE
			var ly := ChaptersData.ground_pixel_y(ch_id, gs)
			var ry := ChaptersData.ground_pixel_y(ch_id, ge)
			var gap_w := maxf(40.0, rx - lx)

			var ravine_mist := CPUParticles2D.new()
			ravine_mist.position = Vector2((lx + rx) * 0.5, maxf(ly, ry) + 90.0)
			ravine_mist.z_index = 2
			ravine_mist.amount = 10
			ravine_mist.lifetime = 2.6
			ravine_mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			ravine_mist.emission_rect_extents = Vector2(gap_w * 0.42, 24.0)
			ravine_mist.gravity = Vector2(8.0, -22.0)
			ravine_mist.scale_amount_min = 4.0
			ravine_mist.scale_amount_max = 9.0
			ravine_mist.color = Color("#f7dec2", 0.22)
			add_child(ravine_mist)

func _build_train_layers(length_u: float) -> void:
	_train_track_min_x = -640.0
	_train_track_max_x = (length_u + 16.0) * ChaptersData.WORLD_SCALE
	var track_y := ChaptersData.ground_pixel_y("doguekspresi", 0.0)

	# Continuous steel rails
	var rail_top := Line2D.new()
	rail_top.points = PackedVector2Array([Vector2(_train_track_min_x, track_y + 1.0), Vector2(_train_track_max_x, track_y + 1.0)])
	rail_top.width = 4.0
	rail_top.default_color = Color("#b8c0c8", 0.92)
	rail_top.z_index = 4
	add_child(rail_top)

	var rail_low := Line2D.new()
	rail_low.points = PackedVector2Array([Vector2(_train_track_min_x, track_y + 9.0), Vector2(_train_track_max_x, track_y + 9.0)])
	rail_low.width = 3.0
	rail_low.default_color = Color("#7c848e", 0.85)
	rail_low.z_index = 4
	add_child(rail_low)

	# Scrolling sleepers
	var sleeper_step := 56.0
	var sx := _train_track_min_x
	while sx < _train_track_max_x:
		var sl := Polygon2D.new()
		sl.polygon = PackedVector2Array([
			Vector2(-10, 0), Vector2(10, 0), Vector2(12, 12), Vector2(-12, 12)
		])
		sl.color = Color("#463022", 0.88)
		sl.position = Vector2(sx, track_y + 2.0)
		sl.z_index = 3
		add_child(sl)
		train_sleepers.append(sl)
		sx += sleeper_step

	# Scrolling background telegraph poles & viaduct arch silhouettes
	var pole_step := 440.0
	var px := _train_track_min_x
	while px < _train_track_max_x:
		var pole := Node2D.new()
		pole.position = Vector2(px, track_y - 8.0)
		pole.z_index = -6

		var post := Polygon2D.new()
		post.polygon = PackedVector2Array([
			Vector2(-4, -220), Vector2(4, -220), Vector2(6, 12), Vector2(-6, 12)
		])
		post.color = Color("#3d2c28", 0.72)
		pole.add_child(post)

		var arm := Polygon2D.new()
		arm.polygon = PackedVector2Array([
			Vector2(-24, -206), Vector2(24, -206), Vector2(24, -198), Vector2(-24, -198)
		])
		arm.color = Color("#4a3731", 0.72)
		pole.add_child(arm)

		add_child(pole)
		train_poles.append(pole)
		px += pole_step

func _build_ledge(ch_id: String, ledge: Dictionary) -> void:
	var wx := float(ledge["x"])
	var h_u := float(ledge["h"])
	var sc := float(ledge.get("scale", 0.62))
	var tex_path := String(ledge.get("tex", "res://assets/ch1/stone_wall.png"))
	# tex "" = invisible ledge (e.g. a branch inside a painted tree canopy).
	var tex: Texture2D = load(tex_path) if tex_path != "" else null
	var vis_w := float(tex.get_width()) * sc if tex != null else float(ledge.get("w", 4.2)) * ChaptersData.WORLD_SCALE
	var vis_h := float(tex.get_height()) * sc if tex != null else 160.0
	var is_crumble := bool(ledge.get("crumble", false))
	var top_y := ChaptersData.ground_pixel_y(ch_id, wx) - h_u * ChaptersData.WORLD_SCALE - 10.0

	var body := StaticBody2D.new()
	body.position = Vector2(wx * ChaptersData.WORLD_SCALE, top_y + 10.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(vis_w, 20.0)
	shape.shape = rect
	shape.one_way_collision = true
	body.add_child(shape)

	var sp: Sprite2D = null
	if tex != null:
		sp = Sprite2D.new()
		sp.texture = tex
		sp.scale = Vector2(sc, sc)
		sp.z_index = -2
		sp.position = Vector2(0.0, (vis_h * 0.5 - 10.0) - 2.0)
		body.add_child(sp)

	var ledge_rim := Line2D.new()
	ledge_rim.visible = tex_path != ""
	ledge_rim.name = "LedgeRimLine"
	ledge_rim.points = PackedVector2Array([Vector2(-vis_w * 0.48, -10.0), Vector2(vis_w * 0.48, -10.0)])
	ledge_rim.width = 2.5 if (ch_id == "fenerburnu" or ch_id == "taskasaba") else 1.8
	if ch_id == "fenerburnu":
		ledge_rim.default_color = Color("#d4ecff", 0.65)
	elif ch_id == "taskasaba":
		ledge_rim.default_color = Color("#ffe2a6", 0.68)
	else:
		ledge_rim.default_color = Color("#fff0c4", 0.35)
	ledge_rim.z_index = 4
	body.add_child(ledge_rim)

	add_child(body)

	if bool(ledge.get("lantern_reveal", false)):
		# Hidden plank: invisible and non-solid until Defne's lantern is close.
		shape.disabled = true
		if sp != null:
			sp.modulate.a = 0.0
		ledge_rim.modulate.a = 0.0
		lantern_ledges.append({"x": wx, "shape": shape, "sprite": sp, "rim": ledge_rim, "solid": false})
	if String(ledge.get("switch", "")) != "":
		shape.disabled = true
		if sp != null:
			sp.modulate.a = 0.0
		ledge_rim.modulate.a = 0.0
		var rope := Line2D.new()
		rope.add_point(Vector2(-vis_w * 0.4, -6.0))
		rope.add_point(Vector2(-vis_w * 0.4, -420.0))
		rope.add_point(Vector2(vis_w * 0.4, -6.0))
		rope.add_point(Vector2(vis_w * 0.4, -420.0))
		rope.width = 3.0
		rope.default_color = Color("#a8875a")
		rope.modulate.a = 0.0
		body.add_child(rope)
		switch_ledges.append({"switch": String(ledge["switch"]), "shape": shape, "sprite": sp, "rim": ledge_rim, "rope": rope, "body": body})

	if is_crumble:
		var sensor := Area2D.new()
		sensor.position = Vector2(0.0, -14.0)
		var sshape := CollisionShape2D.new()
		var srect := RectangleShape2D.new()
		srect.size = Vector2(maxf(24.0, vis_w - 16.0), 14.0)
		sshape.shape = srect
		sensor.add_child(sshape)
		body.add_child(sensor)
		crumble_bridges.append({
			"body": body,
			"shape": shape,
			"sensor": sensor,
			"sprite": sp,
			"rim": ledge_rim,
			"base_scale": Vector2(sc, sc),
			"base_sp_x": 0.0,
			"state": "idle",
			"timer": 0.0,
		})

func _build_sea_layers(length_u: float) -> void:
	var max_px := (length_u + 30.0) * ChaptersData.WORLD_SCALE
	var sea_bg := Polygon2D.new()
	sea_bg.polygon = PackedVector2Array([
		Vector2(-800, 525), Vector2(max_px, 525), Vector2(max_px, 1000), Vector2(-800, 1000)
	])
	sea_bg.uv = PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(max_px / 480.0, 0.0), Vector2(max_px / 480.0, 1.0), Vector2(0.0, 1.0)
	])
	sea_bg.color = Color.WHITE
	if _sea_water_shader != null:
		var smat := ShaderMaterial.new()
		smat.shader = _sea_water_shader
		sea_bg.material = smat
	else:
		sea_bg.color = Color("#0c4f5c")
	sea_bg.z_index = -3
	add_child(sea_bg)

	var wave_tex: Texture2D = load("res://assets/ch2/sea_waves_band.png")
	var tile_w := float(wave_tex.get_width()) * 0.45
	var count := int(ceil(max_px / tile_w)) + 2
	for i in range(-1, count):
		var mw := Sprite2D.new()
		mw.texture = wave_tex
		mw.scale = Vector2(0.45, 0.45)
		mw.position = Vector2(float(i) * tile_w, 500.0)
		mw.modulate = Color("#9be3e8", 0.9)
		mw.z_index = 2
		add_child(mw)
		sea_wave_mid.append(mw)

		var fw := Sprite2D.new()
		fw.texture = wave_tex
		fw.scale = Vector2(0.48, 0.48)
		fw.position = Vector2(float(i) * tile_w + 180.0, 535.0)
		fw.z_index = 18
		add_child(fw)
		sea_wave_front.append(fw)

	var fish_tex: Texture2D = load("res://assets/ch2/sea_fish.png")
	for fx in [28.0, 62.0, 108.0, 148.0, 188.0, 224.0]:
		var fsp := Sprite2D.new()
		fsp.texture = fish_tex
		fsp.scale = Vector2(0.26, 0.26)
		fsp.position = Vector2(fx * ChaptersData.WORLD_SCALE, 560.0)
		fsp.z_index = 14
		add_child(fsp)
		fish_actors.append({
			"node": fsp,
			"anchor_x": fx * ChaptersData.WORLD_SCALE,
			"timer": randf() * 3.0,
		})

func _spawn_prop(ch_id: String, p: Dictionary) -> void:
	var tex_path := String(p["tex"])
	var sp := Sprite2D.new()
	var tex: Texture2D = load(tex_path)
	sp.texture = tex
	var sc := float(p["scale"])
	sp.scale = Vector2(-sc if bool(p.get("flip", false)) else sc, sc)
	sp.z_index = int(p.get("z", -2))
	if sp.z_index >= 10:
		sp.modulate = Color(0.78, 0.80, 0.72, 1.0)
		fg_occluders.append(sp)
	var px := float(p["x"]) * ChaptersData.WORLD_SCALE
	if p.has("y_abs"):
		sp.position = Vector2(px, float(p["y_abs"]))
	else:
		var gy := ChaptersData.ground_pixel_y(ch_id, float(p["x"]))
		var half_h := float(tex.get_height()) * sc * 0.5
		var tuck := float(p.get("tuck", 20.0)) + 10.0
		sp.position = Vector2(px, gy - half_h + tuck)

	# Living wind-sway & flame shaders + warm lights & sparks
	if tex_path.ends_with("olive_tree.png") or tex_path.ends_with("cypress_tree.png") or tex_path.ends_with("pine_storm.png"):
		var mat := ShaderMaterial.new()
		mat.shader = _wind_shader
		mat.set_shader_parameter("amp", 15.0 if tex_path.ends_with("cypress_tree.png") else 11.0)
		mat.set_shader_parameter("speed", 1.55)
		mat.set_shader_parameter("phase", float(p["x"]) * 0.42)
		sp.material = mat
	elif tex_path.ends_with("campfire.png"):
		var fmat := ShaderMaterial.new()
		fmat.shader = _flame_shader
		fmat.set_shader_parameter("amp", 8.5)
		fmat.set_shader_parameter("phase", float(p["x"]))
		sp.material = fmat

		var fl := _add_flicker_light(sp, Vector2(0, -35), Color("#ffad42"), 1.35, 2.8, float(p["x"]))
		flicker_lights.append(fl)

		var embers := CPUParticles2D.new()
		embers.amount = 18
		embers.lifetime = 1.8
		embers.position = Vector2(0, -38)
		embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		embers.emission_rect_extents = Vector2(46, 14)
		embers.gravity = Vector2(14, -95)
		embers.scale_amount_min = 3.5
		embers.scale_amount_max = 7.0
		embers.color = Color("#ffcf56", 0.9)
		sp.add_child(embers)
	elif tex_path.ends_with("brass_gear_wheel.png"):
		rotating_gears.append({"sprite": sp, "speed": float(p.get("rot_speed", 0.55))})
	elif tex_path.ends_with("stone_house.png"):
		var win_glow := Sprite2D.new()
		win_glow.texture = _light_tex
		var wmat := CanvasItemMaterial.new()
		wmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		win_glow.material = wmat
		win_glow.position = Vector2(-70, 20)
		win_glow.scale = Vector2(2.6, 2.4)
		win_glow.modulate = Color("#ffbf66", 0.48)
		sp.add_child(win_glow)
	elif tex_path.ends_with("buoy_lantern.png"):
		sp.modulate = Color(0.56, 0.62, 0.74, 1.0)
		var bl := _add_flicker_light(sp, Vector2(0, -65), Color("#ffd26e"), 0.0, 1.8, float(p["x"]))
		bl["enabled"] = false
		(bl["light"] as PointLight2D).enabled = false
		flicker_lights.append(bl)

		var halo := Sprite2D.new()
		halo.texture = _light_tex
		var hmat := CanvasItemMaterial.new()
		hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = hmat
		halo.position = Vector2(0, -65)
		halo.scale = Vector2(1.4, 1.4)
		halo.modulate = Color("#ffd466", 0.0)
		sp.add_child(halo)

		var matched_mid := ""
		for m in chapter.get("moments", []):
			if String(m.get("kind", "")) == "buoy" and absf(float(p["x"]) - float(m["at"])) <= 0.5:
				matched_mid = String(m["id"])
				break
		if matched_mid != "":
			moment_visuals[matched_mid] = {
				"sprite": sp,
				"light_entry": bl,
				"halo": halo,
				"lit": false,
				"base_scale": sp.scale,
				"pos": sp.position,
			}
	elif tex_path.ends_with("festival_lantern_post.png"):
		sp.modulate = Color(0.58, 0.62, 0.74, 1.0)
		var flp := _add_flicker_light(sp, Vector2(-60, -145), Color("#ffd26e"), 0.0, 2.1, float(p["x"]))
		flp["enabled"] = false
		(flp["light"] as PointLight2D).enabled = false
		flicker_lights.append(flp)

		var halo := Sprite2D.new()
		halo.texture = _light_tex
		var hmat := CanvasItemMaterial.new()
		hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = hmat
		halo.position = Vector2(-60, -145)
		halo.scale = Vector2(1.8, 1.8)
		halo.modulate = Color("#ffd466", 0.0)
		sp.add_child(halo)

		var matched_mid := ""
		for m in chapter.get("moments", []):
			if String(m.get("kind", "")) == "festivalLantern" and absf(float(p["x"]) - float(m["at"])) <= 0.5:
				matched_mid = String(m["id"])
				break
		if matched_mid != "":
			moment_visuals[matched_mid] = {
				"sprite": sp,
				"light_entry": flp,
				"halo": halo,
				"lit": false,
				"base_scale": sp.scale,
				"pos": sp.position,
			}
			var r_idx := _ritual_order.find(matched_mid)
			if r_idx >= 0:
				var pips_root := Node2D.new()
				pips_root.position = Vector2(0.0, -240.0)
				var pip_nodes: Array[Polygon2D] = []
				var count := r_idx + 1
				var start_px := -float(count - 1) * 14.0
				for k in range(count):
					var pip := _make_circle_poly(7.5, Color("#96a2d8", 0.75), 10)
					pip.position = Vector2(start_px + float(k) * 28.0, 0.0)
					pips_root.add_child(pip)
					pip_nodes.append(pip)
				var ring := _make_circle_poly(22.0, Color("#ffd86b", 0.0), 16)
				ring.position = Vector2(-60.0, -145.0)
				sp.add_child(ring)
				sp.add_child(pips_root)
				ritual_lantern_visuals[matched_mid] = {
					"index": r_idx,
					"pips": pip_nodes,
					"ring": ring,
				}
	elif tex_path.ends_with("stone_archway_house.png") or tex_path.ends_with("grandpa_cottage.png"):
		var win_glow := Sprite2D.new()
		win_glow.texture = _light_tex
		var wmat := CanvasItemMaterial.new()
		wmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		win_glow.material = wmat
		win_glow.position = Vector2(0, -25) if tex_path.ends_with("grandpa_cottage.png") else Vector2(-40, -60)
		win_glow.scale = Vector2(3.2, 2.8)
		win_glow.modulate = Color("#ffbe5c", 0.48)
		sp.add_child(win_glow)
	elif tex_path.ends_with("train_locomotive.png"):
		var steam := CPUParticles2D.new()
		steam.amount = 26
		steam.lifetime = 2.0
		steam.position = Vector2(285, -178)
		steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		steam.emission_sphere_radius = 16.0
		steam.direction = Vector2(-1.0, -0.45)
		steam.spread = 18.0
		steam.initial_velocity_min = 90.0
		steam.initial_velocity_max = 165.0
		steam.gravity = Vector2(-95, -55)
		steam.scale_amount_min = 12.0
		steam.scale_amount_max = 26.0
		steam.color = Color("#f4ece6", 0.42)
		sp.add_child(steam)

		var hl := _add_flicker_light(sp, Vector2(380, -105), Color("#ffd87a"), 1.35, 3.2, float(p["x"]))
		flicker_lights.append(hl)

		var halo := Sprite2D.new()
		halo.texture = _light_tex
		var hmat := CanvasItemMaterial.new()
		hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = hmat
		halo.position = Vector2(380, -105)
		halo.scale = Vector2(2.2, 2.2)
		halo.modulate = Color("#ffd87a", 0.45)
		sp.add_child(halo)

		moment_visuals["ch5_whistle"] = {
			"sprite": sp,
			"light_entry": hl,
			"halo": halo,
			"lit": false,
			"base_scale": sp.scale,
			"pos": sp.position,
		}
	elif tex_path.ends_with("tea_vendor_cart.png"):
		var tsteam := CPUParticles2D.new()
		tsteam.amount = 10
		tsteam.lifetime = 1.5
		tsteam.position = Vector2(-36, -155)
		tsteam.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		tsteam.emission_sphere_radius = 8.0
		tsteam.gravity = Vector2(-28, -65)
		tsteam.scale_amount_min = 4.0
		tsteam.scale_amount_max = 9.0
		tsteam.color = Color("#fff5e6", 0.45)
		sp.add_child(tsteam)

		var halo := Sprite2D.new()
		halo.texture = _light_tex
		var hmat := CanvasItemMaterial.new()
		hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = hmat
		halo.position = Vector2(-28, -50)
		halo.scale = Vector2(1.4, 1.4)
		halo.modulate = Color("#ffbe5c", 0.28)
		sp.add_child(halo)

		moment_visuals["ch5_tea"] = {
			"sprite": sp,
			"light_entry": {"light": null, "enabled": false, "base": 0.0},
			"halo": halo,
			"lit": false,
			"base_scale": sp.scale,
			"pos": sp.position,
		}

	add_child(sp)

	if tex_path.ends_with("festival_lantern_post.png"):
		set_ritual_step(_ritual_step)

func _spawn_checkpoint(ch_id: String, mode: String, cp: Dictionary) -> void:
	var cp_id := String(cp["id"])
	var wx := float(cp["x"])
	var px := wx * ChaptersData.WORLD_SCALE

	var root := Node2D.new()
	root.z_index = -1

	var world_pos := Vector2.ZERO
	var camp_tex: Texture2D = load("res://assets/ch1/campfire.png")
	var sp := Sprite2D.new()
	sp.texture = camp_tex
	sp.modulate = Color(0.56, 0.62, 0.74, 1.0)

	if mode == "boat":
		world_pos = Vector2(px, ChaptersData.GROUND_BASE_Y - 10.0)
		root.position = Vector2(px, 510.0)
		var buoy_tex: Texture2D = load("res://assets/ch2/sea_lighthouse_buoy.png")
		if buoy_tex != null:
			sp.texture = buoy_tex
		sp.scale = Vector2(0.28, 0.28)
		sp.position = Vector2(0.0, -28.0)
	elif mode == "balloon":
		var alt := float(cp.get("altitude", 0.45))
		world_pos = Vector2(px, ChaptersData.ground_pixel_y(ch_id, wx) - (130.0 + alt * 310.0))
		root.position = world_pos
		var beacon_tex: Texture2D = load("res://assets/ch3/balloon_beacon.png")
		if beacon_tex != null:
			sp.texture = beacon_tex
		sp.scale = Vector2(0.30, 0.30)
		sp.position = Vector2(0.0, -34.0)
	else:
		var gy := ChaptersData.ground_pixel_y(ch_id, wx)
		world_pos = Vector2(px, gy - 4.0)
		root.position = Vector2(px, gy)
		if mode == "walk":
			var altar_tex: Texture2D = load("res://assets/ch1/shrine_altar.png")
			if altar_tex != null:
				sp.texture = altar_tex
			sp.scale = Vector2(0.24, 0.24)
			var half_h := float(sp.texture.get_height()) * 0.24 * 0.5
			sp.position = Vector2(0.0, -half_h + 6.0)
		else:
			var stone_ring := Polygon2D.new()
			stone_ring.polygon = PackedVector2Array([
				Vector2(-34, 4), Vector2(-18, -4), Vector2(18, -4), Vector2(34, 4), Vector2(26, 12), Vector2(-26, 12)
			])
			stone_ring.color = Color("#4d4745")
			root.add_child(stone_ring)
			sp.scale = Vector2(0.32, 0.32)
			var half_h := float(camp_tex.get_height()) * 0.32 * 0.5
			sp.position = Vector2(0.0, -half_h + 22.0)

	root.add_child(sp)

	# Additive halo only (NO PointLight2D!)
	var halo := Sprite2D.new()
	halo.texture = _light_tex
	var hmat := CanvasItemMaterial.new()
	hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = hmat
	halo.position = sp.position + Vector2(0.0, -18.0)
	halo.scale = Vector2(2.2, 2.2)
	halo.modulate = Color("#ffd466", 0.0)
	root.add_child(halo)

	var embers := CPUParticles2D.new()
	embers.amount = 14
	embers.lifetime = 1.6
	embers.position = sp.position + Vector2(0.0, -22.0)
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(26, 10)
	embers.gravity = Vector2(10, -85)
	embers.scale_amount_min = 3.0
	embers.scale_amount_max = 6.0
	embers.color = Color("#ffcf56", 0.9)
	embers.emitting = false
	root.add_child(embers)

	add_child(root)
	checkpoint_nodes[cp_id] = {
		"id": cp_id,
		"x": wx,
		"world_pos": world_pos,
		"root": root,
		"sprite": sp,
		"halo": halo,
		"embers": embers,
		"lit": false,
		"base_scale": sp.scale,
	}

func mark_checkpoint_lit(cp_id: String) -> void:
	if not checkpoint_nodes.has(cp_id):
		return
	var entry: Dictionary = checkpoint_nodes[cp_id]
	var was_lit := bool(entry.get("lit", false))
	entry["lit"] = true
	var sp: Sprite2D = entry["sprite"]
	var halo: Sprite2D = entry["halo"]
	var embers: CPUParticles2D = entry["embers"]
	if is_instance_valid(sp):
		var fmat := ShaderMaterial.new()
		fmat.shader = _flame_shader
		fmat.set_shader_parameter("amp", 7.5)
		fmat.set_shader_parameter("phase", float(entry["x"]))
		sp.material = fmat
		sp.modulate = Color("#fff4d6")
		if not was_lit:
			var base_sc: Vector2 = entry["base_scale"]
			var tw := sp.create_tween()
			tw.tween_property(sp, "scale", base_sc * 1.15, 0.14)
			tw.tween_property(sp, "scale", base_sc, 0.2)
	if is_instance_valid(halo):
		halo.modulate = Color("#ffd466", 0.68)
	if is_instance_valid(embers):
		embers.emitting = true
	if not was_lit and is_inside_tree():
		_spawn_one_shot_burst(entry["world_pos"] + Vector2(0.0, -24.0), Color("#ffd86b"), 18)

func get_checkpoint_world_pos(cp_id: String) -> Vector2:
	if checkpoint_nodes.has(cp_id):
		return checkpoint_nodes[cp_id]["world_pos"]
	var ch_id := String(chapter.get("id", "zeytinlik"))
	var mode := String(chapter.get("mode", "walk"))
	if mode == "boat":
		return Vector2(64.0, ChaptersData.GROUND_BASE_Y - 10.0)
	if mode == "balloon":
		return Vector2(64.0, ChaptersData.ground_pixel_y(ch_id, 1.0) - (130.0 + 0.45 * 310.0))
	return Vector2(64.0, ChaptersData.ground_pixel_y(ch_id, 1.0) - 4.0)

func _spawn_risk_shrine(ch_id: String, rs: Dictionary) -> void:
	var rs_id := String(rs.get("id", ""))
	var wx := float(rs.get("x", 0.0))
	var wy_off := float(rs.get("y", 3.0))
	var bounty := int(rs.get("bounty", 3))
	if rs_id == "":
		return
	var px := wx * ChaptersData.WORLD_SCALE
	var base_y := ChaptersData.ground_pixel_y(ch_id, wx) - wy_off * ChaptersData.WORLD_SCALE

	var area := Area2D.new()
	area.position = Vector2(px, base_y)
	area.z_index = 6
	area.set_meta("base_y", base_y)
	area.set_meta("claimed", false)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(74.0, 96.0)
	shape.shape = rect
	area.add_child(shape)

	# A wooden post carries the raised altar down to the ground (no floating shrines).
	if wy_off > 0.6:
		var post_h := wy_off * ChaptersData.WORLD_SCALE
		var post := Polygon2D.new()
		post.polygon = PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(8, post_h), Vector2(-8, post_h)])
		post.color = Color("#5a3a1e")
		post.z_index = -1
		area.add_child(post)
		var grain := Line2D.new()
		grain.add_point(Vector2(-1, 0))
		grain.add_point(Vector2(1, post_h))
		grain.width = 2.0
		grain.default_color = Color("#3b2412")
		grain.z_index = -1
		area.add_child(grain)
		var brace := Line2D.new()
		brace.add_point(Vector2(-22, post_h - 2))
		brace.add_point(Vector2(0, post_h - 46))
		brace.add_point(Vector2(22, post_h - 2))
		brace.width = 5.0
		brace.default_color = Color("#4a2f18")
		brace.z_index = -1
		area.add_child(brace)
		var foot := _make_circle_poly(16.0, Color("#7d6e5c"), 10)
		foot.scale = Vector2(1.0, 0.45)
		foot.position = Vector2(0, post_h)
		foot.z_index = -1
		area.add_child(foot)
	var altar_tex: Texture2D = load("res://assets/ch1/shrine_altar.png")
	if altar_tex != null:
		var altar_sp := Sprite2D.new()
		altar_sp.texture = altar_tex
		altar_sp.scale = Vector2(0.18, 0.18)
		altar_sp.position = Vector2(0.0, -34.0)
		altar_sp.modulate = Color("#ffebc2")
		area.add_child(altar_sp)

	var orb := Node2D.new()
	orb.name = "ShrineOrb"
	orb.position = Vector2(0.0, -82.0)
	orb.add_child(_make_circle_poly(20.0, Color("#ffd966", 0.28), 16))
	orb.add_child(_make_circle_poly(12.0, Color("#ffe36e", 0.88), 14))
	orb.add_child(_make_circle_poly(6.0, Color("#fffdf0", 0.98), 12))
	area.add_child(orb)

	var halo := Sprite2D.new()
	halo.name = "ShrineHalo"
	halo.texture = _light_tex
	var hmat := CanvasItemMaterial.new()
	hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = hmat
	halo.position = Vector2(0.0, -72.0)
	halo.scale = Vector2(1.5, 1.5)
	halo.modulate = Color("#ffd466", 0.52)
	area.add_child(halo)

	area.body_entered.connect(func(body):
		if body == defne and not bool(area.get_meta("claimed", false)):
			area.set_meta("claimed", true)
			if is_instance_valid(orb):
				orb.visible = false
			if is_instance_valid(halo):
				halo.modulate = Color("#ffe89e", 0.90)
			if is_inside_tree():
				_spawn_one_shot_burst(area.position + Vector2(0.0, -76.0), Color("#ffe37d"), 24)
			emit_signal("risk_shrine_claimed", rs_id, bounty)
	)
	add_child(area)
	risk_shrine_nodes[rs_id] = area

func _spawn_switch_and_gate(ch_id: String, sw: Dictionary) -> void:
	var sw_id := String(sw["id"])
	var wx := float(sw["x"])
	var gate_x := float(sw.get("gate_x", -1.0))
	var clue_x := float(sw.get("clue_x", wx - 5.0))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx)

	var sw_root := Node2D.new()
	sw_root.position = Vector2(px, gy)
	sw_root.z_index = 4

	var sw_sp := Sprite2D.new()
	var sw_tex: Texture2D = load("res://assets/ch1/ancient_switch.png")
	sw_sp.texture = sw_tex
	sw_sp.scale = Vector2(0.16, 0.16)
	var sw_h := float(sw_tex.get_height()) * 0.16 if sw_tex != null else 96.0
	sw_sp.position = Vector2(0.0, -sw_h * 0.5 + 8.0)
	sw_sp.modulate = Color("#c8d0e4")
	sw_root.add_child(sw_sp)

	# Scent clue wisps leading from clue_x toward switch
	var scent_dir := 1.0 if wx >= clue_x else -1.0
	var scent_origin_x := (clue_x - wx) * ChaptersData.WORLD_SCALE
	var scent := CPUParticles2D.new()
	scent.amount = 14
	scent.lifetime = 1.6
	scent.position = Vector2(scent_origin_x, -18.0)
	scent.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	scent.emission_rect_extents = Vector2(24, 10)
	scent.direction = Vector2(scent_dir, -0.15)
	scent.spread = 15.0
	scent.initial_velocity_min = 65.0
	scent.initial_velocity_max = 110.0
	scent.gravity = Vector2(0, -12)
	scent.scale_amount_min = 3.0
	scent.scale_amount_max = 5.5
	scent.color = Color("#ffcf66", 0.65)
	sw_root.add_child(scent)

	add_child(sw_root)

	if gate_x < 0.0:
		switch_nodes[sw_id] = {"id": sw_id, "x": wx, "root": sw_root, "sprite": sw_sp, "scent": scent, "gate_id": "", "activated": false}
		return

	# Solid Gate at gate_x
	var gpx := gate_x * ChaptersData.WORLD_SCALE
	var ggy := ChaptersData.ground_pixel_y(ch_id, gate_x)
	var gate_id := sw_id + "_gate"

	var gate_body := StaticBody2D.new()
	gate_body.position = Vector2(gpx, ggy - 110.0)
	gate_body.z_index = 6

	var g_shape := CollisionShape2D.new()
	var g_rect := RectangleShape2D.new()
	g_rect.size = Vector2(56.0, 230.0)
	g_shape.shape = g_rect
	gate_body.add_child(g_shape)

	var gate_vis := Node2D.new()
	var gate_sp := Sprite2D.new()
	var gate_tex: Texture2D = load("res://assets/ch1/ancient_gate.png")
	gate_sp.texture = gate_tex
	gate_sp.scale = Vector2(0.36, 0.36)
	gate_sp.position = Vector2(0.0, 6.0)
	gate_sp.modulate = Color("#c8d2ec")
	gate_vis.add_child(gate_sp)
	var seal := _make_circle_poly(14.0, Color("#88a4e6", 0.55), 12)
	seal.position = Vector2(0.0, -18.0)
	gate_vis.add_child(seal)
	gate_body.add_child(gate_vis)
	add_child(gate_body)

	gate_nodes[gate_id] = {
		"id": gate_id,
		"body": gate_body,
		"shape": g_shape,
		"visual": gate_vis,
		"sprite": gate_sp,
		"seal": seal,
		"gate_x": gate_x,
		"open": false,
	}
	switch_nodes[sw_id] = {
		"id": sw_id,
		"x": wx,
		"root": sw_root,
		"sprite": sw_sp,
		"scent": scent,
		"gate_id": gate_id,
		"activated": false,
	}

func activate_switch(id: String) -> void:
	if not switch_nodes.has(id):
		return
	var sw: Dictionary = switch_nodes[id]
	if bool(sw.get("activated", false)):
		return
	sw["activated"] = true

	var sw_sp: Variant = sw.get("sprite", null)
	var plate: Variant = sw.get("plate", null)
	var rune: Variant = sw.get("rune", null)
	var scent: CPUParticles2D = sw["scent"]
	if sw_sp != null and is_instance_valid(sw_sp):
		(sw_sp as Sprite2D).modulate = Color("#ffe37d")
		(sw_sp as Sprite2D).position.y += 6.0
	if plate != null and is_instance_valid(plate):
		(plate as Polygon2D).color = Color("#d9a441")
		(plate as Polygon2D).position.y = 4.0
	if rune != null and is_instance_valid(rune):
		(rune as Polygon2D).color = Color("#ffe37d", 0.95)
	if is_instance_valid(scent):
		scent.emitting = false

	_set_switch_ledges(id, true)
	var gid := String(sw["gate_id"])
	if gate_nodes.has(gid):
		var g: Dictionary = gate_nodes[gid]
		g["open"] = true
		var g_shape: CollisionShape2D = g["shape"]
		var g_vis: Node2D = g["visual"]
		var g_seal: Variant = g.get("seal", null)
		if is_instance_valid(g_shape):
			g_shape.set_deferred("disabled", true)
		if g_seal != null and is_instance_valid(g_seal):
			(g_seal as Polygon2D).color = Color("#ffe37d", 0.95)
		if is_instance_valid(g_vis):
			var tw := g_vis.create_tween()
			tw.set_parallel(true)
			tw.tween_property(g_vis, "position:y", 170.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(g_vis, "modulate:a", 0.15, 0.55)
		if is_inside_tree() and is_instance_valid(g["body"]):
			_spawn_one_shot_burst((g["body"] as Node2D).position, Color("#ffd86b"), 20)
			# Show the player what the stone key did: glance at the opening gate.
			_cam_focus_x = (g["body"] as Node2D).position.x
			_cam_focus_t = 1.6

func is_gate_blocking(wx: float) -> bool:
	for gid in gate_nodes:
		var g: Dictionary = gate_nodes[gid]
		if not bool(g.get("open", false)):
			if absf(wx - float(g["gate_x"])) <= 1.8:
				return true
	return false

func _spawn_current(cur: Dictionary) -> void:
	var xs := float(cur.get("x_start", 0.0))
	var xe := float(cur.get("x_end", xs + 8.0))
	var push := float(cur.get("push", 50.0))
	var dir := 1.0 if push >= 0.0 else -1.0

	var root := Node2D.new()
	root.z_index = 4
	var x := xs + 2.0
	while x < xe - 1.0:
		var chev := Line2D.new()
		chev.points = PackedVector2Array([
			Vector2(-10.0 * dir, -10.0), Vector2(6.0 * dir, 0.0), Vector2(-10.0 * dir, 10.0)
		])
		chev.width = 4.0
		chev.default_color = Color("#8ef6ff", 0.55)
		chev.position = Vector2(x * ChaptersData.WORLD_SCALE, 524.0)
		root.add_child(chev)
		x += 3.5
	add_child(root)
	current_zones.append({
		"id": String(cur.get("id", "")),
		"x_start": xs,
		"x_end": xe,
		"push": push,
		"root": root,
		"tide": (cur.get("tide", {}) as Dictionary).duplicate(),
	})

# Tide pulse: a current with a "tide" config surges and slackens. During the slack
# window the water nearly stills, so a rhythmic rower can slip through against it.
func _tide_factor(cz: Dictionary) -> float:
	var tide: Dictionary = cz.get("tide", {})
	if tide.is_empty():
		return 1.0
	var period := maxf(1.0, float(tide.get("period", 6.0)))
	var calm := float(tide.get("calm", 2.0))
	var t := fmod(time_sec + float(tide.get("offset", 0.0)), period)
	if t < calm:
		return 0.15
	return float(tide.get("surge", 1.5))

func external_tide_here(wx: float) -> bool:
	for cz in current_zones:
		if wx >= float(cz["x_start"]) and wx <= float(cz["x_end"]) and not (cz.get("tide", {}) as Dictionary).is_empty():
			return true
	return false

func is_tide_calm_at(wx: float) -> bool:
	for cz in current_zones:
		if wx >= float(cz["x_start"]) and wx <= float(cz["x_end"]) and not (cz.get("tide", {}) as Dictionary).is_empty():
			return _tide_factor(cz) < 0.5
	return false

func _update_tide_visuals() -> void:
	for cz in current_zones:
		if (cz.get("tide", {}) as Dictionary).is_empty():
			continue
		var r: Node2D = cz["root"]
		if r == null or not is_instance_valid(r):
			continue
		var f := _tide_factor(cz)
		var target := 0.25 if f < 0.5 else 1.0
		r.modulate.a = lerpf(r.modulate.a, target, 0.12)

func get_current_push_at(wx: float) -> float:
	for cz in current_zones:
		if wx >= float(cz["x_start"]) and wx <= float(cz["x_end"]):
			return float(cz["push"]) * _tide_factor(cz)
	return 0.0

func _spawn_thermal(ch_id: String, th: Dictionary) -> void:
	var th_id := String(th["id"])
	var wx := float(th["x"])
	var width_u := float(th.get("width", 8.0))
	var lift := float(th.get("lift", 0.35))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx)
	var half_w := width_u * ChaptersData.WORLD_SCALE * 0.5

	var root := Node2D.new()
	root.position = Vector2(px, gy)
	root.z_index = 6

	var col_poly := Polygon2D.new()
	col_poly.polygon = PackedVector2Array([
		Vector2(-half_w, 0.0), Vector2(half_w, 0.0),
		Vector2(half_w * 0.78, -500.0), Vector2(-half_w * 0.78, -500.0)
	])
	col_poly.color = Color("#ffe5a3", 0.10)
	root.add_child(col_poly)

	var streaks: Array[Line2D] = []
	for i in range(4):
		var sx := lerpf(-half_w * 0.65, half_w * 0.65, float(i) / 3.0)
		var ln := Line2D.new()
		ln.points = PackedVector2Array([Vector2(sx, 0.0), Vector2(sx + 8.0, -70.0), Vector2(sx - 6.0, -140.0)])
		ln.width = 3.5
		ln.default_color = Color("#fff0b8", 0.52)
		ln.position.y = -float(i) * 110.0
		root.add_child(ln)
		streaks.append(ln)

	var p := CPUParticles2D.new()
	p.amount = 18
	p.lifetime = 1.9
	p.position = Vector2(0.0, -40.0)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(half_w * 0.75, 24.0)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 8.0
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 260.0
	p.gravity = Vector2(0.0, -140.0)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color("#ffefc2", 0.65)
	root.add_child(p)

	add_child(root)
	thermal_nodes.append({
		"id": th_id,
		"x": wx,
		"width": width_u,
		"lift": lift,
		"root": root,
		"streaks": streaks,
	})

func get_thermal_lift_at(wx: float) -> float:
	for th in thermal_nodes:
		if absf(wx - float(th["x"])) <= float(th["width"]) * 0.5:
			return float(th["lift"])
	return 0.0

func _spawn_sky_gate(ch_id: String, sg: Dictionary) -> void:
	var sg_id := String(sg.get("id", ""))
	var wx := float(sg.get("x", 0.0))
	var alt := float(sg.get("altitude", 0.55))
	var px := wx * ChaptersData.WORLD_SCALE
	var py := ChaptersData.ground_pixel_y(ch_id, wx) - (130.0 + alt * 310.0)

	var area := Area2D.new()
	area.position = Vector2(px, py)
	area.z_index = 10

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(88.0, 165.0)
	shape.shape = rect
	area.add_child(shape)

	var sp := Sprite2D.new()
	var gtex: Texture2D = load("res://assets/ch3/sky_gate_arch.png")
	if gtex != null:
		sp.texture = gtex
	sp.scale = Vector2(0.36, 0.36)
	area.add_child(sp)

	var halo := Sprite2D.new()
	halo.texture = _light_tex
	var hmat := CanvasItemMaterial.new()
	hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = hmat
	halo.scale = Vector2(1.8, 2.2)
	halo.modulate = Color("#ffd97d", 0.42)
	area.add_child(halo)

	add_child(area)
	sky_gate_nodes.append({
		"id": sg_id,
		"area": area,
		"sprite": sp,
		"halo": halo,
		"boost_vx": float(sg.get("boost_vx", 190.0)),
		"boost_alt": float(sg.get("boost_alt", 0.10)),
		"cooldown": 0.0,
	})

func _spawn_shelter(ch_id: String, sh: Dictionary) -> void:
	var sh_id := String(sh["id"])
	var wx := float(sh["x"])
	var width_u := float(sh.get("width", 3.8))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx)

	var root := Node2D.new()
	root.position = Vector2(px, gy)
	root.z_index = -1

	var sp := Sprite2D.new()
	var tex: Texture2D = load("res://assets/ch1/stone_wall.png")
	sp.texture = tex
	sp.scale = Vector2(0.45, 0.58)
	sp.modulate = Color("#7d93ad")
	var half_h := float(tex.get_height()) * 0.58 * 0.5
	sp.position = Vector2(0.0, -half_h + 16.0)
	root.add_child(sp)

	var aura := Polygon2D.new()
	aura.polygon = PackedVector2Array([
		Vector2(-width_u * 32.0, 0.0), Vector2(width_u * 32.0, 0.0),
		Vector2(width_u * 26.0, -135.0), Vector2(-width_u * 26.0, -135.0)
	])
	aura.color = Color("#9fd8ff", 0.0)
	root.add_child(aura)

	add_child(root)
	shelter_nodes.append({
		"id": sh_id,
		"x": wx,
		"width": width_u,
		"root": root,
		"aura": aura,
	})

func _spawn_debris_zone(ch_id: String, dz: Dictionary) -> void:
	var dz_id := String(dz["id"])
	var wx := float(dz["x"])
	var rad := float(dz.get("radius", 1.6))
	var period := float(dz.get("period", 5.0))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx)

	var root := Node2D.new()
	root.position = Vector2(px, gy)
	root.z_index = 12

	var ring := _make_circle_poly(rad * ChaptersData.WORLD_SCALE * 0.72, Color("#ff8c4a", 0.0), 18)
	ring.scale = Vector2(1.0, 0.25)
	ring.position = Vector2(0.0, -4.0)
	root.add_child(ring)

	var beam := Polygon2D.new()
	beam.polygon = PackedVector2Array([
		Vector2(-12, -380), Vector2(12, -380), Vector2(22, 0), Vector2(-22, 0)
	])
	beam.color = Color("#bfe6ff", 0.0)
	root.add_child(beam)

	add_child(root)
	debris_nodes.append({
		"id": dz_id,
		"x": wx,
		"radius": rad,
		"period": period,
		"timer": period * 0.35,
		"flash": 0.0,
		"root": root,
		"ring": ring,
		"beam": beam,
	})

func _build_lodos_overlay() -> void:
	_lodos_layer = CanvasLayer.new()
	_lodos_layer.layer = 4
	add_child(_lodos_layer)

	_lodos_streaks = Node2D.new()
	_lodos_streaks.visible = false
	_lodos_layer.add_child(_lodos_streaks)

	for i in range(10):
		var ln := Line2D.new()
		ln.points = PackedVector2Array([Vector2(0, 0), Vector2(180 + (i % 3) * 60, 0)])
		ln.width = 2.5
		ln.default_color = Color("#c8dcf4", 0.45)
		ln.position = Vector2(float(i * 150) + 60.0, 90.0 + float((i * 73) % 520))
		_lodos_streaks.add_child(ln)
		_lodos_streaks_list.append(ln)

func _spawn_steam_vent(ch_id: String, sv: Dictionary) -> void:
	var sv_id := String(sv["id"])
	var wx := float(sv["x"])
	var period := float(sv.get("period", 4.0))
	var active_dur := float(sv.get("active_dur", 1.4))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx)

	var area := Area2D.new()
	area.position = Vector2(px, gy - 54.0)
	area.z_index = 9

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(46.0, 116.0)
	shape.shape = rect
	area.add_child(shape)

	var valve := Polygon2D.new()
	valve.polygon = PackedVector2Array([
		Vector2(-18, 42), Vector2(18, 42), Vector2(14, 56), Vector2(-14, 56)
	])
	valve.color = Color("#7d6448")
	area.add_child(valve)

	var gauge := _make_circle_poly(12.0, Color("#ffb347", 0.0), 12)
	gauge.position = Vector2(0.0, 44.0)
	area.add_child(gauge)

	var plume := CPUParticles2D.new()
	plume.amount = 22
	plume.lifetime = 0.75
	plume.position = Vector2(0.0, 40.0)
	plume.direction = Vector2(0.0, -1.0)
	plume.spread = 14.0
	plume.initial_velocity_min = 180.0
	plume.initial_velocity_max = 260.0
	plume.gravity = Vector2(-45, -40)
	plume.scale_amount_min = 8.0
	plume.scale_amount_max = 18.0
	plume.color = Color("#f4f6fa", 0.65)
	plume.emitting = false
	area.add_child(plume)

	add_child(area)
	steam_vent_nodes.append({
		"id": sv_id,
		"x": wx,
		"period": period,
		"active_dur": active_dur,
		"timer": 0.0,
		"area": area,
		"gauge": gauge,
		"plume": plume,
		"active": false,
		"warning": false,
		"hit_cd": 0.0,
	})

func _build_dark_tunnels(ch_id: String, tunnels: Array) -> void:
	for t in tunnels:
		var xs := float(t.get("x_start", 0.0))
		var xe := float(t.get("x_end", xs + 20.0))
		tunnel_zones.append({"x_start": xs, "x_end": xe})

		var mid_x := (xs + xe) * 0.5 * ChaptersData.WORLD_SCALE
		var half_w := (xe - xs) * 0.5 * ChaptersData.WORLD_SCALE
		var gy := ChaptersData.ground_pixel_y(ch_id, (xs + xe) * 0.5)

		var arch := Polygon2D.new()
		arch.polygon = PackedVector2Array([
			Vector2(-half_w, 40), Vector2(-half_w + 48, -280),
			Vector2(half_w - 48, -280), Vector2(half_w, 40),
			Vector2(half_w - 18, 40), Vector2(half_w - 58, -210),
			Vector2(-half_w + 58, -210), Vector2(-half_w + 18, 40)
		])
		arch.color = Color("#12131c", 0.82)
		arch.position = Vector2(mid_x, gy)
		arch.z_index = 16
		add_child(arch)

	_tunnel_layer = CanvasLayer.new()
	_tunnel_layer.layer = 4
	add_child(_tunnel_layer)

	_tunnel_rect = ColorRect.new()
	_tunnel_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tunnel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tunnel_rect.visible = false
	var tmat := ShaderMaterial.new()
	tmat.shader = _tunnel_mask_shader
	tmat.set_shader_parameter("darkness", 0.0)
	tmat.set_shader_parameter("cone_radius", 0.34)
	_tunnel_rect.material = tmat
	_tunnel_layer.add_child(_tunnel_rect)

func is_in_gap(wx: float) -> bool:
	for g in chapter.get("gaps", []):
		if wx >= float(g.get("x_start", 0.0)) and wx <= float(g.get("x_end", 0.0)):
			return true
	return false

func set_tunnel_warmth(warmth: float, wx: float) -> void:
	_tunnel_warmth = clampf(warmth, 0.0, 100.0)
	var blend := 0.0
	for tz in tunnel_zones:
		var xs := float(tz["x_start"])
		var xe := float(tz["x_end"])
		if wx >= xs and wx <= xe:
			blend = 1.0
			break
		elif wx >= xs - 2.5 and wx < xs:
			blend = maxf(blend, clampf((wx - (xs - 2.5)) / 2.5, 0.0, 1.0))
		elif wx > xe and wx <= xe + 2.5:
			blend = maxf(blend, clampf(((xe + 2.5) - wx) / 2.5, 0.0, 1.0))
	_tunnel_blend = blend
	if is_instance_valid(_tunnel_rect):
		_tunnel_rect.visible = (_tunnel_blend > 0.001)
		var mat := _tunnel_rect.material as ShaderMaterial
		if mat != null:
			var radius := lerpf(0.14, 0.46, _tunnel_warmth / 100.0)
			mat.set_shader_parameter("darkness", _tunnel_blend)
			mat.set_shader_parameter("cone_radius", radius)

func _advance_steam_vents(delta: float) -> void:
	for sv in steam_vent_nodes:
		sv["hit_cd"] = maxf(0.0, float(sv["hit_cd"]) - delta)
		var period := maxf(0.5, float(sv["period"]))
		var active_dur := clampf(float(sv["active_dur"]), 0.2, period - 0.5)
		var timer := fposmod(float(sv["timer"]) + delta, period)
		sv["timer"] = timer
		var warn_start := maxf(0.0, period - active_dur - 0.7)
		var active_start := period - active_dur
		var is_warn := (timer >= warn_start and timer < active_start)
		var is_active := (timer >= active_start)
		sv["warning"] = is_warn
		sv["active"] = is_active

		var gauge: Polygon2D = sv["gauge"]
		var plume: CPUParticles2D = sv["plume"]
		if is_instance_valid(gauge):
			gauge.color = Color("#ff6238", 0.92) if is_active else (Color("#ffcf56", 0.75) if is_warn else Color("#ffb347", 0.12))
		if is_instance_valid(plume):
			plume.emitting = is_active

		if is_active and is_instance_valid(defne) and float(sv["hit_cd"]) <= 0.0:
			var area: Area2D = sv["area"]
			if is_instance_valid(area) and area.overlaps_body(defne):
				sv["hit_cd"] = 0.6
				emit_signal("hazard_hit", String(sv["id"]), "steam_vent")

func update_dynamic_hazards(delta: float, defne_wx: float, defne_height: float, braced: bool) -> void:
	if not _lodos_cfg.is_empty():
		var period := maxf(1.0, float(_lodos_cfg.get("period", 8.0)))
		var warn_dur := float(_lodos_cfg.get("warn_dur", 2.0))
		var active_dur := float(_lodos_cfg.get("active_dur", 2.6))
		var push_dir := float(_lodos_cfg.get("push_dir", -1.0))
		_lodos_timer = fposmod(_lodos_timer + delta, period)
		var calm_end := maxf(0.2, period - warn_dur - active_dur)
		var warn_end := maxf(calm_end, period - active_dur)
		var is_warn := (_lodos_timer >= calm_end and _lodos_timer < warn_end)
		var is_active := (_lodos_timer >= warn_end)

		var sheltered := false
		for sh in shelter_nodes:
			var sh_x := float(sh["x"])
			var sh_w := float(sh["width"])
			var in_zone := absf(defne_wx - sh_x) <= sh_w * 0.55
			if in_zone:
				sheltered = true
			var aura: Polygon2D = sh["aura"]
			if is_instance_valid(aura):
				aura.color = Color("#9fd8ff", 0.24 if (in_zone and (is_warn or is_active)) else (0.10 if (is_warn or is_active) else 0.0))

		_lodos_state = {
			"active": is_active,
			"warning": is_warn,
			"push_dir": push_dir,
			"sheltered": sheltered,
		}

		if is_instance_valid(_lodos_streaks):
			_lodos_streaks.visible = (is_warn or is_active)
			var speed := 950.0 if is_active else 380.0
			var col := Color("#dceeff", 0.68) if is_active else Color("#ffd88f", 0.32)
			for ln in _lodos_streaks_list:
				if is_instance_valid(ln):
					ln.default_color = col
					ln.position.x += push_dir * speed * delta
					if ln.position.x < -260.0:
						ln.position.x += 1600.0
					elif ln.position.x > 1420.0:
						ln.position.x -= 1600.0

		for dz in debris_nodes:
			var dz_period := maxf(1.5, float(dz["period"]))
			var t := float(dz["timer"]) + delta
			var ring: Polygon2D = dz["ring"]
			var beam: Polygon2D = dz["beam"]
			if t >= dz_period:
				t -= dz_period
				dz["flash"] = 0.22
				if is_instance_valid(ring):
					ring.color = Color("#ff8c4a", 0.0)
				if is_instance_valid(beam):
					beam.color = Color("#e0f4ff", 0.85)
				if absf(defne_wx - float(dz["x"])) <= float(dz["radius"]) and defne_height < 1.8 and not sheltered and not braced:
					emit_signal("hazard_hit", String(dz["id"]), "debris")
			elif float(dz.get("flash", 0.0)) > 0.0:
				var fl := maxf(0.0, float(dz.get("flash", 0.0)) - delta)
				dz["flash"] = fl
				if is_instance_valid(ring):
					ring.color = Color("#ff8c4a", 0.0)
				if is_instance_valid(beam):
					beam.color = Color("#e0f4ff", 0.85 * (fl / 0.22))
			elif t >= dz_period - 1.1:
				var pulse := 0.42 + 0.28 * sin(time_sec * 16.0)
				if is_instance_valid(ring):
					ring.color = Color("#ff8c4a", pulse)
				if is_instance_valid(beam):
					beam.color = Color("#bfe6ff", 0.14)
			else:
				if is_instance_valid(ring):
					ring.color = Color("#ff8c4a", 0.0)
				if is_instance_valid(beam):
					beam.color = Color("#bfe6ff", 0.0)
			dz["timer"] = t

	if not steam_vent_nodes.is_empty():
		_steam_ticked_this_frame = true
		_advance_steam_vents(delta)

func get_lodos_state() -> Dictionary:
	return _lodos_state.duplicate()

func set_creeping_shadow(progress_darkness: float) -> void:
	_creeping_shadow = clampf(progress_darkness, 0.0, 1.0)
	_apply_festival_lighting()

func _apply_festival_lighting() -> void:
	var total := maxi(1, festival_lantern_total)
	var u := float(festival_level) / float(total)
	if u >= 1.0:
		if canvas_mod:
			canvas_mod.color = Color("#fff2dc")
		if bg_strip:
			bg_strip.modulate = Color("#fff2dc")
		if mid_strip:
			mid_strip.modulate = Color("#fff4e0")
		return

	var base_dark := Color("#aeb6d4").lerp(Color("#525a82"), _creeping_shadow * (1.0 - u))
	var c := base_dark.lerp(Color("#fff2dc"), u)
	if canvas_mod:
		canvas_mod.color = c
	if bg_strip:
		bg_strip.modulate = Color("#6f779c").lerp(Color("#fff2dc"), u)
	if mid_strip:
		mid_strip.modulate = Color("#6a7296").lerp(Color("#fff4e0"), u)

func set_ritual_step(step_idx: int) -> void:
	_ritual_step = step_idx
	for mid in ritual_lantern_visuals:
		var info: Dictionary = ritual_lantern_visuals[mid]
		var idx := int(info["index"])
		var pips: Array = info["pips"]
		var ring: Polygon2D = info["ring"]
		var lit_done := idx < _ritual_step
		var is_next := idx == _ritual_step
		for p in pips:
			if is_instance_valid(p):
				(p as Polygon2D).color = Color("#ffd86b", 0.95) if lit_done else (Color("#fff2b2", 0.95) if is_next else Color("#96a2d8", 0.55))
		if is_instance_valid(ring):
			ring.color = Color("#ffd86b", 0.35 if is_next else 0.0)

func set_phase2_arena(active: bool) -> void:
	_phase2_active = active
	if is_instance_valid(_phase2_overlay):
		_phase2_overlay.visible = active
		_phase2_overlay.color = Color(0.24, 0.06, 0.32, 0.22 if active else 0.0)

func update_patrols(delta: float) -> void:
	var frame := Engine.get_process_frames()
	if _patrols_ticked_this_frame and _patrols_ticked_frame == frame:
		return
	_patrols_ticked_this_frame = true
	_patrols_ticked_frame = frame
	var ch_id := String(chapter.get("id", "zeytinlik"))
	for ph in patrol_hazards:
		var area: Area2D = ph["area"]
		if not is_instance_valid(area):
			continue
		var hid := String(ph["id"])
		if not hazard_nodes.has(hid):
			continue
		var speed := float(ph["speed"])
		var span := float(ph["span"])
		var new_phase := float(ph["phase"]) + delta * speed
		ph["phase"] = new_phase
		var cur_wx := float(ph["base_x"]) + sin(new_phase) * span
		var cur_px := cur_wx * ChaptersData.WORLD_SCALE
		var y_off := float(ph["y_offset"])
		var cur_py := ChaptersData.ground_pixel_y(ch_id, cur_wx) - y_off * ChaptersData.WORLD_SCALE - float(ph["base_y_sub"])
		var knd := String(ph.get("kind", ""))
		if bool(ph.get("is_wisp", false)):
			cur_py += sin(new_phase * 2.2) * 9.0
		elif knd == "jellyfish_mine":
			cur_py += sin(new_phase * 2.4) * 34.0
		elif knd == "rock_falcon":
			cur_py += sin(new_phase * 3.0) * 14.0
		area.position = Vector2(cur_px, cur_py)

		if bool(ph["is_rolling"]):
			var sp: Node2D = ph.get("visual", null)
			if is_instance_valid(sp):
				var vx := cos(new_phase) * span * speed
				sp.rotation += vx * delta * 1.4
		elif bool(ph.get("is_wisp", false)) or knd == "rock_falcon":
			var sp: Node2D = ph.get("visual", null)
			if is_instance_valid(sp):
				var vx := cos(new_phase) * span * speed
				if sp is Sprite2D:
					(sp as Sprite2D).flip_h = (vx > 0.0)
				sp.rotation = clampf(vx * 0.035, -0.14, 0.14)

func _add_flicker_light(parent: Node2D, pos: Vector2, col: Color, base_e: float, sc: float, phase: float) -> Dictionary:
	var pl := PointLight2D.new()
	pl.texture = _light_tex
	pl.position = pos
	pl.color = col
	pl.energy = base_e
	pl.texture_scale = sc
	parent.add_child(pl)
	return {"light": pl, "base": base_e, "phase": phase}

func _make_circle_poly(r: float, col: Color, segs: int = 16) -> Polygon2D:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in range(segs):
		var a := float(k) / float(segs) * TAU
		pts.append(Vector2(cos(a) * r, sin(a) * r))
	poly.polygon = pts
	poly.color = col
	return poly

func _spawn_collectible(ch_id: String, col: Dictionary) -> void:
	var cid := String(col["id"])
	var kind := String(col["kind"])
	var px := float(col["x"]) * ChaptersData.WORLD_SCALE

	if kind == "digSpot":
		var ground_y := ChaptersData.ground_pixel_y(ch_id, float(col["x"]))
		var area := Area2D.new()
		area.position = Vector2(px, ground_y)
		area.z_index = 4
		area.set_meta("is_dig_spot", true)
		area.set_meta("base_y", ground_y)
		area.set_meta("phase", float(col["x"]) * 0.45)

		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 36.0
		shape.shape = circle
		area.add_child(shape)

		var shadow := Polygon2D.new()
		var spts := PackedVector2Array()
		for k in range(14):
			var a := float(k) / 14.0 * TAU
			spts.append(Vector2(cos(a) * 28.0, sin(a) * 7.0))
		shadow.polygon = spts
		shadow.color = Color(0.06, 0.04, 0.02, 0.45)
		shadow.position = Vector2(0, 3)
		area.add_child(shadow)

		var mound := Polygon2D.new()
		var mpts := PackedVector2Array()
		for k in range(11):
			var u := float(k) / 10.0
			var mx := lerpf(-24.0, 24.0, u)
			var my := 2.0 - sin(u * PI) * 17.0
			mpts.append(Vector2(mx, my))
		mound.polygon = mpts
		mound.color = Color("#5c3d26")
		area.add_child(mound)

		var ridge := Polygon2D.new()
		var rpts := PackedVector2Array()
		for k in range(9):
			var u := float(k) / 8.0
			var rx := lerpf(-15.0, 15.0, u)
			var ry := -3.0 - sin(u * PI) * 9.0
			rpts.append(Vector2(rx, ry))
		ridge.polygon = rpts
		ridge.color = Color("#7c5538", 0.85)
		area.add_child(ridge)

		var glint := Node2D.new()
		glint.name = "Glint"
		glint.position = Vector2(3, -9)
		glint.add_child(_make_circle_poly(9.0, Color("#ffd966", 0.35)))
		glint.add_child(_make_circle_poly(4.2, Color("#fff5c0", 0.95)))
		area.add_child(glint)

		add_child(area)
		collectible_nodes[cid] = area
		return

	var py := ChaptersData.ground_pixel_y(ch_id, float(col["x"])) - float(col["y"]) * ChaptersData.WORLD_SCALE

	var area := Area2D.new()
	area.position = Vector2(px, py)
	area.z_index = 12
	area.set_meta("base_y", py)
	area.set_meta("phase", float(col["x"]) * 0.45)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 48.0 if kind == "windRing" else 30.0
	shape.shape = circle
	area.add_child(shape)

	var r := 28.0 if kind == "windRing" else 15.0
	var base_c := Color("#8ff4ff") if kind == "seaspark" else Color("#ffd966")
	area.add_child(_make_circle_poly(r * 1.9, Color(base_c.r, base_c.g, base_c.b, 0.22)))
	area.add_child(_make_circle_poly(r * 1.15, Color(base_c.r, base_c.g, base_c.b, 0.62)))
	area.add_child(_make_circle_poly(r * 0.55, Color("#fffdf0")))

	if kind == "windRing":
		var outer_ring := _make_circle_poly(r * 1.45, Color("#fff2b5", 0.22), 20)
		area.add_child(outer_ring)

	area.body_entered.connect(func(body):
		if body == defne:
			emit_signal("collectible_picked", cid, kind)
			clear_collectible(cid)
	)
	add_child(area)
	collectible_nodes[cid] = area

func _is_defne_clearing_jumpable(meta: Dictionary) -> bool:
	if not bool(meta.get("jumpable", false)) or not is_instance_valid(defne):
		return false
	var clear_h := float(meta.get("clear_height", 28.0))
	var height_above_sea := (ChaptersData.GROUND_BASE_Y - 10.0) - defne.position.y
	if defne.has_method("get_height_above_sea"):
		height_above_sea = maxf(height_above_sea, float(defne.call("get_height_above_sea")))
	return height_above_sea >= clear_h

func _spawn_hazard(ch_id: String, hz: Dictionary) -> void:
	var hid := String(hz["id"])
	var kind := String(hz["kind"])
	var wx := float(hz["x"])
	var y_off := float(hz.get("y_offset", 0.0))
	var px := wx * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, wx) - y_off * ChaptersData.WORLD_SCALE
	var is_wisp := (kind == "bramble_patrol")
	var is_land_thorn := (kind == "bramble" or is_wisp)
	var base_y_sub := 0.0 if (kind == "gustCloud" or y_off > 0.0) else (56.0 if is_wisp else (38.0 if is_land_thorn else 32.0))

	var area := Area2D.new()
	area.position = Vector2(px, gy - base_y_sub)
	area.z_index = 8 if is_land_thorn else 11
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = float(hz["radius"]) * 28.0
	shape.shape = circle
	area.add_child(shape)

	var visual_node: Node2D = null
	if is_wisp:
		var sh := Polygon2D.new()
		var spts := PackedVector2Array()
		for k in range(14):
			var a := float(k) / 14.0 * TAU
			spts.append(Vector2(cos(a) * 34.0, sin(a) * 8.0))
		sh.polygon = spts
		sh.color = Color(0.05, 0.03, 0.06, 0.26)
		sh.position = Vector2(0, 56)
		sh.z_index = -1
		area.add_child(sh)

		var sp := Sprite2D.new()
		var wtex: Texture2D = load("res://assets/ch1/thorn_wisp.png")
		if wtex == null:
			wtex = load("res://assets/ch1/bramble_thorn.png")
		sp.texture = wtex
		sp.scale = Vector2(0.22, 0.22)
		sp.position = Vector2(0, -2)
		area.add_child(sp)
		visual_node = sp

		var wisp_trail := CPUParticles2D.new()
		wisp_trail.amount = 12
		wisp_trail.lifetime = 1.4
		wisp_trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		wisp_trail.emission_sphere_radius = 22.0
		wisp_trail.gravity = Vector2(0, -24)
		wisp_trail.scale_amount_min = 2.5
		wisp_trail.scale_amount_max = 4.8
		wisp_trail.color = Color("#b384ff", 0.52)
		area.add_child(wisp_trail)
	elif kind == "bramble":
		var sh := Polygon2D.new()
		var spts := PackedVector2Array()
		for k in range(14):
			var a := float(k) / 14.0 * TAU
			spts.append(Vector2(cos(a) * 44.0, sin(a) * 11.0))
		sh.polygon = spts
		sh.color = Color(0.05, 0.03, 0.02, 0.42)
		sh.position = Vector2(0, 40)
		sh.z_index = -1
		area.add_child(sh)

		var sp := Sprite2D.new()
		var btex: Texture2D = load("res://assets/ch1/bramble_thorn.png")
		if btex == null:
			btex = load("res://assets/ch1/stone_wall.png")
		sp.texture = btex
		sp.scale = Vector2(0.22, 0.22)
		sp.position = Vector2(0, 2)
		var bmat := ShaderMaterial.new()
		bmat.shader = _wind_shader
		bmat.set_shader_parameter("amp", 8.0)
		bmat.set_shader_parameter("speed", 2.4)
		bmat.set_shader_parameter("phase", wx)
		sp.material = bmat
		area.add_child(sp)
		visual_node = sp

		var spores := CPUParticles2D.new()
		spores.amount = 10
		spores.lifetime = 1.6
		spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		spores.emission_sphere_radius = 28.0
		spores.gravity = Vector2(0, -18)
		spores.scale_amount_min = 2.5
		spores.scale_amount_max = 4.5
		spores.color = Color("#9b7bd8", 0.55)
		area.add_child(spores)
	elif kind == "rolling_stone":
		var boulder := Sprite2D.new()
		boulder.texture = load("res://assets/ch1/rolling_boulder.png")
		boulder.scale = Vector2(0.34, 0.34)
		boulder.position = Vector2(0, -4)
		area.add_child(boulder)
		visual_node = boulder
	elif kind == "reef":
		var sp := Sprite2D.new()
		sp.texture = load("res://assets/ch2/reef_rock.png")
		sp.scale = Vector2(0.26, 0.26)
		area.add_child(sp)
		visual_node = sp
	elif kind == "wave_crest":
		var sp := Sprite2D.new()
		sp.texture = load("res://assets/ch2/sea_waves_band.png")
		sp.scale = Vector2(0.16, 0.16)
		sp.modulate = Color("#8ef8ff")
		area.add_child(sp)
		var foam := Polygon2D.new()
		foam.polygon = PackedVector2Array([
			Vector2(-32, 6), Vector2(-14, -22), Vector2(14, -24), Vector2(34, 6)
		])
		foam.color = Color("#d8fbff", 0.72)
		area.add_child(foam)
		visual_node = sp
	elif kind == "whirlpool":
		var sp := Sprite2D.new()
		sp.texture = load("res://assets/ch2/sea_waves_band.png")
		sp.scale = Vector2(0.14, 0.14)
		sp.modulate = Color("#72f0ff")
		area.add_child(sp)
		visual_node = sp
	elif kind == "jellyfish_mine":
		var sp := Sprite2D.new()
		var jtex: Texture2D = load("res://assets/ch2/jellyfish_mine.png")
		if jtex != null:
			sp.texture = jtex
		sp.scale = Vector2(0.18, 0.18)
		area.add_child(sp)
		visual_node = sp
	elif kind == "rock_falcon":
		var sp := Sprite2D.new()
		var rtex: Texture2D = load("res://assets/ch3/rock_falcon.png")
		if rtex != null:
			sp.texture = rtex
		sp.scale = Vector2(0.22, 0.22)
		area.add_child(sp)
		visual_node = sp
	elif kind == "shadow_spark":
		var core := Node2D.new()
		core.add_child(_make_circle_poly(30.0, Color("#49337a", 0.38), 14))
		core.add_child(_make_circle_poly(16.0, Color("#9a6eff", 0.85), 12))
		core.add_child(_make_circle_poly(7.0, Color("#eedbff", 0.95), 10))
		area.add_child(core)
		var sparks := CPUParticles2D.new()
		sparks.amount = 12
		sparks.lifetime = 1.1
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		sparks.emission_sphere_radius = 18.0
		sparks.gravity = Vector2(0, -24)
		sparks.scale_amount_min = 3.0
		sparks.scale_amount_max = 5.5
		sparks.color = Color("#b388ff", 0.7)
		area.add_child(sparks)
		visual_node = core
	else:
		var sp := Sprite2D.new()
		sp.texture = load("res://assets/shared/cloud_painted.png")
		sp.scale = Vector2(0.32, 0.32)
		sp.modulate = Color("#4a3f66")
		area.add_child(sp)
		visual_node = sp

	var haz_glow := Sprite2D.new()
	haz_glow.name = "HazardRimGlow"
	haz_glow.texture = _light_tex
	var hg_mat := CanvasItemMaterial.new()
	hg_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	haz_glow.material = hg_mat
	haz_glow.z_index = -1
	haz_glow.scale = Vector2(1.15, 0.95)
	haz_glow.modulate = Color("#ff7a9e", 0.46) if (ch_id == "fenerburnu" or ch_id == "taskasaba") else Color("#ff88aa", 0.24)
	area.add_child(haz_glow)

	var jumpable := bool(hz.get("jumpable", false))
	var meta := {
		"id": hid,
		"kind": kind,
		"area": area,
		"jumpable": jumpable,
		"clear_height": float(hz.get("clear_height", 28.0)),
		"overlap_cd": 0.0,
		"light_shy": bool(hz.get("light_shy", false)),
		"retract": 0.0,
		"x": wx,
	}
	hazard_meta[hid] = meta

	if jumpable:
		var crest_hint := Line2D.new()
		crest_hint.points = PackedVector2Array([Vector2(-26, -24), Vector2(0, -34), Vector2(26, -24)])
		crest_hint.width = 3.0
		crest_hint.default_color = Color("#aef8ff", 0.65)
		area.add_child(crest_hint)

	area.body_entered.connect(func(body):
		if body == defne:
			if _is_defne_clearing_jumpable(meta) or float(meta.get("retract", 0.0)) > 0.6:
				return
			meta["overlap_cd"] = 0.45
			emit_signal("hazard_hit", hid, kind)
	)
	add_child(area)
	hazard_nodes[hid] = area

	var patrol_range := float(hz.get("patrol_range", 0.0))
	if patrol_range > 0.0 or kind == "rolling_stone" or kind == "bramble_patrol" or kind == "shadow_spark":
		patrol_hazards.append({
			"id": hid,
			"kind": kind,
			"area": area,
			"visual": visual_node,
			"base_x": wx,
			"y_offset": y_off,
			"base_y_sub": base_y_sub,
			"span": patrol_range if patrol_range > 0.0 else 4.0,
			"speed": float(hz.get("patrol_speed", 2.0)),
			"phase": wx * 0.25,
			"is_rolling": (kind == "rolling_stone"),
			"is_wisp": is_wisp,
		})

func _spawn_encounter(ch_id: String, enc: Dictionary) -> void:
	var eid := String(enc["id"])
	var enc_wx := float(enc.get("at", enc.get("x", 0.0)))
	var px := enc_wx * ChaptersData.WORLD_SCALE
	var is_balloon := String(chapter["mode"]) == "balloon"
	var is_boss := bool(enc.get("is_boss", true))
	var gy := ChaptersData.ground_pixel_y(ch_id, enc_wx) - (390.0 if is_balloon else 88.0)

	var area := Area2D.new()
	area.position = Vector2(px, gy)
	area.z_index = 12
	area.set_meta("base_y", gy)

	var tint: Color = enc["tint"]
	var shape := CollisionShape2D.new()
	if is_balloon:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(140.0, 520.0)
		shape.shape = rect
		area.add_child(shape)

		var outer_col := Polygon2D.new()
		outer_col.polygon = PackedVector2Array([
			Vector2(-68, -240), Vector2(68, -240), Vector2(46, 0), Vector2(68, 240),
			Vector2(-68, 240), Vector2(-46, 0)
		])
		outer_col.color = Color(tint.r, tint.g, tint.b, 0.14)
		area.add_child(outer_col)

		var inner_col := Polygon2D.new()
		inner_col.polygon = PackedVector2Array([
			Vector2(-36, -240), Vector2(36, -240), Vector2(22, 0), Vector2(36, 240),
			Vector2(-36, 240), Vector2(-22, 0)
		])
		inner_col.color = Color(tint.r, tint.g, tint.b, 0.22)
		area.add_child(inner_col)

		var swirl := CPUParticles2D.new()
		swirl.amount = 28
		swirl.lifetime = 1.6
		swirl.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		swirl.emission_rect_extents = Vector2(56, 225)
		swirl.gravity = Vector2(-45, -60)
		swirl.scale_amount_min = 3.5
		swirl.scale_amount_max = 7.0
		swirl.color = Color(tint.r, tint.g, tint.b, 0.55)
		area.add_child(swirl)

		area.add_child(_soft_glow(96.0 if is_boss else 74.0, Color(tint.r, tint.g, tint.b, 0.40)))
	else:
		var circle := CircleShape2D.new()
		circle.radius = 68.0 if is_boss else 56.0
		shape.shape = circle
		area.add_child(shape)

		area.add_child(_soft_glow(78.0 if is_boss else 60.0, Color(tint.r, tint.g, tint.b, 0.40)))

	var sp := Sprite2D.new()
	sp.texture = load(String(enc.get("sprite", "res://assets/spirits/spirit_mist.png")))
	var base_sc := (0.38 if is_balloon else 0.30) * (1.0 if is_boss else 0.78)
	sp.scale = Vector2(base_sc, base_sc)
	sp.modulate = Color.WHITE.lerp(tint, 0.25 if is_boss else 0.42)
	area.add_child(sp)

	area.body_entered.connect(func(body):
		if body == defne:
			emit_signal("encounter_triggered", enc)
	)
	add_child(area)
	encounter_nodes[eid] = area
	if enc.has("sneak"):
		var sc: Dictionary = enc["sneak"]
		sneak_encounters[eid] = {"sprite": sp, "period": float(sc.get("period", 4.0)), "open": float(sc.get("open", 2.2)), "base": sp.modulate}

func _spawn_one_shot_burst(world_pos: Vector2, col: Color, count: int) -> void:
	var p := CPUParticles2D.new()
	p.position = world_pos
	p.z_index = 22
	p.amount = count
	p.lifetime = 0.65
	p.one_shot = true
	p.explosiveness = 0.92
	p.spread = 180.0
	p.initial_velocity_min = 65.0
	p.initial_velocity_max = 175.0
	p.gravity = Vector2(0, 210)
	p.scale_amount_min = 4.0
	p.scale_amount_max = 8.0
	p.color = col
	p.emitting = true
	add_child(p)
	var tree := get_tree()
	if tree != null:
		var pid: int = p.get_instance_id()
		tree.create_timer(0.95).timeout.connect(func():
			if is_instance_id_valid(pid):
				var inst: Object = instance_from_id(pid)
				if inst is Node:
					(inst as Node).queue_free()
		)

func _detach_and_free(n: Node) -> void:
	if is_instance_valid(n):
		if n.get_parent():
			n.get_parent().remove_child(n)
		n.queue_free()

func clear_collectible(id: String) -> void:
	if collectible_nodes.has(id):
		var n: Node = collectible_nodes[id]
		collectible_nodes.erase(id)
		if is_instance_valid(n):
			if n is Node2D:
				_spawn_one_shot_burst((n as Node2D).position, Color("#ffe37d"), 16)
			if Engine.is_in_physics_frame():
				if n is Area2D:
					(n as Area2D).set_deferred("monitoring", false)
					(n as Area2D).set_deferred("monitorable", false)
				if n is CanvasItem:
					(n as CanvasItem).visible = false
				call_deferred("_detach_and_free", n)
			else:
				_detach_and_free(n)

func dig_spot(col_id: String) -> void:
	if not collectible_nodes.has(col_id):
		return
	var n: Node = collectible_nodes[col_id]
	collectible_nodes.erase(col_id)
	emit_signal("collectible_picked", col_id, "digSpot")
	if is_instance_valid(n) and n is Node2D:
		var pos := (n as Node2D).position
		_spawn_one_shot_burst(pos + Vector2(0, -6), Color("#8c5c34"), 14)
		_spawn_one_shot_burst(pos + Vector2(0, -12), Color("#ffe37d"), 18)
		var tw := n.create_tween()
		tw.set_parallel(true)
		tw.tween_property(n, "scale", Vector2(1.25, 0.25), 0.32)
		tw.tween_property(n, "modulate:a", 0.0, 0.32)
		tw.chain().tween_callback(n.queue_free)

func clear_hazard(id: String) -> void:
	hazard_meta.erase(id)
	if hazard_nodes.has(id):
		var n: Node = hazard_nodes[id]
		hazard_nodes.erase(id)
		if is_instance_valid(n):
			if n is Node2D:
				_spawn_one_shot_burst((n as Node2D).position, Color("#d4b4ff"), 22)
			if Engine.is_in_physics_frame():
				if n is Area2D:
					(n as Area2D).set_deferred("monitoring", false)
					(n as Area2D).set_deferred("monitorable", false)
				if n is CanvasItem:
					(n as CanvasItem).visible = false
				call_deferred("_detach_and_free", n)
			else:
				_detach_and_free(n)

func clear_encounter(id: String) -> void:
	if encounter_nodes.has(id):
		var n: Node = encounter_nodes[id]
		encounter_nodes.erase(id)
		if is_instance_valid(n):
			if Engine.is_in_physics_frame():
				if n is Area2D:
					(n as Area2D).set_deferred("monitoring", false)
					(n as Area2D).set_deferred("monitorable", false)
				if n is CanvasItem:
					(n as CanvasItem).visible = false
				call_deferred("_detach_and_free", n)
			else:
				_detach_and_free(n)

# Lantern reflection (sea chapters): a soft amber shimmer rises on the water as the boat
# nears an unlit buoy or a hidden cove, so the lantern itself points the way.
var _reflections: Dictionary = {}
var _reflections_built := false

func _update_reflections() -> void:
	if chapter.is_empty() or String(chapter.get("mode", "")) != "boat" or defne == null:
		return
	if not _reflections_built:
		_reflections_built = true
		for m in chapter.get("moments", []):
			var kind := String(m.get("kind", ""))
			if kind != "buoy" and kind != "secret":
				continue
			var r := Sprite2D.new()
			r.texture = _light_tex
			var rm := CanvasItemMaterial.new()
			rm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			r.material = rm
			r.z_index = 3
			r.position = Vector2(float(m["at"]) * ChaptersData.WORLD_SCALE, 512.0)
			r.scale = Vector2(1.1, 2.8)
			r.modulate = Color("#ffe08a", 0.0)
			add_child(r)
			_reflections[String(m["id"])] = {"node": r, "at": float(m["at"]), "lit": false}
	var px := defne.position.x / ChaptersData.WORLD_SCALE
	for mid in _reflections:
		var e: Dictionary = _reflections[mid]
		var n: Sprite2D = e["node"]
		if not is_instance_valid(n):
			continue
		var target := 0.0
		if not bool(e["lit"]):
			var near := clampf(1.0 - absf(px - float(e["at"])) / 10.0, 0.0, 1.0)
			target = near * 1.0 * (0.8 + 0.2 * sin(time_sec * 3.1 + float(e["at"])))
		n.modulate.a = lerpf(n.modulate.a, target, 0.08)

func mark_moment_lit(moment_id: String) -> void:
	if _reflections.has(moment_id):
		(_reflections[moment_id] as Dictionary)["lit"] = true
	if moment_visuals.has(moment_id):
		var entry: Dictionary = moment_visuals[moment_id]
		entry["lit"] = true
		var sp: Sprite2D = entry["sprite"]
		var fl: Dictionary = entry["light_entry"]
		var pl: PointLight2D = fl["light"]
		var halo: Sprite2D = entry["halo"]
		fl["enabled"] = true
		fl["base"] = 1.65
		if is_instance_valid(pl):
			pl.enabled = true
			pl.color = Color("#ffcf63")
			pl.texture_scale = 3.2
			pl.energy = 1.65
		if is_instance_valid(halo):
			halo.modulate = Color("#ffd466", 0.55)
		if is_instance_valid(sp):
			sp.modulate = Color("#fff4d6")
			var base_sc: Vector2 = entry["base_scale"]
			var tw := sp.create_tween()
			tw.tween_property(sp, "scale", base_sc * 1.18, 0.16)
			tw.tween_property(sp, "scale", base_sc, 0.22)
			_spawn_one_shot_burst(sp.position + Vector2(0, -65.0 * base_sc.y), Color("#ffd86b"), 18)
	else:
		for m in chapter.get("moments", []):
			if String(m["id"]) == moment_id:
				var by := defne.position.y - 36.0 if defne != null else ChaptersData.ground_pixel_y(String(chapter["id"]), float(m["at"])) - 36.0
				_spawn_one_shot_burst(Vector2(float(m["at"]) * ChaptersData.WORLD_SCALE, by), Color("#ffd86b"), 14)
				break

func warm_festival() -> void:
	var total := maxi(1, festival_lantern_total)
	festival_level = mini(total, festival_level + 1)
	set_ritual_step(festival_level)
	_apply_festival_lighting()

func update_train_visuals(delta: float = 0.0) -> void:
	_train_scroll_offset += delta * 260.0
	var span := _train_track_max_x - _train_track_min_x
	if span <= 1.0:
		return
	for sl in train_sleepers:
		if is_instance_valid(sl):
			sl.position.x -= delta * 280.0
			if sl.position.x < _train_track_min_x:
				sl.position.x += span
	for pole in train_poles:
		if is_instance_valid(pole):
			pole.position.x -= delta * 170.0
			if pole.position.x < _train_track_min_x:
				pole.position.x += span

func trigger_shake(sec: float = 0.35) -> void:
	shake_timer = sec

func _spawn_dolphin_actor(start_x: float, end_x: float, tx: float, dir: float, scale_mul: float = 1.0, delay: float = 0.0) -> void:
	var dolphin := Node2D.new()
	dolphin.name = "DolphinCompanionFX"
	dolphin.z_index = 15
	dolphin.position = Vector2(start_x, 558.0)
	dolphin.scale = Vector2(dir * scale_mul, scale_mul)

	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-34, 4), Vector2(-22, -6), Vector2(-4, -14), Vector2(18, -11),
		Vector2(36, -2), Vector2(44, 3), Vector2(28, 7), Vector2(4, 10),
		Vector2(-18, 8), Vector2(-36, 9)
	])
	body.color = Color("#3d7ea6")
	dolphin.add_child(body)

	var belly := Polygon2D.new()
	belly.polygon = PackedVector2Array([
		Vector2(-24, 5), Vector2(-6, 1), Vector2(16, 1), Vector2(30, 3),
		Vector2(22, 8), Vector2(2, 10), Vector2(-18, 7)
	])
	belly.color = Color("#9ee6f2")
	dolphin.add_child(belly)

	var dorsal := Polygon2D.new()
	dorsal.polygon = PackedVector2Array([
		Vector2(-6, -13), Vector2(-16, -28), Vector2(4, -13)
	])
	dorsal.color = Color("#32698c")
	dolphin.add_child(dorsal)

	var fluke := Polygon2D.new()
	fluke.polygon = PackedVector2Array([
		Vector2(-34, 5), Vector2(-50, -7), Vector2(-44, 5), Vector2(-52, 16)
	])
	fluke.color = Color("#32698c")
	dolphin.add_child(fluke)

	var pec := Polygon2D.new()
	pec.polygon = PackedVector2Array([
		Vector2(6, 6), Vector2(-2, 19), Vector2(15, 7)
	])
	pec.color = Color("#5a9dc4")
	dolphin.add_child(pec)

	var eye := _make_circle_poly(2.2, Color("#18293a"), 8)
	eye.position = Vector2(24, -2)
	dolphin.add_child(eye)

	add_child(dolphin)
	if is_inside_tree():
		_spawn_one_shot_burst(Vector2(start_x, 535.0), Color("#9be8f2"), 16)

	var burst_done := [false]
	var tw := dolphin.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_method(func(u: float):
		if not is_instance_valid(dolphin):
			return
		var px := lerpf(start_x, end_x, u)
		var py := lerpf(558.0, 565.0, u) - sin(u * PI) * 175.0
		dolphin.position = Vector2(px, py)
		dolphin.rotation = cos(u * PI) * 0.62 * dir
		if u >= 0.5 and not burst_done[0]:
			burst_done[0] = true
			if is_inside_tree():
				_spawn_one_shot_burst(Vector2(tx, 520.0), Color("#b8f5ff"), 18)
	, 0.0, 1.0, 0.85)
	tw.tween_callback(func():
		if is_inside_tree():
			_spawn_one_shot_burst(Vector2(end_x, 535.0), Color("#9be8f2"), 14)
		if is_instance_valid(dolphin):
			dolphin.queue_free()
	)

func summon_dolphin(target_px) -> void:
	var tx: float = target_px.x if target_px is Vector2 else float(target_px)
	var start_x: float = defne.position.x - float(defne.facing) * 110.0 if defne != null else tx - 140.0
	var dir: float = 1.0 if tx >= start_x else -1.0
	var end_x: float = tx + dir * 80.0

	if _dolphin_chain_timer > 0.0:
		_dolphin_chain_count += 1
	else:
		_dolphin_chain_count = 1
	_dolphin_chain_timer = 4.5

	_spawn_dolphin_actor(start_x, end_x, tx, dir, 1.0, 0.0)
	if _dolphin_chain_count >= 2:
		_spawn_dolphin_actor(start_x + dir * 28.0, end_x + dir * 32.0, tx + dir * 20.0, dir, 0.78, 0.12)
		if is_inside_tree():
			_spawn_one_shot_burst(Vector2(tx, 510.0), Color("#9ef8ff"), 20)

func trigger_wind_lantern(target_px) -> void:
	var tx: float = target_px.x if target_px is Vector2 else float(target_px)
	var start_pos: Vector2 = defne.position + Vector2(0.0, -110.0) if defne != null else Vector2(tx - 200.0, 260.0)
	var end_pos: Vector2 = target_px if target_px is Vector2 else Vector2(tx, start_pos.y)

	var fx := Node2D.new()
	fx.name = "WindLanternFX"
	fx.position = start_pos
	fx.z_index = 15

	var halo := Sprite2D.new()
	halo.texture = _light_tex
	var hmat := CanvasItemMaterial.new()
	hmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = hmat
	halo.modulate = Color("#ffd875", 0.85)
	halo.scale = Vector2(1.4, 1.4)
	fx.add_child(halo)

	var ribbon := Line2D.new()
	ribbon.points = PackedVector2Array([Vector2(-46, 8), Vector2(-18, -6), Vector2(0, 0), Vector2(22, -4)])
	ribbon.width = 7.0
	ribbon.default_color = Color("#ffe594", 0.85)
	fx.add_child(ribbon)

	fx.add_child(_make_circle_poly(14.0, Color("#ffd875", 0.65), 14))
	fx.add_child(_make_circle_poly(7.0, Color("#fff8d6", 0.95), 12))

	add_child(fx)
	if is_inside_tree():
		_spawn_one_shot_burst(end_pos, Color("#ffd875"), 20)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "position", end_pos, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(halo, "scale", Vector2(3.1, 3.1), 0.55)
	tw.tween_property(fx, "modulate:a", 0.0, 0.55).set_delay(0.12)
	tw.chain().tween_callback(fx.queue_free)

func trigger_hit_stop(sec: float = 0.045) -> void:
	hit_stop_timer = maxf(hit_stop_timer, sec)
	if defne != null:
		defne.hit_stop_frozen = true

func _physics_process(delta: float) -> void:
	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - delta)
		if hit_stop_timer <= 0.0 and defne != null:
			defne.hit_stop_frozen = false

func _process(delta: float) -> void:
	_update_sneak_visuals()
	_update_tide_visuals()
	_update_lantern_ledges()
	_update_reflections()
	_update_fg_occluders(delta)
	if hit_stop_timer > 0.0:
		time_sec += delta
		if not defne.paused:
			update_patrols(delta)
		if camera != null and shake_timer > 0.0:
			shake_timer = maxf(0.0, shake_timer - delta)
			camera.offset = Vector2(randf_range(-10, 10), randf_range(-8, 8))
		return
	time_sec += delta
	_dolphin_chain_timer = maxf(0.0, _dolphin_chain_timer - delta)
	var steam_already_ticked := _steam_ticked_this_frame
	_steam_ticked_this_frame = false
	var cur_frame := Engine.get_process_frames()
	if _patrols_ticked_frame != cur_frame:
		_patrols_ticked_this_frame = false

	if defne == null or camera == null:
		return

	if poyraz != null:
		poyraz.update_companion(delta, defne, self)

	# Crumbling bridges state machine (idle -> 0.75s jitter -> 3.0s collapsed -> reform)
	for cb in crumble_bridges:
		var st := String(cb.get("state", "idle"))
		var b_shape: CollisionShape2D = cb.get("shape")
		var b_sensor: Area2D = cb.get("sensor")
		var b_sp: Sprite2D = cb.get("sprite")
		var b_rim: Line2D = cb.get("rim") as Line2D
		var b_body: Node2D = cb.get("body") as Node2D
		var b_top_y := (b_body.position.y - 10.0) if (b_body != null and is_instance_valid(b_body)) else 0.0
		if st == "idle":
			if not defne.paused and b_sensor != null and is_instance_valid(b_sensor) and b_sensor.overlaps_body(defne) and defne.velocity.y >= -25.0 and defne.is_on_floor() and absf(defne.position.y - b_top_y) <= 16.0:
				cb["state"] = "shaking"
				cb["timer"] = 0.75
				if is_inside_tree() and cb.get("body") != null and is_instance_valid(cb["body"]):
					_spawn_one_shot_burst((cb["body"] as Node2D).position, Color("#d4b483"), 8)
		elif st == "shaking":
			cb["timer"] = float(cb.get("timer", 0.0)) - delta
			if b_sp != null and is_instance_valid(b_sp):
				b_sp.position.x = float(cb.get("base_sp_x", 0.0)) + sin(time_sec * 48.0) * 4.5
			if float(cb["timer"]) <= 0.0:
				cb["state"] = "broken"
				cb["timer"] = 3.0
				if b_shape != null and is_instance_valid(b_shape):
					b_shape.disabled = true
				if b_sp != null and is_instance_valid(b_sp):
					b_sp.visible = false
					b_sp.position.x = float(cb.get("base_sp_x", 0.0))
				if b_rim != null and is_instance_valid(b_rim):
					b_rim.visible = false
				if is_inside_tree() and cb.get("body") != null and is_instance_valid(cb["body"]):
					_spawn_one_shot_burst((cb["body"] as Node2D).position, Color("#b89566"), 14)
				if Audio != null and Audio.has_method("play_bump"):
					Audio.play_bump()
		elif st == "broken":
			cb["timer"] = float(cb.get("timer", 0.0)) - delta
			if float(cb["timer"]) <= 0.0:
				cb["state"] = "idle"
				if b_shape != null and is_instance_valid(b_shape):
					b_shape.disabled = false
				if b_sp != null and is_instance_valid(b_sp):
					b_sp.visible = true
					var bsc: Vector2 = cb.get("base_scale", b_sp.scale)
					b_sp.scale = bsc * 0.72
					var tw_cb := b_sp.create_tween()
					tw_cb.tween_property(b_sp, "scale", bsc, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if b_rim != null and is_instance_valid(b_rim):
					b_rim.visible = true

	for rsid in risk_shrine_nodes:
		var rnode: Node = risk_shrine_nodes[rsid]
		if is_instance_valid(rnode) and not bool(rnode.get_meta("claimed", false)):
			var orb := rnode.get_node_or_null("ShrineOrb") as Node2D
			if orb != null:
				orb.position.y = -82.0 + sin(time_sec * 3.4 + rnode.position.x * 0.01) * 7.0

	var cam_anchor_y := (ChaptersData.GROUND_BASE_Y - 10.0 + defne.boat_hop_y) if String(chapter.get("mode", "")) == "boat" else defne.position.y
	var target_cam := Vector2(defne.position.x + 130.0 * defne.facing, cam_anchor_y - 120.0)
	# Look down a little during long falls so the landing spot is visible.
	if String(chapter.get("mode", "")) != "boat" and not defne.is_on_floor():
		target_cam.y += clampf((defne.velocity.y - 250.0) * 0.18, 0.0, 110.0)
	var cam_rate := 6.5
	if _cam_focus_t > 0.0:
		_cam_focus_t -= delta
		target_cam.x = _cam_focus_x
		cam_rate = 3.2
	var cam_alpha := 1.0 - exp(-cam_rate * delta)
	camera.position = camera.position.lerp(target_cam, cam_alpha)
	var defne_wx := defne.position.x / ChaptersData.WORLD_SCALE
	var zone_zoom := 1.0
	for cz in camera_zones:
		if defne_wx >= float(cz.get("x_start", 0.0)) and defne_wx <= float(cz.get("x_end", 0.0)):
			zone_zoom = float(cz.get("zoom", 1.0))
			break
	camera.zoom = camera.zoom.lerp(_base_cam_zoom * zone_zoom, 3.2 * delta)
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		camera.offset = Vector2(randf_range(-10, 10), randf_range(-8, 8))
	else:
		camera.offset = Vector2.ZERO

	if bg_strip:
		bg_strip.position.x = -fposmod(camera.position.x * 0.14, bg_tile_w * 2.0)
	if mid_strip:
		var mid_extra := _train_scroll_offset * 0.18 if String(chapter.get("mode", "")) == "train" else 0.0
		mid_strip.position.x = -fposmod(camera.position.x * 0.34 + mid_extra, mid_tile_w * 2.0)
		mid_strip.position.y = -clampf((camera.position.y - 420.0) * 0.14, -48.0, 48.0)

	if String(chapter.get("mode", "")) == "train":
		update_train_visuals(delta)
		if not steam_already_ticked and not defne.paused:
			_advance_steam_vents(delta)

	if not defne.paused:
		update_patrols(delta)

	# Jumpable hazard continuous overlap check (handles landing early on reef/wave)
	for hid in hazard_meta.keys():
		var meta: Dictionary = hazard_meta[hid]
		meta["overlap_cd"] = maxf(0.0, float(meta["overlap_cd"]) - delta)
		if bool(meta.get("light_shy", false)):
			var near := lantern_raised and absf(defne.position.x / ChaptersData.WORLD_SCALE - float(meta["x"])) < 4.5
			meta["retract"] = move_toward(float(meta["retract"]), 1.0 if near else 0.0, delta * 3.0)
			var harea: Area2D = meta["area"]
			if is_instance_valid(harea):
				var r := float(meta["retract"])
				harea.scale = Vector2(1.0 - 0.35 * r, 1.0 - 0.7 * r)
				harea.modulate.a = 1.0 - 0.45 * r
		if bool(meta.get("jumpable", false)) and float(meta["overlap_cd"]) <= 0.0:
			var area: Area2D = meta["area"]
			if is_instance_valid(area) and area.overlaps_body(defne):
				if not _is_defne_clearing_jumpable(meta):
					meta["overlap_cd"] = 0.45
					emit_signal("hazard_hit", hid, String(meta["kind"]))

	# Update tunnel shader lantern_uv to track Defne in screen UV
	if is_instance_valid(_tunnel_rect) and _tunnel_rect.visible and get_viewport() != null:
		var vp := get_viewport()
		var vsize := vp.get_visible_rect().size
		if vsize.x > 1.0 and vsize.y > 1.0:
			var screen_pos := vp.get_canvas_transform() * (defne.global_position + Vector2(18.0 * defne.facing, -58.0))
			var mat := _tunnel_rect.material as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("lantern_uv", Vector2(screen_pos.x / vsize.x, screen_pos.y / vsize.y))
				mat.set_shader_parameter("aspect", vsize.x / vsize.y)

	# Animate thermal rising streaks
	for th in thermal_nodes:
		var streaks: Array = th["streaks"]
		for ln in streaks:
			if is_instance_valid(ln):
				(ln as Line2D).position.y -= 180.0 * delta
				if (ln as Line2D).position.y < -360.0:
					(ln as Line2D).position.y += 380.0

	for cl in cloud_nodes:
		cl.position.x -= 18.0 * delta
		if cl.position.x < -260.0:
			cl.position.x += 2760.0

	for sb in sunbeams:
		var ray: TextureRect = sb["node"]
		var ph := float(sb["phase"])
		ray.modulate.a = 0.68 + sin(time_sec * 0.85 + ph) * 0.25

	for fl in flicker_lights:
		var pl: PointLight2D = fl["light"]
		if is_instance_valid(pl):
			if not bool(fl.get("enabled", true)):
				pl.energy = 0.0
				continue
			var ph := float(fl["phase"])
			var base := float(fl["base"])
			pl.energy = base + sin(time_sec * 9.5 + ph) * 0.14 + cos(time_sec * 15.2 + ph) * 0.08

	for rid in relic_nodes:
		var rn := relic_nodes[rid] as Node2D
		if is_instance_valid(rn) and bool(rn.get_meta("lantern_only", false)):
			var seen := lantern_raised and absf(defne.position.x - rn.position.x) < 6.0 * ChaptersData.WORLD_SCALE
			rn.modulate.a = move_toward(rn.modulate.a, 1.0 if seen else 0.0, 0.05)
			rn.set_meta("hidden", rn.modulate.a < 0.5)
		if is_instance_valid(rn):
			rn.position.y = float(rn.get_meta("base_y")) + sin(time_sec * 2.4 + float(rn.get_meta("phase"))) * 7.0
			var halo := rn.get_node_or_null("Halo") as Node2D
			if halo != null:
				var hs := 1.0 + sin(time_sec * 3.2) * 0.12
				halo.scale = Vector2(hs, hs)
	_update_trails(time_sec)
	for hid in house_nodes:
		var hn := house_nodes[hid] as Node2D
		if is_instance_valid(hn):
			hn.modulate.a = float(hn.get_meta("alpha", 1.0)) * (0.75 + sin(time_sec * 2.0) * 0.25)
	for cid in collectible_nodes:
		var node: Node = collectible_nodes[cid]
		if is_instance_valid(node) and node is Node2D:
			var n2 := node as Node2D
			var ph := float(n2.get_meta("phase"))
			if bool(n2.get_meta("is_dig_spot", false)):
				var glint := n2.get_node_or_null("Glint") as Node2D
				if glint:
					var gs := 0.85 + sin(time_sec * 4.5 + ph) * 0.22
					glint.scale = Vector2(gs, gs)
				continue
			var by := float(n2.get_meta("base_y"))
			n2.position.y = by + sin(time_sec * 3.0 + ph) * 8.0
			var ps := 1.0 + sin(time_sec * 4.2 + ph) * 0.08
			n2.scale = Vector2(ps, ps)

	for eid in encounter_nodes:
		var node: Node = encounter_nodes[eid]
		if is_instance_valid(node) and node is Node2D:
			var n2 := node as Node2D
			var by := float(n2.get_meta("base_y"))
			n2.position.y = by + sin(time_sec * 2.2) * 10.0

	for f in fish_actors:
		f["timer"] = fmod(float(f["timer"]) + delta, 3.2)
		var fsp: Sprite2D = f["node"]
		var u: float = float(f["timer"]) / 1.1
		if u <= 1.0:
			fsp.visible = true
			fsp.position.x = float(f["anchor_x"]) + (u - 0.5) * 180.0
			fsp.position.y = 532.0 - sin(u * PI) * 115.0
			fsp.rotation = cos(u * PI) * 0.65
		else:
			fsp.visible = false

	for gear in rotating_gears:
		var gsp: Sprite2D = gear.get("sprite")
		if is_instance_valid(gsp):
			gsp.rotation += float(gear.get("speed", 0.55)) * delta

	for sg in sky_gate_nodes:
		sg["cooldown"] = maxf(0.0, float(sg.get("cooldown", 0.0)) - delta)
		var sg_area: Area2D = sg.get("area")
		if not defne.paused and float(sg["cooldown"]) <= 0.0 and is_instance_valid(sg_area) and sg_area.overlaps_body(defne):
			sg["cooldown"] = 2.5
			defne.velocity.x += float(sg.get("boost_vx", 190.0))
			defne.altitude = clampf(defne.altitude + float(sg.get("boost_alt", 0.10)), 0.08, 0.95)
			if Audio != null and Audio.has_method("play_collect"):
				Audio.play_collect()
			_spawn_one_shot_burst(sg_area.position, Color("#ffe37d"), 18)

	for wb in sea_wave_mid:
		wb.position.y = 500.0 + sin(time_sec * 2.2 + wb.position.x * 0.01) * 5.0
	for wf in sea_wave_front:
		wf.position.y = 536.0 + cos(time_sec * 2.6 + wf.position.x * 0.01) * 6.0

func _update_lantern_ledges() -> void:
	if lantern_ledges.is_empty() or defne == null:
		return
	var px := defne.position.x / ChaptersData.WORLD_SCALE
	for e in lantern_ledges:
		var d := absf(px - float(e["x"]))
		var a := clampf(1.0 - (d - 3.4) / 2.2, 0.0, 1.0) if lantern_raised else 0.0
		var sp: Sprite2D = e["sprite"]
		if sp != null and is_instance_valid(sp):
			sp.modulate = Color(1.0, 0.92, 0.75, lerpf(sp.modulate.a, a, 0.15))
		var rim: Line2D = e["rim"]
		if rim != null and is_instance_valid(rim):
			rim.modulate.a = lerpf(rim.modulate.a, a, 0.15)
		var solid := a > 0.45
		if solid != bool(e["solid"]):
			e["solid"] = solid
			var sh: CollisionShape2D = e["shape"]
			if sh != null and is_instance_valid(sh):
				sh.set_deferred("disabled", not solid)

# Golden paw-print burst under Defne when Poyraz boosts her second jump.
func spawn_boost_puff(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = 14
	p.lifetime = 0.55
	p.explosiveness = 0.9
	p.position = at + Vector2(0, 30)
	p.direction = Vector2(0, 1)
	p.spread = 70.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.gravity = Vector2(0, 120)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color("#ffd27a", 0.9)
	p.z_index = 12
	add_child(p)
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_callback(p.queue_free)

func set_chase_x(cx: float) -> void:
	if _chase_root == null or not is_instance_valid(_chase_root):
		_chase_root = Node2D.new()
		_chase_root.z_index = 25
		var body := Polygon2D.new()
		body.polygon = PackedVector2Array([Vector2(-3000, -800), Vector2(0, -800), Vector2(0, 1400), Vector2(-3000, 1400)])
		body.color = Color("#1c1838", 0.92)
		_chase_root.add_child(body)
		var edge := Sprite2D.new()
		var gt := GradientTexture2D.new()
		var g := Gradient.new()
		g.set_color(0, Color("#1c1838", 0.92))
		g.set_color(1, Color("#1c1838", 0.0))
		gt.gradient = g
		gt.width = 256
		gt.height = 8
		edge.texture = gt
		edge.centered = false
		edge.scale = Vector2(1.0, 275.0)
		edge.position = Vector2(0, -800)
		_chase_root.add_child(edge)
		add_child(_chase_root)
	_chase_root.position.x = cx * ChaptersData.WORLD_SCALE + sin(time_sec * 1.7) * 10.0

func set_palette_warmth(ratio: float) -> void:
	if canvas_mod == null or not is_instance_valid(canvas_mod):
		return
	var mode := String(chapter.get("mode", ""))
	if mode == "festival":
		return
	var base_c := Color("#c6d2e6") if mode == "lighthouse" else (Color("#eef5fa") if mode == "walk" else Color("#f4f6fa"))
	var warm_c := Color("#ffefd0") if mode == "lighthouse" else Color("#fff4df")
	if chapter.has("canvas_tint"):
		base_c = chapter["canvas_tint"]
		warm_c = base_c.lerp(Color("#ffe8c8"), 0.35)
	canvas_mod.color = base_c.lerp(warm_c, clampf(ratio, 0.0, 1.0))

# Clouds share one sunset-painted texture; tint it to each chapter's sky so storm and night
# skies don't get warm pink clouds. A chapter can override with "cloud_tint" in chapters_data.
func _cloud_tint_for(ch: Dictionary) -> Color:
	if ch.has("cloud_tint"):
		return ch["cloud_tint"]
	match String(ch.get("id", "")):
		"fenerburnu":
			return Color(0.46, 0.52, 0.64, 0.78)
		"taskasaba":
			return Color(0.42, 0.45, 0.68, 0.55)
		_:
			return Color(1.0, 0.96, 0.90, 0.65)

# Eyes-closed phase of a sneakable shadow (deterministic from world time).
# Choice consequences made visible: a calmed shadow is smaller and paler; an ember keeps
# glowing where it was left.
func calm_encounter(eid: String) -> void:
	if sneak_encounters.has(eid):
		var cfg: Dictionary = sneak_encounters[eid]
		var sp_v: Variant = cfg["sprite"]
		if is_instance_valid(sp_v):
			var sp := sp_v as Sprite2D
			sp.scale *= 0.82
			var b: Color = cfg["base"]
			cfg["base"] = Color(b.r * 0.9 + 0.1, b.g * 0.9 + 0.08, b.b * 0.9, b.a * 0.8)

func leave_ember_at(wx: float) -> void:
	var gy := ChaptersData.ground_pixel_y(String(chapter.get("id", "")), wx)
	var em := CPUParticles2D.new()
	em.amount = 16
	em.lifetime = 1.6
	em.position = Vector2(wx * ChaptersData.WORLD_SCALE, gy - 48.0)
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	em.emission_sphere_radius = 10.0
	em.gravity = Vector2(6, -60)
	em.scale_amount_min = 2.5
	em.scale_amount_max = 5.0
	em.color = Color("#ffb347", 0.9)
	em.z_index = 3
	add_child(em)
	var glow := Sprite2D.new()
	glow.texture = _light_tex
	var gm := CanvasItemMaterial.new()
	gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = gm
	glow.position = em.position
	glow.scale = Vector2(0.9, 0.9)
	glow.modulate = Color("#ffb347", 0.55)
	glow.z_index = 2
	add_child(glow)

func set_sneak_open(eid: String, open_t: float) -> void:
	if sneak_encounters.has(eid):
		var cfg: Dictionary = sneak_encounters[eid]
		cfg["open"] = clampf(open_t, 0.3, float(cfg["period"]) - 0.3)

func is_encounter_asleep(eid: String) -> bool:
	if not sneak_encounters.has(eid):
		return false
	var cfg: Dictionary = sneak_encounters[eid]
	var period := maxf(1.0, float(cfg["period"]))
	return fmod(time_sec, period) >= float(cfg["open"])

func _update_sneak_visuals() -> void:
	for eid in sneak_encounters.keys():
		var cfg: Dictionary = sneak_encounters[eid]
		var sp_v: Variant = cfg["sprite"]
		if not is_instance_valid(sp_v):
			sneak_encounters.erase(eid)
			continue
		var sp := sp_v as Sprite2D
		var base: Color = cfg["base"]
		sp.modulate = Color(base.r * 0.55, base.g * 0.55, base.b * 0.7, 0.45) if is_encounter_asleep(String(eid)) else base

func _update_fg_occluders(delta: float) -> void:
	if defne == null or fg_occluders.is_empty():
		return
	for sp in fg_occluders:
		if sp == null or not is_instance_valid(sp) or sp.texture == null:
			continue
		# Only fade when Eylül is really hidden by the trunk/body, not anywhere under a wide canopy.
		var half_w := float(sp.texture.get_width()) * absf(sp.scale.x) * 0.20
		var behind := absf(defne.position.x - sp.position.x) < half_w
		var target_a := 0.5 if behind else 1.0
		sp.modulate.a = lerpf(sp.modulate.a, target_a, clampf(delta * 6.0, 0.0, 1.0))

# One of Grandpa's belongings, floating where it can be reached (often high up).
func _spawn_relic(ch_id: String, r: Dictionary) -> void:
	var rid := String(r["id"])
	var px := float(r["x"]) * ChaptersData.WORLD_SCALE
	var py := ChaptersData.ground_pixel_y(ch_id, float(r["x"])) - float(r["y"]) * ChaptersData.WORLD_SCALE
	var area := Area2D.new()
	area.name = "Relic_" + rid
	area.position = Vector2(px, py)
	area.z_index = 12
	area.set_meta("base_y", py)
	area.set_meta("phase", float(r["x"]) * 0.37)
	if bool(r.get("lantern", false)):
		area.set_meta("lantern_only", true)
		area.set_meta("hidden", true)
		area.modulate.a = 0.0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 34.0
	shape.shape = circle
	area.add_child(shape)
	var halo := Node2D.new()
	halo.name = "Halo"
	halo.add_child(_make_circle_poly(40.0, Color("#ffcf6a", 0.18), 20))
	halo.add_child(_make_circle_poly(27.0, Color("#ffe3a0", 0.35), 20))
	area.add_child(halo)
	area.add_child(_make_circle_poly(21.0, Color("#5a3a1e", 0.85), 20))
	var spr := Sprite2D.new()
	spr.name = "Icon"
	spr.texture = load(RelicsData.icon_path(String(r.get("icon", "photo"))))
	spr.scale = Vector2(0.52, 0.52)
	spr.modulate = Color("#ffe7a8")
	area.add_child(spr)
	area.body_entered.connect(func(body):
		if body == defne and relic_nodes.has(rid) and not bool(area.get_meta("taken", false)) and not bool(area.get_meta("hidden", false)):
			area.set_meta("taken", true)
			emit_signal("relic_picked", rid)
			clear_relic.call_deferred(rid)
	)
	add_child(area)
	relic_nodes[rid] = area

func clear_relic(rid: String) -> void:
	if not relic_nodes.has(rid):
		return
	var n: Node2D = relic_nodes[rid]
	relic_nodes.erase(rid)
	if is_instance_valid(n):
		_spawn_one_shot_burst(n.global_position, Color("#ffd98a"), 18)
		_detach_and_free(n)

# Warm light in the doorway of a house that can be entered.
func _spawn_house_door(ch_id: String, h: Dictionary) -> void:
	var hid := String(h["id"])
	var px := float(h["x"]) * ChaptersData.WORLD_SCALE
	var gy := ChaptersData.ground_pixel_y(ch_id, float(h["x"]))
	var door := Node2D.new()
	door.name = "Door_" + hid
	door.position = Vector2(px, gy)
	door.z_index = -1
	var arch := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in range(13):
		var a := PI + float(k) / 12.0 * PI
		pts.append(Vector2(cos(a) * 26.0, -70.0 + sin(a) * 26.0))
	pts.append(Vector2(26, 0))
	pts.append(Vector2(-26, 0))
	arch.polygon = pts
	arch.color = Color("#ffd27a", 0.55)
	door.add_child(arch)
	door.add_child(_make_circle_poly(46.0, Color("#ffcf6a", 0.12), 20))
	var mark := Label.new()
	mark.text = "✦"
	mark.position = Vector2(-9, -128)
	mark.add_theme_font_size_override("font_size", 22)
	mark.add_theme_color_override("font_color", Color("#fff0b8"))
	door.add_child(mark)
	door.set_meta("alpha", 1.0)
	add_child(door)
	house_nodes[hid] = door

func set_house_searched(hid: String) -> void:
	if house_nodes.has(hid) and is_instance_valid(house_nodes[hid]):
		var n: Node2D = house_nodes[hid]
		n.set_meta("alpha", 0.35)
		for c in n.get_children():
			if c is Label:
				c.visible = false

func set_lantern_raised(v: bool) -> void:
	lantern_raised = v
	if defne != null and defne.has_method("set_lantern_raised"):
		defne.set_lantern_raised(v)

# A light trail: small sparks along the arc of a jump (or a secret route).
func _spawn_trail(ch_id: String, t: Dictionary) -> void:
	var n := int(t.get("n", 5))
	var sparks: Array = []
	for i in range(n):
		var u := float(i) / float(maxi(1, n - 1))
		var wx := lerpf(float(t["x0"]), float(t["x1"]), u)
		var gy := ChaptersData.ground_pixel_y(ch_id, wx)
		var wy := lerpf(float(t.get("y0", 1.0)), float(t.get("y1", 1.0)), u) + 4.0 * float(t.get("peak", 1.0)) * u * (1.0 - u)
		var node := Node2D.new()
		node.position = Vector2(wx * ChaptersData.WORLD_SCALE, gy - wy * ChaptersData.WORLD_SCALE)
		node.z_index = 11
		# Readable on bright dusk skies too: dark rim, warm halo, bright core.
		node.add_child(_make_circle_poly(15.0, Color("#ff9a3c", 0.32), 14))
		node.add_child(_make_circle_poly(8.0, Color("#5a2f12", 0.55), 12))
		node.add_child(_make_circle_poly(6.5, Color("#ffe27a", 1.0), 12))
		node.add_child(_make_circle_poly(2.8, Color("#ffffff", 1.0), 8))
		add_child(node)
		sparks.append({"node": node, "taken": false, "phase": u * 4.0})
	trails.append({"sparks": sparks, "lantern": bool(t.get("lantern", false)), "done": false})

func _update_trails(time_sec: float) -> void:
	if defne == null:
		return
	var dp := defne.position + Vector2(0, -40)
	for tr in trails:
		var all_taken := true
		for sp in tr["sparks"]:
			if bool(sp["taken"]) or not is_instance_valid(sp["node"]):
				continue
			var node: Node2D = sp["node"]
			all_taken = false
			var shown := (not bool(tr["lantern"])) or lantern_raised
			node.modulate.a = move_toward(node.modulate.a, 1.0 if shown else 0.15, 0.08)
			node.scale = Vector2.ONE * (0.9 + sin(time_sec * 4.0 + float(sp["phase"])) * 0.15)
			if shown and node.position.distance_to(dp) < 46.0:
				sp["taken"] = true
				_spawn_one_shot_burst(node.global_position, Color("#ffe9a8"), 6)
				node.queue_free()
				var left := 0
				for o in tr["sparks"]:
					if not bool(o["taken"]):
						left += 1
				emit_signal("trail_spark", left == 0)
		if all_taken and not bool(tr["done"]):
			tr["done"] = true

func _set_switch_ledges(id: String, on: bool) -> void:
	for e in switch_ledges:
		if String(e["switch"]) != id:
			continue
		var sh: CollisionShape2D = e["shape"]
		if is_instance_valid(sh):
			sh.set_deferred("disabled", not on)
		var body: Node2D = e["body"]
		if is_instance_valid(body):
			var tw := body.create_tween().set_parallel(true)
			for key in ["sprite", "rim", "rope"]:
				var n = e[key]
				if n != null and is_instance_valid(n):
					tw.tween_property(n, "modulate:a", 1.0 if on else 0.0, 0.35)
		if on and is_inside_tree() and is_instance_valid(body):
			_spawn_one_shot_burst(body.global_position, Color("#e8d2a0"), 10)

# A held switch lets go (Poyraz tires): its platforms vanish and its gate closes again.
func deactivate_switch(id: String) -> void:
	if not switch_nodes.has(id):
		return
	var sw: Dictionary = switch_nodes[id]
	if not bool(sw.get("activated", false)):
		return
	sw["activated"] = false
	var sw_sp = sw.get("sprite", null)
	if sw_sp != null and is_instance_valid(sw_sp):
		(sw_sp as Sprite2D).modulate = Color("#c8d0e4")
		(sw_sp as Sprite2D).position.y -= 6.0
	var scent = sw.get("scent", null)
	if scent != null and is_instance_valid(scent):
		(scent as CPUParticles2D).emitting = true
	_set_switch_ledges(id, false)
	var gid := String(sw["gate_id"])
	if gate_nodes.has(gid):
		var g: Dictionary = gate_nodes[gid]
		g["open"] = false
		var g_shape: CollisionShape2D = g["shape"]
		if is_instance_valid(g_shape):
			g_shape.set_deferred("disabled", false)
		var g_vis: Node2D = g["visual"]
		if is_instance_valid(g_vis):
			var tw := g_vis.create_tween().set_parallel(true)
			tw.tween_property(g_vis, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_QUAD)
			tw.tween_property(g_vis, "modulate:a", 1.0, 0.45)

func switch_hold_left(id: String) -> float:
	return float(switch_nodes.get(id, {}).get("hold_left", 0.0))


# Soft round glow (no hard disc edge) and round particles: painted look, never squares.
static var _soft_tex: GradientTexture2D
static func soft_dot_tex() -> GradientTexture2D:
	if _soft_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.add_point(0.45, Color(1, 1, 1, 0.55))
		g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
		_soft_tex = GradientTexture2D.new()
		_soft_tex.gradient = g
		_soft_tex.fill = GradientTexture2D.FILL_RADIAL
		_soft_tex.fill_from = Vector2(0.5, 0.5)
		_soft_tex.fill_to = Vector2(1.0, 0.5)
		_soft_tex.width = 64
		_soft_tex.height = 64
	return _soft_tex

func _soft_glow(radius: float, col: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = soft_dot_tex()
	s.scale = Vector2.ONE * (radius * 2.0 / 64.0)
	s.modulate = col
	return s

func _on_any_node_added(n: Node) -> void:
	if n is CPUParticles2D and (n as CPUParticles2D).texture == null and is_ancestor_of(n):
		var p := n as CPUParticles2D
		p.texture = soft_dot_tex()
		# The texture is 64px: rescale so particles keep their intended size.
		p.scale_amount_min = p.scale_amount_min * 2.0 / 64.0
		p.scale_amount_max = p.scale_amount_max * 2.0 / 64.0

func _enter_tree() -> void:
	if not get_tree().node_added.is_connected(_on_any_node_added):
		get_tree().node_added.connect(_on_any_node_added)
	for n in find_children("*", "CPUParticles2D", true, false):
		_on_any_node_added(n)
