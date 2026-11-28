class_name InteriorOverlay
extends CanvasLayer

# A painted room the player can search by tapping furniture. One spot may hide one of
# Grandpa's belongings; the others answer with a short line.

signal relic_found(relic_id: String)
signal closed

const IMG_SIZE := Vector2(1280, 720)

# Spot rectangles are in painting pixels (1280x720).
const ROOMS := {
	"dede_evi": {
		"art": "res://assets/ch1/interior_dede_evi.jpg",
		"title_key": "room.dede_evi.title",
		"relic_spot": "sandik",
		"spots": [
			{"id": "sandik", "rect": Rect2(462, 446, 276, 162), "text_key": "room.dede_evi.sandik"},
			{"id": "raf", "rect": Rect2(436, 180, 288, 92), "text_key": "room.dede_evi.raf"},
			{"id": "testi", "rect": Rect2(340, 500, 104, 112), "text_key": "room.dede_evi.testi"},
			{"id": "sedir", "rect": Rect2(800, 364, 460, 178), "text_key": "room.dede_evi.sedir"},
			{"id": "cerceve", "rect": Rect2(856, 148, 124, 160), "text_key": "room.dede_evi.cerceve"},
			{"id": "pencere", "rect": Rect2(106, 96, 240, 326), "text_key": "room.dede_evi.pencere"},
		],
	},
}

var root: Control
var art: TextureRect
var spots_root: Control
var title_lbl: Label
var line_panel: PanelContainer
var line_lbl: Label
var btn_exit: Button
var reveal: TextureRect
var reveal_lbl: Label

var room_id := ""
var relic: Dictionary = {}
var relic_taken := false
var _spot_buttons: Array[Button] = []
var _searched := {}
var _t := 0.0

func _init() -> void:
	layer = 45

func _ready() -> void:
	visible = false
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	LBStyle.apply_theme(root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.03, 0.02)
	root.add_child(bg)

	art = TextureRect.new()
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(art)

	spots_root = Control.new()
	spots_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	spots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(spots_root)

	title_lbl = Label.new()
	title_lbl.name = "RoomTitle"
	title_lbl.add_theme_font_size_override("font_size", LBStyle.ts(24))
	title_lbl.add_theme_color_override("font_color", LBStyle.CREAM)
	title_lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.03))
	title_lbl.add_theme_constant_override("outline_size", 8)
	var hf := LBStyle.font_heading()
	if hf != null:
		title_lbl.add_theme_font_override("font", hf)
	root.add_child(title_lbl)

	line_panel = PanelContainer.new()
	line_panel.name = "RoomLine"
	line_panel.add_theme_stylebox_override("panel", LBStyle.paper_panel())
	line_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(line_panel)
	line_lbl = Label.new()
	line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_lbl.add_theme_font_size_override("font_size", LBStyle.ts(20))
	line_lbl.add_theme_color_override("font_color", LBStyle.INK)
	line_panel.add_child(line_lbl)

	reveal = TextureRect.new()
	reveal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reveal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	reveal.modulate = Color(1, 0.86, 0.45, 0)
	reveal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(reveal)
	reveal_lbl = Label.new()
	reveal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reveal_lbl.add_theme_font_size_override("font_size", LBStyle.ts(26))
	reveal_lbl.add_theme_color_override("font_color", LBStyle.AMBER)
	reveal_lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.03))
	reveal_lbl.add_theme_constant_override("outline_size", 8)
	reveal_lbl.modulate.a = 0.0
	root.add_child(reveal_lbl)

	btn_exit = Button.new()
	btn_exit.name = "RoomExit"
	LBStyle.style_button(btn_exit, true, LBStyle.ts(18))
	btn_exit.pressed.connect(close)
	root.add_child(btn_exit)

	get_viewport().size_changed.connect(_layout)

func open(p_room_id: String, p_relic: Dictionary, already_found: bool) -> void:
	if not ROOMS.has(p_room_id):
		return
	room_id = p_room_id
	relic = p_relic
	relic_taken = already_found or p_relic.is_empty()
	_searched.clear()
	var room: Dictionary = ROOMS[room_id]
	art.texture = load(String(room["art"]))
	title_lbl.text = I18n.tr_text(String(room["title_key"]))
	btn_exit.text = I18n.tr_text("room.exit")
	_say(I18n.tr_text("room.hint"))
	reveal.modulate.a = 0.0
	reveal_lbl.modulate.a = 0.0
	for b in _spot_buttons:
		b.queue_free()
	_spot_buttons.clear()
	for s in room["spots"]:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		b.set_meta("spot", s)
		var empty := StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, empty)
		var spark := Label.new()
		spark.name = "Spark"
		spark.text = "✦"
		spark.add_theme_font_size_override("font_size", 26)
		spark.add_theme_color_override("font_color", Color(1, 0.93, 0.62))
		spark.add_theme_color_override("font_outline_color", Color(0.25, 0.14, 0.04))
		spark.add_theme_constant_override("outline_size", 6)
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(spark)
		b.pressed.connect(_on_spot.bind(b))
		spots_root.add_child(b)
		_spot_buttons.append(b)
	visible = true
	_layout()
	if not _spot_buttons.is_empty():
		_spot_buttons[0].grab_focus()

func close() -> void:
	if not visible:
		return
	visible = false
	emit_signal("closed")

func _say(txt: String) -> void:
	line_lbl.text = txt
	_layout.call_deferred()

func _on_spot(b: Button) -> void:
	var s: Dictionary = b.get_meta("spot")
	var sid := String(s["id"])
	_searched[sid] = true
	var spark := b.get_node_or_null("Spark")
	if spark != null:
		spark.visible = false
	Audio.play_page_turn()
	var room: Dictionary = ROOMS[room_id]
	if sid == String(room.get("relic_spot", "")) and not relic_taken:
		relic_taken = true
		_show_reveal()
		Audio.play_chime()
		emit_signal("relic_found", String(relic.get("id", "")))
		return
	if sid == String(room.get("relic_spot", "")):
		_say(I18n.tr_text("room.empty"))
	else:
		_say(I18n.tr_text(String(s["text_key"])))

func _show_reveal() -> void:
	reveal.texture = load(RelicsData.icon_path(String(relic.get("icon", "photo"))))
	reveal_lbl.text = I18n.tr_text(String(relic.get("name_key", "")))
	_say(I18n.tr_text("room.found"))
	_layout()
	reveal.scale = Vector2(0.4, 0.4)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(reveal, "modulate:a", 1.0, 0.35)
	tw.tween_property(reveal, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(reveal_lbl, "modulate:a", 1.0, 0.45)

func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	for i in _spot_buttons.size():
		var spark := _spot_buttons[i].get_node_or_null("Spark") as Label
		if spark != null and spark.visible:
			spark.modulate.a = 0.45 + 0.4 * sin(_t * 2.6 + float(i) * 1.3)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func _map_rect(r: Rect2) -> Rect2:
	var vs := root.get_viewport_rect().size
	var sc := maxf(vs.x / IMG_SIZE.x, vs.y / IMG_SIZE.y)
	var off := (vs - IMG_SIZE * sc) * 0.5
	return Rect2(off + r.position * sc, r.size * sc)

func _layout() -> void:
	if root == null:
		return
	var vs := root.get_viewport_rect().size
	for b in _spot_buttons:
		var s: Dictionary = b.get_meta("spot")
		var rr := _map_rect(s["rect"])
		b.position = rr.position
		b.size = rr.size
		var spark := b.get_node_or_null("Spark") as Label
		if spark != null:
			spark.position = rr.size * 0.5 - Vector2(10, 18)
	title_lbl.position = Vector2(24, 18)
	var lw := minf(vs.x - 48.0, 760.0)
	line_lbl.custom_minimum_size = Vector2(lw - 40.0, 0)
	line_panel.custom_minimum_size = Vector2(lw, 0)
	line_panel.size = Vector2(lw, 0)
	line_panel.size = line_panel.get_combined_minimum_size()
	line_panel.position = Vector2((vs.x - lw) * 0.5, vs.y - 20.0 - line_panel.size.y)
	btn_exit.size = btn_exit.get_combined_minimum_size()
	btn_exit.position = Vector2(vs.x - btn_exit.size.x - 24.0, 16.0)
	var rs := minf(vs.y * 0.34, 240.0)
	reveal.size = Vector2(rs, rs)
	reveal.pivot_offset = reveal.size * 0.5
	reveal.position = Vector2((vs.x - rs) * 0.5, vs.y * 0.22)
	reveal_lbl.size = Vector2(vs.x, 40)
	reveal_lbl.position = Vector2(0, reveal.position.y + rs + 6.0)
