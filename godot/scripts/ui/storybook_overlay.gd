class_name StorybookOverlay
extends CanvasLayer

signal finished

var root: Control
var bg: ColorRect
var card: PanelContainer
var art_rect: TextureRect
var title_lbl: Label
var text_lbl: Label
var dots_lbl: Label
var btn_skip: Button
var btn_next: Button

var slides: Array[Dictionary] = []
var idx: int = 0
var _pan_tween: Tween
var _art_clip: Control

func _init() -> void:
	layer = 40

func _ready() -> void:
	visible = false
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	LBStyle.apply_theme(root)

	bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.035, 0.05, 0.92)
	root.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	card = PanelContainer.new()
	card.custom_minimum_size = Vector2(760, 0)
	card.add_theme_stylebox_override("panel", LBStyle.panel())
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	var clip := Control.new()
	_art_clip = clip
	clip.custom_minimum_size = Vector2(740, 416)
	clip.clip_contents = true
	vbox.add_child(clip)

	art_rect = TextureRect.new()
	art_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	clip.add_child(art_rect)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 18)
	margin.add_child(body)
	vbox.add_child(margin)

	title_lbl = Label.new()
	var hf := LBStyle.font_heading()
	if hf != null:
		title_lbl.add_theme_font_override("font", hf)
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color("#ffe3a8"))
	body.add_child(title_lbl)

	text_lbl = Label.new()
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.add_theme_font_size_override("font_size", 16)
	text_lbl.add_theme_color_override("font_color", Color("#faf2e3"))
	body.add_child(text_lbl)

	var hbox := HBoxContainer.new()
	body.add_child(hbox)

	dots_lbl = Label.new()
	dots_lbl.add_theme_font_size_override("font_size", 16)
	dots_lbl.add_theme_color_override("font_color", Color("#f3c46b"))
	dots_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(dots_lbl)

	btn_skip = Button.new()
	btn_skip.add_theme_font_size_override("font_size", 16)
	btn_skip.pressed.connect(_on_skip)
	hbox.add_child(btn_skip)

	btn_next = Button.new()
	btn_next.add_theme_font_size_override("font_size", 16)
	btn_next.pressed.connect(_on_next)
	LBStyle.style_button(btn_next, true, 16)
	hbox.add_child(btn_next)

	I18n.language_changed.connect(_on_language_changed)

func _slide_path(slide_id: String) -> String:
	match slide_id:
		"prologue_1": return "res://assets/story/prologue_1_bedside.png"
		"prologue_2": return "res://assets/story/prologue_2_lantern.png"
		"prologue_3": return "res://assets/story/prologue_3_dawn.png"
		"prologue_4": return "res://assets/story/prologue_4_journey.png"
		"story_ch1_mist": return "res://assets/story/story_ch1_mist.png"
		"story_ch2_cove": return "res://assets/story/story_ch2_cove.png"
		"story_ch2_squall": return "res://assets/story/story_ch2_squall.png"
		"story_ch3_gale": return "res://assets/story/story_ch3_gale.png"
		"story_ch4_tempest": return "res://assets/story/story_ch4_tempest.png"
		"story_ch4_fresnel": return "res://assets/story/story_ch4_fresnel.png"
		"story_ch5_echo": return "res://assets/story/story_ch5_echo.png"
		"story_ch6_night": return "res://assets/story/story_ch6_night.png"
		"story_ch6_memorial": return "res://assets/story/story_ch6_memorial.png"
		_: return "res://assets/story/prologue_4_journey.png"

func _release_all_inputs() -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)

func show_slides(new_slides: Array[Dictionary]) -> void:
	_release_all_inputs()
	if new_slides.is_empty():
		emit_signal("finished")
		return
	slides = new_slides
	idx = 0
	btn_skip.visible = slides.size() > 1
	btn_skip.text = I18n.tr_text("prologue.skip")
	visible = true
	_render_slide()

func _on_language_changed(_lang: String) -> void:
	if not visible or slides.is_empty():
		return
	btn_skip.text = I18n.tr_text("prologue.skip")
	var s := slides[clampi(idx, 0, slides.size() - 1)]
	title_lbl.text = I18n.tr_text(String(s["title_key"]))
	text_lbl.text = I18n.tr_text(String(s["text_key"]))
	var is_last := idx >= slides.size() - 1
	btn_next.text = I18n.tr_text("prologue.begin" if is_last else "prologue.next")

func _render_slide() -> void:
	Audio.play_page_turn()
	var s := slides[idx]
	_apply_letter_mode(bool(s.get("letter", false)))
	art_rect.texture = load(_slide_path(String(s["id"])))
	art_rect.pivot_offset = Vector2(370, 208)
	art_rect.scale = Vector2.ONE

	if _pan_tween and _pan_tween.is_valid():
		_pan_tween.kill()
	_pan_tween = create_tween()
	_pan_tween.tween_property(art_rect, "scale", Vector2(1.09, 1.09), 11.0).set_trans(Tween.TRANS_SINE)

	title_lbl.text = I18n.tr_text(String(s["title_key"]))
	text_lbl.text = I18n.tr_text(String(s["text_key"]))
	var is_last := idx >= slides.size() - 1
	btn_next.text = I18n.tr_text("prologue.begin" if is_last else "prologue.next")

	if slides.size() > 1:
		var dots := ""
		for i in range(slides.size()):
			dots += "● " if i == idx else "○ "
		dots_lbl.text = dots
	else:
		dots_lbl.text = ""

func _on_next() -> void:
	if idx < slides.size() - 1:
		idx += 1
		_render_slide()
	else:
		_close()

func _on_skip() -> void:
	_close()

func _input(event: InputEvent) -> void:
	if GameState != null and GameState.has_method("detect_input_device"):
		GameState.detect_input_device(event)
	if not visible:
		return
	if event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		if not jb.pressed:
			return
		if jb.button_index == JOY_BUTTON_A:
			_on_next()
			get_viewport().set_input_as_handled()
		elif (jb.button_index == JOY_BUTTON_Y or jb.button_index == JOY_BUTTON_START or jb.button_index == JOY_BUTTON_B) and btn_skip.visible:
			_on_skip()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var kev := event as InputEventKey
		if not kev.pressed or kev.echo:
			return
		if kev.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_on_next()
			get_viewport().set_input_as_handled()
		elif kev.keycode == KEY_ESCAPE and btn_skip.visible:
			_on_skip()
			get_viewport().set_input_as_handled()

func _close() -> void:
	visible = false
	_release_all_inputs()
	emit_signal("finished")

# Letter slides (Grandpa's notes) render as handwritten ink on aged paper with no artwork.
func _apply_letter_mode(is_letter: bool) -> void:
	if _art_clip != null:
		_art_clip.visible = not is_letter
	if card != null:
		card.add_theme_stylebox_override("panel", LBStyle.paper_panel() if is_letter else LBStyle.panel())
		card.custom_minimum_size = Vector2(640 if is_letter else 760, 0)
	var hand := LBStyle.font_hand()
	if is_letter and hand != null:
		text_lbl.add_theme_font_override("font", hand)
		text_lbl.add_theme_font_size_override("font_size", LBStyle.ts(28))
	else:
		text_lbl.remove_theme_font_override("font")
		text_lbl.add_theme_font_size_override("font_size", LBStyle.ts(16))
	text_lbl.add_theme_color_override("font_color", LBStyle.INK if is_letter else Color("#faf2e3"))
	title_lbl.add_theme_color_override("font_color", LBStyle.KILIM_RED if is_letter else Color("#ffe3a8"))
	dots_lbl.add_theme_color_override("font_color", LBStyle.INK_SOFT if is_letter else Color("#f3c46b"))
	if btn_skip != null:
		btn_skip.add_theme_color_override("font_color", LBStyle.INK)
