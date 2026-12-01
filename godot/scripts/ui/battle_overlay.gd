class_name BattleOverlay
extends CanvasLayer

# Light duel: a short real-time fight. The mist spirit throws orbs at Eylül.
# - Mist orbs float in the air: tap them (or press Light) to burst them. Each burst
#   sends a spark back and thins the spirit's mist.
# - Thorn mist rolls along the ground and cannot be burst: jump over it.
# - Poyraz barks (cooldown) and clears every orb on screen.
# Getting hit dims Eylül's light. Story mode never lets the light go out.

signal battle_won(encounter: Dictionary, remaining_warmth: int)

enum BattleState { FIGHT = 0, RESULT = 3 }

const ORB_SIZE := 78.0
const THORN_SIZE := 64.0

var encounter: Dictionary = {}
var state: int = BattleState.RESULT
var player_hp: int = 100
var player_max_hp: int = 100
var enemy_hp: int = 8
var enemy_max_hp: int = 8
var entry_warmth: float = 100.0
var entry_bond: float = 35.0
var won := false
var orbs_burst := 0
var hits_taken := 0
var _phase2_triggered: bool = false
var _t := 0.0
var _spawn_cd := 1.2
var _spawned := 0
var _light_cd := 0.0
var _poyraz_cd := 0.0
var _poyraz_max_cd := 9.0
var _jump_t := -1.0
var _hit_flash := 0.0
var _orbs: Array[Dictionary] = []
var _hint_step := 0
var _hint_t := 0.0
var _is_boss := false
var _speed_mult := 1.0
var _warm_cache: Dictionary = {}
var _fade_tw: Tween

var root: Control
var arena_bg: TextureRect
var tint: ColorRect
var orb_layer: Control
var vfx_layer: Control
var defne_actor: TextureRect
var lantern_glow: TextureRect
var poyraz_actor: TextureRect
var spirit_img: TextureRect
var spirit_aura: TextureRect
var top_box: HBoxContainer
var hero_title: Label
var hero_hp_bar: ProgressBar
var spirit_name_lbl: Label
var enemy_hp_bar: ProgressBar
var badge_lbl: Label
var log_lbl: Label
var btn_jump: Button
var btn_light: Button
var btn_poyraz: Button
var result_box: VBoxContainer
var result_lbl: Label
var btn_continue: Button
var btn_retry: Button
var _glow_tex: Texture2D

func _init() -> void:
	layer = 30

func _ready() -> void:
	visible = false
	root = Control.new()
	root.name = "DuelRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	LBStyle.apply_theme(root)

	arena_bg = TextureRect.new()
	arena_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	arena_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arena_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	arena_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(arena_bg)

	tint = ColorRect.new()
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.10, 0.11, 0.22, 0.55)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tint)

	_glow_tex = _make_glow_texture()

	spirit_aura = _sprite_rect(_glow_tex)
	spirit_aura.modulate = Color(0.55, 0.6, 0.95, 0.75)
	root.add_child(spirit_aura)
	spirit_img = _sprite_rect(null)
	spirit_img.name = "SpiritImg"
	root.add_child(spirit_img)

	lantern_glow = _sprite_rect(_glow_tex)
	lantern_glow.modulate = Color(1.0, 0.8, 0.4, 0.8)
	root.add_child(lantern_glow)
	poyraz_actor = _sprite_rect(load("res://assets/ch1/poyraz_hero.png"))
	root.add_child(poyraz_actor)
	defne_actor = _sprite_rect(load("res://assets/ch1/defne_hero.png"))
	defne_actor.name = "EylulActor"
	root.add_child(defne_actor)

	orb_layer = Control.new()
	orb_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	orb_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(orb_layer)

	vfx_layer = Control.new()
	vfx_layer.name = "DuelVfx"
	vfx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	vfx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vfx_layer)

	# Top: Eylül's light on the left, the spirit's mist on the right.
	top_box = HBoxContainer.new()
	top_box.add_theme_constant_override("separation", 24)
	root.add_child(top_box)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_box.add_child(left)
	hero_title = _label(18, LBStyle.CREAM)
	hero_title.text = "✦ Eylül & Poyraz"
	left.add_child(hero_title)
	hero_hp_bar = ProgressBar.new()
	hero_hp_bar.show_percentage = false
	hero_hp_bar.custom_minimum_size = Vector2(0, 16)
	LBStyle.style_bar(hero_hp_bar, "amber")
	left.add_child(hero_hp_bar)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_box.add_child(right)
	spirit_name_lbl = _label(18, Color("#dfe4ff"))
	spirit_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(spirit_name_lbl)
	enemy_hp_bar = ProgressBar.new()
	enemy_hp_bar.show_percentage = false
	enemy_hp_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	enemy_hp_bar.custom_minimum_size = Vector2(0, 16)
	LBStyle.style_bar(enemy_hp_bar, "teal")
	right.add_child(enemy_hp_bar)

	badge_lbl = _label(16, LBStyle.AMBER)
	badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(badge_lbl)

	# One short instruction at a time.
	log_lbl = _label(20, LBStyle.CREAM)
	log_lbl.name = "DuelHint"
	log_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(log_lbl)

	btn_jump = _action_button("DuelJump", false, _do_jump)
	btn_light = _action_button("DuelLight", true, _do_light)
	btn_poyraz = _action_button("DuelPoyraz", false, _do_poyraz)

	result_box = VBoxContainer.new()
	result_box.name = "DuelResult"
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.add_theme_constant_override("separation", 14)
	result_box.visible = false
	root.add_child(result_box)
	result_lbl = _label(30, LBStyle.AMBER)
	result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_box.add_child(result_lbl)
	btn_continue = Button.new()
	btn_continue.name = "DuelContinue"
	LBStyle.style_button(btn_continue, true, 20)
	btn_continue.pressed.connect(_on_continue)
	result_box.add_child(btn_continue)
	btn_retry = Button.new()
	btn_retry.name = "DuelRetry"
	LBStyle.style_button(btn_retry, true, 20)
	btn_retry.pressed.connect(_on_retry)
	result_box.add_child(btn_retry)

	get_viewport().size_changed.connect(_layout)
	if I18n.has_signal("language_changed"):
		I18n.language_changed.connect(_on_language_changed)

# ---------------------------------------------------------------------------
# Building blocks
# ---------------------------------------------------------------------------
func _label(sz: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", LBStyle.ts(sz))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _sprite_rect(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _action_button(node_name: String, primary: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.focus_mode = Control.FOCUS_NONE
	LBStyle.style_button(b, primary, 20)
	b.button_down.connect(cb)
	root.add_child(b)
	return b

func _make_glow_texture() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	return gt

func set_warm_texture_cache(cache: Dictionary) -> void:
	_warm_cache = cache

func _load_tex(path: String) -> Texture2D:
	if _warm_cache.has(path) and _warm_cache[path] is Texture2D:
		return _warm_cache[path]
	return load(path) if ResourceLoader.exists(path) else null

func _is_story_mode() -> bool:
	return GameState.is_story_mode() if GameState.has_method("is_story_mode") else true

func _upgrade(id: String) -> int:
	return GameState.get_upgrade_level(id) if GameState.has_method("get_upgrade_level") else 0

# ---------------------------------------------------------------------------
# Start / end
# ---------------------------------------------------------------------------
func start_encounter(enc: Dictionary, warmth: float, bond: float, bg_path: String = "res://assets/ch1/bg_aegean_panorama.png", is_retry: bool = false) -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)
	encounter = enc
	if not is_retry:
		entry_warmth = warmth
		entry_bond = bond
	_is_boss = bool(enc.get("is_boss", false))
	var shield_lvl := _upgrade("shield")
	player_max_hp = 100 + shield_lvl * 12
	player_hp = clampi(int(round(entry_warmth)) + shield_lvl * 12, 60, player_max_hp)
	# How many mist orbs must burst: bigger spirits need more.
	enemy_max_hp = clampi(int(round(float(enc.get("max_hp", 40)) / 7.0)) - _upgrade("flame"), 4, 13)
	if GameState.storm_mode and not _is_story_mode():
		enemy_max_hp += 2
	enemy_hp = enemy_max_hp
	_poyraz_max_cd = maxf(5.0, 9.0 - 1.2 * float(_upgrade("poyraz")))
	_poyraz_cd = 0.0
	_light_cd = 0.0
	_jump_t = -1.0
	_spawn_cd = 1.3
	_spawned = 0
	_speed_mult = 1.0
	_phase2_triggered = false
	won = false
	orbs_burst = 0
	hits_taken = 0
	_t = 0.0
	_cleanup_transient_state()
	if _fade_tw != null and _fade_tw.is_valid():
		_fade_tw.kill()
	if bg_path != "":
		arena_bg.texture = _load_tex(bg_path)
	spirit_img.texture = _load_tex(String(enc.get("sprite", "res://assets/spirits/spirit_mist.png")))
	var enc_tint: Color = enc.get("tint", Color.WHITE)
	spirit_img.modulate = Color.WHITE.lerp(enc_tint, 0.18)
	spirit_aura.modulate = Color(enc_tint.r, enc_tint.g, enc_tint.b, 0.7)
	defne_actor.modulate = Color.WHITE
	result_box.visible = false
	btn_continue.visible = false
	btn_retry.visible = false
	for b in [btn_jump, btn_light, btn_poyraz]:
		b.visible = true
	state = BattleState.FIGHT
	# First duel ever: walk the player through it; later duels show one reminder.
	_hint_step = 0 if not GameState.duel_tutorial_seen else 3
	_hint_t = 0.0
	_refresh_texts()
	_show_hint(I18n.tr_text("duel.hint1") if _hint_step == 0 else I18n.tr_text("duel.hint_short"))
	visible = true
	_layout()
	if not is_retry:
		_play_mist_veil()

func _refresh_texts() -> void:
	spirit_name_lbl.text = I18n.tr_text(String(encounter.get("name_key", "spirit.ch1.name")))
	badge_lbl.text = "✦ %s" % I18n.tr_text("duel.title")
	btn_jump.text = I18n.tr_text("duel.jump")
	btn_light.text = I18n.tr_text("duel.light")
	btn_continue.text = I18n.tr_text("duel.continue")
	btn_retry.text = I18n.tr_text("duel.retry")
	if state == BattleState.RESULT and result_box.visible:
		result_lbl.text = I18n.tr_text("duel.win" if won else "duel.lose")
	_sync_bars()

func _on_language_changed(_lang = null) -> void:
	if visible:
		_refresh_texts()
		_show_hint(I18n.tr_text("duel.hint_short"))

func _show_hint(txt: String) -> void:
	log_lbl.text = txt
	log_lbl.modulate.a = 1.0

func _sync_bars() -> void:
	hero_hp_bar.max_value = player_max_hp
	hero_hp_bar.value = player_hp
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	var ready := _poyraz_cd <= 0.0
	btn_poyraz.text = I18n.tr_text("duel.poyraz") if ready else "%s %d" % [I18n.tr_text("duel.poyraz"), int(ceil(_poyraz_cd))]
	btn_poyraz.disabled = not ready

func _play_mist_veil() -> void:
	var veil := TextureRect.new()
	veil.name = "MistVeil"
	veil.texture = load("res://assets/shared/cloud_painted.png")
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.modulate = Color(0.62, 0.66, 0.86, 0.95)
	root.add_child(veil)
	var tw := veil.create_tween()
	tw.tween_property(veil, "modulate:a", 0.0, 0.9).set_delay(0.15)
	tw.tween_callback(veil.queue_free)

func _finish(victory: bool) -> void:
	state = BattleState.RESULT
	won = victory
	for o in _orbs:
		_burst_fx(_orb_center(o), Color("#c4cde8"), 8)
	_clear_orbs()
	for b in [btn_jump, btn_light, btn_poyraz]:
		b.visible = false
	result_lbl.text = I18n.tr_text("duel.win" if victory else "duel.lose")
	result_box.visible = true
	btn_continue.visible = victory
	btn_retry.visible = not victory
	log_lbl.text = ""
	if victory:
		if not GameState.duel_tutorial_seen:
			GameState.duel_tutorial_seen = true
			GameState.save_data()
		Audio.play_victory()
		_fade_tw = create_tween()
		_fade_tw.tween_property(spirit_img, "modulate:a", 0.0, 0.8)
		_burst_fx(spirit_img.position + spirit_img.size * 0.5, Color("#dfe4ff"), 30)
	else:
		Audio.play_bump()
	_layout()
	(btn_continue if victory else btn_retry).grab_focus()

func _on_continue() -> void:
	if not won or not visible:
		return
	visible = false
	result_box.visible = false
	state = BattleState.RESULT
	emit_signal("battle_won", encounter, clampi(player_hp, 1, 100))

func _on_retry() -> void:
	start_encounter(encounter, entry_warmth, entry_bond, arena_bg.texture.resource_path if arena_bg.texture else "", true)

# ---------------------------------------------------------------------------
# Player actions
# ---------------------------------------------------------------------------
func _do_jump() -> void:
	if state != BattleState.FIGHT or _jump_t >= 0.0:
		return
	_jump_t = 0.0
	Audio.play_jump()

func _jump_height01() -> float:
	if _jump_t < 0.0:
		return 0.0
	return sin(clampf(_jump_t / 0.62, 0.0, 1.0) * PI)

# Light: bursts the mist orb closest to Eylül.
func _do_light() -> void:
	if state != BattleState.FIGHT or _light_cd > 0.0:
		return
	_light_cd = 0.22
	var best := -1
	for i in _orbs.size():
		if String(_orbs[i]["kind"]) == "mist" and (best < 0 or float(_orbs[i]["x"]) < float(_orbs[best]["x"])):
			best = i
	_flash_lantern()
	if best >= 0:
		_burst_orb(best)

func _do_poyraz() -> void:
	if state != BattleState.FIGHT or _poyraz_cd > 0.0:
		return
	_poyraz_cd = _poyraz_max_cd
	Audio.play_bark()
	GameState.haptic(35)
	var tw := create_tween()
	var base := poyraz_actor.position
	tw.tween_property(poyraz_actor, "position", base + Vector2(40, -20), 0.12)
	tw.tween_property(poyraz_actor, "position", base, 0.18)
	for i in range(_orbs.size() - 1, -1, -1):
		if String(_orbs[i]["kind"]) == "mist":
			_burst_orb(i)
		else:
			_burst_fx(_orb_center(_orbs[i]), Color("#9a7cc8"), 10)
			_remove_orb(i)
	_sync_bars()

func _on_orb_pressed(btn: Button) -> void:
	if state != BattleState.FIGHT:
		return
	for i in _orbs.size():
		if _orbs[i]["node"] == btn:
			if String(_orbs[i]["kind"]) == "mist":
				_flash_lantern()
				_burst_orb(i)
			else:
				_show_hint(I18n.tr_text("duel.thorn_no"))
				Audio.play_bump()
			return

func _burst_orb(i: int) -> void:
	var o := _orbs[i]
	var from := _orb_center(o)
	_burst_fx(from, Color("#fff0b8"), 14)
	_remove_orb(i)
	orbs_burst += 1
	Audio.play_beam()
	GameState.haptic(18)
	_spark_to_spirit(from)
	enemy_hp = maxi(0, enemy_hp - 1)
	if _hint_step == 0:
		_hint_step = 1
		_hint_t = 0.0
	if not _phase2_triggered and _is_boss and enemy_hp <= enemy_max_hp / 2:
		_phase2_triggered = true
		_speed_mult = 1.25
		_show_hint(I18n.tr_text("duel.rage"))
	_sync_bars()
	if enemy_hp <= 0:
		_finish(true)

func _flash_lantern() -> void:
	var tw := create_tween()
	lantern_glow.modulate.a = 1.0
	tw.tween_property(lantern_glow, "modulate:a", 0.8, 0.25)

# ---------------------------------------------------------------------------
# Orbs
# ---------------------------------------------------------------------------
func _ground_y() -> float:
	return root.get_viewport_rect().size.y * 0.80

func _spawn_orb() -> void:
	var vs := root.get_viewport_rect().size
	_spawned += 1
	var thorn_chance := 0.0 if _spawned <= 3 else (0.34 if _is_boss else 0.25)
	var kind := "thorn" if randf() < thorn_chance else "mist"
	var sz := THORN_SIZE if kind == "thorn" else ORB_SIZE
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(sz, sz)
	b.size = Vector2(sz, sz)
	var st := StyleBoxFlat.new()
	st.set_corner_radius_all(int(sz * 0.5))
	if kind == "mist":
		st.bg_color = Color(0.78, 0.82, 1.0, 0.85)
		st.border_color = Color(1, 1, 1, 0.95)
		st.set_border_width_all(3)
		st.shadow_color = Color(0.7, 0.75, 1.0, 0.6)
		st.shadow_size = 14
	else:
		st.bg_color = Color(0.25, 0.14, 0.34, 0.95)
		st.border_color = Color(0.7, 0.45, 0.85)
		st.set_border_width_all(3)
		st.shadow_color = Color(0.1, 0.0, 0.15, 0.6)
		st.shadow_size = 8
	for k in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(k, st)
	if kind == "thorn":
		b.text = "✶"
		b.add_theme_font_size_override("font_size", 30)
		b.add_theme_color_override("font_color", Color(0.9, 0.7, 1.0))
	b.button_down.connect(_on_orb_pressed.bind(b))
	orb_layer.add_child(b)
	var start_x := spirit_img.position.x + spirit_img.size.x * 0.25
	var y := _ground_y() - sz if kind == "thorn" else lerpf(vs.y * 0.34, vs.y * 0.58, randf())
	var speed := vs.x * (0.17 + minf(0.12, float(_spawned) * 0.006)) * _speed_mult
	if _is_story_mode():
		speed *= 0.85
	if kind == "thorn":
		speed *= 1.15
	var o := {"node": b, "kind": kind, "x": start_x, "y": y, "speed": speed, "phase": randf() * TAU, "size": sz}
	_orbs.append(o)
	_place_orb(o)

func _place_orb(o: Dictionary) -> void:
	var b: Button = o["node"]
	var wob := 0.0 if String(o["kind"]) == "thorn" else sin(_t * 3.0 + float(o["phase"])) * 14.0
	b.position = Vector2(float(o["x"]), float(o["y"]) + wob)
	if String(o["kind"]) == "thorn":
		b.rotation = -_t * 6.0
		b.pivot_offset = b.size * 0.5

func _orb_center(o: Dictionary) -> Vector2:
	var b: Button = o["node"]
	return b.position + b.size * 0.5

func _remove_orb(i: int) -> void:
	var b: Button = _orbs[i]["node"]
	_orbs.remove_at(i)
	if is_instance_valid(b):
		b.queue_free()

# Removes every orb and every running particle right away (same frame).
func _cleanup_transient_state() -> void:
	_clear_orbs()
	if vfx_layer != null:
		for c in vfx_layer.get_children():
			vfx_layer.remove_child(c)
			c.queue_free()

func _clear_orbs() -> void:
	for o in _orbs:
		if is_instance_valid(o["node"]):
			(o["node"] as Node).queue_free()
	_orbs.clear()

func _orb_hits_eylul(i: int) -> void:
	var o := _orbs[i]
	_burst_fx(_orb_center(o), Color("#8f86c8"), 12)
	_remove_orb(i)
	hits_taken += 1
	var dmg := (8 if _is_story_mode() else 14) - 2 * _upgrade("shield")
	if GameState.storm_mode and not _is_story_mode():
		dmg += 3
	player_hp = player_hp - maxi(4, dmg)
	if _is_story_mode():
		player_hp = maxi(12, player_hp)
	_hit_flash = 0.35
	Audio.play_impact(false)
	GameState.haptic(50)
	if String(o["kind"]) == "thorn":
		_show_hint(I18n.tr_text("duel.hint2"))
	_sync_bars()
	if player_hp <= 0:
		player_hp = 0
		_finish(false)

# ---------------------------------------------------------------------------
# Loop
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	var vs := root.get_viewport_rect().size
	# Idle motion for the actors.
	spirit_img.position.y = vs.y * 0.24 + sin(_t * 1.6) * 10.0
	spirit_aura.scale = Vector2.ONE * (1.0 + sin(_t * 2.0) * 0.05)
	var jump_px := _jump_height01() * vs.y * 0.24
	defne_actor.position.y = _ground_y() - defne_actor.size.y - jump_px
	lantern_glow.position.y = defne_actor.position.y + defne_actor.size.y * 0.5 - lantern_glow.size.y * 0.5
	defne_actor.modulate = Color(1, 0.6, 0.6) if _hit_flash > 0.0 else Color.WHITE
	_hit_flash = maxf(0.0, _hit_flash - delta)
	if state != BattleState.FIGHT:
		return
	if _jump_t >= 0.0:
		_jump_t += delta
		if _jump_t > 0.62:
			_jump_t = -1.0
	_light_cd = maxf(0.0, _light_cd - delta)
	if _poyraz_cd > 0.0:
		_poyraz_cd = maxf(0.0, _poyraz_cd - delta)
		_sync_bars()
	# Tutorial steps: tap mist -> jump thorns -> Poyraz.
	_hint_t += delta
	if _hint_step == 1 and _hint_t > 1.2:
		_hint_step = 2
		_hint_t = 0.0
		_show_hint(I18n.tr_text("duel.hint2"))
	elif _hint_step == 2 and _hint_t > 4.0:
		_hint_step = 3
		_show_hint(I18n.tr_text("duel.hint3"))
	elif _hint_step == 3 and _hint_t > 3.5:
		log_lbl.modulate.a = maxf(0.0, log_lbl.modulate.a - delta * 0.6)
	_spawn_cd -= delta
	if _spawn_cd <= 0.0:
		_spawn_orb()
		var base_gap := 1.55 if _is_story_mode() else 1.3
		_spawn_cd = maxf(0.7, base_gap - float(_spawned) * 0.03) / _speed_mult
	var hit_x := defne_actor.position.x + defne_actor.size.x * 0.55
	for i in range(_orbs.size() - 1, -1, -1):
		var o := _orbs[i]
		o["x"] = float(o["x"]) - float(o["speed"]) * delta
		_place_orb(o)
		if float(o["x"]) <= hit_x:
			if String(o["kind"]) == "thorn" and _jump_height01() > 0.35:
				# Cleared it: let it roll past and fade.
				_burst_fx(_orb_center(o), Color("#b89ad8"), 6)
				_remove_orb(i)
			else:
				_orb_hits_eylul(i)
				if state != BattleState.FIGHT:
					return

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if state == BattleState.FIGHT:
		if event.is_action_pressed("jump") or event.is_action_pressed("move_up"):
			_do_jump()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("interact"):
			_do_light()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("whistle"):
			_do_poyraz()
			get_viewport().set_input_as_handled()
	elif result_box.visible and (event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("jump")):
		get_viewport().set_input_as_handled()
		if won:
			_on_continue()
		else:
			_on_retry()

# ---------------------------------------------------------------------------
# Effects
# ---------------------------------------------------------------------------
func _burst_fx(pos: Vector2, col: Color, count: int) -> void:
	for k in range(count):
		var p := ColorRect.new()
		p.size = Vector2(6, 6)
		p.color = col
		p.position = pos
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vfx_layer.add_child(p)
		var ang := randf() * TAU
		var dist := randf_range(30.0, 90.0)
		var tw := p.create_tween().set_parallel(true)
		tw.tween_property(p, "position", pos + Vector2(cos(ang), sin(ang)) * dist, 0.45).set_ease(Tween.EASE_OUT)
		tw.tween_property(p, "modulate:a", 0.0, 0.45)
		tw.chain().tween_callback(p.queue_free)

func _spark_to_spirit(from: Vector2) -> void:
	var s := TextureRect.new()
	s.texture = _glow_tex
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.size = Vector2(40, 40)
	s.modulate = Color(1, 0.85, 0.45)
	s.position = from - s.size * 0.5
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vfx_layer.add_child(s)
	var target := spirit_img.position + spirit_img.size * 0.5 - s.size * 0.5
	var tw := s.create_tween()
	tw.tween_property(s, "position", target, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		s.queue_free()
		if is_instance_valid(spirit_img):
			spirit_img.modulate = Color(1.4, 1.3, 1.0, spirit_img.modulate.a)
			var t2 := spirit_img.create_tween()
			t2.tween_property(spirit_img, "modulate", Color(1, 1, 1, spirit_img.modulate.a), 0.2)
	)

# ---------------------------------------------------------------------------
# Layout (works from 390x844 portrait to wide desktop)
# ---------------------------------------------------------------------------
func _layout() -> void:
	if root == null:
		return
	var vs := root.get_viewport_rect().size
	var portrait := vs.y > vs.x
	var pad := 16.0
	top_box.position = Vector2(pad, pad)
	top_box.size = Vector2(vs.x - pad * 2.0, 0)
	badge_lbl.position = Vector2(0, pad + 52.0)
	badge_lbl.size = Vector2(vs.x, 24)
	log_lbl.position = Vector2(pad * 2.0, vs.y * (0.20 if portrait else 0.17))
	log_lbl.size = Vector2(vs.x - pad * 4.0, 60)
	var hero_h := minf(vs.y * 0.36, vs.x * (0.42 if portrait else 0.26))
	defne_actor.size = Vector2(hero_h * 0.75, hero_h)
	defne_actor.position = Vector2(vs.x * 0.06, _ground_y() - hero_h)
	lantern_glow.size = Vector2(hero_h * 1.1, hero_h * 1.1)
	lantern_glow.position.x = defne_actor.position.x + defne_actor.size.x * 0.5 - lantern_glow.size.x * 0.5
	poyraz_actor.size = Vector2(hero_h * 0.62, hero_h * 0.5)
	poyraz_actor.position = Vector2(defne_actor.position.x + defne_actor.size.x * 0.7, _ground_y() - poyraz_actor.size.y)
	var sp_h := minf(vs.y * 0.46, vs.x * (0.5 if portrait else 0.32))
	spirit_img.size = Vector2(sp_h, sp_h)
	spirit_img.position = Vector2(vs.x - sp_h - vs.x * 0.04, vs.y * 0.24)
	spirit_aura.size = spirit_img.size * 1.5
	spirit_aura.position = spirit_img.position - spirit_img.size * 0.25
	spirit_aura.pivot_offset = spirit_aura.size * 0.5
	# Action buttons along the bottom edge (thumbs).
	var bh := 64.0
	var by := vs.y - bh - pad
	for b in [btn_jump, btn_light, btn_poyraz]:
		b.custom_minimum_size = Vector2(minf(170.0, (vs.x - pad * 4.0) / 3.0), bh)
		b.size = b.custom_minimum_size
	btn_jump.position = Vector2(pad, by)
	btn_light.position = Vector2(vs.x - btn_light.size.x - pad, by)
	btn_poyraz.position = Vector2((vs.x - btn_poyraz.size.x) * 0.5, by)
	var rw := minf(vs.x - pad * 4.0, 520.0)
	result_box.size = Vector2(rw, 0)
	result_box.position = Vector2((vs.x - rw) * 0.5, vs.y * 0.36)
