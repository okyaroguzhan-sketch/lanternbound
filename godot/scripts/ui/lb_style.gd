class_name LBStyle
extends RefCounted
# "Bekçinin Defteri" UI kit: shared textures, fonts, colours and style helpers.
# Every UI script should take its look from here instead of building StyleBoxFlat by hand.

const INK := Color("#3b2a1e")
const INK_SOFT := Color("#5a4330")
const CREAM := Color("#f7ebd3")
const CREAM_DIM := Color("#e4d3b2")
const AMBER := Color("#ffc86b")
const BRASS := Color("#b8863b")
const KILIM_RED := Color("#a33a2a")
const TEAL := Color("#2f8c8c")

const UI := "res://assets/ui/"
const FONT_DIR := "res://assets/fonts/"

static var _cache: Dictionary = {}
static var _theme: Theme = null

static func tex(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_cache[path] = t
	return t

static func icon(icon_name: String) -> Texture2D:
	return tex(UI + "icons/icon_%s.svg" % icon_name)

static func _font(file: String) -> Font:
	var key := "font:" + file
	if _cache.has(key):
		return _cache[key]
	var f: Font = null
	if ResourceLoader.exists(FONT_DIR + file):
		f = load(FONT_DIR + file)
	# Stars, check marks and page dots are not in Alegreya/Caveat: fall back to a tiny symbols font.
	if f != null and file != SYMBOLS_FONT:
		var sym := _font(SYMBOLS_FONT)
		if sym != null and not f.fallbacks.has(sym):
			var fb := f.fallbacks.duplicate()
			fb.append(sym)
			f.fallbacks = fb
	_cache[key] = f
	return f

const SYMBOLS_FONT := "LB_Symbols.ttf"

# Engine default font (labels without an override) also gets the symbols fallback.
static func install_symbol_fallback() -> void:
	var sym := _font(SYMBOLS_FONT)
	var df := ThemeDB.fallback_font
	if sym != null and df != null and not df.fallbacks.has(sym):
		var fb := df.fallbacks.duplicate()
		fb.append(sym)
		df.fallbacks = fb

static func font_display() -> Font:
	return _font("Alegreya-ExtraBold.ttf")

static func font_heading() -> Font:
	return _font("Alegreya-Bold.ttf")

static func font_body() -> Font:
	return _font("AlegreyaSans-Medium.ttf")

static func font_body_bold() -> Font:
	return _font("AlegreyaSans-Bold.ttf")

static func font_hand() -> Font:
	return _font("Caveat-Bold.ttf")

static func sb(path: String, margin: float, content: Vector4 = Vector4(14, 10, 14, 10)) -> StyleBox:
	var t := tex(path)
	if t == null:
		var fb := StyleBoxFlat.new()
		fb.bg_color = Color(0.12, 0.09, 0.06, 0.9)
		fb.set_corner_radius_all(8)
		return fb
	var s := StyleBoxTexture.new()
	s.texture = t
	s.texture_margin_left = margin
	s.texture_margin_right = margin
	s.texture_margin_top = margin
	s.texture_margin_bottom = margin
	s.content_margin_left = content.x
	s.content_margin_top = content.y
	s.content_margin_right = content.z
	s.content_margin_bottom = content.w
	return s

# Dark leather-notebook panel (HUD, modals, battle card). Cream text reads well on it.
static func panel() -> StyleBox:
	# Content margins stay 0: every panel in the game already pads with its own MarginContainer.
	return sb(UI + "panel_dark.png", 26.0, Vector4(0, 0, 0, 0))

# Aged paper panel (notes, letters). Use ink-coloured text on it.
static func paper_panel() -> StyleBox:
	return sb(UI + "panel_paper.png", 26.0, Vector4(12, 10, 12, 10))

static func note() -> StyleBox:
	return sb(UI + "note_pinned.png", 22.0, Vector4(30, 8, 14, 8))

static func slip() -> StyleBox:
	return sb(UI + "slip_toast.png", 18.0, Vector4(18, 8, 18, 8))

static func focus_ring() -> StyleBox:
	return sb(UI + "btn_focus.png", 14.0, Vector4(0, 0, 0, 0))

# Paper-tag button (default) or red wax-seal button (primary action).
static func style_button(b: Button, primary: bool = false, font_size: int = -1) -> void:
	if b == null:
		return
	var base := "btn_seal" if primary else "btn_paper"
	var cm := Vector4(12, 6, 12, 6)
	b.add_theme_stylebox_override("normal", sb(UI + base + ".png", 22.0, cm))
	b.add_theme_stylebox_override("hover", sb(UI + base + "_hover.png", 22.0, cm))
	b.add_theme_stylebox_override("pressed", sb(UI + base + "_pressed.png", 22.0, cm))
	b.add_theme_stylebox_override("hover_pressed", sb(UI + base + "_pressed.png", 22.0, cm))
	b.add_theme_stylebox_override("disabled", sb(UI + ("btn_paper_disabled.png" if not primary else "btn_seal_pressed.png"), 22.0, cm))
	b.add_theme_stylebox_override("focus", focus_ring())
	var fc := CREAM if primary else INK
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_disabled_color", Color(fc, 0.55))
	b.add_theme_color_override("icon_normal_color", fc)
	b.add_theme_color_override("icon_hover_color", fc)
	b.add_theme_color_override("icon_pressed_color", fc)
	b.add_theme_color_override("icon_focus_color", fc)
	b.add_theme_constant_override("icon_max_width", 24)
	b.add_theme_constant_override("h_separation", 8)
	var f := font_body_bold()
	if f != null:
		b.add_theme_font_override("font", f)
	if font_size > 0:
		b.add_theme_font_size_override("font_size", font_size)

# Small round brass button with an icon (pause, sound, language...).
static func style_disc_button(b: Button, icon_name: String, sz: float = 48.0) -> void:
	if b == null:
		return
	var cm := Vector4(0, 0, 0, 0)
	b.add_theme_stylebox_override("normal", sb(UI + "disc_brass.png", 0.0, cm))
	b.add_theme_stylebox_override("hover", sb(UI + "disc_brass_glow.png", 0.0, cm))
	b.add_theme_stylebox_override("pressed", sb(UI + "disc_brass_pressed.png", 0.0, cm))
	b.add_theme_stylebox_override("hover_pressed", sb(UI + "disc_brass_pressed.png", 0.0, cm))
	b.add_theme_stylebox_override("focus", sb(UI + "disc_brass_glow.png", 0.0, cm))
	b.icon = icon(icon_name)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = false
	b.add_theme_constant_override("icon_max_width", int(sz * 0.46))
	for k in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, INK)
	b.custom_minimum_size = Vector2(sz, sz)

static func style_bar(bar: ProgressBar, kind: String = "amber") -> void:
	if bar == null:
		return
	var fill_path := UI + "bar_fill_%s.png" % kind
	bar.add_theme_stylebox_override("background", sb(UI + "bar_bg.png", 7.0, Vector4(0, 0, 0, 0)))
	bar.add_theme_stylebox_override("fill", sb(fill_path, 7.0, Vector4(0, 0, 0, 0)))

static func kilim_strip(w: float = 140.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex(UI + "kilim_strip.png")
	tr.stretch_mode = TextureRect.STRETCH_TILE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.custom_minimum_size = Vector2(w, 12)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

# Removes pictographic emoji (keeps letters, digits, punctuation, arrows) so text never
# shows platform emoji glyphs that clash with the painted art.
static func strip_emoji(s: String) -> String:
	var out := ""
	for i in range(s.length()):
		var c := s.unicode_at(i)
		var is_emoji := (c >= 0x1F000 and c <= 0x1FAFF) or (c >= 0x2600 and c <= 0x27BF) or c == 0xFE0F or c == 0x200D or (c >= 0x2B00 and c <= 0x2BFF)
		if not is_emoji:
			out += String.chr(c)
	return out.strip_edges()

static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	var body := font_body()
	if body != null:
		t.default_font = body
	t.default_font_size = 18
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", Color(0.08, 0.05, 0.03, 0.85))
	var cm := Vector4(12, 6, 12, 6)
	t.set_stylebox("normal", "Button", sb(UI + "btn_paper.png", 22.0, cm))
	t.set_stylebox("hover", "Button", sb(UI + "btn_paper_hover.png", 22.0, cm))
	t.set_stylebox("pressed", "Button", sb(UI + "btn_paper_pressed.png", 22.0, cm))
	t.set_stylebox("hover_pressed", "Button", sb(UI + "btn_paper_pressed.png", 22.0, cm))
	t.set_stylebox("disabled", "Button", sb(UI + "btn_paper_disabled.png", 22.0, cm))
	t.set_stylebox("focus", "Button", focus_ring())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		t.set_color(k, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(INK, 0.5))
	var bb := font_body_bold()
	if bb != null:
		t.set_font("font", "Button", bb)
	t.set_constant("icon_max_width", "Button", 24)
	t.set_constant("h_separation", "Button", 8)
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_stylebox("panel", "Panel", panel())
	t.set_stylebox("background", "ProgressBar", sb(UI + "bar_bg.png", 7.0, Vector4(0, 0, 0, 0)))
	t.set_stylebox("fill", "ProgressBar", sb(UI + "bar_fill_amber.png", 7.0, Vector4(0, 0, 0, 0)))
	t.set_color("font_color", "RichTextLabel", CREAM)
	if body != null:
		t.set_font("normal_font", "RichTextLabel", body)
	_theme = t
	return t

# Apply the kit theme to a control subtree root.
static func apply_theme(root: Control) -> void:
	if root != null:
		root.theme = theme()


# Reading-text size (Settings → Large text). Only body/caption text scales; layout chrome stays.
static func ts(size: int) -> int:
	var big := false
	if Engine.get_main_loop() != null:
		var gs = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("GameState")
		if gs != null:
			big = bool(gs.get("large_text"))
	return int(round(float(size) * (1.2 if big else 1.0)))
