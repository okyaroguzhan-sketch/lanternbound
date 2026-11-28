class_name BattleOverlay
extends CanvasLayer

signal battle_won(encounter: Dictionary, remaining_warmth: int)

enum BattleState { CHOOSE, TIMING, ANIMATING, ENDED }

const STAGE_SIZE := Vector2(880, 310)
const DEFNE_BASE_POS := Vector2(156, 178)
const POYRAZ_BASE_POS := Vector2(278, 214)
const ENEMY_BASE_POS := Vector2(698, 158)
const FOCUS_REPEAT_DELAY := 0.42
const FOCUS_REPEAT_INTERVAL := 0.12

var encounter: Dictionary
var state: int = BattleState.CHOOSE
var player_hp: int = 100
var player_max_hp: int = 100
var enemy_hp: int = 54
var enemy_max_hp: int = 54
var enemy_shield: int = 0
var bond_charges: int = 1
var next_intent: String = "attack"
var turn: int = 1

var shake_trauma: float = 0.0
var time_sec: float = 0.0
var pending_action: String = ""
var timing_pos: float = 0.0
var timing_dir: float = 1.0
var timing_elapsed: float = 0.0
var shelter_streak: int = 0
var entry_warmth: float = 100.0
var entry_bond: float = 35.0
var _timing_speed: float = 1.18
var _shield_power: int = 12
var _turns_since_shield: int = 2
var _log_mode: String = "desc"
var _last_enemy_dmg: int = 0
var _last_enemy_intent: String = ""
var _last_mech_key: String = ""
var _encounter_seq: int = 0
var _active_mechanic: String = "mist"
var _last_player_action: String = ""
var _echo_empowered: bool = false
var _phase2_triggered: bool = false
var _phase3_triggered: bool = false
var _mist_speed_mult: float = 1.0
var _good_dist: float = 0.19
var _perf_dist: float = 0.075
var _glancing_dist: float = 0.30
var _storm_atk_mult: float = 1.0
var enemy_locks: Array[String] = []
var enemy_stunned: bool = false

var _parry_window_active: bool = false
var _parry_late_window: bool = false
var _parry_attempted: bool = false
var _parry_succeeded: bool = false
var _parry_window_elapsed: float = 0.0
var _parry_window_dur: float = 0.55
var _active_tweens: Array[Tween] = []
var _vfx_tweens: Array[Tween] = []
var _in_hit_stop: bool = false
var _halo_grad_cache: Dictionary = {}
var _warm_tex_cache: Dictionary = {}
var _focus_hold_dir: String = ""
var _focus_hold_timer: float = 0.0
var _focus_repeating: bool = false
var arena_motes_ref: CPUParticles2D

var card: PanelContainer
var badge_lbl: Label
var hero_hp_trail: ProgressBar
var hero_hp_bar: ProgressBar
var hero_hp_lbl: Label
var bond_lbl: Label
var spirit_name_lbl: Label
var enemy_hp_trail: ProgressBar
var enemy_hp_bar: ProgressBar
var enemy_hp_lbl: Label

var arena_stage: Control
var stage_shake_root: Control
var arena_bg: TextureRect
var defne_actor: Control
var lantern_rune_ring: Panel
var poyraz_actor: Control
var enemy_actor: Control
var sp_aura: TextureRect
var spirit_img: TextureRect
var hero_shield_fx: Panel
var enemy_shield_fx: Panel
var intent_pill: PanelContainer
var intent_lbl: Label
var lock_row: HBoxContainer
var mech_badge_pill: PanelContainer
var mech_badge_lbl: Label
var vfx_layer: Control

var log_lbl: Label
var timing_panel: VBoxContainer
var timing_track: ColorRect
var glancing_band: ColorRect
var good_band: ColorRect
var perf_band: ColorRect
var timing_cursor: ColorRect
var timing_btn: Button
var parry_panel: VBoxContainer
var parry_progress: ColorRect
var parry_progress_fill: ColorRect
var parry_btn: Button
var actions_grid: GridContainer
var btn_combo: Button
var result_box: HBoxContainer
var result_lbl: Label
var btn_continue: Button
var btn_retry: Button

func _init() -> void:
	layer = 30

func _ready() -> void:
	visible = false
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.035, 0.075, 0.88)
	add_child(bg)

	var center := Control.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	LBStyle.apply_theme(center)

	card = PanelContainer.new()
	card.custom_minimum_size = Vector2(920, 565)
	card.size = Vector2(920, 565)
	card.gui_input.connect(_on_arena_gui_input)
	card.add_theme_stylebox_override("panel", LBStyle.panel())
	center.add_child(card)

	var margin := MarginContainer.new()
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(k, 18)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 1. Top Status Bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 18)
	vbox.add_child(top_bar)

	var hero_col := VBoxContainer.new()
	hero_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_col.add_theme_constant_override("separation", 4)
	top_bar.add_child(hero_col)

	var hero_title := Label.new()
	hero_title.text = "✦ Eylül & Poyraz"
	hero_title.add_theme_color_override("font_color", Color("#ffe4a8"))
	hero_title.add_theme_font_size_override("font_size", 16)
	hero_col.add_child(hero_title)

	var hero_bar_stack := _make_hp_stack(Color("#f5a638"))
	hero_hp_trail = hero_bar_stack["trail"]
	hero_hp_bar = hero_bar_stack["bar"]
	hero_col.add_child(hero_bar_stack["root"])

	var hero_sub := HBoxContainer.new()
	hero_col.add_child(hero_sub)
	hero_hp_lbl = Label.new()
	hero_hp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_hp_lbl.add_theme_font_size_override("font_size", 16)
	hero_sub.add_child(hero_hp_lbl)
	bond_lbl = Label.new()
	bond_lbl.add_theme_color_override("font_color", Color("#ffe39a"))
	bond_lbl.add_theme_font_size_override("font_size", 16)
	hero_sub.add_child(bond_lbl)

	badge_lbl = Label.new()
	badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge_lbl.custom_minimum_size = Vector2(200, 0)
	badge_lbl.add_theme_color_override("font_color", Color("#f6c76d"))
	badge_lbl.add_theme_font_size_override("font_size", 17)
	top_bar.add_child(badge_lbl)

	var enemy_col := VBoxContainer.new()
	enemy_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_col.add_theme_constant_override("separation", 4)
	top_bar.add_child(enemy_col)

	spirit_name_lbl = Label.new()
	spirit_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	spirit_name_lbl.add_theme_color_override("font_color", Color("#e2d4ff"))
	spirit_name_lbl.add_theme_font_size_override("font_size", 16)
	enemy_col.add_child(spirit_name_lbl)

	var enemy_bar_stack := _make_hp_stack(Color("#d44d72"))
	enemy_hp_trail = enemy_bar_stack["trail"]
	enemy_hp_bar = enemy_bar_stack["bar"]
	enemy_col.add_child(enemy_bar_stack["root"])

	enemy_hp_lbl = Label.new()
	enemy_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	enemy_hp_lbl.add_theme_font_size_override("font_size", 16)
	enemy_col.add_child(enemy_hp_lbl)

	# 2. Live 2D Combat Arena Stage
	arena_stage = Control.new()
	arena_stage.custom_minimum_size = STAGE_SIZE
	arena_stage.clip_contents = true
	arena_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	arena_stage.gui_input.connect(_on_arena_gui_input)
	vbox.add_child(arena_stage)

	stage_shake_root = Control.new()
	stage_shake_root.size = STAGE_SIZE
	stage_shake_root.position = Vector2.ZERO
	stage_shake_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_stage.add_child(stage_shake_root)

	arena_bg = TextureRect.new()
	arena_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arena_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	arena_bg.size = STAGE_SIZE
	arena_bg.modulate = Color(0.54, 0.49, 0.62)
	arena_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(arena_bg)

	var shade := ColorRect.new()
	shade.size = STAGE_SIZE
	shade.color = Color(0.06, 0.05, 0.10, 0.36)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(shade)

	var ground_strip := ColorRect.new()
	ground_strip.position = Vector2(0, 248)
	ground_strip.size = Vector2(STAGE_SIZE.x, 62)
	ground_strip.color = Color(0.11, 0.09, 0.08, 0.90)
	ground_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(ground_strip)

	var ground_rim := ColorRect.new()
	ground_rim.position = Vector2(0, 248)
	ground_rim.size = Vector2(STAGE_SIZE.x, 3)
	ground_rim.color = Color("#d8a65a", 0.55)
	ground_rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(ground_rim)

	# Ground contact shadows under Defne, Poyraz, Spirit
	stage_shake_root.add_child(_make_ground_shadow(Vector2(DEFNE_BASE_POS.x, 253), Vector2(82, 16)))
	stage_shake_root.add_child(_make_ground_shadow(Vector2(POYRAZ_BASE_POS.x, 254), Vector2(88, 15)))
	stage_shake_root.add_child(_make_ground_shadow(Vector2(ENEMY_BASE_POS.x, 254), Vector2(118, 18)))

	# Subtle ambient drifting embers inside arena
	var arena_motes := CPUParticles2D.new()
	arena_motes_ref = arena_motes
	arena_motes.amount = 24
	arena_motes.lifetime = 3.2
	arena_motes.position = Vector2(STAGE_SIZE.x * 0.5, STAGE_SIZE.y * 0.55)
	arena_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	arena_motes.emission_rect_extents = Vector2(STAGE_SIZE.x * 0.48, STAGE_SIZE.y * 0.42)
	arena_motes.gravity = Vector2(14, -22)
	arena_motes.scale_amount_min = 2.2
	arena_motes.scale_amount_max = 4.6
	arena_motes.color = Color("#ffd97a", 0.55)
	stage_shake_root.add_child(arena_motes)

	# Hero Actors (Defne + Poyraz) with proper bounded portraits & soft radial glows
	defne_actor = Control.new()
	defne_actor.size = Vector2(120, 158)
	defne_actor.pivot_offset = Vector2(60, 79)
	defne_actor.position = DEFNE_BASE_POS - Vector2(60, 79)
	defne_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(defne_actor)

	var halo := _make_radial_glow(Color("#ffcf6b", 0.42), Vector2(170, 170))
	halo.position = Vector2(-20, 6)
	defne_actor.add_child(halo)
	defne_actor.add_child(_bounded_portrait("res://assets/ch1/defne_hero.png", defne_actor.size))
	lantern_rune_ring = _make_ring_panel(Color("#ffdf73", 0.16), Color("#ffe996", 0.92), Vector2(56, 56), 28)
	lantern_rune_ring.pivot_offset = Vector2(28, 28)
	lantern_rune_ring.position = Vector2(58, 48)
	lantern_rune_ring.visible = false
	defne_actor.add_child(lantern_rune_ring)

	poyraz_actor = Control.new()
	poyraz_actor.size = Vector2(112, 88)
	poyraz_actor.pivot_offset = Vector2(56, 44)
	poyraz_actor.position = POYRAZ_BASE_POS - Vector2(56, 44)
	poyraz_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(poyraz_actor)
	poyraz_actor.add_child(_bounded_portrait("res://assets/ch1/poyraz_hero.png", poyraz_actor.size))

	hero_shield_fx = _make_ring_panel(Color("#ffd975", 0.14), Color("#ffe79e", 0.85), Vector2(246, 178), 89)
	hero_shield_fx.position = Vector2(92, 92)
	hero_shield_fx.visible = false
	stage_shake_root.add_child(hero_shield_fx)

	# Spirit Enemy Actor + Soft Radial Aura + Intent Pill
	enemy_actor = Control.new()
	enemy_actor.size = Vector2(168, 178)
	enemy_actor.pivot_offset = Vector2(84, 89)
	enemy_actor.position = ENEMY_BASE_POS - Vector2(84, 89)
	enemy_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(enemy_actor)

	sp_aura = _make_radial_glow(Color("#ffffff", 0.44), Vector2(220, 220))
	sp_aura.position = Vector2(-26, -20)
	enemy_actor.add_child(sp_aura)

	spirit_img = _bounded_portrait("res://assets/spirits/spirit_mist.png", enemy_actor.size)
	enemy_actor.add_child(spirit_img)

	enemy_shield_fx = _make_ring_panel(Color("#72c8ff", 0.14), Color("#a8e4ff", 0.85), Vector2(188, 192), 94)
	enemy_shield_fx.position = Vector2(604, 62)
	enemy_shield_fx.visible = false
	stage_shake_root.add_child(enemy_shield_fx)

	intent_pill = PanelContainer.new()
	intent_pill.position = Vector2(580, 14)
	intent_pill.custom_minimum_size = Vector2(236, 0)
	intent_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ist := StyleBoxFlat.new()
	ist.bg_color = Color(0.14, 0.08, 0.16, 0.90)
	ist.border_color = Color("#ffbfa8", 0.65)
	ist.set_border_width_all(1)
	ist.set_corner_radius_all(12)
	intent_pill.add_theme_stylebox_override("panel", ist)
	stage_shake_root.add_child(intent_pill)

	intent_lbl = Label.new()
	intent_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intent_lbl.add_theme_color_override("font_color", Color("#ffccb8"))
	intent_lbl.add_theme_font_size_override("font_size", 16)
	intent_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intent_pill.add_child(intent_lbl)

	lock_row = HBoxContainer.new()
	lock_row.name = "LockRow"
	lock_row.position = Vector2(580, 50)
	lock_row.custom_minimum_size = Vector2(236, 0)
	lock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lock_row.add_theme_constant_override("separation", 6)
	lock_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock_row.visible = false
	stage_shake_root.add_child(lock_row)

	mech_badge_pill = PanelContainer.new()
	mech_badge_pill.position = Vector2(14, 14)
	mech_badge_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mst := StyleBoxFlat.new()
	mst.bg_color = Color(0.14, 0.10, 0.18, 0.88)
	mst.border_color = Color("#f3c46b", 0.55)
	mst.set_border_width_all(1)
	mst.set_corner_radius_all(12)
	mech_badge_pill.add_theme_stylebox_override("panel", mst)
	stage_shake_root.add_child(mech_badge_pill)

	mech_badge_lbl = Label.new()
	mech_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mech_badge_lbl.add_theme_color_override("font_color", Color("#ffe39a"))
	mech_badge_lbl.add_theme_font_size_override("font_size", 16)
	mech_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mech_badge_pill.add_child(mech_badge_lbl)

	vfx_layer = Control.new()
	vfx_layer.size = STAGE_SIZE
	vfx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_shake_root.add_child(vfx_layer)

	# 3. Battle Log
	log_lbl = Label.new()
	log_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_lbl.custom_minimum_size = Vector2(0, 26)
	log_lbl.add_theme_font_size_override("font_size", 16)
	log_lbl.add_theme_color_override("font_color", Color("#f2e6cf"))
	vbox.add_child(log_lbl)

	# 4. Active Strike Timing Bar
	timing_panel = VBoxContainer.new()
	timing_panel.visible = false
	timing_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	timing_panel.add_theme_constant_override("separation", 8)
	vbox.add_child(timing_panel)

	var track_center := CenterContainer.new()
	timing_panel.add_child(track_center)

	timing_track = ColorRect.new()
	timing_track.custom_minimum_size = Vector2(640, 28)
	timing_track.color = Color(0.24, 0.10, 0.14, 1.0)
	track_center.add_child(timing_track)

	glancing_band = ColorRect.new()
	glancing_band.position = Vector2(640.0 * 0.20, 0)
	glancing_band.size = Vector2(640.0 * 0.60, 28)
	glancing_band.color = Color("#8b4a2b", 0.62)
	timing_track.add_child(glancing_band)

	good_band = ColorRect.new()
	good_band.position = Vector2(640.0 * 0.31, 0)
	good_band.size = Vector2(640.0 * 0.38, 28)
	good_band.color = Color("#c87c2a", 0.72)
	timing_track.add_child(good_band)

	perf_band = ColorRect.new()
	perf_band.position = Vector2(640.0 * 0.425, 0)
	perf_band.size = Vector2(640.0 * 0.15, 28)
	perf_band.color = Color("#ffe373", 0.95)
	timing_track.add_child(perf_band)

	timing_cursor = ColorRect.new()
	timing_cursor.position = Vector2(0, -4)
	timing_cursor.size = Vector2(10, 36)
	timing_cursor.color = Color("#ffffff")
	timing_track.add_child(timing_cursor)

	var tbtn_center := CenterContainer.new()
	timing_panel.add_child(tbtn_center)
	timing_btn = Button.new()
	timing_btn.custom_minimum_size = Vector2(320, 46)
	timing_btn.pressed.connect(_confirm_timing)
	_style_action_btn(timing_btn, Color("#3a2711"), Color("#ffd269"))
	tbtn_center.add_child(timing_btn)

	# 4b. Active Defense / Parry Panel (visible only during enemy attack window)
	parry_panel = VBoxContainer.new()
	parry_panel.visible = false
	parry_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	parry_panel.add_theme_constant_override("separation", 6)
	vbox.add_child(parry_panel)

	var p_track_center := CenterContainer.new()
	parry_panel.add_child(p_track_center)

	parry_progress = ColorRect.new()
	parry_progress.custom_minimum_size = Vector2(420, 10)
	parry_progress.color = Color(0.16, 0.13, 0.19, 1.0)
	parry_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_track_center.add_child(parry_progress)

	parry_progress_fill = ColorRect.new()
	parry_progress_fill.position = Vector2.ZERO
	parry_progress_fill.size = Vector2(420, 10)
	parry_progress_fill.color = Color("#ffd269")
	parry_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parry_progress.add_child(parry_progress_fill)

	var pbtn_center := CenterContainer.new()
	parry_panel.add_child(pbtn_center)
	parry_btn = Button.new()
	parry_btn.custom_minimum_size = Vector2(360, 52)
	_style_action_btn(parry_btn, Color("#3a2614"), Color("#ffd269"))
	parry_btn.add_theme_font_size_override("font_size", 18)
	parry_btn.pressed.connect(_attempt_parry)
	pbtn_center.add_child(parry_btn)

	# 5. Action Cards Grid (2x2)
	actions_grid = GridContainer.new()
	actions_grid.columns = 2
	actions_grid.add_theme_constant_override("h_separation", 10)
	actions_grid.add_theme_constant_override("v_separation", 10)
	vbox.add_child(actions_grid)

	_add_action_btn("beam", "battle.lanternBeam", "battle.lanternBeamSub")
	_add_action_btn("bark", "battle.poyrazBark", "battle.poyrazBarkSub")
	_add_action_btn("shelter", "battle.shelterPet", "battle.shelterPetSub")
	btn_combo = _add_action_btn("combo", "battle.duoCombo", "battle.duoComboSub")

	# 6. Victory / Defeat Result Row
	result_box = HBoxContainer.new()
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.add_theme_constant_override("separation", 14)
	vbox.add_child(result_box)

	result_lbl = Label.new()
	result_lbl.add_theme_color_override("font_color", Color("#ffe5a8"))
	result_lbl.add_theme_font_size_override("font_size", 18)
	result_box.add_child(result_lbl)

	btn_continue = Button.new()
	btn_continue.custom_minimum_size = Vector2(190, 44)
	_style_action_btn(btn_continue, Color("#2a2214"), Color("#f5c76b"))
	btn_continue.pressed.connect(func():
		visible = false
		emit_signal("battle_won", encounter, player_hp)
	)
	result_box.add_child(btn_continue)

	btn_retry = Button.new()
	btn_retry.custom_minimum_size = Vector2(190, 44)
	_style_action_btn(btn_retry, Color("#2a161a"), Color("#e87b7b"))
	btn_retry.pressed.connect(func():
		var retry_w := clampf(maxf(entry_warmth, 72.0), 60.0, 90.0)
		var retry_b := clampf(entry_bond, 0.0, 68.0)
		start_encounter(encounter, retry_w, retry_b, arena_bg.texture.resource_path if arena_bg.texture else "res://assets/ch1/bg_aegean_panorama.png", true)
	)
	result_box.add_child(btn_retry)
	I18n.language_changed.connect(_on_language_changed)
	if GameState != null and GameState.has_signal("input_device_changed") and not GameState.is_connected("input_device_changed", _on_input_device_changed):
		GameState.connect("input_device_changed", _on_input_device_changed)
	visibility_changed.connect(_on_visibility_changed)
	if get_viewport() != null:
		get_viewport().size_changed.connect(_fit_card_to_viewport)
	card.resized.connect(_fit_card_to_viewport)
	vbox.sort_children.connect(_fit_card_to_viewport)
	card.minimum_size_changed.connect(func(): call_deferred("_fit_card_to_viewport"))
	call_deferred("_fit_card_to_viewport")

func set_warm_texture_cache(cache: Dictionary) -> void:
	_warm_tex_cache = cache

func _load_tex(path: String) -> Texture2D:
	if _warm_tex_cache.has(path) and _warm_tex_cache[path] is Texture2D:
		return _warm_tex_cache[path] as Texture2D
	var tex := load(path)
	if tex is Texture2D:
		_warm_tex_cache[path] = tex
		return tex as Texture2D
	return null

func _bounded_portrait(path: String, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = sz
	tr.size = sz
	tr.position = Vector2.ZERO
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = _load_tex(path)
	return tr

func _make_radial_glow(col: Color, sz: Vector2) -> TextureRect:
	var cache_key := "%d_%d_%d_%d" % [int(round(col.r * 255.0)), int(round(col.g * 255.0)), int(round(col.b * 255.0)), int(round(col.a * 255.0))]
	var gtex: GradientTexture2D = _halo_grad_cache.get(cache_key, null) as GradientTexture2D
	if gtex == null:
		var grad := Gradient.new()
		grad.set_color(0, col)
		grad.set_color(1, Color(col.r, col.g, col.b, 0.0))
		grad.add_point(0.5, Color(col.r, col.g, col.b, col.a * 0.38))
		gtex = GradientTexture2D.new()
		gtex.gradient = grad
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(0.5, 0.0)
		gtex.width = 96
		gtex.height = 96
		_halo_grad_cache[cache_key] = gtex

	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size = sz
	tr.custom_minimum_size = sz
	tr.texture = gtex
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _make_ground_shadow(center_pos: Vector2, sz: Vector2) -> TextureRect:
	var tr := _make_radial_glow(Color(0.02, 0.015, 0.03, 0.65), sz)
	tr.position = center_pos - sz * 0.5
	return tr

func _make_hp_stack(fill_col: Color) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = Vector2(0, 14)

	var trail := ProgressBar.new()
	trail.set_anchors_preset(Control.PRESET_FULL_RECT)
	trail.show_percentage = false
	_apply_bar_style(trail, Color("#fff2cc", 0.9), Color(0.14, 0.11, 0.15, 0.95))
	root.add_child(trail)

	var bar := ProgressBar.new()
	bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar.show_percentage = false
	_apply_bar_style(bar, fill_col, Color(0, 0, 0, 0))
	root.add_child(bar)

	return {"root": root, "trail": trail, "bar": bar}

func _apply_bar_style(bar: ProgressBar, fill_col: Color, _bg_col: Color) -> void:
	var kind := "amber"
	if fill_col.b > fill_col.r:
		kind = "teal"
	elif fill_col.r > 0.7 and fill_col.g < 0.5:
		kind = "red"
	LBStyle.style_bar(bar, kind)

func _make_ring_panel(bg_col: Color, border_col: Color, sz: Vector2, rad: int) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = sz
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	if border_col.a > 0.01:
		st.set_border_width_all(2)
	st.set_corner_radius_all(rad)
	p.add_theme_stylebox_override("panel", st)
	return p

func _style_action_btn(b: Button, _bg_col: Color, _border_col: Color) -> void:
	# "Bekçinin Defteri" paper-tag action buttons with ink text.
	LBStyle.style_button(b, false, 16)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("focus", LBStyle.focus_ring())

func _style_action_btn_legacy(b: Button, bg_col: Color, border_col: Color) -> void:
	var norm := StyleBoxFlat.new()
	norm.bg_color = bg_col
	norm.border_color = Color(border_col, 0.65)
	norm.set_border_width_all(1)
	norm.set_corner_radius_all(14)
	var hov := norm.duplicate()
	hov.bg_color = bg_col.lightened(0.12)
	hov.border_color = border_col
	var dis := norm.duplicate()
	dis.bg_color = Color(0.12, 0.10, 0.13, 0.6)
	dis.border_color = Color(0.35, 0.32, 0.38, 0.35)
	var foc := hov.duplicate()
	foc.bg_color = bg_col.lightened(0.22)
	foc.border_color = Color("#fff3a8")
	foc.set_border_width_all(3)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", norm)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.add_theme_stylebox_override("focus", foc)
	b.add_theme_stylebox_override("disabled", dis)
	b.add_theme_color_override("font_color", Color("#fff4dc"))
	b.add_theme_color_override("font_hover_color", Color("#ffffff"))
	b.add_theme_font_size_override("font_size", 16)

func _add_action_btn(id: String, title_key: String, sub_key: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(360, 56)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.set_meta("title_key", title_key)
	b.set_meta("sub_key", sub_key)
	_style_action_btn(b, Color(0.17, 0.14, 0.19, 0.96), Color("#e5ba67"))
	b.pressed.connect(func(): _on_action(id))
	actions_grid.add_child(b)
	return b

func _is_story_mode() -> bool:
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return false
	if gs.has_method("is_story_mode"):
		return bool(gs.call("is_story_mode"))
	return String(gs.get("difficulty")) == "story"

func _has_seal(seal_id: String) -> bool:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("has_equipped_seal"):
		return bool(gs.call("has_equipped_seal", seal_id))
	return false

func _refresh_lock_row() -> void:
	if lock_row == null or not is_instance_valid(lock_row):
		return
	for c in lock_row.get_children():
		lock_row.remove_child(c)
		c.queue_free()
	lock_row.visible = not enemy_locks.is_empty()
	for l_kind in enemy_locks:
		var badge := Label.new()
		badge.add_theme_font_size_override("font_size", 16)
		badge.add_theme_color_override("font_color", Color("#ffe49a") if l_kind == "beam" else Color("#9cf0ff"))
		badge.text = "✕ ✦" if l_kind == "beam" else "✕ ●"
		lock_row.add_child(badge)

func _spawn_locks_for_intent(intent_str: String) -> void:
	enemy_locks.clear()
	if intent_str == "heavy":
		enemy_locks.append("beam")
		enemy_locks.append("bark")
		if String(encounter.get("id", "")) == "enc_ch6_night" and (_phase2_triggered or _phase3_triggered):
			enemy_locks.append("beam")
	_refresh_lock_row()

func _try_break_lock(act: String) -> int:
	if enemy_locks.is_empty() or enemy_hp <= 0:
		return 0
	var broken := 0
	if act == "combo":
		while not enemy_locks.is_empty() and broken < 2:
			enemy_locks.pop_front()
			broken += 1
	elif act == "parry":
		enemy_locks.pop_front()
		broken = 1
	elif enemy_locks.has(act):
		enemy_locks.erase(act)
		broken = 1
	if broken > 0:
		_refresh_lock_row()
		var bonus := broken * 4
		enemy_hp = maxi(0, enemy_hp - bonus)
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -82), "%s -%d" % [_tr_or("battle.lockBroken", "KİLİT KIRILDI!", "LOCK BROKEN!"), bonus], Color("#8cf5ff"), 16)
		if enemy_locks.is_empty() and enemy_hp > 0:
			enemy_stunned = true
			Audio.play_crit()
			_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -104), _tr_or("battle.stunned", "SERSEMLEDİ!", "STUNNED!"), Color("#ffe875"), 20)
	return broken

func _current_lang() -> String:
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		return String(gs.get("lang"))
	return "tr"

func _tr_or(key: String, tr_fallback: String, en_fallback: String = "") -> String:
	var val := I18n.tr_text(key)
	if val != key and val != "":
		return val
	if en_fallback == "":
		return tr_fallback
	return tr_fallback if _current_lang() == "tr" else en_fallback

func _device_prompt_key(base_key: String) -> String:
	var gs := get_node_or_null("/root/GameState")
	var dev := String(gs.get("last_input_device")) if gs != null else "keyboard"
	if dev == "gamepad":
		return base_key + ".gamepad"
	if dev == "touch":
		return base_key + ".touch"
	return base_key

func _on_input_device_changed(_dev: String) -> void:
	if timing_btn != null:
		timing_btn.text = I18n.tr_text(_device_prompt_key("battle.tapStrike"))
	if parry_btn != null and not _parry_attempted and not _parry_succeeded:
		parry_btn.text = _tr_or(_device_prompt_key("battle.parry_prompt"), "SAVUN!", "PARRY!")

func _grab_battle_default_focus() -> void:
	if not visible or not is_inside_tree():
		return
	if state == BattleState.CHOOSE and actions_grid != null:
		for c in actions_grid.get_children():
			if c is Button and c.visible and not (c as Button).disabled:
				(c as Button).grab_focus()
				return
	elif state == BattleState.ENDED:
		if btn_continue != null and btn_continue.visible:
			btn_continue.grab_focus()
		elif btn_retry != null and btn_retry.visible:
			btn_retry.grab_focus()

func _move_battle_focus(dir: String) -> void:
	if state != BattleState.CHOOSE or actions_grid == null:
		return
	var btns: Array[Button] = []
	for c in actions_grid.get_children():
		if c is Button and c.visible and not (c as Button).disabled:
			btns.append(c as Button)
	if btns.is_empty():
		return
	var vp := get_viewport()
	var owner := vp.gui_get_focus_owner() if vp != null else null
	var idx := btns.find(owner as Button) if owner is Button else -1
	if idx < 0:
		btns[0].grab_focus()
		return
	var delta_i := 1 if (dir == "right" or dir == "down") else -1
	btns[wrapi(idx + delta_i, 0, btns.size())].grab_focus()

func _step_battle_focus_hold(dir: String, delta: float) -> void:
	if dir == "":
		_focus_hold_dir = ""
		_focus_hold_timer = 0.0
		_focus_repeating = false
		return
	if _focus_hold_dir != dir:
		_focus_hold_dir = dir
		_focus_hold_timer = FOCUS_REPEAT_DELAY
		_focus_repeating = false
		_move_battle_focus(dir)
		return
	_focus_hold_timer -= delta
	while _focus_hold_timer <= 0.0:
		_move_battle_focus(dir)
		_focus_repeating = true
		_focus_hold_timer += FOCUS_REPEAT_INTERVAL

func _resolve_mechanic(enc: Dictionary) -> String:
	var m := String(enc.get("mechanic", ""))
	if m != "":
		return m
	var eid := String(enc.get("id", ""))
	match eid:
		"enc_ch1_mist":
			return "phase2_enrage"
		"enc_ch2_squall":
			return "armor_regen"
		"enc_ch3_gale":
			return "accel_bar"
		"enc_ch4_tempest":
			return "double_strike"
		"enc_ch5_echo":
			return "echo_mimic"
		"enc_ch6_night":
			return "phase2_enrage"
		_:
			return "skirmish"

func _mechanic_badge_text(mech: String) -> String:
	match mech:
		"mist":
			return _tr_or("battle.mech.mist", "Sis Örtüsü", "Mist Veil")
		"armor_regen":
			return "◆ " + _tr_or("battle.mech.armor_regen", "Zırh Yenileme", "Armor Regen")
		"accel_bar":
			return "⚡ " + _tr_or("battle.mech.accel_bar", "Hızlanan Çubuk", "Accelerating Bar")
		"double_strike":
			return "⚔ " + _tr_or("battle.mech.double_strike", "Çift Darbe", "Double Strike")
		"echo_mimic":
			return _tr_or("battle.mech.echo_mimic", "Yankı Taklidi", "Echo Mimic")
		"phase2_enrage":
			if _phase2_triggered:
				return _tr_or("battle.mech.phase2", "2. Faz Öfkesi!", "Phase 2 Enrage!")
			return _tr_or("battle.mech.phase2_idle", "Çift Fazlı Gölge", "Twin-Phase Shadow")
		_:
			return _tr_or("battle.mech.skirmish", "✦ Ara Çatışma", "✦ Skirmish")

func _sync_timing_bands() -> void:
	_glancing_dist = 0.50 if _is_story_mode() else (_good_dist + 0.11)
	if glancing_band != null:
		glancing_band.visible = not _is_story_mode()
		glancing_band.position = Vector2(640.0 * maxf(0.0, 0.5 - _glancing_dist), 0)
		glancing_band.size = Vector2(640.0 * minf(1.0, _glancing_dist * 2.0), 28)
	if good_band != null:
		good_band.position = Vector2(640.0 * (0.5 - _good_dist), 0)
		good_band.size = Vector2(640.0 * (_good_dist * 2.0), 28)
	if perf_band != null:
		perf_band.position = Vector2(640.0 * (0.5 - _perf_dist), 0)
		perf_band.size = Vector2(640.0 * (_perf_dist * 2.0), 28)

func _pulse_lantern_rune(dur: float = 0.36) -> void:
	if lantern_rune_ring == null or not is_instance_valid(lantern_rune_ring):
		return
	lantern_rune_ring.visible = true
	lantern_rune_ring.scale = Vector2(0.55, 0.55)
	lantern_rune_ring.modulate = Color("#ffe796", 0.95)
	var tw := _make_tracked_tween()
	tw.set_parallel(true)
	tw.tween_property(lantern_rune_ring, "scale", Vector2(1.30, 1.30), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lantern_rune_ring, "modulate:a", 0.0, dur)
	tw.chain().tween_callback(func():
		if is_instance_valid(lantern_rune_ring):
			lantern_rune_ring.visible = false
	)

func _fit_card_to_viewport() -> void:
	if card == null:
		return
	var vp := Vector2(1280.0, 720.0)
	if get_viewport() != null:
		var r := get_viewport().get_visible_rect().size
		if r.x > 0.0 and r.y > 0.0:
			vp = r
	var target_sz := Vector2(920.0, 596.0 if (actions_grid != null and actions_grid.visible) else 565.0)
	if log_lbl != null and log_lbl.size.x >= 400.0:
		var min_sz := card.get_combined_minimum_size()
		target_sz = Vector2(maxf(920.0, min_sz.x), maxf(565.0, min_sz.y))
	if absf(card.size.x - target_sz.x) > 0.5 or absf(card.size.y - target_sz.y) > 0.5:
		card.size = target_sz
	var csize := card.size
	var sx := (vp.x - 24.0) / maxf(csize.x, 1.0)
	var sy := (vp.y - 24.0) / maxf(csize.y, 1.0)
	var s := maxf(0.1, minf(1.0, minf(sx, sy)))
	card.pivot_offset = csize * 0.5
	card.scale = Vector2(s, s)
	card.position = (vp - csize) * 0.5

func _make_tracked_tween() -> Tween:
	var kept: Array[Tween] = []
	for tw in _active_tweens:
		if is_instance_valid(tw) and tw.is_running():
			kept.append(tw)
	_active_tweens = kept
	var new_tw := create_tween()
	_active_tweens.append(new_tw)
	return new_tw

func _make_vfx_tween() -> Tween:
	var kept: Array[Tween] = []
	for tw in _vfx_tweens:
		if is_instance_valid(tw) and tw.is_running():
			kept.append(tw)
	_vfx_tweens = kept
	var new_tw := create_tween()
	_vfx_tweens.append(new_tw)
	return new_tw

func _cleanup_transient_state() -> void:
	for tw in _active_tweens:
		if is_instance_valid(tw):
			tw.kill()
	_active_tweens.clear()
	for vtw in _vfx_tweens:
		if is_instance_valid(vtw):
			vtw.kill()
	_vfx_tweens.clear()
	_in_hit_stop = false
	if arena_motes_ref != null and is_instance_valid(arena_motes_ref):
		arena_motes_ref.speed_scale = 1.0
	_parry_window_active = false
	_parry_late_window = false
	_parry_attempted = false
	_parry_succeeded = false
	_parry_window_elapsed = 0.0
	enemy_locks.clear()
	enemy_stunned = false
	_refresh_lock_row()
	shake_trauma = 0.0
	if stage_shake_root != null:
		stage_shake_root.position = Vector2.ZERO
	if parry_panel != null:
		parry_panel.visible = false
	if timing_panel != null:
		timing_panel.visible = false
	if vfx_layer != null:
		for c in vfx_layer.get_children():
			vfx_layer.remove_child(c)
			c.queue_free()

func _on_visibility_changed() -> void:
	if not visible:
		_encounter_seq += 1
		_cleanup_transient_state()
	else:
		_fit_card_to_viewport()

# The encounter opens out of a rolling bank of mist (the Mist of Forgetting gathering
# into a spirit), then the mist thins away. Purely visual; input is never blocked.
var _mist_veil: TextureRect = null

func _play_mist_veil() -> void:
	if _mist_veil == null or not is_instance_valid(_mist_veil):
		_mist_veil = TextureRect.new()
		_mist_veil.name = "MistVeil"
		_mist_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mist_veil.texture = load("res://assets/shared/cloud_painted.png")
		_mist_veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_mist_veil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_mist_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_mist_veil)
	move_child(_mist_veil, get_child_count() - 1)
	_mist_veil.modulate = Color(0.62, 0.66, 0.86, 0.95)
	_mist_veil.scale = Vector2(1.0, 1.0)
	_mist_veil.visible = true
	var tw := _mist_veil.create_tween()
	tw.set_parallel(true)
	tw.tween_property(_mist_veil, "modulate:a", 0.0, 0.9).set_delay(0.15).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): if is_instance_valid(_mist_veil): _mist_veil.visible = false)

func start_encounter(enc: Dictionary, warmth: float, bond: float, bg_path: String = "res://assets/ch1/bg_aegean_panorama.png", is_retry: bool = false) -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)
	_encounter_seq += 1
	_cleanup_transient_state()

	encounter = enc
	_log_mode = "desc"
	_last_enemy_dmg = 0
	_last_enemy_intent = ""
	_last_mech_key = ""
	_last_player_action = ""
	_echo_empowered = false
	_phase2_triggered = false
	_phase3_triggered = false
	_mist_speed_mult = 1.0
	_active_mechanic = _resolve_mechanic(enc)
	_storm_atk_mult = 1.15 if (GameState != null and GameState.storm_mode and not _is_story_mode()) else 1.0
	if not is_retry:
		entry_warmth = warmth
		entry_bond = bond
	var shield_lvl := GameState.get_upgrade_level("shield") if GameState.has_method("get_upgrade_level") else 0
	player_max_hp = 100 + shield_lvl * 12
	player_hp = clampi(int(round(warmth)) + shield_lvl * 12, 60, player_max_hp)
	enemy_max_hp = int(enc.get("max_hp", 36))
	if _storm_atk_mult > 1.0:
		enemy_max_hp = int(round(float(enemy_max_hp) * 1.20))
	enemy_hp = enemy_max_hp
	enemy_shield = 0
	bond_charges = 3 if _has_seal("keeper_resolve") else mini(3, maxi(1, int(bond / 34.0)))
	shelter_streak = 0
	_turns_since_shield = 2
	turn = 1
	state = BattleState.CHOOSE
	shake_trauma = 0.0
	enemy_stunned = false

	if _is_story_mode():
		_perf_dist = 0.115
		_good_dist = 0.27
	else:
		_perf_dist = 0.075
		_good_dist = 0.19
	if _has_seal("sharp_dawn"):
		_good_dist = maxf(_perf_dist + 0.04, _good_dist - 0.03)
	elif _has_seal("steady_flame"):
		_good_dist = minf(0.28, _good_dist + 0.03)
	_sync_timing_bands()

	var eid := String(enc.get("id", ""))
	match eid:
		"enc_ch1_mist":
			_timing_speed = 1.12
			_shield_power = 10
		"enc_ch2_squall":
			_timing_speed = 1.18
			_shield_power = 12
		"enc_ch3_gale":
			_timing_speed = 1.24
			_shield_power = 13
		"enc_ch4_tempest":
			_timing_speed = 1.28
			_shield_power = 15
		"enc_ch5_echo":
			_timing_speed = 1.32
			_shield_power = 16
		"enc_ch6_night":
			_timing_speed = 1.36
			_shield_power = 18
		_:
			if _active_mechanic == "skirmish":
				_timing_speed = 1.08
				_shield_power = 8
			else:
				_timing_speed = 1.12
				_shield_power = 10
	next_intent = _choose_next_intent(1, true)

	if bg_path != "":
		arena_bg.texture = _load_tex(bg_path)

	_reset_actor_poses()
	badge_lbl.text = "✦ %s · %d" % [I18n.tr_text("battle.title"), turn]
	spirit_name_lbl.text = I18n.tr_text(String(enc.get("name_key", "spirit.ch1.name")))
	var sp_path := String(enc.get("sprite", "res://assets/spirits/spirit_mist.png"))
	spirit_img.texture = _load_tex(sp_path)
	var enc_tint: Color = enc.get("tint", Color.WHITE)
	spirit_img.modulate = Color.WHITE.lerp(enc_tint, 0.18)
	if sp_aura != null:
		sp_aura.modulate = Color(enc_tint.r, enc_tint.g, enc_tint.b, 0.85)
	enemy_actor.modulate = Color.WHITE
	enemy_actor.scale = Vector2.ONE
	hero_shield_fx.visible = false
	enemy_shield_fx.visible = false
	if mech_badge_pill != null:
		var mst := mech_badge_pill.get_theme_stylebox("panel") as StyleBoxFlat
		if mst != null:
			mst.border_color = Color("#f3c46b", 0.55)
		mech_badge_lbl.text = _mechanic_badge_text(_active_mechanic)
		mech_badge_lbl.add_theme_color_override("font_color", Color("#ffe39a"))
	log_lbl.text = I18n.tr_text(String(enc.get("desc_key", "spirit.ch1.desc")))
	timing_panel.visible = false
	parry_panel.visible = false
	actions_grid.visible = true
	result_box.visible = false
	btn_continue.visible = false
	btn_retry.visible = false

	for b in actions_grid.get_children():
		if b is Button:
			var tk := String(b.get_meta("title_key"))
			var sk := String(b.get_meta("sub_key"))
			b.text = "%s\n%s" % [I18n.tr_text(tk), I18n.tr_text(sk)]
	timing_btn.text = I18n.tr_text(_device_prompt_key("battle.tapStrike"))
	parry_btn.text = _tr_or(_device_prompt_key("battle.parry_prompt"), "SAVUN!", "PARRY!")

	_sync_ui(true)
	_spawn_locks_for_intent(next_intent)
	visible = true
	if not is_retry:
		_play_mist_veil()
	_fit_card_to_viewport()
	call_deferred("_fit_card_to_viewport")
	_grab_battle_default_focus()

func _reset_actor_poses() -> void:
	defne_actor.position = DEFNE_BASE_POS - Vector2(60, 79)
	defne_actor.rotation = 0.0
	defne_actor.scale = Vector2.ONE
	defne_actor.modulate = Color.WHITE
	poyraz_actor.position = POYRAZ_BASE_POS - Vector2(56, 44)
	poyraz_actor.rotation = 0.0
	poyraz_actor.scale = Vector2.ONE
	poyraz_actor.modulate = Color.WHITE
	enemy_actor.position = ENEMY_BASE_POS - Vector2(84, 89)
	enemy_actor.rotation = 0.0
	enemy_actor.scale = Vector2.ONE
	enemy_actor.modulate = Color.WHITE
	if sp_aura != null:
		sp_aura.scale = Vector2.ONE
		sp_aura.modulate = Color.WHITE
	if spirit_img != null:
		spirit_img.scale = Vector2.ONE
		spirit_img.modulate = Color.WHITE
	if hero_shield_fx != null:
		hero_shield_fx.visible = false
		hero_shield_fx.modulate = Color.WHITE
	if enemy_shield_fx != null:
		enemy_shield_fx.visible = false
		enemy_shield_fx.modulate = Color.WHITE
	if lantern_rune_ring != null:
		lantern_rune_ring.visible = false
		lantern_rune_ring.scale = Vector2.ONE
		lantern_rune_ring.modulate = Color.WHITE

func _on_arena_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	var is_press := false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		is_press = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		is_press = (event as InputEventScreenTouch).pressed
	if not is_press:
		return
	if state == BattleState.TIMING:
		_confirm_timing()
		get_viewport().set_input_as_handled()
	elif state == BattleState.ANIMATING and (_parry_window_active or _parry_late_window):
		_attempt_parry()
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if GameState != null and GameState.has_method("detect_input_device"):
		GameState.detect_input_device(event)
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var in_rect := (arena_stage != null and arena_stage.get_global_rect().has_point(st.position)) or (card != null and card.get_global_rect().has_point(st.position))
			if in_rect:
				if state == BattleState.TIMING:
					_confirm_timing()
					get_viewport().set_input_as_handled()
					return
				elif state == BattleState.ANIMATING and (_parry_window_active or _parry_late_window):
					_attempt_parry()
					get_viewport().set_input_as_handled()
					return
	if event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		if not jb.pressed:
			return
		if state == BattleState.TIMING:
			if jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_X:
				_confirm_timing()
				get_viewport().set_input_as_handled()
		elif state == BattleState.ANIMATING and (_parry_window_active or _parry_late_window):
			if jb.button_index in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_B]:
				_attempt_parry()
				get_viewport().set_input_as_handled()
		elif state == BattleState.CHOOSE:
			match jb.button_index:
				JOY_BUTTON_DPAD_RIGHT:
					_step_battle_focus_hold("right", 0.0)
					get_viewport().set_input_as_handled()
				JOY_BUTTON_DPAD_LEFT:
					_step_battle_focus_hold("left", 0.0)
					get_viewport().set_input_as_handled()
				JOY_BUTTON_DPAD_DOWN:
					_step_battle_focus_hold("down", 0.0)
					get_viewport().set_input_as_handled()
				JOY_BUTTON_DPAD_UP:
					_step_battle_focus_hold("up", 0.0)
					get_viewport().set_input_as_handled()
				JOY_BUTTON_A:
					var vp := get_viewport()
					var owner := vp.gui_get_focus_owner() if vp != null else null
					if owner is Button and owner.get_parent() == actions_grid and not (owner as Button).disabled:
						(owner as Button).emit_signal("pressed")
					else:
						_on_action("beam")
					get_viewport().set_input_as_handled()
				JOY_BUTTON_X:
					_on_action("beam")
					get_viewport().set_input_as_handled()
				JOY_BUTTON_Y:
					_on_action("bark")
					get_viewport().set_input_as_handled()
				JOY_BUTTON_B:
					_on_action("shelter")
					get_viewport().set_input_as_handled()
				JOY_BUTTON_RIGHT_SHOULDER:
					if bond_charges >= 3:
						_on_action("combo")
						get_viewport().set_input_as_handled()
		elif state == BattleState.ENDED:
			if jb.button_index == JOY_BUTTON_A:
				if btn_continue != null and btn_continue.visible:
					btn_continue.emit_signal("pressed")
					get_viewport().set_input_as_handled()
				elif btn_retry != null and btn_retry.visible:
					btn_retry.emit_signal("pressed")
					get_viewport().set_input_as_handled()
	if event is InputEventKey:
		var kev := event as InputEventKey
		if not kev.pressed or kev.echo:
			return
		if state == BattleState.TIMING:
			if kev.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				_confirm_timing()
				get_viewport().set_input_as_handled()
		elif state == BattleState.ANIMATING and (_parry_window_active or _parry_late_window):
			if kev.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				_attempt_parry()
				get_viewport().set_input_as_handled()
		elif state == BattleState.CHOOSE:
			if kev.keycode == KEY_1:
				_on_action("beam")
				get_viewport().set_input_as_handled()
			elif kev.keycode == KEY_2:
				_on_action("bark")
				get_viewport().set_input_as_handled()
			elif kev.keycode == KEY_3:
				_on_action("shelter")
				get_viewport().set_input_as_handled()
			elif kev.keycode == KEY_4 and bond_charges >= 3:
				_on_action("combo")
				get_viewport().set_input_as_handled()
		elif state == BattleState.ENDED:
			if kev.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				if btn_continue != null and btn_continue.visible:
					btn_continue.emit_signal("pressed")
					get_viewport().set_input_as_handled()
				elif btn_retry != null and btn_retry.visible:
					btn_retry.emit_signal("pressed")
					get_viewport().set_input_as_handled()

func _on_action(act: String) -> void:
	if state != BattleState.CHOOSE:
		return
	if act == "combo" and bond_charges < 3:
		return
	pending_action = act
	if act == "shelter":
		state = BattleState.ANIMATING
		actions_grid.visible = false
		_execute_player_turn(1.0, "")
	else:
		state = BattleState.TIMING
		actions_grid.visible = false
		timing_panel.visible = true
		timing_pos = 0.08
		timing_dir = 1.0
		timing_elapsed = 0.0
		Audio.play_charge()

func _confirm_timing() -> void:
	if state != BattleState.TIMING:
		return
	state = BattleState.ANIMATING
	timing_panel.visible = false
	var dist := absf(timing_pos - 0.5)
	var mult := 1.0
	var tag := ""
	if dist <= _perf_dist:
		mult = 1.70 if _has_seal("sharp_dawn") else 1.45
		tag = I18n.tr_text("battle.perfect")
		Audio.play_crit()
		GameState.haptic(40)
	elif dist <= _good_dist:
		mult = 1.2
		tag = I18n.tr_text("battle.good")
	elif _is_story_mode():
		mult = 0.65
		tag = I18n.tr_text("battle.glancing")
	elif dist <= _glancing_dist:
		mult = 0.85 if _has_seal("steady_flame") else 0.75
		tag = I18n.tr_text("battle.glancing")
	else:
		mult = 0.0
		tag = _tr_or("battle.miss", "ISKALADI!", "MISSED!")
	_mist_speed_mult = 1.0
	_execute_player_turn(mult, tag)

func _attempt_parry() -> void:
	if not visible or state != BattleState.ANIMATING or _parry_attempted:
		return
	if not (_parry_window_active or _parry_late_window):
		return
	_parry_attempted = true
	if _parry_window_active:
		_parry_succeeded = true
		_parry_window_active = false
		Audio.play_shield()
		Audio.play_crit()
		GameState.haptic(35)
		hero_shield_fx.visible = true
		hero_shield_fx.modulate = Color("#ffe885", 0.95)
		parry_btn.disabled = true
		parry_btn.text = _tr_or("battle.parry_success", "SAVUNMA!", "PARRY!")
	else:
		_parry_succeeded = false
		_parry_late_window = false
		parry_btn.disabled = true
		parry_btn.text = _tr_or("battle.parry_miss", "KAÇIRDI!", "MISSED!")
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(36, -64), _tr_or("battle.parry_miss", "KAÇIRDI!", "MISSED!"), Color("#ffb4a2"), 16)

func _choose_next_intent(next_turn: int, is_opening: bool = false) -> String:
	if is_opening:
		return "attack"
	var eid := String(encounter.get("id", ""))
	var can_shield := enemy_shield == 0 and _turns_since_shield >= 3
	var hp_ratio := float(enemy_hp) / float(maxi(1, enemy_max_hp))
	match eid:
		"enc_ch2_squall":
			if next_turn % 3 == 2:
				return "heavy"
			if can_shield and next_turn % 4 == 0:
				return "shield"
			return "attack"
		"enc_ch3_gale":
			if (hp_ratio < 0.6 and next_turn % 2 == 0) or next_turn % 3 == 2:
				return "heavy"
			if can_shield and randf() < 0.35:
				return "shield"
			return "attack"
		"enc_ch4_tempest":
			if can_shield and next_turn % 3 == 1:
				return "shield"
			if next_turn % 3 == 0:
				return "heavy"
			return "attack"
		"enc_ch5_echo":
			if next_turn % 3 == 2:
				return "heavy"
			if can_shield and next_turn % 4 == 0:
				return "shield"
			return "attack"
		"enc_ch6_night":
			if hp_ratio <= 0.5 and next_turn % 2 == 0:
				return "heavy"
			if can_shield and next_turn % 3 == 1:
				return "shield"
			if next_turn % 3 == 2:
				return "heavy"
			return "attack"
		_:
			if _active_mechanic == "skirmish":
				if next_turn % 3 == 0:
					return "heavy"
				if can_shield and next_turn >= 3 and hp_ratio < 0.70 and randf() < 0.30:
					return "shield"
				return "attack"
			if next_turn % 3 == 0:
				return "heavy"
			if can_shield and next_turn >= 3 and hp_ratio < 0.85 and randf() < 0.30:
				return "shield"
			return "attack"

func _execute_player_turn(mult: float, rating_tag: String) -> void:
	var seq := _encounter_seq
	var act := pending_action
	var weaken := false
	var guard := false
	var guard_mult := 0.35
	var had_shield := enemy_shield > 0
	var flame_lvl := GameState.get_upgrade_level("flame") if GameState.has_method("get_upgrade_level") else 0
	var poyraz_lvl := GameState.get_upgrade_level("poyraz") if GameState.has_method("get_upgrade_level") else 0
	var shield_lvl := GameState.get_upgrade_level("shield") if GameState.has_method("get_upgrade_level") else 0
	var low_hp_bonus := 8 if (_has_seal("last_ember") and player_hp <= int(float(player_max_hp) * 0.35)) else 0
	var dmg := 0
	var heal := 0

	if mult <= 0.001 and act != "shelter":
		shelter_streak = 0
		if act == "beam":
			_pulse_lantern_rune(0.30)
			var tw_wind := _make_tracked_tween()
			tw_wind.tween_property(defne_actor, "position:x", DEFNE_BASE_POS.x - 70.0, 0.10)
			await tw_wind.finished
			if not is_inside_tree() or not visible or seq != _encounter_seq: return
			Audio.play_beam()
			await _spawn_projectile(DEFNE_BASE_POS + Vector2(36, -6), ENEMY_BASE_POS + Vector2(46, -84), Color("#ffc77d"), Color("#d46a3a"), 11.0, 0.18, seq)
			if not is_inside_tree() or not visible or seq != _encounter_seq: return
			var tw_ret := _make_tracked_tween()
			tw_ret.tween_property(defne_actor, "position:x", DEFNE_BASE_POS.x - 60.0, 0.12)
		elif act == "bark":
			var tw_crouch := _make_tracked_tween()
			tw_crouch.tween_property(poyraz_actor, "scale", Vector2(1.10, 0.85), 0.09)
			await tw_crouch.finished
			if not is_inside_tree() or not visible or seq != _encounter_seq: return
			Audio.play_bark()
			var tw_dash := _make_tracked_tween()
			tw_dash.tween_property(poyraz_actor, "position", Vector2(ENEMY_BASE_POS.x - 185.0, POYRAZ_BASE_POS.y - 54.0), 0.18)
			await tw_dash.finished
			if not is_inside_tree() or not visible or seq != _encounter_seq: return
			var tw_back := _make_tracked_tween()
			tw_back.set_parallel(true)
			tw_back.tween_property(poyraz_actor, "position", POYRAZ_BASE_POS - Vector2(56, 44), 0.20)
			tw_back.tween_property(poyraz_actor, "scale", Vector2.ONE, 0.18)
			await tw_back.finished
			if not is_inside_tree() or not visible or seq != _encounter_seq: return
		elif act == "combo":
			_pulse_lantern_rune(0.32)
			bond_charges = maxi(0, bond_charges - 1)
			Audio.play_beam()
			await _spawn_projectile(DEFNE_BASE_POS + Vector2(36, -10), ENEMY_BASE_POS + Vector2(46, -86), Color("#ffcf87"), Color("#c45c3e"), 16.0, 0.18, seq)
			if not is_inside_tree() or not visible or seq != _encounter_seq: return

		Audio.play_bump()
		var tw_evade := _make_tracked_tween()
		tw_evade.tween_property(enemy_actor, "position:x", ENEMY_BASE_POS.x - 66.0, 0.08)
		tw_evade.tween_property(enemy_actor, "position:x", ENEMY_BASE_POS.x - 84.0, 0.14)
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -48), rating_tag, Color("#ff8e8e"), 20)
		_log_mode = "miss"
		log_lbl.text = _tr_or("battle.missLog", "Işık huzmesi boşa gitti! Düşman sıyrıldı.", "The lantern beam went wide! The spirit slipped aside.")
		_sync_ui()
		await get_tree().create_timer(0.18).timeout
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
		_last_player_action = act
		await _execute_enemy_turn(false, false, 0.35, seq)
		return

	if act == "beam":
		shelter_streak = 0
		_pulse_lantern_rune(0.36)
		var tw_wind := _make_tracked_tween()
		tw_wind.tween_property(defne_actor, "position:x", DEFNE_BASE_POS.x - 74.0, 0.12)
		tw_wind.tween_property(defne_actor, "scale", Vector2(1.06, 0.95), 0.12)
		await tw_wind.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

		var tw_shoot := _make_tracked_tween()
		tw_shoot.tween_property(defne_actor, "position:x", DEFNE_BASE_POS.x - 42.0, 0.08)
		tw_shoot.tween_property(defne_actor, "scale", Vector2(1.0, 1.0), 0.10)
		Audio.play_beam()
		await _spawn_projectile(DEFNE_BASE_POS + Vector2(36, -6), ENEMY_BASE_POS + Vector2(-12, -6), Color("#fffbe0"), Color("#ffbe3d"), 16.0, 0.22, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

		dmg = int(round(float(randi_range(16, 20) + flame_lvl * 3 + low_hp_bonus + (6 if had_shield else 0)) * mult))
		bond_charges = mini(3, bond_charges + 1)
		await _apply_enemy_hit(dmg, mult >= 1.4, had_shield, Color("#ffd65c"), rating_tag, 18, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
		_try_break_lock("beam")
		var tw_ret := _make_tracked_tween()
		tw_ret.tween_property(defne_actor, "position:x", DEFNE_BASE_POS.x - 60.0, 0.14)

	elif act == "bark":
		shelter_streak = 0
		var tw_crouch := _make_tracked_tween()
		tw_crouch.tween_property(poyraz_actor, "scale", Vector2(1.14, 0.82), 0.10)
		await tw_crouch.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

		Audio.play_bark()
		var tw_dash := _make_tracked_tween()
		tw_dash.set_parallel(true)
		tw_dash.tween_property(poyraz_actor, "position", Vector2(ENEMY_BASE_POS.x - 118.0, POYRAZ_BASE_POS.y - 68.0), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_dash.tween_property(poyraz_actor, "rotation", -0.22, 0.14)
		tw_dash.tween_property(poyraz_actor, "scale", Vector2(1.12, 0.94), 0.14)
		await tw_dash.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

		dmg = int(round(float(randi_range(11, 14) + poyraz_lvl * 3 + low_hp_bonus) * mult))
		weaken = true
		bond_charges = mini(3, bond_charges + 1)
		await _apply_enemy_hit(dmg, mult >= 1.4, false, Color("#ffae42"), rating_tag, 18, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
		_try_break_lock("bark")
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -68), I18n.tr_text("battle.weakened"), Color("#94e8ff"), 16)

		var tw_back := _make_tracked_tween()
		tw_back.set_parallel(true)
		tw_back.tween_property(poyraz_actor, "position", POYRAZ_BASE_POS - Vector2(56, 44), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tw_back.tween_property(poyraz_actor, "rotation", 0.0, 0.20)
		tw_back.tween_property(poyraz_actor, "scale", Vector2.ONE, 0.20)
		await tw_back.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

	elif act == "shelter":
		const SHELTER_HEALS := [14, 7, 3, 0]
		const SHELTER_GUARDS := [0.35, 0.55, 0.75, 0.85]
		var s_idx := mini(shelter_streak, SHELTER_HEALS.size() - 1)
		_pulse_lantern_rune(0.38)
		Audio.play_shield()
		heal = SHELTER_HEALS[s_idx]
		guard_mult = maxf(0.20, SHELTER_GUARDS[s_idx] - float(shield_lvl) * 0.05)
		shelter_streak += 1
		guard = true
		bond_charges = mini(3, bond_charges + 1)
		player_hp = mini(player_max_hp, player_hp + heal)
		hero_shield_fx.visible = true
		hero_shield_fx.modulate = Color(1, 1, 1, 0.0)
		var tw_sh := _make_tracked_tween()
		tw_sh.tween_property(hero_shield_fx, "modulate:a", 1.0, 0.22)
		_spawn_impact_burst(DEFNE_BASE_POS + Vector2(40, 0), Color("#ffe27a"), 14, 72.0)
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(36, -64), "+%d" % heal, Color("#ffe885"), 22)
		_sync_ui()
		await get_tree().create_timer(0.32).timeout
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

	elif act == "combo":
		shelter_streak = 0
		bond_charges = 0
		_pulse_lantern_rune(0.45)
		Audio.play_combo()
		var tw_p := _make_tracked_tween()
		tw_p.tween_property(poyraz_actor, "position", Vector2(ENEMY_BASE_POS.x - 122.0, POYRAZ_BASE_POS.y - 68.0), 0.18).set_trans(Tween.TRANS_EXPO)
		await tw_p.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
		_spawn_impact_burst(ENEMY_BASE_POS + Vector2(-24, 12), Color("#ffbf52"), 12, 54.0)
		Audio.play_impact(false)
		await _spawn_projectile(DEFNE_BASE_POS + Vector2(36, -10), ENEMY_BASE_POS, Color("#ffffff"), Color("#ffb830"), 28.0, 0.18, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

		dmg = int(round(float(randi_range(40, 46) + flame_lvl * 3 + low_hp_bonus) * mult))
		heal = 14
		player_hp = mini(player_max_hp, player_hp + heal)
		await _apply_enemy_hit(dmg, true, had_shield, Color("#ffe36e"), rating_tag, 28, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
		_try_break_lock("combo")
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(20, -64), "+%d" % heal, Color("#ffe885"), 20)

		var tw_pb := _make_tracked_tween()
		tw_pb.tween_property(poyraz_actor, "position", POYRAZ_BASE_POS - Vector2(56, 44), 0.22)
		await tw_pb.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

	_sync_ui()
	if enemy_hp <= 0:
		await _finish_victory(seq)
		return

	if _active_mechanic == "echo_mimic":
		if _last_player_action != "" and act == _last_player_action:
			_echo_empowered = true
			enemy_shield += 5
			enemy_shield_fx.visible = true
			enemy_shield_fx.modulate = Color(1, 1, 1, 1.0)
			Audio.play_shield()
			_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -68), _tr_or("battle.mech.echo_trigger", "YANKI! +5 ◆", "ECHO! +5 ◆"), Color("#d6a8ff"), 18)
			_sync_ui()
		else:
			_echo_empowered = false
	_last_player_action = act

	await _check_phase2_enrage(seq)
	if not is_inside_tree() or not visible or seq != _encounter_seq: return

	await get_tree().create_timer(0.14).timeout
	if not is_inside_tree() or not visible or seq != _encounter_seq: return

	await _execute_enemy_turn(weaken, guard, guard_mult, seq)

func _check_phase2_enrage(seq: int) -> void:
	if _active_mechanic != "phase2_enrage":
		return
	if not _phase2_triggered and enemy_hp > 0 and enemy_hp <= int(enemy_max_hp * 0.5):
		_phase2_triggered = true
		Audio.play_impact(true)
		shake_trauma = 0.65
		if sp_aura != null:
			sp_aura.modulate = Color("#d43b7a", 1.0)
		spirit_img.modulate = Color.WHITE.lerp(Color("#d43b7a"), 0.35)
		_timing_speed *= (1.06 if _is_story_mode() else 1.15)
		if mech_badge_pill != null:
			var mst := mech_badge_pill.get_theme_stylebox("panel") as StyleBoxFlat
			if mst != null:
				mst.border_color = Color("#ff5b8d", 0.9)
			mech_badge_lbl.text = _mechanic_badge_text(_active_mechanic)
			mech_badge_lbl.add_theme_color_override("font_color", Color("#ff9ebe"))
		_spawn_impact_burst(ENEMY_BASE_POS, Color("#e8488a"), 24, 108.0)
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -76), _tr_or("battle.mech.phase2", "2. FAZ ÖFKESİ!", "PHASE 2 ENRAGE!"), Color("#ff8ab5"), 20)
		_log_mode = "mech"
		_last_mech_key = "battle.mech.phase2"
		var ename := I18n.tr_text(String(encounter.get("name_key", "spirit.ch1.name")))
		log_lbl.text = "%s — %s" % [ename, I18n.tr_text("battle.mech.phase2")]
		var tw_p2 := _make_tracked_tween()
		tw_p2.tween_property(enemy_actor, "scale", Vector2(1.16, 1.16), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw_p2.tween_property(enemy_actor, "scale", Vector2.ONE, 0.16)
		await tw_p2.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
	if String(encounter.get("id", "")) == "enc_ch6_night" and _phase2_triggered and not _phase3_triggered and enemy_hp > 0 and enemy_hp <= int(enemy_max_hp * 0.25):
		_phase3_triggered = true
		Audio.play_impact(true)
		shake_trauma = 0.80
		if sp_aura != null:
			sp_aura.modulate = Color("#ff9a3d", 1.0)
		spirit_img.modulate = Color("#ffd599")
		_timing_speed *= (1.05 if _is_story_mode() else 1.12)
		enemy_locks.assign(["beam", "bark", "parry"])
		_refresh_lock_row()
		_spawn_impact_burst(ENEMY_BASE_POS, Color("#ffbe5c"), 28, 125.0)
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -82), _tr_or("battle.mech.phase3", "3. FAZ: ŞAFAK ÇEKİRDEĞİ!", "PHASE 3: DAWN CORE!"), Color("#ffe082"), 22)
		_log_mode = "mech"
		_last_mech_key = "battle.mech.phase3"
		var ename3 := I18n.tr_text(String(encounter.get("name_key", "spirit.ch6.name")))
		log_lbl.text = "%s — %s" % [ename3, _tr_or("battle.mech.phase3", "3. FAZ: ŞAFAK ÇEKİRDEĞİ!", "PHASE 3: DAWN CORE!")]
		var tw_p3 := _make_tracked_tween()
		tw_p3.tween_property(enemy_actor, "scale", Vector2(1.22, 1.22), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw_p3.tween_property(enemy_actor, "scale", Vector2.ONE, 0.18)
		await tw_p3.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return

func _finish_victory(seq: int) -> void:
	_parry_window_active = false
	_parry_late_window = false
	parry_panel.visible = false
	state = BattleState.ENDED
	btn_continue.visible = true
	btn_retry.visible = false
	Audio.play_victory()
	_spawn_impact_burst(ENEMY_BASE_POS, Color("#ffe894"), 32, 130.0)
	var tw_die := _make_tracked_tween()
	tw_die.set_parallel(true)
	tw_die.tween_property(enemy_actor, "modulate:a", 0.0, 0.55)
	tw_die.tween_property(enemy_actor, "position:y", enemy_actor.position.y - 45.0, 0.55)
	tw_die.tween_property(enemy_actor, "scale", Vector2(1.25, 0.7), 0.55)
	await tw_die.finished
	if not is_inside_tree() or not visible or seq != _encounter_seq: return
	actions_grid.visible = false
	result_box.visible = true
	result_lbl.text = I18n.tr_text("battle.victory")
	btn_continue.text = I18n.tr_text("battle.continue")
	_grab_battle_default_focus()

func _finish_defeat() -> void:
	_parry_window_active = false
	_parry_late_window = false
	parry_panel.visible = false
	state = BattleState.ENDED
	actions_grid.visible = false
	result_box.visible = true
	result_lbl.text = I18n.tr_text("battle.defeat")
	btn_retry.text = I18n.tr_text("battle.retry")
	btn_continue.visible = false
	btn_retry.visible = true
	_grab_battle_default_focus()

func _execute_enemy_turn(weaken: bool, guard: bool, guard_mult: float, seq: int) -> void:
	var intent_used := next_intent
	_last_enemy_dmg = 0
	_last_enemy_intent = intent_used

	if enemy_stunned:
		enemy_stunned = false
		_turns_since_shield += 1
		_log_mode = "stun"
		log_lbl.text = _tr_or("battle.stunnedLog", "Tüm kilitler kırıldı — gölge bu tur sersemledi!", "All locks shattered — the shade is stunned this turn!")
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -64), _tr_or("battle.stunned", "SERSEMLEDİ!", "STUNNED!"), Color("#ffe875"), 18)
		await get_tree().create_timer(0.32).timeout
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
	elif intent_used == "shield":
		enemy_shield = _shield_power
		_turns_since_shield = 0
		enemy_shield_fx.visible = true
		enemy_shield_fx.modulate = Color(1, 1, 1, 0.0)
		var tw_es := _make_tracked_tween()
		tw_es.tween_property(enemy_shield_fx, "modulate:a", 1.0, 0.24)
		Audio.play_shield()
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -68), "+%d ◆" % _shield_power, Color("#9be4ff"), 20)
		if _active_mechanic == "mist":
			_mist_speed_mult = 1.08
		_log_mode = "shield"
		log_lbl.text = I18n.tr_text("battle.intentShield")
		await get_tree().create_timer(0.32).timeout
		if not is_inside_tree() or not visible or seq != _encounter_seq: return
	else:
		_turns_since_shield += 1
		var is_heavy := intent_used == "heavy"
		var is_double := (_active_mechanic == "double_strike") or (_active_mechanic == "phase2_enrage" and _phase2_triggered and is_heavy)
		var story := _is_story_mode()
		if is_double:
			var dmg_scale := 0.52 if _active_mechanic == "double_strike" else 0.50
			var w1 := 0.25 if story else 0.24
			var t1 := 0.25 if story else 0.24
			var ended := await _run_enemy_projectile_attack(seq, is_heavy, dmg_scale, w1, t1, weaken, guard, guard_mult, false)
			if not is_inside_tree() or not visible or seq != _encounter_seq or ended: return
			if player_hp > 0:
				await get_tree().create_timer(0.04 if story else 0.06).timeout
				if not is_inside_tree() or not visible or seq != _encounter_seq: return
				if not guard:
					hero_shield_fx.visible = false
				var w2 := 0.24 if story else 0.20
				var t2 := 0.25 if story else 0.24
				ended = await _run_enemy_projectile_attack(seq, is_heavy, dmg_scale, w2, t2, weaken, guard, guard_mult, true, 0.12)
				if not is_inside_tree() or not visible or seq != _encounter_seq or ended: return
		else:
			var windup := 0.45 if story else 0.27
			var travel := 0.40 if story else 0.28
			var ended := await _run_enemy_projectile_attack(seq, is_heavy, 1.0, windup, travel, weaken, guard, guard_mult, true)
			if not is_inside_tree() or not visible or seq != _encounter_seq or ended: return
		_log_mode = "hit"
		log_lbl.text = "-%d (%s)" % [_last_enemy_dmg, I18n.tr_text(_intent_key(intent_used))]

	if _active_mechanic == "armor_regen" and intent_used != "shield" and turn % 2 == 0 and enemy_shield == 0 and enemy_hp > 0 and player_hp > 0:
		var regen := 4 if _is_story_mode() else 6
		enemy_shield = regen
		enemy_shield_fx.visible = true
		enemy_shield_fx.modulate = Color(1, 1, 1, 1.0)
		Audio.play_shield()
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(0, -68), "+%d ◆" % regen, Color("#7ee8ff"), 18)
		_log_mode = "mech"
		_last_mech_key = "battle.mech.armor_regen"
		log_lbl.text = _tr_or("battle.mech.armor_regen", "Anafor zırhını yeniledi! (+%d ◆)" % regen, "Whirlpool regenerated armor! (+%d ◆)" % regen)

	hero_shield_fx.visible = false
	hero_shield_fx.modulate = Color.WHITE
	turn += 1
	next_intent = _choose_next_intent(turn, false)
	_spawn_locks_for_intent(next_intent)
	badge_lbl.text = "✦ %s · %d" % [I18n.tr_text("battle.title"), turn]
	_sync_ui()

	if player_hp <= 0:
		_finish_defeat()
	else:
		state = BattleState.CHOOSE
		actions_grid.visible = true
		_grab_battle_default_focus()

func _run_enemy_projectile_attack(seq: int, is_heavy: bool, dmg_scale: float, windup_sec: float, travel_sec: float, weaken: bool, guard: bool, guard_mult: float, do_return: bool, return_sec: float = 0.16) -> bool:
	_parry_attempted = false
	_parry_succeeded = false
	_parry_late_window = false
	_parry_window_elapsed = 0.0
	_parry_window_dur = windup_sec + travel_sec
	_parry_window_active = true
	parry_panel.visible = true
	parry_btn.disabled = false
	parry_btn.text = _tr_or(_device_prompt_key("battle.parry_prompt"), "SAVUN!", "PARRY!")
	if parry_progress_fill != null and parry_progress != null:
		parry_progress_fill.size.x = parry_progress.size.x

	var tw_ewind := _make_tracked_tween()
	tw_ewind.set_parallel(true)
	tw_ewind.tween_property(enemy_actor, "position:x", ENEMY_BASE_POS.x - 62.0, windup_sec)
	tw_ewind.tween_property(enemy_actor, "scale", Vector2(1.09, 0.94), windup_sec)
	await tw_ewind.finished
	if not is_inside_tree() or not visible or seq != _encounter_seq: return true

	await _spawn_projectile(ENEMY_BASE_POS + Vector2(-42, 0), DEFNE_BASE_POS + Vector2(46, 0), Color("#f2d6ff"), Color("#7c4dff"), 20.0 if is_heavy else 14.0, travel_sec, seq)
	if not is_inside_tree() or not visible or seq != _encounter_seq: return true

	_parry_window_active = false
	parry_panel.visible = false

	var atk_min := int(encounter.get("atk_min", 6))
	var atk_max := int(encounter.get("atk_max", 10))
	var raw := randi_range(atk_min, atk_max)
	var echo_mult := 1.20 if (_active_mechanic == "echo_mimic" and _echo_empowered) else 1.0
	var p2_mult := (1.05 if _is_story_mode() else 1.18) if _phase2_triggered else 1.0
	var diff_mult := 0.68 if _is_story_mode() else 1.0
	var parry_mult := 0.35 if _parry_succeeded else 1.0
	var heavy_mult := (1.45 if _is_story_mode() else 1.55) if is_heavy else 1.0
	var seal_heavy_mult := 0.80 if (is_heavy and _has_seal("echo_ward")) else 1.0
	var dmg_mult := heavy_mult * seal_heavy_mult * _storm_atk_mult * (0.45 if weaken else 1.0) * (guard_mult if guard else 1.0) * parry_mult * dmg_scale * echo_mult * p2_mult * diff_mult
	var edmg := maxi(2, int(round(float(raw) * dmg_mult)))
	player_hp = maxi(0, player_hp - edmg)
	_last_enemy_dmg += edmg

	if _parry_succeeded and player_hp > 0:
		bond_charges = mini(3, bond_charges + 1)
		if _has_seal("poyraz_guard"):
			player_hp = mini(player_max_hp, player_hp + 10)
		shake_trauma = 0.28
		_spawn_impact_burst(DEFNE_BASE_POS + Vector2(54, 0), Color("#ffe478"), 18, 76.0)
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(46, -64), "%s -%d" % [_tr_or("battle.parry_success", "SAVUNMA!", "PARRY!"), edmg], Color("#ffe875"), 18)
		_sync_ui()
		await _spawn_projectile(DEFNE_BASE_POS + Vector2(36, -8), ENEMY_BASE_POS + Vector2(-12, -8), Color("#fffbe0"), Color("#ffd24d"), 14.0, 0.16, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return true
		var flame_lvl_p := GameState.get_upgrade_level("flame") if GameState.has_method("get_upgrade_level") else 0
		var counter_dmg := randi_range(8, 12) + flame_lvl_p * 2 + (4 if _has_seal("poyraz_guard") else 0)
		var had_sh := enemy_shield > 0
		_try_break_lock("parry")
		await _apply_enemy_hit(counter_dmg, false, had_sh, Color("#ffe36e"), _tr_or("battle.parry_success", "SAVUNMA!", "PARRY!"), 14, seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return true
		if enemy_hp <= 0:
			await _finish_victory(seq)
			return true
		await _check_phase2_enrage(seq)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return true
	elif _parry_succeeded:
		Audio.play_impact(is_heavy)
		shake_trauma = 0.35
		_spawn_impact_burst(DEFNE_BASE_POS + Vector2(54, 0), Color("#ffe478"), 14, 64.0)
		var parry_ko_lbl := "SAVUNMA!" if _current_lang() == "tr" else "PARRY!"
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(46, -64), "%s -%d" % [parry_ko_lbl, edmg], Color("#ff7b7b"), 18)
		_sync_ui()
	elif guard:
		Audio.play_shield()
		shake_trauma = 0.22
		_spawn_impact_burst(DEFNE_BASE_POS + Vector2(60, 0), Color("#ffe48c"), 14, 64.0)
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(52, -52), "%s -%d" % [I18n.tr_text("battle.blocked"), edmg], Color("#ffe48c"), 18)
	else:
		if not _parry_attempted:
			_parry_late_window = true
		Audio.play_impact(is_heavy)
		GameState.haptic(45 if is_heavy else 25)
		shake_trauma = 0.65 if is_heavy else 0.42
		defne_actor.modulate = Color(2.4, 1.3, 1.3)
		poyraz_actor.modulate = Color(2.4, 1.3, 1.3)
		_spawn_impact_burst(DEFNE_BASE_POS + Vector2(45, 0), Color("#b488ff"), 18, 74.0)
		await _hit_stop(0.04)
		if not is_inside_tree() or not visible or seq != _encounter_seq: return true
		_flash_and_recoil(defne_actor, DEFNE_BASE_POS - Vector2(60, 79), -20.0, -7.0, Color(2.4, 1.3, 1.3), Color.WHITE)
		_flash_and_recoil(poyraz_actor, POYRAZ_BASE_POS - Vector2(56, 44), -16.0, -6.0, Color(2.4, 1.3, 1.3), Color.WHITE)
		_spawn_floating_text(DEFNE_BASE_POS + Vector2(36, -54), "-%d" % edmg, Color("#ff7b7b"), 24)

	if do_return:
		var tw_eret := _make_tracked_tween()
		tw_eret.set_parallel(true)
		tw_eret.tween_property(enemy_actor, "position:x", ENEMY_BASE_POS.x - 84.0, return_sec)
		tw_eret.tween_property(enemy_actor, "scale", Vector2.ONE, return_sec)
		await tw_eret.finished
		if not is_inside_tree() or not visible or seq != _encounter_seq: return true
	_parry_late_window = false
	return false

func _apply_enemy_hit(dmg: int, is_heavy: bool, shield_broken: bool, burst_col: Color, rating_tag: String, sparks: int = 18, seq: int = -1) -> void:
	var use_seq := _encounter_seq if seq < 0 else seq
	var absorbed := mini(enemy_shield, dmg)
	enemy_shield = maxi(0, enemy_shield - absorbed)
	enemy_hp = maxi(0, enemy_hp - (dmg - absorbed))
	enemy_shield_fx.visible = enemy_shield > 0

	Audio.play_impact(is_heavy)
	GameState.haptic(55 if is_heavy else 30)
	shake_trauma = 0.78 if is_heavy else 0.48
	enemy_actor.modulate = Color(3.2, 3.0, 2.5)
	_spawn_impact_burst(ENEMY_BASE_POS, burst_col, sparks, 96.0 if is_heavy else 70.0)
	await _hit_stop(0.065 if is_heavy else 0.045)
	if not is_inside_tree() or not visible or use_seq != _encounter_seq: return
	_flash_and_recoil(enemy_actor, ENEMY_BASE_POS - Vector2(84, 89), 24.0 if is_heavy else 16.0, 8.0, Color(3.2, 3.0, 2.5), Color.WHITE)

	var txt := "-%d" % dmg
	if rating_tag != "":
		txt = "%s\n-%d" % [rating_tag, dmg]
	_spawn_floating_text(ENEMY_BASE_POS + Vector2(-10, -48), txt, Color("#fff399") if is_heavy else Color("#ffffff"), 24 if is_heavy else 20)
	if shield_broken and enemy_shield == 0:
		_spawn_floating_text(ENEMY_BASE_POS + Vector2(-10, 12), I18n.tr_text("battle.shieldBroken"), Color("#99ecff"), 18)
	_sync_ui()
	await get_tree().create_timer(0.16).timeout
	if not is_inside_tree() or not visible or use_seq != _encounter_seq: return

func _hit_stop(sec: float) -> void:
	_in_hit_stop = true
	var paused_tws: Array[Tween] = []
	for tw in _active_tweens:
		if is_instance_valid(tw) and tw.is_running():
			tw.pause()
			paused_tws.append(tw)
	if arena_motes_ref != null and is_instance_valid(arena_motes_ref):
		arena_motes_ref.speed_scale = 0.0
	await get_tree().create_timer(sec, true, false, true).timeout
	_in_hit_stop = false
	if arena_motes_ref != null and is_instance_valid(arena_motes_ref):
		arena_motes_ref.speed_scale = 1.0
	for tw in paused_tws:
		if is_instance_valid(tw):
			tw.play()

func _flash_and_recoil(actor: Control, base_pos: Vector2, knock_x: float, tilt_deg: float, flash_col: Color, base_col: Color) -> void:
	actor.modulate = flash_col
	var tw := _make_tracked_tween()
	tw.set_parallel(true)
	tw.tween_property(actor, "position:x", base_pos.x + knock_x, 0.06).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(actor, "rotation", deg_to_rad(tilt_deg), 0.06)
	tw.tween_property(actor, "scale", Vector2(0.88, 1.12), 0.06)
	tw.chain().set_parallel(true)
	tw.tween_property(actor, "modulate", base_col, 0.18)
	tw.tween_property(actor, "position:x", base_pos.x, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(actor, "rotation", 0.0, 0.20)
	tw.tween_property(actor, "scale", Vector2.ONE, 0.20)

func _spawn_projectile(from_pos: Vector2, to_pos: Vector2, col_core: Color, col_glow: Color, radius: float, dur: float, seq: int = -1) -> void:
	var use_seq := _encounter_seq if seq < 0 else seq
	var holder := Control.new()
	holder.position = from_pos
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vfx_layer.add_child(holder)

	var outer := _make_ring_panel(Color(col_glow.r, col_glow.g, col_glow.b, 0.45), Color.TRANSPARENT, Vector2(radius * 2.2, radius * 2.2), int(radius * 1.1))
	outer.position = -Vector2(radius * 1.1, radius * 1.1)
	holder.add_child(outer)

	var core := _make_ring_panel(col_core, Color.TRANSPARENT, Vector2(radius, radius), int(radius * 0.5))
	core.position = -Vector2(radius * 0.5, radius * 0.5)
	holder.add_child(core)

	var steps := 5
	for i in range(steps):
		var u := float(i + 1) / float(steps)
		var tw := create_tween()
		tw.tween_property(holder, "position", from_pos.lerp(to_pos, u), dur / float(steps))
		await tw.finished
		if not is_inside_tree() or not visible or use_seq != _encounter_seq or not is_instance_valid(holder):
			if is_instance_valid(holder):
				holder.queue_free()
			return
		var tr := _make_ring_panel(Color(col_glow.r, col_glow.g, col_glow.b, 0.55), Color.TRANSPARENT, Vector2(radius * 1.2, radius * 1.2), int(radius * 0.6))
		tr.position = holder.position - Vector2(radius * 0.6, radius * 0.6)
		vfx_layer.add_child(tr)
		var tw_tr := create_tween()
		tw_tr.set_parallel(true)
		tw_tr.tween_property(tr, "modulate:a", 0.0, 0.16)
		tw_tr.tween_property(tr, "scale", Vector2(0.3, 0.3), 0.16)
		tw_tr.chain().tween_callback(tr.queue_free)

	if is_instance_valid(holder):
		holder.queue_free()

func _spawn_impact_burst(pos: Vector2, col: Color, count: int, ring_radius: float) -> void:
	var ring := _make_ring_panel(Color.TRANSPARENT, col, Vector2(24, 24), 12)
	ring.pivot_offset = Vector2(12, 12)
	ring.position = pos - Vector2(12, 12)
	vfx_layer.add_child(ring)
	var tw_r := _make_vfx_tween()
	tw_r.set_parallel(true)
	var sc := ring_radius / 12.0
	tw_r.tween_property(ring, "scale", Vector2(sc, sc), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_r.tween_property(ring, "modulate:a", 0.0, 0.26)
	tw_r.chain().tween_callback(ring.queue_free)

	for i in range(count):
		var sp := _make_ring_panel(col.lightened(0.25), Color.TRANSPARENT, Vector2(8, 8), 4)
		sp.position = pos - Vector2(4, 4)
		vfx_layer.add_child(sp)
		var ang := randf() * TAU
		var dist := randf_range(26.0, ring_radius * 1.25)
		var target := pos + Vector2(cos(ang), sin(ang)) * dist
		var tw_s := _make_vfx_tween()
		tw_s.set_parallel(true)
		tw_s.tween_property(sp, "position", target, randf_range(0.18, 0.34)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_s.tween_property(sp, "modulate:a", 0.0, 0.34)
		tw_s.chain().tween_callback(sp.queue_free)

func _spawn_floating_text(pos: Vector2, txt: String, col: Color, font_size: int) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(160, 0)
	lbl.position = pos - Vector2(80, 0)
	lbl.pivot_offset = Vector2(80, 14)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.06, 0.95))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.scale = Vector2(1.45, 1.45)
	vfx_layer.add_child(lbl)

	var tw := _make_vfx_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", lbl.position.y - 44.0, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.72).set_delay(0.24)
	tw.chain().tween_callback(lbl.queue_free)

func _process(delta: float) -> void:
	if not visible:
		return
	if _in_hit_stop:
		return
	time_sec += delta

	hero_hp_trail.value = move_toward(hero_hp_trail.value, hero_hp_bar.value, 42.0 * delta)
	enemy_hp_trail.value = move_toward(enemy_hp_trail.value, enemy_hp_bar.value, 42.0 * delta)

	if shake_trauma > 0.0:
		shake_trauma = maxf(0.0, shake_trauma - delta * 2.8)
		var mag := shake_trauma * shake_trauma * 16.0
		stage_shake_root.position = Vector2(randf_range(-mag, mag), randf_range(-mag * 0.75, mag * 0.75))
	else:
		stage_shake_root.position = Vector2.ZERO

	if state == BattleState.CHOOSE:
		var held := ""
		if Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
			held = "right"
		elif Input.is_action_pressed("ui_left") or Input.is_action_pressed("move_left"):
			held = "left"
		elif Input.is_action_pressed("ui_down") or Input.is_action_pressed("move_down"):
			held = "down"
		elif Input.is_action_pressed("ui_up") or Input.is_action_pressed("move_up"):
			held = "up"
		if held != "" and _focus_hold_dir == held:
			_step_battle_focus_hold(held, delta)
		elif held == "":
			_focus_hold_dir = ""
			_focus_hold_timer = 0.0
			_focus_repeating = false
	else:
		_focus_hold_dir = ""
		_focus_hold_timer = 0.0
		_focus_repeating = false

	if state == BattleState.CHOOSE or state == BattleState.TIMING:
		defne_actor.scale.y = 1.0 + sin(time_sec * 2.6) * 0.024
		poyraz_actor.position.y = (POYRAZ_BASE_POS.y - 44.0) + sin(time_sec * 3.5) * 2.5
		enemy_actor.position.y = (ENEMY_BASE_POS.y - 89.0) + sin(time_sec * 2.3) * 6.0

	if state == BattleState.TIMING:
		timing_elapsed += delta
		var cur_speed := _timing_speed * _mist_speed_mult
		if _active_mechanic == "accel_bar":
			cur_speed *= (1.0 + timing_elapsed * (0.25 if _is_story_mode() else 0.55))
		timing_pos += delta * timing_dir * cur_speed
		if timing_pos >= 1.0:
			timing_pos = 1.0
			timing_dir = -1.0
		elif timing_pos <= 0.0:
			timing_pos = 0.0
			timing_dir = 1.0
		timing_cursor.position.x = timing_pos * 630.0
		if timing_elapsed >= 2.2:
			_confirm_timing()
	elif state == BattleState.ANIMATING and _parry_window_active and parry_panel.visible:
		_parry_window_elapsed += delta
		if parry_progress_fill != null and parry_progress != null and _parry_window_dur > 0.0:
			var rem := clampf(1.0 - (_parry_window_elapsed / _parry_window_dur), 0.0, 1.0)
			parry_progress_fill.size.x = parry_progress.size.x * rem

func _intent_key(i: String) -> String:
	if i == "heavy": return "battle.intentHeavy"
	if i == "shield": return "battle.intentShield"
	return "battle.intentAttack"

func _sync_ui(snap_trail: bool = false) -> void:
	hero_hp_bar.max_value = player_max_hp
	hero_hp_trail.max_value = player_max_hp
	hero_hp_bar.value = player_hp
	if snap_trail:
		hero_hp_trail.value = player_hp
	hero_hp_lbl.text = "%d / %d" % [player_hp, player_max_hp]

	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_trail.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	if snap_trail:
		enemy_hp_trail.value = enemy_hp
	enemy_hp_lbl.text = "%d%s / %d" % [enemy_hp, (" (+%d ◆)" % enemy_shield if enemy_shield > 0 else ""), enemy_max_hp]
	intent_lbl.text = "⚡ %s" % I18n.tr_text(_intent_key(next_intent))

	var orbs := ""
	for i in range(3):
		orbs += "● " if i < bond_charges else "○ "
	bond_lbl.text = "%s: %s" % [I18n.tr_text("action.whistle"), orbs]
	btn_combo.disabled = bond_charges < 3

func _on_language_changed(_lang: String) -> void:
	if not visible:
		return
	badge_lbl.text = "✦ %s · %d" % [I18n.tr_text("battle.title"), turn]
	spirit_name_lbl.text = I18n.tr_text(String(encounter.get("name_key", "spirit.ch1.name")))
	for b in actions_grid.get_children():
		if b is Button and b.has_meta("title_key"):
			var tk := String(b.get_meta("title_key"))
			var sk := String(b.get_meta("sub_key"))
			b.text = "%s\n%s" % [I18n.tr_text(tk), I18n.tr_text(sk)]
	timing_btn.text = I18n.tr_text(_device_prompt_key("battle.tapStrike"))
	if mech_badge_lbl != null:
		mech_badge_lbl.text = _mechanic_badge_text(_active_mechanic)
	if parry_btn != null:
		if _parry_succeeded:
			parry_btn.text = _tr_or("battle.parry_success", "SAVUNMA!", "PARRY!")
		elif _parry_attempted:
			parry_btn.text = _tr_or("battle.parry_miss", "KAÇIRDI!", "MISSED!")
		else:
			parry_btn.text = _tr_or(_device_prompt_key("battle.parry_prompt"), "SAVUN!", "PARRY!")
	if _log_mode == "desc":
		log_lbl.text = I18n.tr_text(String(encounter.get("desc_key", "spirit.ch1.desc")))
	elif _log_mode == "shield":
		log_lbl.text = I18n.tr_text("battle.intentShield")
	elif _log_mode == "hit" and _last_enemy_intent != "":
		log_lbl.text = "-%d (%s)" % [_last_enemy_dmg, I18n.tr_text(_intent_key(_last_enemy_intent))]
	elif _log_mode == "mech" and _last_mech_key != "":
		var mech_fb_tr := "Anafor zırhını yeniledi!" if _last_mech_key == "battle.mech.armor_regen" else ("3. Faz: Şafak Çekirdeği!" if _last_mech_key == "battle.mech.phase3" else "2. Faz Öfkesi!")
		var mech_fb_en := "Whirlpool regenerated armor!" if _last_mech_key == "battle.mech.armor_regen" else ("Phase 3: Dawn Core!" if _last_mech_key == "battle.mech.phase3" else "Phase 2 Enrage!")
		log_lbl.text = _tr_or(_last_mech_key, mech_fb_tr, mech_fb_en)
	elif _log_mode == "stun":
		log_lbl.text = _tr_or("battle.stunnedLog", "Tüm kilitler kırıldı — gölge bu tur sersemledi!", "All locks shattered — the shade is stunned this turn!")
	elif _log_mode == "miss":
		log_lbl.text = _tr_or("battle.missLog", "Işık huzmesi boşa gitti! Düşman sıyrıldı.", "The lantern beam went wide! The spirit slipped aside.")
	if result_box.visible:
		if enemy_hp <= 0:
			result_lbl.text = I18n.tr_text("battle.victory")
			btn_continue.text = I18n.tr_text("battle.continue")
		else:
			result_lbl.text = I18n.tr_text("battle.defeat")
			btn_retry.text = I18n.tr_text("battle.retry")
	_sync_ui()
