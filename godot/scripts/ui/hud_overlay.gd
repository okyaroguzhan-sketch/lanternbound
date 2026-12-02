class_name HudOverlay
extends CanvasLayer

const FOCUS_REPEAT_DELAY := 0.42
const FOCUS_REPEAT_INTERVAL := 0.12

class TouchPadButton extends TouchScreenButton:
	const GLYPH_ICONS := {"◀": "left", "▶": "right", "↑": "up", "↓": "down", "🐾": "paw", "🔥": "flame", "🌊": "oar", "🐬": "dolphin", "🏮": "lantern"}
	var glyph_label: Label
	var icon_rect: TextureRect
	var text: String = "":
		set(v):
			text = v
			var icon_name: String = GLYPH_ICONS.get(v, "")
			var ic: Texture2D = LBStyle.icon(icon_name) if icon_name != "" else null
			if icon_rect != null:
				icon_rect.texture = ic
				icon_rect.visible = ic != null
			if glyph_label != null:
				glyph_label.text = v
				glyph_label.visible = ic == null

signal start_pressed
signal watch_prologue_pressed
signal select_chapter(idx: int)
signal interact_pressed
signal whistle_pressed
signal next_chapter_pressed
signal restart_chapter_pressed
signal back_to_title_pressed
signal unlock_full_pressed
signal toggle_lang_pressed
signal toggle_mute_pressed
signal toggle_difficulty_pressed
signal pause_pressed
signal resume_pressed
signal pause_restart_pressed
signal pause_home_pressed
signal iap_purchase_pressed
signal iap_restore_pressed
signal modal_state_changed(is_open: bool)
signal upgrade_purchased(upgrade_id: String)
signal choice_made(choice_id: String, option: String)

var relic_status := Vector2i(0, 0)
var btn_lantern: TouchPadButton
var _lantern_allowed := false
var end_relic_row: HFlowContainer
var end_relic_lbl: Label

var safe_root: Control
var hud_panel: PanelContainer
var chap_lbl: Label
var amber_lbl: Label
var prog_bar: ProgressBar
var warmth_bar: ProgressBar
var bond_bar: ProgressBar
var mission_lbl: Label
var knockout_lbl: Label
var caption_lbl: Label
var caption_words_box: HFlowContainer
var toast_lbl: Label
var interact_btn: Button

var story_card_panel: PanelContainer
var story_card_icon: TextureRect
var story_card_eyebrow: Label
var story_card_title: Label
var story_card_body: Label
var story_card_close: Button
var _story_card_margin: MarginContainer
var _story_card_vbox: VBoxContainer

var wind_gauge: PanelContainer
var wind_lbl: Label

var hint_panel: PanelContainer
var hint_lbl: Label

var btn_left: TouchPadButton
var btn_right: TouchPadButton
var btn_jump: TouchPadButton
var btn_down: TouchPadButton
var btn_whistle: TouchPadButton
var whistle_cd_bar: TextureProgressBar
var mobile_pad: Control

var title_panel: Control
var title_btn_play: Button
var title_btn_prologue: Button
var title_btn_atlas: Button
var title_btn_credits: Button
var title_sub_lbl: Label
var title_btn_difficulty: Button
var title_btn_vibration: Button
var title_btn_textsize: Button
var title_diff_desc_lbl: Label

var top_right_box: HBoxContainer
var btn_atlas: Button
var btn_journal: Button
var btn_lang: Button
var btn_mute: Button
var btn_pause: Button

var end_panel: PanelContainer
var end_stars_lbl: Label
var end_lbl: Label
var end_stats_lbl: Label
var btn_end_next: Button
var end_letter_panel: PanelContainer
var end_letter_lbl: Label
var btn_end_restart: Button
var btn_end_home: Button

var modal_backdrop: ColorRect
var modal_title: Label
var modal_list: VBoxContainer
var modal_close: Button

var pause_backdrop: ColorRect
var pause_panel: PanelContainer
var pause_title_lbl: Label
var pause_sub_lbl: Label
var btn_pause_resume: Button
var btn_pause_restart: Button
var btn_pause_difficulty: Button
var pause_diff_desc_lbl: Label
var btn_pause_sound: Button
var btn_pause_lang: Button
var btn_pause_home: Button

var iap_backdrop: ColorRect
var iap_panel: PanelContainer
var iap_badge_lbl: Label
var iap_title_lbl: Label
var iap_desc_lbl: Label
var iap_bullet_lbls: Array[Label] = []
var iap_status_lbl: Label
var btn_iap_buy: Button
var btn_iap_restore: Button
var btn_iap_close: Button

var toast_timer: float = 0.0
var caption_timer: float = 0.0
var _caption_duration: float = 5.0
var _caption_elapsed: float = 0.0
var _caption_word_entries: Array[Dictionary] = []
var _story_card_timer: float = 0.0
# One reading text at a time: captions/toasts that arrive while a story card is up wait for it.
var _pending_caption: String = ""
var _pending_toast: String = ""
var _story_card_title_key: String = ""
var _story_card_body_key: String = ""
var _hint_timer: float = 0.0
var _hint_mode: String = "walk"

var _last_chapter: Dictionary = {}
var _last_mode: String = "walk"
var _last_altitude: float = 0.45
var _last_mission_key: String = ""
var _last_mission_done: int = 0
var _last_mission_total: int = 1
var _last_prompt_key: String = ""
var _last_whistle_cd_ratio: float = 0.0
var _last_knockout_count: int = 0
var _last_end_stars: int = -1
var _last_end_stats: Dictionary = {}
var _active_modal_mode: String = ""
var _iap_status_key: String = ""
var _modal_card: PanelContainer
var _external_blocking: bool = false

var _touch_tex_norm: Texture2D
var _touch_tex_pressed: Texture2D
var _touch_tex_cd: Texture2D
var _has_safe_override: bool = false
var _override_safe_rect: Rect2i = Rect2i()
var _override_screen_size: Vector2i = Vector2i()
var _last_safe_w: float = 1280.0
var _last_safe_h: float = 720.0
var _safe_insets: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _in_layout: bool = false

var _hud_margin: MarginContainer
var _hud_vbox: VBoxContainer
var _hint_margin: MarginContainer
var _title_center: Control
var _title_vbox: VBoxContainer
var _title_heading_lbl: Label
var _title_btns_row: HFlowContainer
var _title_tags_box: VBoxContainer
var _title_tag_holders: Array[Control] = []
var _title_settings_panel: PanelContainer
var _title_glow: TextureRect
var _title_logo_lamp: TextureRect
var _title_heading_tail: Label
var _title_anim_t: float = 0.0
var title_btn_journal: Button
var title_btn_settings: Button
var _end_margin: MarginContainer
var _end_scroll: ScrollContainer
var _end_vbox: VBoxContainer
var _modal_center: CenterContainer
var _pause_center: CenterContainer
var _pause_margin: MarginContainer
var _pause_scroll: ScrollContainer
var _pause_vbox: VBoxContainer
var _iap_center: CenterContainer
var _iap_margin: MarginContainer
var _iap_scroll: ScrollContainer
var _iap_vbox: VBoxContainer
var _relayout_queued: bool = false
var _focus_style: StyleBox
var _focus_hold_dir: String = ""
var _focus_hold_timer: float = 0.0
var _focus_repeating: bool = false

func _init() -> void:
	layer = 20

func _ready() -> void:
	_build_touch_textures()
	_build_safe_root()
	_build_gameplay_hud()
	_build_title_screen()
	_build_end_banner()
	_build_modal()
	_build_pause_modal()
	_build_iap_modal()

	I18n.language_changed.connect(_on_language_changed)
	if GameState != null and GameState.has_signal("input_device_changed") and not GameState.is_connected("input_device_changed", _on_input_device_changed):
		GameState.connect("input_device_changed", _on_input_device_changed)
	if GameState.has_signal("difficulty_changed") and not GameState.is_connected("difficulty_changed", _on_difficulty_changed):
		GameState.connect("difficulty_changed", _on_difficulty_changed)
	if get_viewport() != null and not get_viewport().size_changed.is_connected(apply_safe_area):
		get_viewport().size_changed.connect(apply_safe_area)
	for ctrl in [hud_panel, caption_lbl, toast_lbl, hint_panel]:
		if ctrl != null and not ctrl.resized.is_connected(_on_hud_item_resized):
			ctrl.resized.connect(_on_hud_item_resized)
	# "Bekçinin Defteri" kit: fonts, paper buttons and leather panels for every HUD subtree.
	for themed in [safe_root, title_panel, modal_backdrop, pause_backdrop, iap_backdrop]:
		LBStyle.apply_theme(themed)
	for primary in [btn_end_next, btn_iap_buy]:
		LBStyle.style_button(primary, true)
	_build_focus_style()
	for root_ctrl in [safe_root, modal_backdrop, pause_backdrop, iap_backdrop, title_panel]:
		_apply_focus_theme_recursive(root_ctrl)
	_refresh_difficulty_strings()
	apply_safe_area()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED:
		apply_safe_area()

func _build_touch_textures() -> void:
	# Brass discs from the "Bekçinin Defteri" UI kit (fallback to the old procedural pads).
	_touch_tex_norm = LBStyle.tex(LBStyle.UI + "pad_disc.png")
	_touch_tex_pressed = LBStyle.tex(LBStyle.UI + "pad_disc_glow.png")
	_touch_tex_cd = LBStyle.tex(LBStyle.UI + "pad_disc_cd.png")
	if _touch_tex_norm == null:
		_touch_tex_norm = _make_rounded_pad_tex(Color(0.10, 0.08, 0.06, 0.72), Color("#f3c46b", 0.65))
	if _touch_tex_pressed == null:
		_touch_tex_pressed = _make_rounded_pad_tex(Color(0.28, 0.20, 0.11, 0.94), Color("#ffe29a", 0.98))
	if _touch_tex_cd == null:
		_touch_tex_cd = _make_rounded_pad_tex(Color(0.05, 0.04, 0.03, 0.72), Color("#f3c46b", 0.30))

func _make_rounded_pad_tex(fill_col: Color, border_col: Color) -> ImageTexture:
	var sz := 76
	var rad := 18.0
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var px := float(x) + 0.5
			var py := float(y) + 0.5
			var cx := clampf(px, rad, float(sz) - rad)
			var cy := clampf(py, rad, float(sz) - rad)
			var dist := Vector2(px - cx, py - cy).length()
			if dist > rad:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif dist > rad - 2.2:
				img.set_pixel(x, y, border_col)
			else:
				img.set_pixel(x, y, fill_col)
	return ImageTexture.create_from_image(img)

func _build_safe_root() -> void:
	safe_root = Control.new()
	safe_root.name = "SafeRoot"
	safe_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe_root)

func _panel_style() -> StyleBox:
	return LBStyle.panel()

func _style_bar(bar: ProgressBar, fill_col: Color, _bg_col := Color(0.18, 0.14, 0.11, 0.9)) -> void:
	# Pick the kit fill that matches the requested hue (warm = amber, cool = teal, red = red).
	var kind := "amber"
	if fill_col.b > fill_col.r:
		kind = "teal"
	elif fill_col.r > 0.7 and fill_col.g < 0.5:
		kind = "red"
	LBStyle.style_bar(bar, kind)

func _build_gameplay_hud() -> void:
	hud_panel = PanelContainer.new()
	hud_panel.name = "HudPanel"
	hud_panel.position = Vector2(18, 16)
	hud_panel.add_theme_stylebox_override("panel", _panel_style())
	safe_root.add_child(hud_panel)

	var m := MarginContainer.new()
	_hud_margin = m
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 10)
	hud_panel.add_child(m)

	var v := VBoxContainer.new()
	_hud_vbox = v
	v.add_theme_constant_override("separation", 5)
	m.add_child(v)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 8)
	v.add_child(hdr_row)

	chap_lbl = Label.new()
	chap_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chap_lbl.add_theme_font_size_override("font_size", 16)
	chap_lbl.add_theme_color_override("font_color", Color("#ffe4a8"))
	var cf := LBStyle.font_heading()
	if cf != null:
		chap_lbl.add_theme_font_override("font", cf)
	hdr_row.add_child(chap_lbl)

	amber_lbl = Label.new()
	amber_lbl.name = "AmberLbl"
	amber_lbl.add_theme_font_size_override("font_size", 16)
	amber_lbl.add_theme_color_override("font_color", Color("#ffd875"))
	amber_lbl.text = "0"
	hdr_row.add_child(_hud_icon("spark", Color("#ffd875")))
	hdr_row.add_child(amber_lbl)

	prog_bar = ProgressBar.new()
	prog_bar.custom_minimum_size = Vector2(210, 8)
	prog_bar.show_percentage = false
	_style_bar(prog_bar, Color("#e8c47a"))
	v.add_child(prog_bar)

	var vitals := HBoxContainer.new()
	vitals.add_theme_constant_override("separation", 8)
	v.add_child(vitals)
	warmth_bar = ProgressBar.new()
	warmth_bar.custom_minimum_size = Vector2(96, 8)
	warmth_bar.show_percentage = false
	_style_bar(warmth_bar, Color("#f59f3d"))
	bond_bar = ProgressBar.new()
	bond_bar.custom_minimum_size = Vector2(96, 8)
	bond_bar.show_percentage = false
	_style_bar(bond_bar, Color("#72dcff"))
	vitals.add_child(_hud_icon("flame", LBStyle.AMBER))
	vitals.add_child(warmth_bar)
	vitals.add_child(_hud_icon("paw", Color("#9fe3e0")))
	vitals.add_child(bond_bar)

	mission_lbl = Label.new()
	mission_lbl.add_theme_font_size_override("font_size", 16)
	mission_lbl.add_theme_color_override("font_color", Color("#f5dfb2"))
	var mf := LBStyle.font_body_bold()
	if mf != null:
		mission_lbl.add_theme_font_override("font", mf)
	v.add_child(mission_lbl)

	knockout_lbl = Label.new()
	knockout_lbl.name = "KnockoutLbl"
	knockout_lbl.visible = false
	knockout_lbl.add_theme_font_size_override("font_size", 16)
	knockout_lbl.add_theme_color_override("font_color", Color("#ffb8a8"))
	v.add_child(knockout_lbl)

	top_right_box = HBoxContainer.new()
	top_right_box.name = "TopRightBox"
	top_right_box.anchor_left = 1.0
	top_right_box.anchor_right = 1.0
	top_right_box.offset_left = -420
	top_right_box.offset_top = 16
	top_right_box.offset_right = -16
	top_right_box.alignment = BoxContainer.ALIGNMENT_END
	top_right_box.add_theme_constant_override("separation", 6)
	safe_root.add_child(top_right_box)

	btn_atlas = Button.new()
	btn_atlas.custom_minimum_size = Vector2(0, 44)
	btn_atlas.add_theme_font_size_override("font_size", 16)
	btn_atlas.pressed.connect(_open_atlas)
	LBStyle.style_button(btn_atlas, false, 16)
	btn_atlas.icon = LBStyle.icon("map")
	top_right_box.add_child(btn_atlas)

	btn_journal = Button.new()
	btn_journal.custom_minimum_size = Vector2(0, 44)
	btn_journal.add_theme_font_size_override("font_size", 16)
	btn_journal.pressed.connect(_open_journal)
	LBStyle.style_button(btn_journal, false, 16)
	btn_journal.icon = LBStyle.icon("journal")
	top_right_box.add_child(btn_journal)

	btn_lang = Button.new()
	btn_lang.name = "BtnLang"
	btn_lang.text = "TR/EN"
	btn_lang.custom_minimum_size = Vector2(0, 44)
	btn_lang.add_theme_font_size_override("font_size", 16)
	btn_lang.pressed.connect(func(): emit_signal("toggle_lang_pressed"))
	LBStyle.style_disc_button(btn_lang, "lang", 46.0)
	btn_lang.text = ""
	btn_lang.tooltip_text = "TR / EN"
	top_right_box.add_child(btn_lang)

	btn_mute = Button.new()
	btn_mute.custom_minimum_size = Vector2(44, 44)
	btn_mute.add_theme_font_size_override("font_size", 16)
	btn_mute.pressed.connect(func(): emit_signal("toggle_mute_pressed"))
	LBStyle.style_disc_button(btn_mute, "sound_on", 46.0)
	top_right_box.add_child(btn_mute)

	btn_pause = Button.new()
	btn_pause.name = "BtnPause"
	btn_pause.text = ""
	btn_pause.tooltip_text = "II"
	btn_pause.add_theme_font_size_override("font_size", 16)
	LBStyle.style_disc_button(btn_pause, "pause", 46.0)
	btn_pause.pressed.connect(open_pause)
	top_right_box.add_child(btn_pause)

	wind_gauge = PanelContainer.new()
	wind_gauge.name = "WindGauge"
	wind_gauge.visible = false
	wind_gauge.anchor_left = 0.5
	wind_gauge.anchor_right = 0.5
	wind_gauge.offset_left = -140
	wind_gauge.offset_right = 140
	wind_gauge.offset_top = 18
	wind_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wind_gauge.add_theme_stylebox_override("panel", _panel_style())
	safe_root.add_child(wind_gauge)

	var wg_m := MarginContainer.new()
	wg_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		wg_m.add_theme_constant_override(k, 8)
	wind_gauge.add_child(wg_m)
	wind_lbl = Label.new()
	wind_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wind_lbl.add_theme_font_size_override("font_size", 16)
	wind_lbl.add_theme_color_override("font_color", Color("#9ee8ff"))
	wind_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wg_m.add_child(wind_lbl)

	hint_panel = PanelContainer.new()
	hint_panel.name = "HintPanel"
	hint_panel.visible = false
	hint_panel.anchor_left = 0.5
	hint_panel.anchor_right = 0.5
	hint_panel.offset_left = -280
	hint_panel.offset_right = 280
	hint_panel.offset_top = 104
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_panel.add_theme_stylebox_override("panel", _panel_style())
	safe_root.add_child(hint_panel)

	var hm := MarginContainer.new()
	_hint_margin = hm
	hm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		hm.add_theme_constant_override(k, 8)
	hint_panel.add_child(hm)
	hint_lbl = Label.new()
	hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_lbl.add_theme_font_size_override("font_size", 16)
	hint_lbl.add_theme_color_override("font_color", Color("#ffe4a8"))
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hm.add_child(hint_lbl)

	interact_btn = Button.new()
	interact_btn.name = "InteractBtn"
	interact_btn.visible = false
	interact_btn.anchor_left = 1.0
	interact_btn.anchor_right = 1.0
	interact_btn.anchor_top = 1.0
	interact_btn.anchor_bottom = 1.0
	interact_btn.offset_left = -262
	interact_btn.offset_right = -22
	interact_btn.offset_top = -164
	interact_btn.offset_bottom = -118
	interact_btn.custom_minimum_size = Vector2(220, 44)
	LBStyle.style_button(interact_btn, false, 16)
	interact_btn.icon = LBStyle.icon("heart")
	interact_btn.pressed.connect(func(): emit_signal("interact_pressed"))
	safe_root.add_child(interact_btn)

	caption_lbl = Label.new()
	caption_lbl.anchor_left = 0.5
	caption_lbl.anchor_right = 0.5
	caption_lbl.anchor_top = 1.0
	caption_lbl.anchor_bottom = 1.0
	caption_lbl.offset_left = -320
	caption_lbl.offset_right = 320
	caption_lbl.offset_top = -115
	caption_lbl.offset_bottom = -34
	caption_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption_lbl.add_theme_font_size_override("font_size", LBStyle.ts(18))
	caption_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.0))
	caption_lbl.add_theme_stylebox_override("normal", LBStyle.sb(LBStyle.UI + "panel_dark.png", 22.0, Vector4(20, 8, 20, 8)))
	caption_lbl.visible = false
	caption_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_root.add_child(caption_lbl)

	caption_words_box = HFlowContainer.new()
	caption_words_box.name = "CaptionWordsBox"
	caption_words_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	caption_words_box.offset_left = 18
	caption_words_box.offset_right = -18
	caption_words_box.offset_top = 6
	caption_words_box.offset_bottom = -6
	caption_words_box.alignment = FlowContainer.ALIGNMENT_CENTER
	caption_words_box.add_theme_constant_override("h_separation", 6)
	caption_words_box.add_theme_constant_override("v_separation", 2)
	caption_words_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption_lbl.add_child(caption_words_box)

	toast_lbl = Label.new()
	toast_lbl.anchor_left = 0.5
	toast_lbl.anchor_right = 0.5
	toast_lbl.offset_left = -260
	toast_lbl.offset_right = 260
	toast_lbl.offset_top = 66
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_lbl.add_theme_font_size_override("font_size", 16)
	toast_lbl.add_theme_color_override("font_color", LBStyle.INK)
	var hand_f := LBStyle.font_hand()
	if hand_f != null:
		toast_lbl.add_theme_font_override("font", hand_f)
		toast_lbl.add_theme_font_size_override("font_size", LBStyle.ts(22))
	toast_lbl.add_theme_stylebox_override("normal", LBStyle.slip())
	toast_lbl.visible = false
	safe_root.add_child(toast_lbl)

	story_card_panel = PanelContainer.new()
	story_card_panel.name = "StoryCardPanel"
	story_card_panel.visible = false
	story_card_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	story_card_panel.add_theme_stylebox_override("panel", LBStyle.panel())
	safe_root.add_child(story_card_panel)

	_story_card_margin = MarginContainer.new()
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_story_card_margin.add_theme_constant_override(k, 12)
	story_card_panel.add_child(_story_card_margin)

	var sc_hbox := HBoxContainer.new()
	sc_hbox.add_theme_constant_override("separation", 12)
	_story_card_margin.add_child(sc_hbox)

	story_card_icon = TextureRect.new()
	# Cards lead with a picture (story clue), text stays short.
	story_card_icon.custom_minimum_size = Vector2(88, 88)
	story_card_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_card_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	story_card_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sc_hbox.add_child(story_card_icon)

	_story_card_vbox = VBoxContainer.new()
	_story_card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_card_vbox.add_theme_constant_override("separation", 3)
	sc_hbox.add_child(_story_card_vbox)

	var sc_head := HBoxContainer.new()
	sc_head.add_theme_constant_override("separation", 8)
	_story_card_vbox.add_child(sc_head)

	story_card_eyebrow = Label.new()
	story_card_eyebrow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_card_eyebrow.add_theme_font_size_override("font_size", 16)
	story_card_eyebrow.add_theme_color_override("font_color", Color("#f0be64"))
	sc_head.add_child(story_card_eyebrow)

	story_card_close = Button.new()
	story_card_close.name = "StoryCardClose"
	story_card_close.text = "✕"
	story_card_close.custom_minimum_size = Vector2(36, 36)
	story_card_close.add_theme_font_size_override("font_size", 16)
	story_card_close.pressed.connect(hide_story_card)
	sc_head.add_child(story_card_close)

	story_card_title = Label.new()
	story_card_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_card_title.add_theme_font_size_override("font_size", 18)
	story_card_title.add_theme_color_override("font_color", Color("#fff6e0"))
	_story_card_vbox.add_child(story_card_title)

	story_card_body = Label.new()
	story_card_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_card_body.add_theme_font_size_override("font_size", LBStyle.ts(16))
	story_card_body.add_theme_color_override("font_color", Color("#e7d7bc"))
	_story_card_vbox.add_child(story_card_body)

	# True Multi-Touch Mobile Controls (TouchScreenButton)
	mobile_pad = Control.new()
	mobile_pad.name = "MobilePad"
	mobile_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	mobile_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_root.add_child(mobile_pad)

	btn_left = _touch_btn("BtnLeft", "◀", "move_left")
	btn_right = _touch_btn("BtnRight", "▶", "move_right")
	btn_whistle = _touch_btn("BtnWhistle", "🐾", "whistle")
	whistle_cd_bar = TextureProgressBar.new()
	whistle_cd_bar.name = "WhistleCdBar"
	whistle_cd_bar.min_value = 0.0
	whistle_cd_bar.max_value = 1.0
	whistle_cd_bar.step = 0.01
	whistle_cd_bar.value = 0.0
	whistle_cd_bar.fill_mode = TextureProgressBar.FILL_CLOCKWISE
	whistle_cd_bar.texture_progress = _touch_tex_cd
	whistle_cd_bar.position = Vector2.ZERO
	whistle_cd_bar.size = Vector2(76, 76)
	whistle_cd_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	whistle_cd_bar.visible = false
	btn_whistle.add_child(whistle_cd_bar)
	btn_whistle.move_child(whistle_cd_bar, 0)
	btn_down = _touch_btn("BtnDown", "↓", "move_down")
	btn_down.visible = false
	btn_jump = _touch_btn("BtnJump", "↑", "jump")
	btn_lantern = _touch_btn("BtnLantern", "", "lantern")
	btn_lantern.icon_rect.texture = LBStyle.icon("lantern")
	btn_lantern.visible = false

func _touch_btn(node_name: String, txt: String, action: String) -> TouchPadButton:
	var b := TouchPadButton.new()
	b.name = node_name
	b.texture_normal = _touch_tex_norm
	b.texture_pressed = _touch_tex_pressed
	b.shape_centered = true
	var rect := RectangleShape2D.new()
	rect.size = Vector2(76, 76)
	b.shape = rect
	b.action = action
	b.passby_press = false

	var glyph := Label.new()
	glyph.name = "Glyph"
	glyph.position = Vector2.ZERO
	glyph.size = Vector2(76, 76)
	glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glyph.add_theme_font_size_override("font_size", 24)
	glyph.add_theme_color_override("font_color", LBStyle.INK)
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(glyph)
	b.glyph_label = glyph
	var ic := TextureRect.new()
	ic.name = "Icon"
	ic.position = Vector2(22, 22)
	ic.size = Vector2(32, 32)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = LBStyle.INK
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	b.icon_rect = ic
	b.text = txt

	mobile_pad.add_child(b)
	return b

func _set_touch_btn_text(b: TouchPadButton, txt: String) -> void:
	if b == null:
		return
	b.text = txt

func _build_title_screen() -> void:
	title_panel = Control.new()
	title_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(title_panel)
	move_child(title_panel, 0)

	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/story/prologue_3_dawn.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.46, 0.42, 0.40, 1.0)
	title_panel.add_child(bg)

	# Build version tag (bottom-right) so testers always know which build they opened.
	var ver_lbl := Label.new()
	ver_lbl.name = "BuildVersionLabel"
	ver_lbl.text = "v%s" % String(ProjectSettings.get_setting("application/config/version", "dev"))
	ver_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver_lbl.offset_left = -260.0
	ver_lbl.offset_top = -30.0
	ver_lbl.offset_right = -12.0
	ver_lbl.offset_bottom = -8.0
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver_lbl.add_theme_font_size_override("font_size", 16)
	ver_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85, 0.55))
	ver_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_panel.add_child(ver_lbl)


	# Soft dark vignette all round: the painting becomes a table the journal rests on.
	var vign := TextureRect.new()
	vign.name = "TitleVignette"
	var grad := Gradient.new()
	grad.set_color(0, Color(0.05, 0.03, 0.02, 0.15))
	grad.set_color(1, Color(0.05, 0.03, 0.02, 0.78))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.05, 1.05)
	vign.texture = gt
	vign.set_anchors_preset(Control.PRESET_FULL_RECT)
	vign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_panel.add_child(vign)

	var center := Control.new()
	center.name = "TitleLayout"
	_title_center = center
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_panel.add_child(center)

	# "Bekçinin defteri": the menu is Grandpa's open journal.
	var book := TextureRect.new()
	book.name = "TitleJournal"
	book.texture = load(JOURNAL_UI + "page.png")
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_SCALE
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(book)
	_title_book = book

	# Left page: wordmark, hand-written line, and the brass lantern that lights up.
	var v := VBoxContainer.new()
	v.name = "TitleColumn"
	_title_vbox = v
	v.add_theme_constant_override("separation", 10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var logo_row := HBoxContainer.new()
	logo_row.name = "TitleLogo"
	logo_row.alignment = BoxContainer.ALIGNMENT_CENTER
	logo_row.add_theme_constant_override("separation", 0)
	v.add_child(logo_row)
	var h := Label.new()
	_title_heading_lbl = h
	h.text = "Lanternb"
	_style_logo_label(h)
	logo_row.add_child(h)
	h.visible = false
	var lamp := TextureRect.new()
	lamp.name = "TitleLogoLantern"
	lamp.texture = _logo_texture()
	lamp.custom_minimum_size = _logo_size(60)
	lamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	logo_row.add_child(lamp)
	_title_logo_lamp = lamp
	var h2 := Label.new()
	h2.text = "und"
	_style_logo_label(h2)
	h2.visible = false
	logo_row.add_child(h2)
	_title_heading_tail = h2

	var sub_row := VBoxContainer.new()
	sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_row.add_theme_constant_override("separation", 6)
	v.add_child(sub_row)
	title_sub_lbl = Label.new()
	title_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_sub_lbl.custom_minimum_size = Vector2(320, 0)
	var hf := LBStyle.font_hand()
	if hf != null:
		title_sub_lbl.add_theme_font_override("font", hf)
	title_sub_lbl.add_theme_font_size_override("font_size", 26)
	title_sub_lbl.add_theme_color_override("font_color", LBStyle.INK)
	sub_row.add_child(title_sub_lbl)
	var strip := LBStyle.kilim_strip(110.0)
	strip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_row.add_child(strip)

	# Brass lantern: painted body, flame and glow from code.
	var lan_box := Control.new()
	lan_box.name = "TitleLantern"
	lan_box.custom_minimum_size = Vector2(120, 170)
	lan_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lan_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(lan_box)
	_title_lantern_box = lan_box
	var lan_glow := TextureRect.new()
	lan_glow.name = "TitleLanternGlow"
	var gg := Gradient.new()
	gg.set_color(0, Color(1, 1, 1, 1.0))
	gg.add_point(0.35, Color(1, 1, 1, 0.35))
	gg.set_color(gg.get_point_count() - 1, Color(1, 1, 1, 0.0))
	var ggt := GradientTexture2D.new()
	ggt.gradient = gg
	ggt.fill = GradientTexture2D.FILL_RADIAL
	ggt.fill_from = Vector2(0.5, 0.5)
	ggt.fill_to = Vector2(1.0, 0.5)
	ggt.width = 128
	ggt.height = 128
	lan_glow.texture = ggt
	lan_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lan_glow.modulate = Color(1.0, 0.62, 0.22, 0.0)
	lan_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lan_box.add_child(lan_glow)
	_title_glow = lan_glow
	var flame := Polygon2D.new()
	flame.name = "TitleFlame"
	flame.polygon = PackedVector2Array([Vector2(0, -26), Vector2(7, -10), Vector2(8, 0), Vector2(4, 6), Vector2(-4, 6), Vector2(-8, 0), Vector2(-7, -10)])
	flame.color = Color("#ffb54a")
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0, -14), Vector2(4, -4), Vector2(3, 3), Vector2(-3, 3), Vector2(-4, -4)])
	core.color = Color("#fff4c8")
	flame.add_child(core)
	flame.scale = Vector2.ZERO
	_title_flame = flame
	var lan_img := TextureRect.new()
	lan_img.texture = load(JOURNAL_UI + "lantern.png")
	lan_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lan_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lan_img.set_anchors_preset(Control.PRESET_FULL_RECT)
	lan_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lan_box.add_child(lan_img)
	lan_box.add_child(flame)

	# Right page: the play plank with Grandpa's seal, then hand-written entries.
	var btns := VBoxContainer.new()
	btns.name = "TitleTags"
	btns.add_theme_constant_override("separation", 4)
	center.add_child(btns)
	_title_tags_box = btns

	title_btn_play = Button.new()
	title_btn_play.name = "TitleBtnPlay"
	title_btn_play.custom_minimum_size = Vector2(240, 64)
	_style_plank_button(title_btn_play)
	title_btn_play.pressed.connect(func(): emit_signal("start_pressed"))
	btns.add_child(title_btn_play)
	var seal := TextureRect.new()
	seal.name = "TitleSeal"
	seal.texture = load(JOURNAL_UI + "seal.png")
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_btn_play.add_child(seal)
	_title_seal = seal

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btns.add_child(spacer)
	_title_entries_spacer = spacer

	title_btn_atlas = _make_journal_entry("TitleBtnAtlas", "map", btns)
	title_btn_atlas.pressed.connect(_open_atlas)
	title_btn_journal = _make_journal_entry("TitleBtnJournal", "journal", btns)
	title_btn_journal.pressed.connect(_open_journal)
	title_btn_prologue = _make_journal_entry("TitleBtnPrologue", "scroll", btns)
	title_btn_prologue.pressed.connect(func(): emit_signal("watch_prologue_pressed"))
	title_btn_settings = _make_journal_entry("TitleBtnSettings", "settings", btns)
	title_btn_settings.pressed.connect(_toggle_title_settings)

	# Settings card (difficulty + credits) opens next to the tags.
	_title_settings_panel = PanelContainer.new()
	_title_settings_panel.name = "TitleSettingsPanel"
	_title_settings_panel.visible = false
	_title_settings_panel.add_theme_stylebox_override("panel", LBStyle.sb(LBStyle.UI + "panel_dark.png", 26.0, Vector4(18, 16, 18, 16)))
	center.add_child(_title_settings_panel)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	_title_settings_panel.add_child(sv)

	title_btn_difficulty = Button.new()
	title_btn_difficulty.name = "TitleBtnDifficulty"
	title_btn_difficulty.custom_minimum_size = Vector2(260, 44)
	LBStyle.style_button(title_btn_difficulty, false, 16)
	title_btn_difficulty.pressed.connect(func(): emit_signal("toggle_difficulty_pressed"))
	sv.add_child(title_btn_difficulty)

	title_diff_desc_lbl = Label.new()
	title_diff_desc_lbl.name = "TitleDiffDescLbl"
	title_diff_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_diff_desc_lbl.custom_minimum_size = Vector2(300, 0)
	title_diff_desc_lbl.add_theme_font_size_override("font_size", 16)
	title_diff_desc_lbl.add_theme_color_override("font_color", LBStyle.CREAM_DIM)
	sv.add_child(title_diff_desc_lbl)

	title_btn_vibration = Button.new()
	title_btn_vibration.name = "TitleBtnVibration"
	title_btn_vibration.custom_minimum_size = Vector2(260, 44)
	LBStyle.style_button(title_btn_vibration, false, 16)
	title_btn_vibration.pressed.connect(func():
		GameState.vibration = not GameState.vibration
		GameState.save_data()
		GameState.haptic(30)
		_refresh_settings_strings()
	)
	sv.add_child(title_btn_vibration)

	title_btn_textsize = Button.new()
	title_btn_textsize.name = "TitleBtnTextSize"
	title_btn_textsize.custom_minimum_size = Vector2(260, 44)
	LBStyle.style_button(title_btn_textsize, false, 16)
	title_btn_textsize.pressed.connect(func():
		GameState.large_text = not GameState.large_text
		GameState.save_data()
		_apply_text_scale()
		_refresh_settings_strings()
	)
	sv.add_child(title_btn_textsize)

	title_btn_credits = Button.new()
	title_btn_credits.name = "TitleBtnCredits"
	title_btn_credits.custom_minimum_size = Vector2(260, 44)
	LBStyle.style_button(title_btn_credits, false, 16)
	title_btn_credits.icon = LBStyle.icon("star")
	title_btn_credits.pressed.connect(_open_credits)
	sv.add_child(title_btn_credits)

	var ver_node := title_panel.get_node_or_null("BuildVersionLabel")
	if ver_node != null:
		title_panel.move_child(ver_node, title_panel.get_child_count() - 1)
	# Legacy handle kept for layout code: the title buttons now live in a vertical tag list.
	_title_btns_row = null

func _style_logo_label(l: Label) -> void:
	var df := LBStyle.font_display()
	if df != null:
		l.add_theme_font_override("font", df)
	l.add_theme_font_size_override("font_size", 60)
	l.add_theme_color_override("font_color", Color("#f2c66e"))
	l.add_theme_color_override("font_outline_color", Color("#4a3014"))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 4)

const JOURNAL_UI := "res://assets/ui/journal/"
var _title_book: TextureRect
var _title_lantern_box: Control
var _title_flame: Polygon2D
var _title_seal: TextureRect
var _title_entries_spacer: Control
var _title_intro_t := -1.0

# Wooden plank (Gemini art) for the main action; dark burnt-in letters.
func _style_plank_button(b: Button) -> void:
	var plank := load(JOURNAL_UI + "plank.png") as Texture2D
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var sbt := StyleBoxTexture.new()
		sbt.texture = plank
		sbt.texture_margin_left = 40
		sbt.texture_margin_right = 40
		sbt.texture_margin_top = 30
		sbt.texture_margin_bottom = 30
		sbt.content_margin_left = 64
		sbt.content_margin_right = 26
		sbt.content_margin_top = 6
		sbt.content_margin_bottom = 8
		if st == "hover" or st == "hover_pressed":
			sbt.modulate_color = Color(1.08, 1.04, 0.95)
		elif st == "pressed":
			sbt.modulate_color = Color(0.86, 0.80, 0.72)
			sbt.content_margin_top = 10
			sbt.content_margin_bottom = 4
		b.add_theme_stylebox_override(st, sbt)
	b.add_theme_stylebox_override("focus", LBStyle.focus_ring())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color("#3a2010"))
	b.add_theme_color_override("font_outline_color", Color(1.0, 0.9, 0.7, 0.35))
	b.add_theme_constant_override("outline_size", 2)
	var df := LBStyle.font_display()
	if df != null:
		b.add_theme_font_override("font", df)
	b.add_theme_font_size_override("font_size", 24)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.clip_text = false

# A hand-written line on the journal page: ink text, small icon, underline on hover.
func _make_journal_entry(node_name: String, icon_name: String, parent: Control) -> Button:
	var b := Button.new()
	b.name = node_name
	b.flat = true
	b.icon = LBStyle.icon(icon_name)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(220, 46)
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 10
	for st in ["normal", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	var hov := StyleBoxLine.new()
	hov.color = Color(0.66, 0.19, 0.13, 0.75)
	hov.thickness = 2
	hov.grow_begin = -10
	hov.vertical = false
	var hov_sb := StyleBoxFlat.new()
	hov_sb.bg_color = Color(0.66, 0.19, 0.13, 0.08)
	hov_sb.border_color = Color(0.66, 0.19, 0.13, 0.7)
	hov_sb.border_width_bottom = 2
	hov_sb.content_margin_left = 10
	hov_sb.corner_radius_top_left = 4
	hov_sb.corner_radius_top_right = 4
	b.add_theme_stylebox_override("hover", hov_sb)
	b.add_theme_stylebox_override("hover_pressed", hov_sb)
	b.add_theme_stylebox_override("focus", hov_sb)
	var ink := LBStyle.INK
	var red := Color("#9a2e1e")
	b.add_theme_color_override("font_color", ink)
	b.add_theme_color_override("font_pressed_color", red)
	b.add_theme_color_override("font_hover_color", red)
	b.add_theme_color_override("font_focus_color", red)
	b.add_theme_color_override("font_hover_pressed_color", red)
	b.add_theme_color_override("icon_normal_color", LBStyle.INK_SOFT)
	b.add_theme_color_override("icon_hover_color", red)
	b.add_theme_color_override("icon_pressed_color", red)
	b.add_theme_color_override("icon_focus_color", red)
	b.add_theme_constant_override("icon_max_width", 24)
	b.add_theme_constant_override("h_separation", 12)
	var hf := LBStyle.font_hand()
	if hf != null:
		b.add_theme_font_override("font", hf)
	b.add_theme_font_size_override("font_size", 30)
	parent.add_child(b)
	return b

# Places the journal and its two pages inside the safe area.
func _layout_title_journal(safe_w: float, safe_h: float, tight_h: bool) -> void:
	if _title_book == null:
		return
	var top := 56.0
	var avail := Vector2(safe_w - 12.0, safe_h - top - 6.0)
	var aspect := 1280.0 / 729.0
	var bw := minf(avail.x, avail.y * aspect)
	var bh := bw / aspect
	var bx := (safe_w - bw) * 0.5
	var by := top + (avail.y - bh) * 0.5
	_title_book.position = Vector2(bx, by)
	_title_book.size = Vector2(bw, bh)
	var lp := Rect2(bx + bw * 0.085, by + bh * 0.07, bw * 0.37, bh * 0.84)
	var rp := Rect2(bx + bw * 0.545, by + bh * 0.10, bw * 0.355, bh * 0.80)
	var small := bh < 420.0
	var logo_fs := 30 if bh < 340.0 else (38 if small else 54)
	if _title_logo_lamp != null:
		_title_logo_lamp.custom_minimum_size = _logo_size(logo_fs)
		var ls := _title_logo_lamp.custom_minimum_size
		if ls.x > lp.size.x:
			_title_logo_lamp.custom_minimum_size = ls * (lp.size.x / ls.x)
	for hl in [_title_heading_lbl, _title_heading_tail]:
		if hl != null:
			hl.add_theme_font_size_override("font_size", logo_fs)
	if title_sub_lbl != null:
		title_sub_lbl.add_theme_font_size_override("font_size", 18 if small else 26)
		title_sub_lbl.custom_minimum_size = _measure_wrapped_label(title_sub_lbl, lp.size.x, 24.0)
	if _title_lantern_box != null:
		var lh := clampf(bh * 0.30, 0.0, 190.0)
		_title_lantern_box.visible = lh >= 70.0
		_title_lantern_box.custom_minimum_size = Vector2(lh * 0.62, lh)
		_title_glow.size = Vector2(lh * 1.3, lh * 1.3)
		_title_glow.position = Vector2(lh * 0.31 - lh * 0.65, lh * 0.58 - lh * 0.65)
		_title_flame.position = Vector2(lh * 0.31, lh * 0.60)
	_title_vbox.add_theme_constant_override("separation", 4 if small else 12)
	_title_vbox.position = lp.position
	_title_vbox.custom_minimum_size = Vector2(lp.size.x, 0)
	_title_vbox.size = Vector2(lp.size.x, 0)
	_title_vbox.reset_size()
	var vh := _title_vbox.get_combined_minimum_size().y
	_title_vbox.position.y = lp.position.y + maxf(0.0, (lp.size.y - vh) * 0.5)
	# Right page.
	var row_h := clampf(floorf((rp.size.y - 70.0) / 5.0), 38.0, 52.0)
	var play_h := clampf(row_h + 18.0, 54.0, 72.0)
	var entry_fs := 22 if row_h < 44.0 else 28
	if title_btn_play != null:
		title_btn_play.custom_minimum_size = Vector2(rp.size.x, play_h)
		title_btn_play.add_theme_font_size_override("font_size", 16 if rp.size.x < 300.0 else (20 if small else 24))
		var seal_sz := play_h * (1.08 if rp.size.x < 300.0 else 1.25)
		_title_seal.size = Vector2(seal_sz, seal_sz)
		_title_seal.position = Vector2(-seal_sz * 0.32, (play_h - seal_sz) * 0.5)
		_title_seal.pivot_offset = _title_seal.size * 0.5
		var sbt := title_btn_play.get_theme_stylebox("normal") as StyleBoxTexture
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var sb2 := title_btn_play.get_theme_stylebox(st) as StyleBoxTexture
			if sb2 != null:
				sb2.content_margin_left = seal_sz * 0.58
				sb2.content_margin_right = maxf(30.0, play_h * 0.62)
	if _title_entries_spacer != null:
		_title_entries_spacer.custom_minimum_size.y = 2.0 if small else 10.0
	for tb in [title_btn_atlas, title_btn_journal, title_btn_prologue, title_btn_settings]:
		if tb != null:
			tb.custom_minimum_size = Vector2(rp.size.x, row_h)
			tb.add_theme_font_size_override("font_size", entry_fs)
	_title_tags_box.add_theme_constant_override("separation", 0 if small else 4)
	_title_tags_box.position = rp.position
	_title_tags_box.size = Vector2(rp.size.x, 0)
	_title_tags_box.reset_size()
	var th := _title_tags_box.get_combined_minimum_size().y
	_title_tags_box.position.y = rp.position.y + maxf(0.0, (rp.size.y - th) * 0.42)

# Opening: the lantern lights, the seal is pressed onto the plank.
func play_title_intro() -> void:
	_title_intro_t = 0.0

# Wraps a title button in a hanging paper-tag holder (a string from the beam + the tag).
func _add_title_tag(parent: Control, btn: Button, string_len: float) -> void:
	var holder := VBoxContainer.new()
	holder.name = "Tag_" + String(btn.name)
	holder.add_theme_constant_override("separation", 0)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	var string_line := ColorRect.new()
	string_line.color = Color("#e8d6b0")
	string_line.custom_minimum_size = Vector2(2, string_len)
	string_line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	string_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 36)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(string_line)
	holder.add_child(pad)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	holder.add_child(btn)
	parent.add_child(holder)
	_title_tag_holders.append(holder)

func _toggle_title_settings() -> void:
	if _title_settings_panel == null:
		return
	_title_settings_panel.visible = not _title_settings_panel.visible
	if _title_settings_panel.visible:
		_layout_title_settings()
		_refresh_difficulty_strings()
		_refresh_settings_strings()
		_layout_title_settings()
		title_btn_difficulty.grab_focus()

func _layout_title_settings() -> void:
	if _title_settings_panel == null or title_btn_settings == null:
		return
	_title_settings_panel.reset_size()
	var sz := _title_settings_panel.get_combined_minimum_size()
	var btn_r := title_btn_settings.get_global_rect()
	var base := _title_center.get_global_rect()
	var x := btn_r.end.x - base.position.x + 18.0
	var y := btn_r.position.y - base.position.y - sz.y + btn_r.size.y
	if x + sz.x > base.size.x - 8.0:
		x = maxf(8.0, base.size.x - sz.x - 8.0)
	_title_settings_panel.position = Vector2(x, clampf(y, 8.0, maxf(8.0, base.size.y - sz.y - 8.0)))
	_title_settings_panel.size = sz

# Gentle sway of the hanging tags + breathing lantern glow (title screen only).
func _animate_title(delta: float) -> void:
	if title_panel == null or not title_panel.visible:
		_title_intro_t = -1.0
		return
	_title_anim_t += delta
	if _title_intro_t < 0.0:
		_title_intro_t = 0.0
	_title_intro_t += delta
	# Lantern lights after a beat, then breathes and flickers.
	var light := clampf((_title_intro_t - 0.5) / 0.7, 0.0, 1.0)
	var flick := 0.92 + sin(_title_anim_t * 13.0) * 0.04 + sin(_title_anim_t * 7.3) * 0.05
	if _title_flame != null and _title_lantern_box != null:
		var fs := _title_lantern_box.custom_minimum_size.y / 120.0
		_title_flame.scale = Vector2(fs * light * (0.96 + sin(_title_anim_t * 9.0) * 0.05), fs * light * flick)
	if _title_glow != null:
		_title_glow.modulate.a = light * (0.55 + sin(_title_anim_t * 1.7) * 0.08) * flick
	# Seal is stamped onto the plank: drops from above, slight bounce.
	if _title_seal != null:
		var st := clampf((_title_intro_t - 1.1) / 0.28, 0.0, 1.0)
		var sc := lerpf(1.9, 1.0, ease(st, 0.4))
		if _title_intro_t > 1.38:
			sc = 1.0 + maxf(0.0, 0.08 - (_title_intro_t - 1.38) * 0.4)
		_title_seal.scale = Vector2(sc, sc)
		_title_seal.modulate.a = st
		_title_seal.rotation = deg_to_rad(-8.0)

func _build_end_banner() -> void:
	end_panel = PanelContainer.new()
	end_panel.name = "EndPanel"
	end_panel.anchor_left = 0.5
	end_panel.anchor_right = 0.5
	end_panel.anchor_top = 0.52
	end_panel.offset_left = -260
	end_panel.offset_right = 260
	end_panel.add_theme_stylebox_override("panel", _panel_style())
	end_panel.visible = false
	safe_root.add_child(end_panel)

	var m := MarginContainer.new()
	_end_margin = m
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 18)
	end_panel.add_child(m)

	var sc := ScrollContainer.new()
	_end_scroll = sc
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.follow_focus = true
	m.add_child(sc)

	var v := VBoxContainer.new()
	_end_vbox = v
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)

	end_stars_lbl = Label.new()
	end_stars_lbl.name = "EndStarsLbl"
	end_stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_stars_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_stars_lbl.add_theme_font_size_override("font_size", 20)
	end_stars_lbl.add_theme_color_override("font_color", Color("#ffd76a"))
	v.add_child(end_stars_lbl)

	end_lbl = Label.new()
	end_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_lbl.add_theme_font_size_override("font_size", 17)
	v.add_child(end_lbl)

	# Grandpa's letter for this chapter, handwritten on a paper slip.
	end_letter_panel = PanelContainer.new()
	end_letter_panel.name = "EndLetterPanel"
	end_letter_panel.add_theme_stylebox_override("panel", LBStyle.paper_panel())
	end_letter_panel.visible = false
	v.add_child(end_letter_panel)
	end_letter_lbl = Label.new()
	end_letter_lbl.name = "EndLetterLbl"
	end_letter_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var lhf := LBStyle.font_hand()
	if lhf != null:
		end_letter_lbl.add_theme_font_override("font", lhf)
	end_letter_lbl.add_theme_font_size_override("font_size", LBStyle.ts(22))
	end_letter_lbl.add_theme_color_override("font_color", LBStyle.INK)
	end_letter_panel.add_child(end_letter_lbl)

	end_stats_lbl = Label.new()
	end_stats_lbl.name = "EndStatsLbl"
	end_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_stats_lbl.add_theme_font_size_override("font_size", 16)
	end_stats_lbl.add_theme_color_override("font_color", Color("#f2e5c8"))
	v.add_child(end_stats_lbl)

	# Grandpa's belongings: found ones glow, missing ones are dark silhouettes.
	end_relic_lbl = Label.new()
	end_relic_lbl.name = "EndRelicLbl"
	end_relic_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_relic_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_relic_lbl.add_theme_font_size_override("font_size", 16)
	end_relic_lbl.add_theme_color_override("font_color", Color("#ffe3a0"))
	end_relic_lbl.visible = false
	v.add_child(end_relic_lbl)
	end_relic_row = HFlowContainer.new()
	end_relic_row.name = "EndRelicRow"
	end_relic_row.alignment = FlowContainer.ALIGNMENT_CENTER
	end_relic_row.add_theme_constant_override("h_separation", 10)
	end_relic_row.add_theme_constant_override("v_separation", 6)
	end_relic_row.visible = false
	v.add_child(end_relic_row)

	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 6)
	v.add_child(row)

	btn_end_next = Button.new()
	btn_end_next.add_theme_font_size_override("font_size", 16)
	btn_end_next.pressed.connect(func(): emit_signal("next_chapter_pressed"))
	row.add_child(btn_end_next)

	btn_end_restart = Button.new()
	btn_end_restart.add_theme_font_size_override("font_size", 16)
	btn_end_restart.pressed.connect(func(): emit_signal("restart_chapter_pressed"))
	row.add_child(btn_end_restart)

	btn_end_home = Button.new()
	btn_end_home.add_theme_font_size_override("font_size", 16)
	btn_end_home.pressed.connect(func(): emit_signal("back_to_title_pressed"))
	row.add_child(btn_end_home)

func _build_modal() -> void:
	modal_backdrop = ColorRect.new()
	modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.color = Color(0.04, 0.03, 0.03, 0.85)
	modal_backdrop.visible = false
	add_child(modal_backdrop)

	var center := CenterContainer.new()
	_modal_center = center
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.add_child(center)

	var card := PanelContainer.new()
	_modal_card = card
	card.custom_minimum_size = Vector2(620, 440)
	card.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(card)

	var m := MarginContainer.new()
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 18)
	card.add_child(m)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)
	modal_title = Label.new()
	modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_title.add_theme_font_size_override("font_size", 22)
	modal_title.add_theme_color_override("font_color", Color("#ffe4a8"))
	hdr.add_child(modal_title)
	modal_close = Button.new()
	modal_close.add_theme_font_size_override("font_size", 16)
	modal_close.pressed.connect(_close_modal)
	hdr.add_child(modal_close)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)

	modal_list = VBoxContainer.new()
	modal_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_list.add_theme_constant_override("separation", 10)
	scroll.add_child(modal_list)

func _build_pause_modal() -> void:
	pause_backdrop = ColorRect.new()
	pause_backdrop.name = "PauseBackdrop"
	pause_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_backdrop.color = Color(0.03, 0.025, 0.04, 0.84)
	pause_backdrop.visible = false
	add_child(pause_backdrop)

	var center := CenterContainer.new()
	_pause_center = center
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_backdrop.add_child(center)

	pause_panel = PanelContainer.new()
	pause_panel.name = "PausePanel"
	pause_panel.custom_minimum_size = Vector2(420, 0)
	pause_panel.add_theme_stylebox_override("panel", _panel_style())
	pause_panel.visible = false
	center.add_child(pause_panel)

	var m := MarginContainer.new()
	_pause_margin = m
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 22)
	pause_panel.add_child(m)

	var sc := ScrollContainer.new()
	_pause_scroll = sc
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.follow_focus = true
	m.add_child(sc)

	var v := VBoxContainer.new()
	_pause_vbox = v
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)

	pause_title_lbl = Label.new()
	pause_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title_lbl.add_theme_font_size_override("font_size", 24)
	pause_title_lbl.add_theme_color_override("font_color", Color("#ffe4a8"))
	v.add_child(pause_title_lbl)

	pause_sub_lbl = Label.new()
	pause_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_sub_lbl.add_theme_font_size_override("font_size", 16)
	pause_sub_lbl.add_theme_color_override("font_color", Color("#e6d8be"))
	v.add_child(pause_sub_lbl)

	btn_pause_resume = Button.new()
	btn_pause_resume.name = "BtnPauseResume"
	btn_pause_resume.custom_minimum_size = Vector2(0, 44)
	btn_pause_resume.add_theme_font_size_override("font_size", 17)
	btn_pause_resume.pressed.connect(close_pause)
	v.add_child(btn_pause_resume)

	btn_pause_restart = Button.new()
	btn_pause_restart.name = "BtnPauseRestart"
	btn_pause_restart.custom_minimum_size = Vector2(0, 42)
	btn_pause_restart.add_theme_font_size_override("font_size", 16)
	btn_pause_restart.pressed.connect(func():
		close_pause()
		emit_signal("pause_restart_pressed")
	)
	v.add_child(btn_pause_restart)

	btn_pause_difficulty = Button.new()
	btn_pause_difficulty.name = "BtnPauseDifficulty"
	btn_pause_difficulty.custom_minimum_size = Vector2(0, 42)
	btn_pause_difficulty.add_theme_font_size_override("font_size", 16)
	btn_pause_difficulty.pressed.connect(func(): emit_signal("toggle_difficulty_pressed"))
	v.add_child(btn_pause_difficulty)

	pause_diff_desc_lbl = Label.new()
	pause_diff_desc_lbl.name = "PauseDiffDescLbl"
	pause_diff_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_diff_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_diff_desc_lbl.add_theme_font_size_override("font_size", 16)
	pause_diff_desc_lbl.add_theme_color_override("font_color", Color("#d8cab0"))
	v.add_child(pause_diff_desc_lbl)

	btn_pause_sound = Button.new()
	btn_pause_sound.name = "BtnPauseSound"
	btn_pause_sound.custom_minimum_size = Vector2(0, 42)
	btn_pause_sound.add_theme_font_size_override("font_size", 16)
	btn_pause_sound.pressed.connect(func(): emit_signal("toggle_mute_pressed"))
	v.add_child(btn_pause_sound)

	btn_pause_lang = Button.new()
	btn_pause_lang.name = "BtnPauseLang"
	btn_pause_lang.custom_minimum_size = Vector2(0, 42)
	btn_pause_lang.add_theme_font_size_override("font_size", 16)
	btn_pause_lang.pressed.connect(func(): emit_signal("toggle_lang_pressed"))
	v.add_child(btn_pause_lang)

	btn_pause_home = Button.new()
	btn_pause_home.name = "BtnPauseHome"
	btn_pause_home.custom_minimum_size = Vector2(0, 42)
	btn_pause_home.add_theme_font_size_override("font_size", 16)
	btn_pause_home.pressed.connect(func():
		close_pause()
		emit_signal("pause_home_pressed")
	)
	v.add_child(btn_pause_home)

func _build_iap_modal() -> void:
	iap_backdrop = ColorRect.new()
	iap_backdrop.name = "IapBackdrop"
	iap_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	iap_backdrop.color = Color(0.03, 0.025, 0.04, 0.88)
	iap_backdrop.visible = false
	add_child(iap_backdrop)

	var center := CenterContainer.new()
	_iap_center = center
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	iap_backdrop.add_child(center)

	iap_panel = PanelContainer.new()
	iap_panel.name = "IapPanel"
	iap_panel.custom_minimum_size = Vector2(560, 0)
	iap_panel.add_theme_stylebox_override("panel", _panel_style())
	iap_panel.visible = false
	center.add_child(iap_panel)

	var m := MarginContainer.new()
	_iap_margin = m
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(k, 22)
	iap_panel.add_child(m)

	var sc := ScrollContainer.new()
	_iap_scroll = sc
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.follow_focus = true
	m.add_child(sc)

	var v := VBoxContainer.new()
	_iap_vbox = v
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)

	iap_badge_lbl = Label.new()
	iap_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iap_badge_lbl.add_theme_font_size_override("font_size", 16)
	iap_badge_lbl.add_theme_color_override("font_color", Color("#f5c76b"))
	v.add_child(iap_badge_lbl)

	iap_title_lbl = Label.new()
	iap_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iap_title_lbl.add_theme_font_size_override("font_size", 24)
	iap_title_lbl.add_theme_color_override("font_color", Color("#ffe4a8"))
	v.add_child(iap_title_lbl)

	iap_desc_lbl = Label.new()
	iap_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iap_desc_lbl.add_theme_font_size_override("font_size", 16)
	iap_desc_lbl.add_theme_color_override("font_color", Color("#f5ead6"))
	v.add_child(iap_desc_lbl)

	iap_bullet_lbls.clear()
	for _i in range(4):
		var bl := Label.new()
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 16)
		bl.add_theme_color_override("font_color", Color("#ffe9b8"))
		v.add_child(bl)
		iap_bullet_lbls.append(bl)

	iap_status_lbl = Label.new()
	iap_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iap_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iap_status_lbl.add_theme_font_size_override("font_size", 16)
	iap_status_lbl.add_theme_color_override("font_color", Color("#ffb8a8"))
	iap_status_lbl.visible = false
	v.add_child(iap_status_lbl)

	btn_iap_buy = Button.new()
	btn_iap_buy.name = "BtnIapBuy"
	btn_iap_buy.custom_minimum_size = Vector2(0, 46)
	btn_iap_buy.add_theme_font_size_override("font_size", 17)
	btn_iap_buy.pressed.connect(func(): emit_signal("iap_purchase_pressed"))
	v.add_child(btn_iap_buy)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)

	btn_iap_restore = Button.new()
	btn_iap_restore.name = "BtnIapRestore"
	btn_iap_restore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_iap_restore.custom_minimum_size = Vector2(0, 42)
	btn_iap_restore.add_theme_font_size_override("font_size", 16)
	btn_iap_restore.pressed.connect(func(): emit_signal("iap_restore_pressed"))
	row.add_child(btn_iap_restore)

	btn_iap_close = Button.new()
	btn_iap_close.name = "BtnIapClose"
	btn_iap_close.custom_minimum_size = Vector2(120, 42)
	btn_iap_close.add_theme_font_size_override("font_size", 16)
	btn_iap_close.pressed.connect(close_iap)
	row.add_child(btn_iap_close)

func release_all_inputs() -> void:
	for act in ["move_left", "move_right", "move_up", "move_down", "jump", "interact", "whistle"]:
		if InputMap.has_action(act) and Input.is_action_pressed(act):
			Input.action_release(act)

func _is_blocking_overlay_open() -> bool:
	if _external_blocking:
		return true
	if title_panel != null and title_panel.visible:
		return true
	if (pause_backdrop != null and pause_backdrop.visible) or (pause_panel != null and pause_panel.visible):
		return true
	if modal_backdrop != null and modal_backdrop.visible:
		return true
	if (iap_backdrop != null and iap_backdrop.visible) or (iap_panel != null and iap_panel.visible):
		return true
	if end_panel != null and end_panel.visible:
		return true
	return false

func sync_mobile_controls_visibility() -> void:
	var blocked := _is_blocking_overlay_open()
	if blocked and story_card_panel != null and story_card_panel.visible:
		hide_story_card()
	if mobile_pad != null:
		mobile_pad.visible = not blocked
	if interact_btn != null:
		if blocked:
			interact_btn.visible = false
		else:
			interact_btn.visible = (_last_prompt_key != "")

func set_external_blocking(blocked: bool) -> void:
	_external_blocking = blocked
	release_all_inputs()
	sync_mobile_controls_visibility()

func apply_safe_area() -> void:
	if _has_safe_override:
		apply_safe_area_rect(_override_safe_rect, _override_screen_size)
		return
	var safe_rect := DisplayServer.get_display_safe_area()
	var scr_sz := DisplayServer.window_get_size()
	apply_safe_area_rect(safe_rect, scr_sz)

func _apply_safe_area() -> void:
	apply_safe_area()

func apply_safe_area_rect(safe_rect: Rect2i, screen_size: Vector2i) -> void:
	if safe_root == null:
		return
	if screen_size.x > 0 and screen_size.y > 0 and safe_rect.size.x > 0 and safe_rect.size.y > 0:
		_has_safe_override = (safe_rect != DisplayServer.get_display_safe_area() or screen_size != DisplayServer.window_get_size())
		if _has_safe_override:
			_override_safe_rect = safe_rect
			_override_screen_size = screen_size
	var vp := get_viewport()
	var vp_sz := vp.get_visible_rect().size if vp != null else Vector2(1280.0, 720.0)
	if vp_sz.x <= 1.0 or vp_sz.y <= 1.0:
		vp_sz = Vector2(1280.0, 720.0)

	var left_in := 0.0
	var top_in := 0.0
	var right_in := 0.0
	var bottom_in := 0.0
	if screen_size.x > 0 and screen_size.y > 0 and safe_rect.size.x > 0 and safe_rect.size.y > 0:
		var sx := vp_sz.x / float(screen_size.x)
		var sy := vp_sz.y / float(screen_size.y)
		left_in = maxf(0.0, float(safe_rect.position.x) * sx)
		top_in = maxf(0.0, float(safe_rect.position.y) * sy)
		right_in = maxf(0.0, float(screen_size.x - safe_rect.end.x) * sx)
		bottom_in = maxf(0.0, float(screen_size.y - safe_rect.end.y) * sy)

	_safe_insets = [left_in, top_in, right_in, bottom_in]
	safe_root.anchor_left = 0.0
	safe_root.anchor_top = 0.0
	safe_root.anchor_right = 1.0
	safe_root.anchor_bottom = 1.0
	safe_root.offset_left = left_in
	safe_root.offset_top = top_in
	safe_root.offset_right = -right_in
	safe_root.offset_bottom = -bottom_in

	for ctr in [_title_center, _modal_center, _pause_center, _iap_center]:
		if ctr != null:
			ctr.anchor_left = 0.0
			ctr.anchor_top = 0.0
			ctr.anchor_right = 1.0
			ctr.anchor_bottom = 1.0
			ctr.offset_left = left_in
			ctr.offset_top = top_in
			ctr.offset_right = -right_in
			ctr.offset_bottom = -bottom_in

	var safe_w := maxf(200.0, vp_sz.x - left_in - right_in)
	var safe_h := maxf(200.0, vp_sz.y - top_in - bottom_in)
	_last_safe_w = safe_w
	_last_safe_h = safe_h

	_layout_responsive_hud(safe_w, safe_h)

func _place_control_in_safe(ctrl: Control, rect: Rect2) -> void:
	if ctrl == null:
		return
	ctrl.anchor_left = 0.0
	ctrl.anchor_top = 0.0
	ctrl.anchor_right = 0.0
	ctrl.anchor_bottom = 0.0
	ctrl.offset_left = rect.position.x
	ctrl.offset_top = rect.position.y
	ctrl.offset_right = rect.end.x
	ctrl.offset_bottom = rect.end.y
	ctrl.position = rect.position
	ctrl.size = rect.size

func _measure_wrapped_label(lbl: Label, target_w: float, min_h: float = 23.0) -> Vector2:
	if lbl == null:
		return Vector2(target_w, min_h)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(target_w, 0.0)
	lbl.size = Vector2(target_w, 0.0)
	var lc_lbl := lbl.get_line_count()
	var ms := lbl.get_combined_minimum_size()
	var f_h := 0.0
	var pad_x := 10.0
	var pad_y := 6.0
	if lbl.has_theme_stylebox_override("normal"):
		var nst := lbl.get_theme_stylebox("normal")
		if nst != null:
			pad_x = maxf(10.0, nst.content_margin_left + nst.content_margin_right + 4.0)
			pad_y = maxf(6.0, nst.content_margin_top + nst.content_margin_bottom + 4.0)
	if lbl.text != "":
		var fnt := lbl.get_theme_font("font")
		var fs := lbl.get_theme_font_size("font_size")
		if fnt != null and fs > 0:
			var tp := TextParagraph.new()
			tp.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
			tp.width = maxf(1.0, target_w - pad_x)
			tp.add_string(lbl.text, fnt, fs)
			var lc := maxi(lc_lbl, tp.get_line_count())
			if lbl.max_lines_visible > 0:
				lc = mini(lc, lbl.max_lines_visible)
			var line_h := maxf(fnt.get_height(fs), tp.get_size().y / float(maxi(1, tp.get_line_count())))
			var ls := lbl.get_theme_constant("line_spacing")
			f_h = float(lc) * line_h + float(maxi(0, lc - 1) * ls) + pad_y
	return Vector2(target_w, maxf(maxf(ms.y, f_h), min_h))

func _measure_hint_panel(target_w: float, pad_v: int, pad_h: int = 8) -> Vector2:
	if hint_panel == null or hint_lbl == null:
		return Vector2(target_w, 40.0)
	if _hint_margin != null:
		_hint_margin.add_theme_constant_override("margin_top", pad_v)
		_hint_margin.add_theme_constant_override("margin_bottom", pad_v)
		_hint_margin.add_theme_constant_override("margin_left", pad_h)
		_hint_margin.add_theme_constant_override("margin_right", pad_h)
	var inner_w := maxf(80.0, target_w - float(pad_h * 2 + 2))
	var lsz := _measure_wrapped_label(hint_lbl, inner_w, 23.0)
	hint_lbl.custom_minimum_size = lsz
	hint_panel.custom_minimum_size = Vector2(target_w, 0.0)
	hint_panel.reset_size()
	var ms := hint_panel.get_combined_minimum_size()
	return Vector2(target_w, maxf(ms.y, lsz.y + float(pad_v * 2) + 2.0))

func _fits_without_overlap(cand: Rect2, placed: Array[Rect2], safe_w: float, safe_h: float) -> bool:
	if cand.position.x < 4.0 or cand.position.y < 4.0:
		return false
	if cand.end.x > safe_w - 4.0 or cand.end.y > safe_h - 4.0:
		return false
	for r in placed:
		if cand.intersects(r.grow(2.0)):
			return false
	return true

func _total_overlap_area(cand: Rect2, placed: Array[Rect2], safe_w: float, safe_h: float) -> float:
	var penalty := 0.0
	if cand.position.x < 4.0:
		penalty += (4.0 - cand.position.x) * maxf(1.0, cand.size.y) * 10.0
	if cand.position.y < 4.0:
		penalty += (4.0 - cand.position.y) * maxf(1.0, cand.size.x) * 10.0
	if cand.end.x > safe_w - 4.0:
		penalty += (cand.end.x - (safe_w - 4.0)) * maxf(1.0, cand.size.y) * 10.0
	if cand.end.y > safe_h - 4.0:
		penalty += (cand.end.y - (safe_h - 4.0)) * maxf(1.0, cand.size.x) * 10.0
	for r in placed:
		var inter := cand.intersection(r)
		if inter.size.x > 0.0 and inter.size.y > 0.0:
			penalty += inter.size.x * inter.size.y
	return penalty

func _scan_free_hud_rect(placed: Array[Rect2], safe_w: float, safe_h: float, widths: Array[float], anchor_xs: Array[float], y_start: float, measure_fn: Callable, y_step: int = 6) -> Dictionary:
	var best_rect := Rect2()
	var best_pen := INF
	var tried_w: Dictionary = {}
	var step_y := maxi(2, y_step)
	for raw_w in widths:
		var w := clampf(raw_w, 160.0, safe_w - 16.0)
		var w_key := int(round(w))
		if tried_w.has(w_key):
			continue
		tried_w[w_key] = true
		var sz: Vector2 = measure_fn.call(w)
		var xs: Array[float] = []
		for ax in anchor_xs:
			var cx := clampf(ax, 6.0, maxf(6.0, safe_w - sz.x - 6.0))
			if not xs.has(cx):
				xs.append(cx)
		var cx_mid := clampf((safe_w - sz.x) * 0.5, 6.0, maxf(6.0, safe_w - sz.x - 6.0))
		if not xs.has(cx_mid):
			xs.append(cx_mid)
		var gx := 8.0
		while gx <= safe_w - sz.x - 6.0:
			if not xs.has(gx):
				xs.append(gx)
			gx += 16.0
		var y_min := int(maxf(6.0, y_start))
		var y_max := int(maxf(float(y_min), safe_h - sz.y - 6.0))
		for sy_i in range(y_min, y_max + 1, step_y):
			for sx in xs:
				var sc_rect := Rect2(Vector2(sx, float(sy_i)), sz)
				if _fits_without_overlap(sc_rect, placed, safe_w, safe_h):
					return {"found": true, "rect": sc_rect}
				var pen := _total_overlap_area(sc_rect, placed, safe_w, safe_h)
				if pen < best_pen:
					best_pen = pen
					best_rect = sc_rect
	return {"found": false, "rect": best_rect}

func _layout_scrollable_modal(panel: PanelContainer, margin_c: MarginContainer, scroll_c: ScrollContainer, vbox_c: VBoxContainer, target_w: float, safe_w: float, safe_h: float, tight_h: bool, primary_btn: Button) -> void:
	if panel == null or margin_c == null or scroll_c == null or vbox_c == null:
		return
	var pad := 10 if tight_h else 22
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin_c.add_theme_constant_override(k, pad)
	vbox_c.add_theme_constant_override("separation", 4 if tight_h else 10)
	var btn_h := 34.0 if tight_h else 42.0
	for c in vbox_c.get_children():
		if c is Button:
			var b := c as Button
			b.custom_minimum_size.y = (36.0 if tight_h else 46.0) if b == primary_btn else btn_h
		elif c is BoxContainer:
			for sub in c.get_children():
				if sub is Button:
					(sub as Button).custom_minimum_size.y = btn_h

	var panel_w := minf(target_w, safe_w - 16.0)
	var inner_w := maxf(120.0, panel_w - float(pad * 2) - 2.0)
	for c in vbox_c.get_children():
		if c is Label:
			var l := c as Label
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
				l.custom_minimum_size = _measure_wrapped_label(l, inner_w, 23.0)
				l.size = l.custom_minimum_size

	scroll_c.custom_minimum_size = Vector2(inner_w, 0.0)
	vbox_c.custom_minimum_size = Vector2(inner_w, 0.0)
	vbox_c.reset_size()
	var content_h := vbox_c.get_combined_minimum_size().y
	var max_panel_h := maxf(140.0, safe_h - 16.0)
	var max_scroll_h := maxf(80.0, max_panel_h - float(pad * 2) - 4.0)
	var scroll_h := minf(content_h, max_scroll_h)
	scroll_c.custom_minimum_size = Vector2(inner_w, scroll_h)

	panel.custom_minimum_size = Vector2(panel_w, 0.0)
	panel.reset_size()
	var p_sz := panel.get_combined_minimum_size()
	p_sz.x = minf(panel_w, safe_w - 16.0)
	p_sz.y = minf(p_sz.y, max_panel_h)
	panel.size = p_sz

func _layout_responsive_hud(safe_w: float, safe_h: float) -> void:
	if _in_layout or safe_root == null:
		return
	_in_layout = true

	var win_sz := DisplayServer.window_get_size()
	var is_portrait_win := (win_sz.y > win_sz.x and win_sz.x > 0) or (safe_h > safe_w)
	var tight_h := safe_h < 460.0
	var compact := safe_w < 700.0 or tight_h or is_portrait_win

	_layout_touch_controls(safe_w, safe_h)

	var pad_scale := 1.35 if (is_portrait_win and safe_w >= 900.0) else 1.0
	var btn_sz := 76.0 * pad_scale
	var pad_margin_b := 12.0 if tight_h else 22.0
	var pad_margin_x := 14.0 if safe_w < 460.0 else 20.0
	var pad_y := safe_h - pad_margin_b - btn_sz
	var step := (90.0 if safe_w >= 410.0 else 80.0) * pad_scale
	var right_x := safe_w - pad_margin_x - btn_sz
	var left_pad_rect := Rect2(Vector2(pad_margin_x, pad_y), Vector2(step + btn_sz, btn_sz))
	var right_pad_rect := Rect2(Vector2(right_x - step, pad_y), Vector2(step + btn_sz, btn_sz))

	var ib_h := 40.0 if tight_h else 46.0
	var ib_margin_r := 14.0 if compact else 22.0
	var ib_base_w := 220.0 if compact else 240.0
	var ib_max_w := maxf(180.0, safe_w - ib_margin_r * 2.0)
	var ib_w := minf(ib_base_w, ib_max_w)
	if interact_btn != null:
		interact_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
		interact_btn.custom_minimum_size = Vector2(0.0, ib_h)
		interact_btn.reset_size()
		var ib_min := interact_btn.get_combined_minimum_size()
		if ib_min.x > ib_max_w:
			interact_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ib_w = ib_max_w
			interact_btn.custom_minimum_size = Vector2(ib_w, ib_h)
			interact_btn.size = Vector2(ib_w, ib_h)
			interact_btn.reset_size()
			ib_h = maxf(ib_h, interact_btn.get_combined_minimum_size().y)
		else:
			ib_w = clampf(maxf(ib_base_w, ib_min.x), 180.0, ib_max_w)
	var ib_gap_pad := 8.0 if tight_h else 16.0
	var ib_bottom := pad_y - ib_gap_pad
	var ib_top := ib_bottom - ib_h
	var interact_rect := Rect2(Vector2(safe_w - ib_margin_r - ib_w, ib_top), Vector2(ib_w, ib_h))
	if interact_btn != null:
		interact_btn.anchor_left = 1.0
		interact_btn.anchor_right = 1.0
		interact_btn.anchor_top = 1.0
		interact_btn.anchor_bottom = 1.0
		interact_btn.custom_minimum_size = Vector2(ib_w, ib_h)
		interact_btn.offset_right = -ib_margin_r
		interact_btn.offset_left = -(ib_margin_r + ib_w)
		interact_btn.offset_bottom = ib_bottom - safe_h
		interact_btn.offset_top = ib_top - safe_h
		interact_btn.position = interact_rect.position
		interact_btn.size = interact_rect.size

	if _hud_margin != null:
		var hm_h := 6 if tight_h else (8 if compact else 10)
		var hm_v := 4 if tight_h else (8 if compact else 10)
		_hud_margin.add_theme_constant_override("margin_left", hm_h)
		_hud_margin.add_theme_constant_override("margin_right", hm_h)
		_hud_margin.add_theme_constant_override("margin_top", hm_v)
		_hud_margin.add_theme_constant_override("margin_bottom", hm_v)
	if _hud_vbox != null:
		_hud_vbox.add_theme_constant_override("separation", 1 if tight_h else (3 if compact else 5))

	if chap_lbl != null and mission_lbl != null:
		if compact:
			var max_lbl_w := minf(260.0, safe_w - 52.0)
			var chap_w := minf(175.0, maxf(100.0, max_lbl_w - 86.0)) if (amber_lbl != null and amber_lbl.visible) else max_lbl_w
			chap_lbl.custom_minimum_size = _measure_wrapped_label(chap_lbl, chap_w, 23.0)
			mission_lbl.custom_minimum_size = _measure_wrapped_label(mission_lbl, max_lbl_w, 23.0)
			if knockout_lbl != null and knockout_lbl.visible:
				knockout_lbl.custom_minimum_size = _measure_wrapped_label(knockout_lbl, max_lbl_w, 23.0)
			elif knockout_lbl != null:
				knockout_lbl.custom_minimum_size = Vector2.ZERO
		else:
			chap_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			mission_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			chap_lbl.custom_minimum_size = Vector2.ZERO
			mission_lbl.custom_minimum_size = Vector2.ZERO
			if knockout_lbl != null:
				knockout_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
				knockout_lbl.custom_minimum_size = Vector2.ZERO
	if prog_bar != null:
		prog_bar.custom_minimum_size = Vector2(minf(210.0, safe_w - 56.0) if compact else 210.0, 6.0 if tight_h else 8.0)
	if warmth_bar != null and bond_bar != null:
		var vit_w := minf(96.0, maxf(48.0, (safe_w - 130.0) * 0.5)) if compact else 96.0
		warmth_bar.custom_minimum_size.x = vit_w
		bond_bar.custom_minimum_size.x = vit_w

	var hud_pos := Vector2(12.0, 8.0) if compact else Vector2(18.0, 16.0)
	var hud_rect := Rect2(hud_pos, Vector2(260.0, 100.0))
	if hud_panel != null:
		var max_hud_w := safe_w - hud_pos.x * 2.0
		hud_panel.position = hud_pos
		hud_panel.custom_minimum_size = Vector2.ZERO
		hud_panel.reset_size()
		var hud_sz := hud_panel.get_combined_minimum_size()
		hud_sz.x = minf(hud_sz.x, max_hud_w)
		hud_panel.size = hud_sz
		hud_panel.reset_size()
		hud_sz = hud_panel.get_combined_minimum_size()
		hud_sz.x = minf(hud_sz.x, max_hud_w)
		hud_panel.size = hud_sz
		hud_rect = Rect2(hud_pos, hud_sz)

	var tr_margin_r := 12.0 if compact else 16.0
	var tr_rect := Rect2(Vector2(safe_w - tr_margin_r - 302.0, hud_pos.y), Vector2(302.0, 44.0))
	if top_right_box != null:
		var ultra_compact := safe_w < 540.0
		top_right_box.add_theme_constant_override("separation", 2 if ultra_compact else 6)
		var roomy := safe_w >= 900.0
		for b in [btn_atlas, btn_journal]:
			if b != null:
				var cm := Vector4(8, 4, 8, 4) if not roomy else Vector4(12, 6, 12, 6)
				b.add_theme_stylebox_override("normal", LBStyle.sb(LBStyle.UI + "btn_paper.png", 20.0, cm))
				b.icon = LBStyle.icon("map" if b == btn_atlas else "journal") if roomy else null
		top_right_box.reset_size()
		var tr_sz := top_right_box.get_combined_minimum_size()
		var tr_w := minf(tr_sz.x, safe_w - tr_margin_r * 2.0)
		var tr_h := maxf(tr_sz.y, 44.0)
		var tr_top := hud_pos.y
		if (safe_w - tr_margin_r - tr_w) < (hud_rect.end.x + 10.0):
			tr_top = hud_rect.end.y + 8.0
		top_right_box.anchor_left = 1.0
		top_right_box.anchor_right = 1.0
		top_right_box.offset_right = -tr_margin_r
		top_right_box.offset_left = -(tr_w + tr_margin_r)
		top_right_box.offset_top = tr_top
		top_right_box.offset_bottom = tr_top + tr_h
		tr_rect = Rect2(Vector2(safe_w - tr_margin_r - tr_w, tr_top), Vector2(tr_w, tr_h))

	var top_cluster_bottom := maxf(hud_rect.end.y, tr_rect.end.y)
	var wg_rect := Rect2(Vector2((safe_w - 280.0) * 0.5, hud_pos.y), Vector2(280.0, 41.0))
	if wind_gauge != null:
		var wg_w := minf(280.0, safe_w - 28.0)
		if wind_lbl != null:
			wind_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			wind_lbl.custom_minimum_size.x = maxf(80.0, wg_w - 18.0)
		wind_gauge.custom_minimum_size = Vector2(wg_w, 0.0)
		wind_gauge.reset_size()
		var wg_sz := wind_gauge.get_combined_minimum_size()
		wg_w = clampf(wg_sz.x, minf(280.0, safe_w - 28.0), safe_w - 28.0)
		var wg_h := maxf(41.0, wg_sz.y)
		var cand_a := Rect2(Vector2((safe_w - wg_w) * 0.5, hud_pos.y), Vector2(wg_w, wg_h))
		var cand_b := Rect2(Vector2(safe_w - tr_margin_r - wg_w, tr_rect.end.y + 6.0), Vector2(wg_w, wg_h))
		var cand_c := Rect2(Vector2((safe_w - wg_w) * 0.5, top_cluster_bottom + 8.0), Vector2(wg_w, wg_h))
		var chosen := cand_c
		if not cand_a.intersects(hud_rect.grow(6.0)) and not cand_a.intersects(tr_rect.grow(6.0)):
			chosen = cand_a
		elif cand_b.position.x >= 12.0 and not cand_b.intersects(hud_rect.grow(6.0)) and not cand_b.intersects(tr_rect.grow(6.0)):
			chosen = cand_b
		wg_rect = chosen
		_place_control_in_safe(wind_gauge, wg_rect)
		if wind_gauge.visible:
			top_cluster_bottom = maxf(top_cluster_bottom, wg_rect.end.y)

	var placed: Array[Rect2] = [hud_rect, tr_rect, left_pad_rect, right_pad_rect, interact_rect]
	if wind_gauge != null and wind_gauge.visible:
		placed.append(wg_rect)

	var right_pocket_x0 := hud_rect.end.x + 10.0
	var right_pocket_w := safe_w - 12.0 - right_pocket_x0
	var right_pocket_y0 := (wg_rect.end.y if (wind_gauge != null and wind_gauge.visible) else tr_rect.end.y) + 6.0
	var bot_x0 := left_pad_rect.end.x + 3.0
	var bot_x1 := right_pad_rect.position.x - 3.0
	var bot_w := bot_x1 - bot_x0
	var bot_y_top := maxf(pad_y, interact_rect.end.y + 3.0)
	var mid_left_max_w := maxf(160.0, interact_rect.position.x - 20.0)
	var scan_anchors: Array[float] = [12.0, right_pocket_x0, bot_x0]

	var scan_y_step := 2 if tight_h else 6
	var mid_band_widths: Array[float] = [minf(580.0, safe_w - 24.0), minf(520.0, safe_w - 24.0), 460.0, 400.0, 380.0]

	# 1. Place caption_lbl without intersecting pads, interact_btn, or top cluster
	var cap_rect := Rect2()
	if caption_lbl != null:
		caption_lbl.max_lines_visible = -1
		caption_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		caption_lbl.add_theme_font_size_override("font_size", LBStyle.ts(16 if (tight_h or compact) else 18))
		var cap_cands: Array[Rect2] = []
		if safe_w >= 960.0 and not tight_h:
			var cw := minf(560.0, safe_w - 420.0)
			var csz := _measure_wrapped_label(caption_lbl, cw, 28.0)
			cap_cands.append(Rect2(Vector2((safe_w - cw) * 0.5, safe_h - 18.0 - csz.y), csz))
		if bot_w >= 190.0:
			var cw_bot := minf(420.0, bot_w)
			var csz_bot := _measure_wrapped_label(caption_lbl, cw_bot, 24.0)
			cap_cands.append(Rect2(Vector2(bot_x0 + (bot_w - cw_bot) * 0.5, maxf(bot_y_top, safe_h - 8.0 - csz_bot.y)), csz_bot))
			cap_cands.append(Rect2(Vector2(bot_x0 + (bot_w - cw_bot) * 0.5, bot_y_top), csz_bot))
		var lp_w := interact_rect.position.x - 22.0
		if tight_h and right_pocket_w >= 200.0:
			for raw_rw in [right_pocket_w, 280.0, 240.0]:
				if raw_rw >= 190.0 and raw_rw <= right_pocket_w + 1.0:
					var csz_r := _measure_wrapped_label(caption_lbl, raw_rw, 24.0)
					cap_cands.append(Rect2(Vector2(right_pocket_x0, right_pocket_y0), csz_r))
					cap_cands.append(Rect2(Vector2(right_pocket_x0, interact_rect.position.y - 6.0 - csz_r.y), csz_r))
		for raw_lpw in [minf(hud_rect.size.x, mid_left_max_w), minf(400.0, lp_w), minf(340.0, mid_left_max_w), 280.0, 240.0]:
			if raw_lpw >= 190.0 and raw_lpw <= mid_left_max_w + 1.0:
				var lpsz := _measure_wrapped_label(caption_lbl, raw_lpw, 24.0)
				cap_cands.append(Rect2(Vector2(12.0, pad_y - 6.0 - lpsz.y), lpsz))
				cap_cands.append(Rect2(Vector2(12.0, hud_rect.end.y + 6.0), lpsz))
		if right_pocket_w >= 200.0 and not tight_h:
			for raw_rw in [right_pocket_w, 280.0, 240.0]:
				if raw_rw >= 190.0 and raw_rw <= right_pocket_w + 1.0:
					var csz_r := _measure_wrapped_label(caption_lbl, raw_rw, 24.0)
					cap_cands.append(Rect2(Vector2(right_pocket_x0, right_pocket_y0), csz_r))
					cap_cands.append(Rect2(Vector2(right_pocket_x0, interact_rect.position.y - 6.0 - csz_r.y), csz_r))
		for mb_w in mid_band_widths:
			if mb_w >= 190.0 and mb_w <= safe_w - 20.0:
				var csz_mb := _measure_wrapped_label(caption_lbl, mb_w, 24.0)
				cap_cands.append(Rect2(Vector2((safe_w - mb_w) * 0.5, top_cluster_bottom + 4.0), csz_mb))
				cap_cands.append(Rect2(Vector2(12.0, hud_rect.end.y + 4.0), csz_mb))
		var cw2 := minf(560.0, safe_w - 28.0)
		var csz2 := _measure_wrapped_label(caption_lbl, cw2, 24.0)
		cap_cands.append(Rect2(Vector2((safe_w - cw2) * 0.5, interact_rect.position.y - 8.0 - csz2.y), csz2))
		cap_rect = cap_cands[0]
		var found_c := false
		for cand in cap_cands:
			if _fits_without_overlap(cand, placed, safe_w, safe_h):
				cap_rect = cand
				found_c = true
				break
		if not found_c:
			var cap_widths: Array[float] = [bot_w, mid_left_max_w, right_pocket_w, 300.0, 260.0, 220.0, 190.0]
			for mb_w in mid_band_widths:
				cap_widths.append(mb_w)
			var scan_c := _scan_free_hud_rect(placed, safe_w, safe_h, cap_widths, scan_anchors, hud_pos.y, func(w: float) -> Vector2: return _measure_wrapped_label(caption_lbl, w, 24.0), scan_y_step)
			if bool(scan_c["found"]):
				cap_rect = scan_c["rect"]
				found_c = true
			elif tight_h:
				var fb_best := Rect2()
				var fb_pen := INF
				for cap_lines in [3, 2]:
					caption_lbl.max_lines_visible = cap_lines
					caption_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
					var fb_scan := _scan_free_hud_rect(placed, safe_w, safe_h, cap_widths, scan_anchors, hud_pos.y, func(w: float) -> Vector2: return _measure_wrapped_label(caption_lbl, w, 24.0), scan_y_step)
					if bool(fb_scan["found"]):
						cap_rect = fb_scan["rect"]
						found_c = true
						break
					var fb_rect: Rect2 = fb_scan["rect"]
					if fb_rect.size.x > 0.0:
						var p := _total_overlap_area(fb_rect, placed, safe_w, safe_h)
						if p < fb_pen:
							fb_pen = p
							fb_best = fb_rect
				if not found_c:
					var best_c: Rect2 = cap_cands[0]
					var best_c_pen := _total_overlap_area(best_c, placed, safe_w, safe_h)
					for cand in cap_cands:
						var p := _total_overlap_area(cand, placed, safe_w, safe_h)
						if p < best_c_pen:
							best_c_pen = p
							best_c = cand
					var sc_rect: Rect2 = scan_c["rect"]
					if sc_rect.size.x > 0.0 and _total_overlap_area(sc_rect, placed, safe_w, safe_h) < best_c_pen:
						best_c = sc_rect
						best_c_pen = _total_overlap_area(sc_rect, placed, safe_w, safe_h)
					if fb_best.size.x > 0.0 and fb_pen < best_c_pen:
						best_c = fb_best
					else:
						caption_lbl.max_lines_visible = -1
						caption_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
					cap_rect = best_c
			else:
				var best_c: Rect2 = cap_cands[0]
				var best_c_pen := _total_overlap_area(best_c, placed, safe_w, safe_h)
				for cand in cap_cands:
					var p := _total_overlap_area(cand, placed, safe_w, safe_h)
					if p < best_c_pen:
						best_c_pen = p
						best_c = cand
				var sc_rect: Rect2 = scan_c["rect"]
				if sc_rect.size.x > 0.0 and _total_overlap_area(sc_rect, placed, safe_w, safe_h) < best_c_pen:
					best_c = sc_rect
				cap_rect = best_c
		_measure_wrapped_label(caption_lbl, cap_rect.size.x, 24.0)
		_place_control_in_safe(caption_lbl, cap_rect)
		placed.append(cap_rect)

	# 2. Place toast_lbl without overlap
	var toast_rect := Rect2()
	if toast_lbl != null:
		toast_lbl.max_lines_visible = -1
		toast_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		var t_cands: Array[Rect2] = []
		var tw_wide := minf(520.0, safe_w - 28.0)
		var tsz_wide := _measure_wrapped_label(toast_lbl, tw_wide, 23.0)
		if not tight_h:
			t_cands.append(Rect2(Vector2((safe_w - tw_wide) * 0.5, top_cluster_bottom + 8.0), tsz_wide))
		if right_pocket_w >= 190.0:
			for raw_rw in [right_pocket_w, 280.0, 240.0, 200.0]:
				if raw_rw >= 190.0 and raw_rw <= right_pocket_w + 1.0:
					var tsz_r := _measure_wrapped_label(toast_lbl, raw_rw, 23.0)
					t_cands.append(Rect2(Vector2(right_pocket_x0, right_pocket_y0), tsz_r))
		var left_w := minf(hud_rect.size.x, mid_left_max_w)
		for raw_lw in [minf(340.0, mid_left_max_w), left_w, 260.0, 220.0]:
			if raw_lw >= 180.0 and raw_lw <= mid_left_max_w + 1.0:
				var tsz_l := _measure_wrapped_label(toast_lbl, raw_lw, 23.0)
				t_cands.append(Rect2(Vector2(12.0, hud_rect.end.y + 6.0), tsz_l))
				t_cands.append(Rect2(Vector2(12.0, pad_y - 6.0 - tsz_l.y), tsz_l))
		for mb_w in mid_band_widths:
			if mb_w >= 190.0 and mb_w <= safe_w - 20.0:
				var tsz_mb := _measure_wrapped_label(toast_lbl, mb_w, 23.0)
				t_cands.append(Rect2(Vector2((safe_w - mb_w) * 0.5, top_cluster_bottom + 4.0), tsz_mb))
				t_cands.append(Rect2(Vector2(12.0, hud_rect.end.y + 4.0), tsz_mb))
		if bot_w >= 190.0:
			var tw_bot := minf(360.0, bot_w)
			var tsz_bot := _measure_wrapped_label(toast_lbl, tw_bot, 23.0)
			t_cands.append(Rect2(Vector2(bot_x0 + (bot_w - tw_bot) * 0.5, bot_y_top), tsz_bot))
		t_cands.append(Rect2(Vector2((safe_w - tw_wide) * 0.5, top_cluster_bottom + 6.0), tsz_wide))
		toast_rect = t_cands[0]
		var found_t := false
		for cand in t_cands:
			if _fits_without_overlap(cand, placed, safe_w, safe_h):
				toast_rect = cand
				found_t = true
				break
		if not found_t:
			var toast_widths: Array[float] = [right_pocket_w, mid_left_max_w, bot_w, tw_wide, 280.0, 240.0, 200.0]
			for mb_w in mid_band_widths:
				toast_widths.append(mb_w)
			var scan_t := _scan_free_hud_rect(placed, safe_w, safe_h, toast_widths, scan_anchors, hud_pos.y, func(w: float) -> Vector2: return _measure_wrapped_label(toast_lbl, w, 23.0), scan_y_step)
			if bool(scan_t["found"]):
				toast_rect = scan_t["rect"]
				found_t = true
			elif tight_h:
				var fb_best_t := Rect2()
				var fb_pen_t := INF
				for toast_lines in [3, 2]:
					toast_lbl.max_lines_visible = toast_lines
					toast_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
					var fb_scan_t := _scan_free_hud_rect(placed, safe_w, safe_h, toast_widths, scan_anchors, hud_pos.y, func(w: float) -> Vector2: return _measure_wrapped_label(toast_lbl, w, 23.0), scan_y_step)
					if bool(fb_scan_t["found"]):
						toast_rect = fb_scan_t["rect"]
						found_t = true
						break
					var fb_rect_t: Rect2 = fb_scan_t["rect"]
					if fb_rect_t.size.x > 0.0:
						var p := _total_overlap_area(fb_rect_t, placed, safe_w, safe_h)
						if p < fb_pen_t:
							fb_pen_t = p
							fb_best_t = fb_rect_t
				if not found_t:
					var best_t: Rect2 = t_cands[0]
					var best_t_pen := _total_overlap_area(best_t, placed, safe_w, safe_h)
					for cand in t_cands:
						var p := _total_overlap_area(cand, placed, safe_w, safe_h)
						if p < best_t_pen:
							best_t_pen = p
							best_t = cand
					var sc_t: Rect2 = scan_t["rect"]
					if sc_t.size.x > 0.0 and _total_overlap_area(sc_t, placed, safe_w, safe_h) < best_t_pen:
						best_t = sc_t
						best_t_pen = _total_overlap_area(sc_t, placed, safe_w, safe_h)
					if fb_best_t.size.x > 0.0 and fb_pen_t < best_t_pen:
						best_t = fb_best_t
					else:
						toast_lbl.max_lines_visible = -1
						toast_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
					toast_rect = best_t
			else:
				var best_t: Rect2 = t_cands[0]
				var best_t_pen := _total_overlap_area(best_t, placed, safe_w, safe_h)
				for cand in t_cands:
					var p := _total_overlap_area(cand, placed, safe_w, safe_h)
					if p < best_t_pen:
						best_t_pen = p
						best_t = cand
				var sc_t: Rect2 = scan_t["rect"]
				if sc_t.size.x > 0.0 and _total_overlap_area(sc_t, placed, safe_w, safe_h) < best_t_pen:
					best_t = sc_t
				toast_rect = best_t
		_measure_wrapped_label(toast_lbl, toast_rect.size.x, 23.0)
		_place_control_in_safe(toast_lbl, toast_rect)
		placed.append(toast_rect)

	# 3. Place hint_panel sequentially without overlapping toast_lbl, caption_lbl, hud_panel, etc.
	if hint_panel != null:
		var hint_pad_v := 3 if tight_h else 8
		var hint_pad_h := 6 if tight_h else 8
		var h_cands: Array[Rect2] = []
		var hw_wide := minf(560.0, safe_w - 28.0)
		var hsz_wide := _measure_hint_panel(hw_wide, hint_pad_v, hint_pad_h)
		if not tight_h:
			h_cands.append(Rect2(Vector2((safe_w - hw_wide) * 0.5, toast_rect.end.y + 8.0), hsz_wide))
			h_cands.append(Rect2(Vector2((safe_w - hw_wide) * 0.5, top_cluster_bottom + 8.0), hsz_wide))
		if right_pocket_w >= 190.0:
			for raw_rw in [right_pocket_w, 280.0, 240.0, 200.0]:
				if raw_rw >= 190.0 and raw_rw <= right_pocket_w + 1.0:
					var hsz_r := _measure_hint_panel(raw_rw, hint_pad_v, hint_pad_h)
					h_cands.append(Rect2(Vector2(right_pocket_x0, right_pocket_y0), hsz_r))
					h_cands.append(Rect2(Vector2(right_pocket_x0, toast_rect.end.y + 6.0), hsz_r))
					h_cands.append(Rect2(Vector2(right_pocket_x0, interact_rect.position.y - 6.0 - hsz_r.y), hsz_r))
		var left_hw := minf(380.0, mid_left_max_w)
		for raw_lw in [left_hw, minf(340.0, mid_left_max_w), 260.0, 220.0]:
			if raw_lw >= 190.0 and raw_lw <= mid_left_max_w + 1.0:
				var hsz_l := _measure_hint_panel(raw_lw, hint_pad_v, hint_pad_h)
				h_cands.append(Rect2(Vector2(12.0, hud_rect.end.y + 6.0), hsz_l))
				h_cands.append(Rect2(Vector2(12.0, toast_rect.end.y + 6.0), hsz_l))
				h_cands.append(Rect2(Vector2(12.0, pad_y - 6.0 - hsz_l.y), hsz_l))
		if bot_w >= 190.0:
			var hw_bot := minf(360.0, bot_w)
			var hsz_bot := _measure_hint_panel(hw_bot, hint_pad_v, hint_pad_h)
			h_cands.append(Rect2(Vector2(bot_x0 + (bot_w - hw_bot) * 0.5, bot_y_top), hsz_bot))
		h_cands.append(Rect2(Vector2((safe_w - hw_wide) * 0.5, top_cluster_bottom + 6.0), hsz_wide))
		var hint_rect := h_cands[0]
		var found_h := false
		for cand in h_cands:
			if _fits_without_overlap(cand, placed, safe_w, safe_h):
				hint_rect = cand
				found_h = true
				break
		if not found_h:
			var scan_h := _scan_free_hud_rect(placed, safe_w, safe_h, [right_pocket_w, mid_left_max_w, bot_w, hw_wide, 280.0, 240.0, 200.0, 180.0], scan_anchors, hud_pos.y, func(w: float) -> Vector2: return _measure_hint_panel(w, hint_pad_v, hint_pad_h), scan_y_step)
			if bool(scan_h["found"]):
				hint_rect = scan_h["rect"]
				found_h = true
			else:
				var best_h: Rect2 = h_cands[0]
				var best_h_pen := _total_overlap_area(best_h, placed, safe_w, safe_h)
				for cand in h_cands:
					var p := _total_overlap_area(cand, placed, safe_w, safe_h)
					if p < best_h_pen:
						best_h_pen = p
						best_h = cand
				var sc_h: Rect2 = scan_h["rect"]
				if sc_h.size.x > 0.0 and _total_overlap_area(sc_h, placed, safe_w, safe_h) < best_h_pen:
					best_h = sc_h
				hint_rect = best_h
		_measure_hint_panel(hint_rect.size.x, hint_pad_v, hint_pad_h)
		_place_control_in_safe(hint_panel, hint_rect)
		placed.append(hint_rect)

	# 3b. Place story_card_panel when visible without overlapping any active HUD element
	if story_card_panel != null and story_card_panel.visible:
		var sc_w := minf(520.0, safe_w - 28.0)
		var sc_text_w := maxf(140.0, sc_w - 116.0)
		if story_card_title != null:
			story_card_title.custom_minimum_size = _measure_wrapped_label(story_card_title, sc_text_w, 22.0)
		if story_card_body != null:
			story_card_body.custom_minimum_size = _measure_wrapped_label(story_card_body, sc_text_w, 22.0)
		story_card_panel.custom_minimum_size = Vector2(sc_w, 0.0)
		story_card_panel.reset_size()
		var sc_sz := story_card_panel.get_combined_minimum_size()
		sc_sz.x = minf(sc_w, safe_w - 16.0)
		var sc_cands: Array[Rect2] = [
			Rect2(Vector2((safe_w - sc_sz.x) * 0.5, top_cluster_bottom + 10.0), sc_sz),
			Rect2(Vector2((safe_w - sc_sz.x) * 0.5, interact_rect.position.y - 12.0 - sc_sz.y), sc_sz),
			Rect2(Vector2(14.0, hud_rect.end.y + 10.0), sc_sz),
		]
		var sc_rect := sc_cands[0]
		var found_sc := false
		for cand in sc_cands:
			if _fits_without_overlap(cand, placed, safe_w, safe_h):
				sc_rect = cand
				found_sc = true
				break
		if not found_sc:
			var scan_sc := _scan_free_hud_rect(placed, safe_w, safe_h, [sc_w, 420.0, 340.0, 280.0], scan_anchors, hud_pos.y, func(_w: float) -> Vector2: return sc_sz, scan_y_step)
			if bool(scan_sc["found"]):
				sc_rect = scan_sc["rect"]
		sc_rect.position.x = clampf(sc_rect.position.x, 8.0, maxf(8.0, safe_w - sc_rect.size.x - 8.0))
		sc_rect.position.y = clampf(sc_rect.position.y, 8.0, maxf(8.0, safe_h - sc_rect.size.y - 8.0))
		_place_control_in_safe(story_card_panel, sc_rect)

	# 4. Clamp title_panel, end_panel & modals inside safe_root
	if _title_vbox != null:
		var title_inner_w := maxf(240.0, minf(560.0, safe_w - 24.0))
		_layout_title_journal(safe_w, safe_h, tight_h)
		if title_btn_difficulty != null:
			title_btn_difficulty.custom_minimum_size = Vector2(minf(260.0, title_inner_w), 36.0 if tight_h else 44.0)
		if title_diff_desc_lbl != null:
			var td_w := minf(300.0, title_inner_w)
			title_diff_desc_lbl.custom_minimum_size = _measure_wrapped_label(title_diff_desc_lbl, td_w, 23.0)
		if _title_settings_panel != null and _title_settings_panel.visible:
			_layout_title_settings.call_deferred()

	if end_panel != null:
		var end_w := minf(520.0, safe_w - 16.0)
		var epad := 10 if tight_h else 18
		if _end_margin != null:
			for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
				_end_margin.add_theme_constant_override(k, epad)
		if _end_vbox != null:
			_end_vbox.add_theme_constant_override("separation", 5 if tight_h else 10)
		var ew := maxf(120.0, end_w - float(epad * 2) - 4.0)
		for el in [end_stars_lbl, end_lbl, end_stats_lbl]:
			if el != null:
				if el.visible and el.text != "":
					el.custom_minimum_size = _measure_wrapped_label(el, ew, 23.0)
				else:
					el.custom_minimum_size = Vector2.ZERO
		if end_letter_lbl != null:
			if end_letter_panel != null and end_letter_panel.visible and end_letter_lbl.text != "":
				end_letter_lbl.custom_minimum_size = _measure_wrapped_label(end_letter_lbl, ew - 28.0, 30.0)
			else:
				end_letter_lbl.custom_minimum_size = Vector2.ZERO
		if _end_scroll != null and _end_vbox != null:
			_end_scroll.custom_minimum_size = Vector2(ew, 0.0)
			_end_vbox.custom_minimum_size = Vector2(ew, 0.0)
			_end_vbox.reset_size()
			var max_end_h := maxf(140.0, safe_h - 16.0)
			var max_scroll_h := maxf(80.0, max_end_h - float(epad * 2) - 4.0)
			_end_scroll.custom_minimum_size = Vector2(ew, minf(_end_vbox.get_combined_minimum_size().y, max_scroll_h))
		end_panel.custom_minimum_size = Vector2(end_w, 0.0)
		end_panel.reset_size()
		var end_sz := end_panel.get_combined_minimum_size()
		end_sz.x = minf(end_w, safe_w - 16.0)
		end_sz.y = minf(end_sz.y, safe_h - 16.0)
		var end_x := (safe_w - end_sz.x) * 0.5
		var end_y := clampf(safe_h * 0.52, 8.0, maxf(8.0, safe_h - end_sz.y - 8.0))
		_place_control_in_safe(end_panel, Rect2(Vector2(end_x, end_y), end_sz))

	_layout_scrollable_modal(iap_panel, _iap_margin, _iap_scroll, _iap_vbox, 560.0, safe_w, safe_h, tight_h, btn_iap_buy)
	_layout_scrollable_modal(pause_panel, _pause_margin, _pause_scroll, _pause_vbox, 420.0, safe_w, safe_h, tight_h, btn_pause_resume)
	if _modal_card != null:
		_modal_card.custom_minimum_size = Vector2(minf(620.0, safe_w - 16.0), minf(440.0, safe_h - 16.0))
		_modal_card.size = _modal_card.custom_minimum_size

	_in_layout = false

func _on_hud_item_resized() -> void:
	if _in_layout or _relayout_queued or not is_inside_tree():
		return
	_relayout_queued = true
	call_deferred("_relayout_deferred")

func _relayout_deferred() -> void:
	_relayout_queued = false
	if safe_root != null and not _in_layout:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _layout_touch_controls(safe_w: float, safe_h: float) -> void:
	if btn_left == null:
		return
	var win_sz := DisplayServer.window_get_size()
	var is_portrait_win := (win_sz.y > win_sz.x and win_sz.x > 0) or (safe_h > safe_w)
	var tight_h := safe_h < 460.0
	var pad_scale := 1.35 if (is_portrait_win and safe_w >= 900.0) else 1.0
	var btn_sz := 76.0 * pad_scale
	var pad_margin_b := 12.0 if tight_h else 22.0
	var pad_margin_x := 14.0 if safe_w < 460.0 else 20.0
	var pad_y := safe_h - pad_margin_b - btn_sz
	var step := (90.0 if safe_w >= 410.0 else 80.0) * pad_scale
	for b in [btn_left, btn_right, btn_whistle, btn_down, btn_jump, btn_lantern]:
		if b != null:
			b.scale = Vector2(pad_scale, pad_scale)
	btn_left.position = Vector2(pad_margin_x, pad_y)
	btn_right.position = Vector2(pad_margin_x + step, pad_y)

	var right_x := safe_w - pad_margin_x - btn_sz
	btn_jump.position = Vector2(right_x, pad_y)
	btn_whistle.position = Vector2(right_x - step, pad_y)
	btn_down.position = Vector2(right_x - step, pad_y)
	if btn_lantern != null:
		btn_lantern.position = Vector2(right_x, pad_y - step)

func set_title_visible(vis: bool) -> void:
	title_panel.visible = vis
	hud_panel.visible = not vis
	btn_pause.visible = not vis
	end_panel.visible = false
	if vis:
		wind_gauge.visible = false
		hide_onboarding_hint()
		release_all_inputs()
		_refresh_difficulty_strings()
		_grab_first_focus(title_panel)
	else:
		update_wind_gauge(_last_altitude, _last_mode)
	sync_mobile_controls_visibility()

func _refresh_settings_strings() -> void:
	if title_btn_vibration != null:
		title_btn_vibration.text = "%s: %s" % [I18n.tr_text("settings.vibration"), I18n.tr_text("settings.on" if GameState.vibration else "settings.off")]
	if title_btn_textsize != null:
		title_btn_textsize.text = "%s: %s" % [I18n.tr_text("settings.textsize"), I18n.tr_text("settings.large" if GameState.large_text else "settings.normal")]

func _apply_text_scale() -> void:
	if caption_lbl != null:
		caption_lbl.add_theme_font_size_override("font_size", LBStyle.ts(18))
	if toast_lbl != null:
		toast_lbl.add_theme_font_size_override("font_size", LBStyle.ts(22))
	if story_card_body != null:
		story_card_body.add_theme_font_size_override("font_size", LBStyle.ts(16))
	if end_letter_lbl != null:
		end_letter_lbl.add_theme_font_size_override("font_size", LBStyle.ts(22))
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _refresh_difficulty_strings() -> void:
	_refresh_settings_strings()
	var is_story: bool = GameState.is_story_mode() if GameState.has_method("is_story_mode") else (String(GameState.get("difficulty")) == "story")
	var diff_val := I18n.tr_text("diff.story" if is_story else "diff.challenge")
	var btn_txt := "%s: %s" % [I18n.tr_text("diff.label"), diff_val]
	var desc_txt := I18n.tr_text("diff.desc.story" if is_story else "diff.desc.challenge")
	if title_btn_difficulty != null:
		title_btn_difficulty.text = btn_txt
		title_btn_difficulty.tooltip_text = desc_txt
	if title_diff_desc_lbl != null:
		title_diff_desc_lbl.text = desc_txt
	if btn_pause_difficulty != null:
		btn_pause_difficulty.text = btn_txt
		btn_pause_difficulty.tooltip_text = desc_txt
	if pause_diff_desc_lbl != null:
		pause_diff_desc_lbl.text = desc_txt

func _on_difficulty_changed(_mode: String) -> void:
	_refresh_difficulty_strings()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _format_knockout_text(count: int) -> String:
	var tmpl := I18n.tr_text("hud.knockouts")
	if tmpl.contains("%d"):
		return tmpl % count
	return "%s: %d" % [tmpl, count]

func refresh_strings(ch: Dictionary) -> void:
	_last_chapter = ch
	var has_prog := GameState.current_chapter > 0 or GameState.completed_chapters.size() > 0
	title_btn_play.text = I18n.tr_text("menu.continue" if has_prog else "menu.start")
	title_btn_prologue.text = I18n.tr_text("menu.watchPrologue")
	title_btn_atlas.text = I18n.tr_text("menu.chapters")
	if title_btn_journal != null:
		title_btn_journal.text = I18n.tr_text("menu.journal")
	if title_btn_settings != null:
		title_btn_settings.text = I18n.tr_text("menu.settings")
	if title_btn_credits != null:
		title_btn_credits.text = I18n.tr_text("menu.credits")
	title_sub_lbl.text = I18n.tr_text("game.subtitle")
	btn_atlas.text = I18n.tr_text("menu.chapters")
	btn_journal.text = I18n.tr_text("menu.journal")
	_sync_mute_icon()
	modal_close.text = I18n.tr_text("menu.close")
	chap_lbl.text = "%s  %s" % [String(ch["roman"]), I18n.tr_text(String(ch["title_key"]))]
	var mode := String(ch["mode"])
	_last_mode = mode
	_last_mission_key = String(ch["mission_key"])
	_set_touch_btn_text(btn_jump, "🔥" if mode == "balloon" else ("🌊" if mode == "boat" else "↑"))
	_set_touch_btn_text(btn_whistle, "🐬" if mode == "boat" else ("🏮" if mode == "balloon" else "🐾"))
	btn_jump.visible = true
	btn_whistle.visible = (mode != "balloon")
	btn_down.visible = (mode == "balloon")
	update_wind_gauge(_last_altitude, mode)
	_refresh_difficulty_strings()
	_refresh_pause_strings()
	_refresh_iap_strings()
	apply_safe_area()

func update_wind_gauge(altitude: float, mode: String) -> void:
	_last_altitude = altitude
	_last_mode = mode
	var show_gauge := (mode == "balloon") and (not title_panel.visible)
	wind_gauge.visible = show_gauge
	if not show_gauge:
		return
	var key := "hint.windLow"
	var col := Color("#9ee8ff")
	if altitude >= 0.64:
		key = "hint.windHigh"
		col = Color("#ffe47a")
	elif altitude >= 0.34:
		key = "hint.windMid"
		col = Color("#f7b277")
	wind_lbl.text = I18n.tr_text(key)
	wind_lbl.add_theme_color_override("font_color", col)
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func update_hud(progress_x: float, max_x: float, warmth: float, bond: float, mission_text: String, done: int, total: int, prompt_key: String, whistle_cd_ratio: float = 0.0, knockout_count: int = 0, ember_streak: int = 0) -> void:
	_last_mission_done = done
	_last_mission_total = total
	_last_prompt_key = prompt_key
	prog_bar.max_value = max_x
	prog_bar.value = progress_x
	warmth_bar.max_value = 100.0
	warmth_bar.value = warmth
	bond_bar.max_value = 100.0
	bond_bar.value = bond
	var new_mission := "%s (%d/%d)" % [mission_text, done, total]
	if relic_status.y > 0:
		new_mission += "  ·  ◆ %d/%d" % [relic_status.x, relic_status.y]
	var mission_changed := (mission_lbl.text != new_mission)
	mission_lbl.text = new_mission
	if amber_lbl != null:
		var mult := 3 if ember_streak >= 6 else (2 if ember_streak >= 3 else 1)
		var streak_txt := (" · x%d" % mult) if mult > 1 else ""
		var new_amber := "%d%s" % [GameState.amber_sparks, streak_txt]
		if amber_lbl.text != new_amber:
			amber_lbl.text = new_amber
			mission_changed = true

	var cd_clamped := clampf(whistle_cd_ratio, 0.0, 1.0)
	_last_whistle_cd_ratio = cd_clamped
	if whistle_cd_bar != null:
		var on_cd := cd_clamped > 0.001
		whistle_cd_bar.visible = on_cd
		whistle_cd_bar.value = cd_clamped
	if btn_whistle != null:
		btn_whistle.modulate = Color(0.68, 0.65, 0.62, 0.80) if cd_clamped > 0.001 else Color.WHITE

	var ko_clamped := maxi(0, knockout_count)
	_last_knockout_count = ko_clamped
	var ko_changed := false
	if knockout_lbl != null:
		var prev_ko_vis := knockout_lbl.visible
		var prev_ko_txt := knockout_lbl.text
		knockout_lbl.visible = (ko_clamped > 0)
		if ko_clamped > 0:
			knockout_lbl.text = _format_knockout_text(ko_clamped)
		ko_changed = (knockout_lbl.visible != prev_ko_vis) or (knockout_lbl.text != prev_ko_txt)

	var prev_ib_vis := interact_btn.visible
	var prev_ib_txt := interact_btn.text
	if prompt_key != "" and not _is_blocking_overlay_open():
		interact_btn.visible = true
		interact_btn.text = I18n.tr_text(prompt_key)
	else:
		interact_btn.visible = false
		if prompt_key != "":
			interact_btn.text = I18n.tr_text(prompt_key)
	var interact_changed := (interact_btn.visible != prev_ib_vis) or (interact_btn.text != prev_ib_txt)
	if (mission_changed or interact_changed or ko_changed) and safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func show_toast(msg: String) -> void:
	if story_card_panel != null and story_card_panel.visible:
		_pending_toast = msg
		return
	toast_lbl.text = msg
	toast_lbl.visible = true
	toast_timer = 2.8
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func show_caption(msg: String) -> void:
	if story_card_panel != null and story_card_panel.visible:
		_pending_caption = msg
		return
	_clear_caption_words()
	caption_lbl.text = msg
	caption_lbl.visible = true
	caption_timer = 5.0
	_caption_duration = 5.0
	_caption_elapsed = 0.0
	if caption_words_box != null:
		var cap_fs := 16 if (_last_safe_h < 460.0 or _last_safe_w < 700.0) else 18
		var words := msg.split(" ", false)
		for i in range(words.size()):
			var wlbl := Label.new()
			wlbl.text = String(words[i])
			wlbl.add_theme_font_size_override("font_size", cap_fs)
			wlbl.add_theme_color_override("font_color", Color("#fff6e3"))
			wlbl.add_theme_color_override("font_shadow_color", Color(0.03, 0.02, 0.01, 0.85))
			wlbl.add_theme_constant_override("shadow_offset_x", 1)
			wlbl.add_theme_constant_override("shadow_offset_y", 1)
			wlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wlbl.modulate = Color(1.0, 1.0, 1.0, 0.0)
			caption_words_box.add_child(wlbl)
			_caption_word_entries.append({
				"lbl": wlbl,
				"in_delay": float(i) * 0.045,
				"out_delay": float(i) * 0.035,
			})
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _clear_caption_words() -> void:
	_caption_word_entries.clear()
	if caption_words_box != null and is_instance_valid(caption_words_box):
		for c in caption_words_box.get_children():
			caption_words_box.remove_child(c)
			c.queue_free()

func show_story_card(card_id: String, icon_path: String, title_key: String, body_key: String, duration: float = 7.5) -> void:
	if story_card_panel == null or _is_blocking_overlay_open():
		return
	_story_card_title_key = title_key
	_story_card_body_key = body_key
	_story_card_timer = duration
	story_card_eyebrow.text = I18n.tr_text("card.label")
	story_card_title.text = I18n.tr_text(title_key)
	story_card_body.text = I18n.tr_text(body_key)
	if icon_path != "" and story_card_icon != null:
		story_card_icon.texture = load(icon_path)
	story_card_panel.set_meta("card_id", card_id)
	story_card_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	# The card replaces whatever caption/toast was on screen; they come back afterwards.
	if caption_lbl != null and caption_lbl.visible and caption_timer > 1.0:
		_pending_caption = caption_lbl.text
	if caption_lbl != null:
		caption_lbl.visible = false
		_clear_caption_words()
		caption_timer = 0.0
	if toast_lbl != null and toast_lbl.visible:
		toast_lbl.visible = false
		toast_timer = 0.0
	story_card_panel.visible = true
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func hide_story_card() -> void:
	_story_card_timer = 0.0
	var was_open := story_card_panel != null and is_instance_valid(story_card_panel) and story_card_panel.visible
	if story_card_panel != null and is_instance_valid(story_card_panel):
		story_card_panel.visible = false
	if was_open:
		if _pending_caption != "":
			var c := _pending_caption
			_pending_caption = ""
			show_caption(c)
		if _pending_toast != "":
			var tmsg := _pending_toast
			_pending_toast = ""
			show_toast(tmsg)

func show_onboarding_hint(mode: String = "walk", duration: float = 30.0) -> void:
	_hint_mode = mode
	_hint_timer = duration
	_refresh_hint_text()
	hint_panel.visible = true
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func hide_onboarding_hint() -> void:
	_hint_timer = 0.0
	if hint_panel != null:
		hint_panel.visible = false

func _refresh_hint_text() -> void:
	if hint_lbl == null:
		return
	var dev: String = String(GameState.last_input_device) if GameState != null else "keyboard"
	if _hint_mode == "walk":
		if dev == "gamepad":
			hint_lbl.text = I18n.tr_text("hint.walk.gamepad")
		elif dev == "touch":
			hint_lbl.text = I18n.tr_text("hint.walk.touch")
		else:
			hint_lbl.text = "%s  ·  %s" % [I18n.tr_text("hint.whistle"), I18n.tr_text("hint.jump")]
	else:
		var dev_key := "hint.%s.%s" % [_hint_mode, dev]
		if dev != "keyboard" and (I18n.TR.has(dev_key) or I18n.EN.has(dev_key)):
			hint_lbl.text = I18n.tr_text(dev_key)
		else:
			hint_lbl.text = I18n.tr_text("hint." + _hint_mode)
	if interact_btn != null and _last_prompt_key != "":
		if dev == "gamepad":
			interact_btn.tooltip_text = "%s (X)" % I18n.tr_text(_last_prompt_key)
		elif dev == "keyboard":
			interact_btn.tooltip_text = "%s (E)" % I18n.tr_text(_last_prompt_key)
		else:
			interact_btn.tooltip_text = I18n.tr_text(_last_prompt_key)

func _on_input_device_changed(_dev: String) -> void:
	if hint_panel != null and hint_panel.visible:
		_refresh_hint_text()
	elif interact_btn != null and _last_prompt_key != "":
		_refresh_hint_text()

func show_end_banner(ch: Dictionary, stars: int = -1, end_stats: Dictionary = {}) -> void:
	var same_open_ch := end_panel.visible and (not _last_chapter.is_empty()) and String(_last_chapter.get("id", "")) == String(ch.get("id", ""))
	_last_chapter = ch
	release_all_inputs()

	var cid := String(ch.get("id", ""))
	if stars >= 0:
		_last_end_stars = clampi(stars, 0, 3)
	elif not (same_open_ch and _last_end_stars >= 0):
		var saved_stars: int = GameState.get_chapter_stars(cid) if GameState.has_method("get_chapter_stars") else 0
		if saved_stars <= 0 and GameState.completed_chapters.has(int(ch.get("index", -1))):
			saved_stars = 1
		_last_end_stars = clampi(saved_stars, 0, 3)

	if not end_stats.is_empty():
		_last_end_stats = end_stats.duplicate(true)
	elif not (same_open_ch and not _last_end_stats.is_empty()):
		var raw_lights = GameState.collected_lights.get(cid, [])
		var found_l := (raw_lights as Array).size() if raw_lights is Array else 0
		var total_l := (ch.get("collectibles", []) as Array).size()
		var found_m := 0
		for m in ch.get("moments", []):
			if GameState.has_moment(cid, String(m.get("id", ""))):
				found_m += 1
		var total_m := (ch.get("moments", []) as Array).size()
		_last_end_stats = {
			"lights": found_l,
			"total_lights": total_l,
			"moments": found_m,
			"total_moments": total_m,
			"knockouts": _last_knockout_count,
		}

	var star_glyphs := "★".repeat(_last_end_stars) + "☆".repeat(3 - _last_end_stars)
	if end_stars_lbl != null:
		end_stars_lbl.text = "%s  ·  %s (%d/3)" % [star_glyphs, I18n.tr_text("stars.summary"), _last_end_stars]
		end_stars_lbl.add_theme_color_override("font_color", Color("#ffd76a") if _last_end_stars > 0 else Color("#c9bfa8"))
		end_stars_lbl.visible = true

	end_lbl.text = I18n.tr_text(String(ch["end_caption_key"]))
	if end_letter_lbl != null:
		var letter_key := "letter.ch%d.text" % (int(ch.get("index", 0)) + 1)
		var letter_txt := I18n.tr_text(letter_key)
		if int(ch.get("index", 0)) == 5 and letter_txt != letter_key:
			var kind_n := GameState.kindness_count()
			var kind_key := "letter.kind.many" if kind_n >= 4 else ("letter.kind.some" if kind_n >= 1 else "letter.kind.none")
			letter_txt += "\n" + I18n.tr_text(kind_key)
		var vp_h := get_viewport().get_visible_rect().size.y if get_viewport() != null else 720.0
		end_letter_lbl.text = letter_txt
		end_letter_panel.visible = letter_txt != letter_key and vp_h >= 560.0

	if end_stats_lbl != null:
		var l_got := int(_last_end_stats.get("lights", 0))
		var l_tot := int(_last_end_stats.get("total_lights", 0))
		var m_got := int(_last_end_stats.get("moments", 0))
		var m_tot := int(_last_end_stats.get("total_moments", 0))
		var ko_cnt := int(_last_end_stats.get("knockouts", 0))
		var clear_str := "✓ " + I18n.tr_text("stars.criteria.clear")
		var collect_str := "%s: %d/%d · %d/%d" % [I18n.tr_text("stars.criteria.collect"), l_got, l_tot, m_got, m_tot]
		var ko_str := ("✓ " + I18n.tr_text("stars.criteria.nodown")) if ko_cnt == 0 else ("%s: %d" % [I18n.tr_text("stars.criteria.ko_count"), ko_cnt])
		end_stats_lbl.text = "%s  ·  %s\n%s" % [clear_str, ko_str, collect_str]
		# Decisions taken in this stage, in a word ("Your choice: ...").
		for c in ch.get("choices", []):
			if not (c is Dictionary):
				continue
			var opt := String(GameState.kind_choices.get(String(c.get("id", "")), ""))
			if opt == "":
				continue
			var sum_key := String(c.get("title_key", "")).replace(".title", ".sum_" + opt)
			if I18n.tr_text(sum_key) != sum_key:
				end_stats_lbl.text += "\n%s: %s" % [I18n.tr_text("end.choice_label"), I18n.tr_text(sum_key)]
		end_stats_lbl.visible = true

	var relic_missing := _fill_end_relics(ch)

	var next_idx := int(ch["index"]) + 1
	var all := ChaptersData.get_all()
	var st_now := int(ch.get("stage", 1))
	var mid_stage := st_now < GameState.stage_count_for(int(ch["index"]))
	if mid_stage:
		var base_roman := String(all[int(ch["index"])]["roman"])
		btn_end_next.text = "%s %s-%d" % [I18n.tr_text("menu.nextStage"), base_roman, st_now + 1]
		btn_end_next.visible = true
		if end_letter_panel != null:
			end_letter_panel.visible = false
	elif next_idx < all.size():
		var next_ch: Dictionary = all[next_idx]
		var need_iap := (not bool(next_ch["free"])) and (not GameState.full_unlocked)
		btn_end_next.text = I18n.tr_text("menu.unlockNext" if need_iap else "menu.nextChapter")
		btn_end_next.visible = true
	else:
		btn_end_next.visible = false
	btn_end_restart.text = I18n.tr_text("menu.replayFind" if relic_missing > 0 else "menu.restart")
	btn_end_home.text = I18n.tr_text("menu.backToTitle")
	end_panel.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(end_panel)
	_grab_first_focus(end_panel)

func hide_end_banner() -> void:
	var was_open := end_panel.visible
	end_panel.visible = false
	_last_end_stars = -1
	_last_end_stats.clear()
	if was_open:
		release_all_inputs()
	sync_mobile_controls_visibility()

func open_pause() -> void:
	if title_panel.visible:
		return
	release_all_inputs()
	_refresh_pause_strings()
	pause_backdrop.visible = true
	pause_panel.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(pause_panel)
	_grab_first_focus(pause_panel)
	emit_signal("pause_pressed")

func close_pause() -> void:
	if not pause_backdrop.visible and not pause_panel.visible:
		return
	pause_backdrop.visible = false
	pause_panel.visible = false
	release_all_inputs()
	sync_mobile_controls_visibility()
	emit_signal("resume_pressed")

func _refresh_pause_strings() -> void:
	if pause_title_lbl == null:
		return
	pause_title_lbl.text = I18n.tr_text("pause.title")
	pause_sub_lbl.text = I18n.tr_text("pause.sub")
	btn_pause_resume.text = I18n.tr_text("pause.resume")
	btn_pause_restart.text = I18n.tr_text("pause.restart")
	btn_pause_sound.text = I18n.tr_text("pause.soundOff" if GameState.muted else "pause.soundOn")
	btn_pause_lang.text = I18n.tr_text("pause.lang")
	btn_pause_home.text = I18n.tr_text("pause.home")
	_refresh_difficulty_strings()

func open_iap() -> void:
	release_all_inputs()
	_refresh_iap_strings()
	_iap_status_key = ""
	if iap_status_lbl != null:
		iap_status_lbl.text = ""
		iap_status_lbl.visible = false
	iap_backdrop.visible = true
	iap_panel.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(iap_panel)
	_grab_first_focus(iap_panel)
	emit_signal("modal_state_changed", true)

func close_iap() -> void:
	var was_open := (iap_backdrop != null and iap_backdrop.visible) or (iap_panel != null and iap_panel.visible)
	iap_backdrop.visible = false
	iap_panel.visible = false
	if was_open:
		release_all_inputs()
	sync_mobile_controls_visibility()
	if was_open:
		emit_signal("modal_state_changed", false)

func _resolve_i18n_key(msg_or_key: String) -> String:
	if msg_or_key == "":
		return ""
	if I18n.TR.has(msg_or_key) or I18n.EN.has(msg_or_key):
		return msg_or_key
	for k in I18n.TR.keys():
		if String(I18n.TR[k]) == msg_or_key:
			return String(k)
	for k in I18n.EN.keys():
		if String(I18n.EN[k]) == msg_or_key:
			return String(k)
	return ""

func show_iap_status(msg_or_key: String, is_ok: bool = false, status_key: String = "") -> void:
	if iap_status_lbl == null:
		return
	var resolved_key := status_key if status_key != "" else _resolve_i18n_key(msg_or_key)
	_iap_status_key = resolved_key
	iap_status_lbl.text = I18n.tr_text(resolved_key) if resolved_key != "" else msg_or_key
	iap_status_lbl.add_theme_color_override("font_color", Color("#9effb8") if is_ok else Color("#ffb8a8"))
	iap_status_lbl.visible = iap_status_lbl.text != ""
	if safe_root != null and iap_panel != null and iap_panel.visible:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _refresh_iap_strings() -> void:
	if iap_title_lbl == null:
		return
	iap_badge_lbl.text = I18n.tr_text("iap.badge")
	iap_title_lbl.text = I18n.tr_text("iap.title")
	iap_desc_lbl.text = I18n.tr_text("iap.desc")
	for i in range(iap_bullet_lbls.size()):
		iap_bullet_lbls[i].text = "• " + I18n.tr_text("iap.bullet%d" % (i + 1))
	var buy_txt := I18n.tr_text("iap.buy")
	if StoreService._native_price != "":
		var price := StoreService.get_price_text()
		var lparen := buy_txt.find("(")
		var base_txt := buy_txt.substr(0, lparen).strip_edges() if lparen > 0 else buy_txt
		btn_iap_buy.text = "%s (%s)" % [base_txt, price]
	else:
		btn_iap_buy.text = buy_txt
	btn_iap_restore.text = I18n.tr_text("iap.restore")
	btn_iap_close.text = I18n.tr_text("menu.close")
	if iap_status_lbl != null and iap_status_lbl.visible and _iap_status_key != "":
		iap_status_lbl.text = I18n.tr_text(_iap_status_key)

func _close_modal() -> void:
	var was_open := modal_backdrop != null and modal_backdrop.visible
	_active_modal_mode = ""
	modal_backdrop.visible = false
	if was_open:
		release_all_inputs()
	sync_mobile_controls_visibility()
	if was_open:
		emit_signal("modal_state_changed", false)

func open_choice(choice: Dictionary) -> void:
	release_all_inputs()
	_active_modal_mode = "choice"
	var cid := String(choice.get("id", ""))
	modal_title.text = I18n.tr_text(String(choice.get("title_key", "")))
	for c in modal_list.get_children():
		modal_list.remove_child(c)
		c.queue_free()
	var body := Label.new()
	body.name = "ChoiceBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", LBStyle.font_hand())
	body.add_theme_font_size_override("font_size", LBStyle.ts(22))
	body.add_theme_color_override("font_color", Color("#f3e3c0"))
	body.text = I18n.tr_text(String(choice.get("body_key", "")))
	modal_list.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	modal_list.add_child(row)
	for opt in ["a", "b"]:
		var b := Button.new()
		b.name = "BtnChoice_" + opt
		b.custom_minimum_size = Vector2(190, 48)
		b.text = I18n.tr_text(String(choice.get("opt_%s_key" % opt, "")))
		LBStyle.style_button(b, opt == "a", 17)
		var picked := String(opt)
		b.pressed.connect(func():
			Audio.play_chime()
			_close_modal()
			emit_signal("choice_made", cid, picked)
		)
		row.add_child(b)
	modal_backdrop.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(modal_backdrop)
	_grab_first_focus(modal_backdrop)
	emit_signal("modal_state_changed", true)

func open_campfire_upgrades() -> void:
	release_all_inputs()
	_active_modal_mode = "camp"
	_render_campfire_upgrades()
	modal_backdrop.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(modal_backdrop)
	_grab_first_focus(modal_backdrop)
	emit_signal("modal_state_changed", true)

func _render_campfire_upgrades() -> void:
	modal_title.text = I18n.tr_text("camp.title")
	for c in modal_list.get_children():
		modal_list.remove_child(c)
		c.queue_free()

	var hdr := Label.new()
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr.add_theme_font_size_override("font_size", 16)
	hdr.add_theme_color_override("font_color", Color("#ffe4a8"))
	hdr.text = "%s\n%s: %d" % [I18n.tr_text("camp.sub"), I18n.tr_text("camp.sparks"), GameState.amber_sparks]
	modal_list.add_child(hdr)

	for uid in ["flame", "poyraz", "shield"]:
		var lvl := GameState.get_upgrade_level(uid)
		var cost := GameState.get_upgrade_cost(uid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		modal_list.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var nm := Label.new()
		nm.add_theme_font_size_override("font_size", 17)
		nm.add_theme_color_override("font_color", Color("#ffe7b8"))
		nm.text = "%s (Lv.%d/3)" % [I18n.tr_text("camp.%s.name" % uid), lvl]
		info.add_child(nm)

		var desc := Label.new()
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 16)
		desc.add_theme_color_override("font_color", Color("#d8ccb4"))
		desc.text = I18n.tr_text("camp.%s.desc" % uid)
		info.add_child(desc)

		var btn := Button.new()
		btn.name = "BtnUpgrade_" + uid
		btn.custom_minimum_size = Vector2(130, 44)
		btn.add_theme_font_size_override("font_size", 16)
		if cost < 0:
			btn.text = I18n.tr_text("camp.maxed")
			btn.disabled = true
		else:
			btn.text = "%s · %d" % [I18n.tr_text("camp.buy"), cost]
			btn.disabled = GameState.amber_sparks < cost
			var target_uid := String(uid)
			btn.pressed.connect(func():
				if GameState.buy_upgrade(target_uid):
					Audio.play_chime()
					emit_signal("upgrade_purchased", target_uid)
					_render_campfire_upgrades()
				else:
					Audio.play_bump()
					show_toast(I18n.tr_text("camp.not_enough"))
			)
		row.add_child(btn)

	# Lantern Seals section
	var seal_sep := HSeparator.new()
	modal_list.add_child(seal_sep)
	var eq_count := GameState.equipped_seals.size() if "equipped_seals" in GameState else 0
	var max_slots := GameState.get_seal_slot_count() if GameState.has_method("get_seal_slot_count") else 2
	var seal_hdr := Label.new()
	seal_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	seal_hdr.add_theme_font_size_override("font_size", 17)
	seal_hdr.add_theme_color_override("font_color", Color("#ffd875"))
	var slots_fmt := I18n.tr_text("camp.seal.slots")
	seal_hdr.text = "%s (%s)" % [I18n.tr_text("camp.seals.header"), (slots_fmt % [eq_count, max_slots]) if slots_fmt.contains("%d") else ("%d/%d" % [eq_count, max_slots])]
	modal_list.add_child(seal_hdr)

	var catalog: Array = GameState.SEAL_CATALOG if "SEAL_CATALOG" in GameState else []
	for seal_entry in catalog:
		var sid := String(seal_entry.get("id", ""))
		var unlocked := GameState.has_unlocked_seal(sid) if GameState.has_method("has_unlocked_seal") else false
		var equipped := GameState.has_equipped_seal(sid) if GameState.has_method("has_equipped_seal") else false
		var scost := int(seal_entry.get("cost", 5))
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 10)
		modal_list.add_child(srow)

		var sinfo := VBoxContainer.new()
		sinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		srow.add_child(sinfo)

		var snm := Label.new()
		snm.add_theme_font_size_override("font_size", 16)
		snm.add_theme_color_override("font_color", Color("#9effc4") if equipped else Color("#ffe7b8"))
		snm.text = "%s%s" % [I18n.tr_text("seal.%s.name" % sid), (" ✓" if equipped else "")]
		sinfo.add_child(snm)

		var sdesc := Label.new()
		sdesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sdesc.add_theme_font_size_override("font_size", 16)
		sdesc.add_theme_color_override("font_color", Color("#c8bea6"))
		sdesc.text = I18n.tr_text("seal.%s.desc" % sid)
		sinfo.add_child(sdesc)

		var sbtn := Button.new()
		sbtn.name = "BtnSeal_" + sid
		sbtn.custom_minimum_size = Vector2(138, 44)
		sbtn.add_theme_font_size_override("font_size", 16)
		var target_sid := sid
		if unlocked:
			sbtn.text = I18n.tr_text("camp.seal.unequip" if equipped else "camp.seal.equip")
			sbtn.pressed.connect(func():
				if GameState.toggle_equip_seal(target_sid):
					Audio.play_chime()
					_render_campfire_upgrades()
				else:
					Audio.play_bump()
					show_toast(I18n.tr_text("camp.seal.slotFull"))
			)
		else:
			sbtn.text = "%s · %d" % [I18n.tr_text("camp.seal.unlock"), scost]
			sbtn.disabled = GameState.amber_sparks < scost
			sbtn.pressed.connect(func():
				if GameState.buy_seal(target_sid):
					Audio.play_chime()
					_render_campfire_upgrades()
				else:
					Audio.play_bump()
					show_toast(I18n.tr_text("camp.not_enough"))
			)
		srow.add_child(sbtn)

	# Storm Mode toggle
	var storm_sep := HSeparator.new()
	modal_list.add_child(storm_sep)
	var storm_on := bool(GameState.get("storm_mode")) if "storm_mode" in GameState else false
	var st_row := HBoxContainer.new()
	st_row.add_theme_constant_override("separation", 10)
	modal_list.add_child(st_row)

	var st_info := VBoxContainer.new()
	st_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_row.add_child(st_info)

	var st_nm := Label.new()
	st_nm.add_theme_font_size_override("font_size", 17)
	st_nm.add_theme_color_override("font_color", Color("#ff9ebe") if storm_on else Color("#ffe7b8"))
	st_nm.text = I18n.tr_text("camp.storm.label")
	st_info.add_child(st_nm)

	var st_desc := Label.new()
	st_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_desc.add_theme_font_size_override("font_size", 16)
	st_desc.add_theme_color_override("font_color", Color("#d8ccb4"))
	st_desc.text = I18n.tr_text("camp.storm.desc")
	st_info.add_child(st_desc)

	var st_btn := Button.new()
	st_btn.name = "BtnStormMode"
	st_btn.custom_minimum_size = Vector2(138, 44)
	st_btn.add_theme_font_size_override("font_size", 16)
	st_btn.text = I18n.tr_text("camp.storm.on" if storm_on else "camp.storm.off")
	st_btn.pressed.connect(func():
		var cur := bool(GameState.get("storm_mode"))
		if GameState.has_method("set_storm_mode"):
			GameState.set_storm_mode(not cur)
		Audio.play_chime()
		_render_campfire_upgrades()
	)
	st_row.add_child(st_btn)

func _open_atlas() -> void:
	release_all_inputs()
	_active_modal_mode = "atlas"
	_render_atlas()
	modal_backdrop.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(modal_backdrop)
	_grab_first_focus(modal_backdrop)
	emit_signal("modal_state_changed", true)

func _render_atlas() -> void:
	# "Dede'nin Haritası": each chapter is a paper stop pinned on Grandpa's map,
	# joined by a dotted pencil trail. Row nodes keep their names for tests.
	modal_title.text = I18n.tr_text("menu.atlasTitle")
	for c in modal_list.get_children():
		modal_list.remove_child(c)
		c.queue_free()
	var ink := Color("#3a2a1c")
	var all := ChaptersData.get_all()
	for ch in all:
		var idx := int(ch["index"])
		var unlocked := GameState.is_chapter_unlocked(idx)
		var iap_lock := (not bool(ch["free"])) and (not GameState.full_unlocked)
		var done := GameState.completed_chapters.has(idx)
		var is_here := unlocked and not done and idx == int(GameState.current_chapter)
		if idx > 0:
			var trail := Control.new()
			trail.name = "MapTrail"
			trail.custom_minimum_size = Vector2(0, 14)
			trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var trail_lit := unlocked
			trail.draw.connect(func():
				var x := 34.0
				var col := Color("#e8b860", 0.9) if trail_lit else Color("#cdbb98", 0.35)
				var y := 0.0
				while y < trail.size.y:
					trail.draw_line(Vector2(x, y), Vector2(x, minf(y + 4.0, trail.size.y)), col, 2.0)
					y += 7.0
			)
			modal_list.add_child(trail)

		var row := HBoxContainer.new()
		row.name = "MapStop_%d" % idx
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 62)
		var slip_sb := LBStyle.slip()
		row.draw.connect(func():
			row.draw_style_box(slip_sb, Rect2(Vector2.ZERO, row.size))
		)
		modal_list.add_child(row)

		var pad_l := Control.new()
		pad_l.custom_minimum_size = Vector2(8, 0)
		row.add_child(pad_l)

		var marker := TextureRect.new()
		marker.name = "StopMarker"
		marker.custom_minimum_size = Vector2(36, 36)
		marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not unlocked:
			marker.texture = LBStyle.icon("lock")
			marker.modulate = Color("#8a7a62")
		elif done:
			marker.texture = LBStyle.icon("check")
			marker.modulate = Color("#4f7a3a")
		else:
			marker.texture = LBStyle.icon("lantern")
			marker.modulate = Color("#c8641e") if is_here else Color("#8a5a2a")
		row.add_child(marker)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 0)
		row.add_child(info)

		var lbl := Label.new()
		lbl.name = "StopTitle"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_override("font", LBStyle.font_heading())
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", ink)
		if unlocked:
			lbl.text = "%s  %s — %s" % [ch["roman"], I18n.tr_text(String(ch["title_key"])), I18n.tr_text(String(ch["subtitle_key"]))]
		else:
			lbl.text = "%s  %s — %s" % [ch["roman"], I18n.tr_text("menu.lockedChapter"), I18n.tr_text("menu.lockedSub")]
			lbl.add_theme_color_override("font_color", Color(ink, 0.55))
		info.add_child(lbl)

		var note_key := ""
		if done:
			note_key = "atlas.note.done"
		elif is_here:
			note_key = "atlas.note.here"
		elif unlocked and iap_lock:
			note_key = "atlas.note.sealed"
		if note_key != "":
			var note := Label.new()
			note.name = "StopNote"
			note.add_theme_font_override("font", LBStyle.font_hand())
			note.add_theme_font_size_override("font_size", 18)
			note.add_theme_color_override("font_color", Color("#8a4a1c"))
			note.text = I18n.tr_text(note_key)
			info.add_child(note)

		var st_cnt := GameState.stage_count_for(idx)
		if unlocked and st_cnt > 1:
			var st_done := mini(GameState.stages_done(idx), st_cnt)
			var st_lbl := Label.new()
			st_lbl.name = "StopStages"
			st_lbl.add_theme_font_size_override("font_size", 16)
			st_lbl.add_theme_color_override("font_color", Color("#5a4630"))
			var pips := ""
			for k in range(st_cnt):
				pips += ("%s-%d ✓  " if k < st_done else "%s-%d  ") % [String(ch["roman"]), k + 1]
			st_lbl.text = pips.strip_edges()
			info.add_child(st_lbl)

		var cid := String(ch["id"])
		var stars: int = GameState.get_chapter_stars(cid) if GameState.has_method("get_chapter_stars") else 0
		if unlocked and (stars > 0 or done):
			var s_clamped := clampi(stars, 0, 3)
			var star_lbl := Label.new()
			star_lbl.name = "StarLbl"
			star_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			star_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			star_lbl.add_theme_font_size_override("font_size", 18)
			star_lbl.add_theme_color_override("font_color", Color("#b8860b") if s_clamped > 0 else Color("#9e9482"))
			star_lbl.text = "★".repeat(s_clamped) + "☆".repeat(3 - s_clamped)
			star_lbl.tooltip_text = "%s: %d/3" % [I18n.tr_text("atlas.stars"), s_clamped]
			row.add_child(star_lbl)

		var btn := Button.new()
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.custom_minimum_size = Vector2(112, 44)
		if not unlocked:
			btn.text = ""
			btn.icon = LBStyle.icon("lock")
			btn.disabled = true
			LBStyle.style_button(btn, false, 16)
		elif iap_lock:
			btn.text = I18n.tr_text("menu.unlockAction")
			btn.icon = LBStyle.icon("lock")
			LBStyle.style_button(btn, false, 16)
			btn.pressed.connect(func():
				_close_modal()
				emit_signal("unlock_full_pressed")
			)
		else:
			btn.text = I18n.tr_text("menu.play")
			LBStyle.style_button(btn, is_here, 16)
			btn.pressed.connect(func():
				_close_modal()
				emit_signal("select_chapter", idx)
			)
		btn.expand_icon = false
		btn.add_theme_constant_override("icon_max_width", 18)
		row.add_child(btn)

		var pad_r := Control.new()
		pad_r.custom_minimum_size = Vector2(6, 0)
		row.add_child(pad_r)

func _open_credits() -> void:
	release_all_inputs()
	_active_modal_mode = "credits"
	_render_credits()
	modal_backdrop.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(modal_backdrop)
	_grab_first_focus(modal_backdrop)
	emit_signal("modal_state_changed", true)

func _render_credits() -> void:
	modal_title.text = I18n.tr_text("credits.title")
	for c in modal_list.get_children():
		modal_list.remove_child(c)
		c.queue_free()

	var sub_lbl := Label.new()
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_font_size_override("font_size", 16)
	sub_lbl.add_theme_color_override("font_color", Color("#e5d7be"))
	sub_lbl.text = I18n.tr_text("credits.sub")
	modal_list.add_child(sub_lbl)

	var team_hdr := Label.new()
	team_hdr.add_theme_font_size_override("font_size", 17)
	team_hdr.add_theme_color_override("font_color", Color("#ffd875"))
	team_hdr.text = "✦ " + I18n.tr_text("credits.teamHeader")
	modal_list.add_child(team_hdr)

	var team_body := Label.new()
	team_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	team_body.add_theme_font_size_override("font_size", 16)
	team_body.add_theme_color_override("font_color", Color("#f2e6cf"))
	team_body.text = I18n.tr_text("credits.teamBody")
	modal_list.add_child(team_body)

	var sep := HSeparator.new()
	modal_list.add_child(sep)

	var mus_hdr := Label.new()
	mus_hdr.add_theme_font_size_override("font_size", 17)
	mus_hdr.add_theme_color_override("font_color", Color("#ffd875"))
	mus_hdr.text = "✦ " + I18n.tr_text("credits.musicHeader")
	modal_list.add_child(mus_hdr)

	var entries := [
		"• East of Tunesia — Kevin MacLeod (incompetech.com) · CC BY 3.0 US",
		"• Bushwick Tarantella — Kevin MacLeod (incompetech.com) · CC BY 3.0 US",
		"• Cicada orni (Olive Grove) — DavidDelon (Wikimedia Commons) · Public Domain",
		"• Oceanwavescrushing.ogg (Turquoise Cove) — Luftrum (Wikimedia Commons) · CC BY 3.0",
		"• Gentle wind after shower (Fairy Valley) — CutSomeSlackenstein (Wikimedia Commons) · CC BY 4.0",
		"• Rain thunder steps (Cape Lighthouse) — ezwa (Wikimedia Commons) · Public Domain",
		"• Taiwan railways EP727 train cars (Eastern Express) — Jidanni (Wikimedia Commons) · CC0",
		"• Dordogne pond night ambience (Stone Town) — Glaneur de sons (Wikimedia Commons) · CC BY 3.0",
	]
	for line in entries:
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color("#f2e6cf"))
		lbl.text = line
		modal_list.add_child(lbl)

	var lic_note := Label.new()
	lic_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lic_note.add_theme_font_size_override("font_size", 16)
	lic_note.add_theme_color_override("font_color", Color("#c8bea6"))
	lic_note.text = I18n.tr_text("credits.licenseNote")
	modal_list.add_child(lic_note)

func _open_journal() -> void:
	release_all_inputs()
	_active_modal_mode = "journal"
	_render_journal()
	modal_backdrop.visible = true
	sync_mobile_controls_visibility()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)
	_apply_focus_theme_recursive(modal_backdrop)
	_grab_first_focus(modal_backdrop)
	emit_signal("modal_state_changed", true)

func _render_journal() -> void:
	modal_title.text = I18n.tr_text("menu.journalTitle")
	for c in modal_list.get_children():
		modal_list.remove_child(c)
		c.queue_free()

	var all_chs := ChaptersData.get_all()
	var total_moments := 0
	var found_moments := 0
	var total_lights := 0
	var found_lights := 0
	for ch in all_chs:
		var cid := String(ch["id"])
		total_moments += (ch["moments"] as Array).size()
		total_lights += (ch["collectibles"] as Array).size()
		for m in ch["moments"]:
			if GameState.has_moment(cid, String(m["id"])):
				found_moments += 1
		var raw_lights = GameState.collected_lights.get(cid, [])
		found_lights += (raw_lights as Array).size() if raw_lights is Array else 0

	var stats_lbl := Label.new()
	stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_lbl.add_theme_font_size_override("font_size", 16)
	stats_lbl.add_theme_color_override("font_color", Color("#ffe4a8"))
	stats_lbl.text = "%s: %d/%d  ·  %s: %d/%d  ·  %s: %d/%d" % [
		I18n.tr_text("menu.journalChapters"), GameState.completed_chapters.size(), all_chs.size(),
		I18n.tr_text("menu.journalMoments"), found_moments, total_moments,
		I18n.tr_text("menu.journalLights"), found_lights, total_lights,
	]
	modal_list.add_child(stats_lbl)

	for ch in all_chs:
		var idx := int(ch["index"])
		var cid := String(ch["id"])
		var unlocked := GameState.is_chapter_unlocked(idx)
		var hdr := Label.new()
		hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hdr.add_theme_font_size_override("font_size", 17)
		if unlocked:
			var raw_ch_lights = GameState.collected_lights.get(cid, [])
			var lights: Array = raw_ch_lights if raw_ch_lights is Array else []
			hdr.add_theme_color_override("font_color", Color("#ffe7b8"))
			hdr.text = "%s %s (%d/%d)" % [ch["roman"], I18n.tr_text(String(ch["title_key"])), lights.size(), ch["collectibles"].size()]
			modal_list.add_child(hdr)
			for m in ch["moments"]:
				var found := GameState.has_moment(cid, String(m["id"]))
				var ml := Label.new()
				ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ml.add_theme_font_size_override("font_size", 16)
				if found:
					ml.add_theme_color_override("font_color", Color("#f2e6cf"))
					ml.text = "  ✦ %s — %s" % [I18n.tr_text(String(m["label_key"])), I18n.tr_text(String(m["caption_key"]))]
				else:
					ml.add_theme_color_override("font_color", Color("#b8ad99"))
					ml.text = "  ○ %s" % I18n.tr_text("menu.undiscovered")
				modal_list.add_child(ml)
		else:
			hdr.text = "%s  %s" % [ch["roman"], I18n.tr_text("menu.lockedChapter")]
			hdr.modulate = Color(1, 1, 1, 0.5)
			modal_list.add_child(hdr)

func _on_language_changed(_lang: String) -> void:
	if _title_logo_lamp != null:
		_title_logo_lamp.texture = _logo_texture()
		_title_logo_lamp.custom_minimum_size = _logo_size(int(_title_logo_lamp.custom_minimum_size.y / 1.9))
	if not _last_chapter.is_empty():
		refresh_strings(_last_chapter)
		if _last_mission_key != "":
			mission_lbl.text = "%s (%d/%d)" % [I18n.tr_text(_last_mission_key), _last_mission_done, _last_mission_total]
		if _last_prompt_key != "" and interact_btn.visible:
			interact_btn.text = I18n.tr_text(_last_prompt_key)
		if end_panel.visible:
			show_end_banner(_last_chapter)
	else:
		_refresh_difficulty_strings()
		_refresh_pause_strings()
		_refresh_iap_strings()
	if knockout_lbl != null and knockout_lbl.visible:
		knockout_lbl.text = _format_knockout_text(_last_knockout_count)
	if hint_panel != null and hint_panel.visible:
		_refresh_hint_text()
	if story_card_panel != null and story_card_panel.visible and _story_card_title_key != "":
		story_card_eyebrow.text = I18n.tr_text("card.label")
		story_card_title.text = I18n.tr_text(_story_card_title_key)
		story_card_body.text = I18n.tr_text(_story_card_body_key)
	if modal_backdrop != null and modal_backdrop.visible:
		if _active_modal_mode == "atlas":
			_render_atlas()
		elif _active_modal_mode == "journal":
			_render_journal()
		elif _active_modal_mode == "camp":
			_render_campfire_upgrades()
		elif _active_modal_mode == "credits":
			_render_credits()
	if safe_root != null:
		_layout_responsive_hud(_last_safe_w, _last_safe_h)

func _exit_tree() -> void:
	_clear_caption_words()

func _build_focus_style() -> void:
	# Amber lantern-glow ring drawn around the focused paper tag / brass disc.
	_focus_style = LBStyle.focus_ring()

func _apply_focus_theme_recursive(root: Node) -> void:
	if root == null or not is_instance_valid(root):
		return
	if _focus_style == null:
		_build_focus_style()
	if root is Button:
		var btn := root as Button
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_stylebox_override("focus", _focus_style)
	for child in root.get_children():
		_apply_focus_theme_recursive(child)

func _active_overlay_root() -> Control:
	if _external_blocking:
		return null
	if iap_panel != null and iap_panel.visible:
		return iap_panel
	if modal_backdrop != null and modal_backdrop.visible:
		return modal_backdrop
	if pause_panel != null and pause_panel.visible:
		return pause_panel
	if end_panel != null and end_panel.visible:
		return end_panel
	if title_panel != null and title_panel.visible:
		return title_panel
	return null

func _collect_focus_buttons(root: Node, out: Array[Button]) -> void:
	if root == null or not is_instance_valid(root):
		return
	if root is Control and not (root as Control).visible:
		return
	if root is Button:
		var btn := root as Button
		if btn.visible and not btn.disabled and btn.focus_mode != Control.FOCUS_NONE:
			out.append(btn)
	for child in root.get_children():
		_collect_focus_buttons(child, out)

func _grab_first_focus(root: Node) -> void:
	var btns: Array[Button] = []
	_collect_focus_buttons(root, btns)
	if not btns.is_empty() and is_inside_tree():
		btns[0].grab_focus()

func _move_focus_dir(dir: String) -> void:
	var root := _active_overlay_root()
	if root == null:
		return
	var btns: Array[Button] = []
	_collect_focus_buttons(root, btns)
	if btns.is_empty():
		return
	var vp := get_viewport()
	var cur := vp.gui_get_focus_owner() if vp != null else null
	var idx := -1
	if cur is Button:
		idx = btns.find(cur as Button)
	if idx < 0:
		btns[0].grab_focus()
		return
	var delta_i := 1 if (dir == "down" or dir == "right") else -1
	var next_idx := wrapi(idx + delta_i, 0, btns.size())
	btns[next_idx].grab_focus()

func step_focus_hold(dir: String, delta: float) -> void:
	if dir == "":
		_focus_hold_dir = ""
		_focus_hold_timer = 0.0
		_focus_repeating = false
		return
	if _focus_hold_dir != dir:
		_focus_hold_dir = dir
		_focus_hold_timer = FOCUS_REPEAT_DELAY
		_focus_repeating = false
		_move_focus_dir(dir)
		return
	_focus_hold_timer -= delta
	while _focus_hold_timer <= 0.0:
		_move_focus_dir(dir)
		_focus_repeating = true
		_focus_hold_timer += FOCUS_REPEAT_INTERVAL

func _current_held_overlay_dir() -> String:
	if Input.is_action_pressed("ui_down") or Input.is_action_pressed("move_down"):
		return "down"
	if Input.is_action_pressed("ui_up") or Input.is_action_pressed("move_up"):
		return "up"
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
		return "right"
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("move_left"):
		return "left"
	return ""

func _input(event: InputEvent) -> void:
	if GameState != null and GameState.has_method("detect_input_device"):
		GameState.detect_input_device(event)
	var overlay := _active_overlay_root()
	if overlay == null:
		if story_card_panel != null and story_card_panel.visible and event is InputEventJoypadButton:
			var jbs := event as InputEventJoypadButton
			if jbs.pressed and (jbs.button_index == JOY_BUTTON_A or jbs.button_index == JOY_BUTTON_B):
				hide_story_card()
				get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		if not jb.pressed:
			return
		match jb.button_index:
			JOY_BUTTON_DPAD_DOWN:
				step_focus_hold("down", 0.0)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_UP:
				step_focus_hold("up", 0.0)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_RIGHT:
				step_focus_hold("right", 0.0)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_LEFT:
				step_focus_hold("left", 0.0)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_A:
				var vp := get_viewport()
				var owner := vp.gui_get_focus_owner() if vp != null else null
				var btns: Array[Button] = []
				_collect_focus_buttons(overlay, btns)
				if owner is Button and btns.has(owner as Button) and not (owner as Button).disabled:
					(owner as Button).emit_signal("pressed")
				elif not btns.is_empty():
					btns[0].grab_focus()
					btns[0].emit_signal("pressed")
				get_viewport().set_input_as_handled()
			JOY_BUTTON_B:
				if iap_panel != null and iap_panel.visible:
					close_iap()
					get_viewport().set_input_as_handled()
				elif modal_backdrop != null and modal_backdrop.visible:
					_close_modal()
					get_viewport().set_input_as_handled()
				elif pause_panel != null and pause_panel.visible:
					close_pause()
					get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_animate_title(delta)
	if _active_overlay_root() != null:
		var held := _current_held_overlay_dir()
		if held != "" and _focus_hold_dir == held:
			step_focus_hold(held, delta)
		elif held == "":
			_focus_hold_dir = ""
			_focus_hold_timer = 0.0
			_focus_repeating = false
	else:
		_focus_hold_dir = ""
		_focus_hold_timer = 0.0
		_focus_repeating = false
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_lbl.visible = false
	if caption_timer > 0.0:
		caption_timer -= delta
		_caption_elapsed += delta
		var fade_window := 1.15
		for entry in _caption_word_entries:
			var wlbl: Label = entry.get("lbl", null)
			if wlbl == null or not is_instance_valid(wlbl):
				continue
			if caption_timer <= fade_window:
				var out_t := clampf((fade_window - caption_timer - float(entry.get("out_delay", 0.0))) / 0.50, 0.0, 1.0)
				wlbl.modulate = Color.WHITE.lerp(Color(1.0, 0.85, 0.45, 0.0), out_t)
			else:
				var in_t := clampf((_caption_elapsed - float(entry.get("in_delay", 0.0))) / 0.22, 0.0, 1.0)
				wlbl.modulate = Color(1.0, 1.0, 1.0, in_t)
		# The dark band fades with its words, so no empty bar is left behind.
		var band_a := clampf(_caption_elapsed / 0.2, 0.0, 1.0)
		if caption_timer <= fade_window:
			band_a = minf(band_a, clampf((caption_timer - 0.25) / (fade_window - 0.6), 0.0, 1.0))
		caption_lbl.self_modulate.a = band_a
		if caption_timer <= 0.0:
			caption_lbl.visible = false
			caption_lbl.self_modulate.a = 1.0
			_clear_caption_words()
	if _story_card_timer > 0.0:
		_story_card_timer -= delta
		if _story_card_timer <= 0.0:
			hide_story_card()
		elif _story_card_timer <= 0.45 and story_card_panel != null:
			story_card_panel.modulate.a = clampf(_story_card_timer / 0.45, 0.0, 1.0)
	if _hint_timer > 0.0:
		_hint_timer -= delta
		if _hint_timer <= 0.0:
			hide_onboarding_hint()

# Mute state is shown with a brass-disc icon; the state is also exposed as metadata
# ("muted") so tests and tools can read it without relying on emoji glyphs.
func _sync_mute_icon() -> void:
	if btn_mute == null:
		return
	var m := bool(GameState.muted)
	btn_mute.text = ""
	btn_mute.icon = LBStyle.icon("sound_off" if m else "sound_on")
	btn_mute.set_meta("muted", m)
	btn_mute.tooltip_text = I18n.tr_text("menu.mute") if I18n.TR.has("menu.mute") else ("Ses kapalı" if m else "Ses açık")

func _hud_icon(icon_name: String, tint: Color, sz: float = 18.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = LBStyle.icon(icon_name)
	tr.modulate = tint
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func set_relic_status(found: int, total: int) -> void:
	relic_status = Vector2i(found, total)

# Returns how many belongings are still missing in this stage.
func _fill_end_relics(ch: Dictionary) -> int:
	if end_relic_row == null:
		return 0
	for c in end_relic_row.get_children():
		c.queue_free()
	var relics: Array = ch.get("relics", [])
	if relics.is_empty():
		end_relic_row.visible = false
		end_relic_lbl.visible = false
		return 0
	var skey := RelicsData.stage_key(ch)
	var got := 0
	for r in relics:
		var has := GameState.has_relic(skey, String(r["id"]))
		if has:
			got += 1
		var cell := VBoxContainer.new()
		cell.alignment = BoxContainer.ALIGNMENT_CENTER
		var disc := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#5a3a1e") if has else Color(0.12, 0.09, 0.07, 0.9)
		st.set_corner_radius_all(30)
		st.border_color = Color("#ffcf6a") if has else Color("#6e5a44")
		st.set_border_width_all(2)
		st.content_margin_left = 6
		st.content_margin_right = 6
		st.content_margin_top = 6
		st.content_margin_bottom = 6
		disc.add_theme_stylebox_override("panel", st)
		var ic := TextureRect.new()
		ic.texture = load(RelicsData.icon_path(String(r.get("icon", "photo"))))
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(40, 40)
		ic.modulate = Color("#ffe3a0") if has else Color(0.42, 0.36, 0.3, 0.9)
		disc.add_child(ic)
		cell.add_child(disc)
		var nm := Label.new()
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 16)
		nm.add_theme_color_override("font_color", Color("#f2e5c8") if has else Color("#9c8c74"))
		nm.text = I18n.tr_text(String(r["name_key"])) if has else "?"
		nm.custom_minimum_size = Vector2(96, 0)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_child(nm)
		end_relic_row.add_child(cell)
	var missing := relics.size() - got
	end_relic_lbl.text = I18n.tr_text("end.relics") % [got, relics.size()]
	if missing > 0:
		end_relic_lbl.text += "\n" + I18n.tr_text("end.relics_missing")
	end_relic_lbl.visible = true
	end_relic_row.visible = true
	return missing

func _logo_texture() -> Texture2D:
	return LBStyle.tex(LBStyle.UI + ("logo_tr.png" if GameState.lang == "tr" else "logo_en.png"))

# Logo box for a given "font size" (keeps the old heading scale steps).
func _logo_size(fs: int) -> Vector2:
	var t := _logo_texture()
	var h := float(fs) * 1.9
	if t == null or t.get_height() == 0:
		return Vector2(h * 4.0, h)
	return Vector2(h * float(t.get_width()) / float(t.get_height()), h)

func set_lantern_state(raised: bool, allowed: bool) -> void:
	_lantern_allowed = allowed
	if btn_lantern == null:
		return
	btn_lantern.visible = allowed
	btn_lantern.modulate = Color(1.25, 1.1, 0.75) if raised else Color(0.8, 0.78, 0.75)
	if btn_lantern.icon_rect != null:
		btn_lantern.icon_rect.modulate = Color("#b8560f") if raised else LBStyle.INK
