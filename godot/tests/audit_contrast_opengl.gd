extends SceneTree

const OUT_DIR := "C:/Users/kmc13/.gemini/antigravity/brain/e3ee8144-9e20-4cd7-9f83-c90b402d9b7f/scratch"

func _luma(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b

func _sample_rect_luma(img: Image, rect: Rect2i) -> float:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := clampi(rect.position.x, 0, maxi(0, w - 1))
	var y0 := clampi(rect.position.y, 0, maxi(0, h - 1))
	var x1 := clampi(rect.end.x, x0 + 1, w)
	var y1 := clampi(rect.end.y, y0 + 1, h)
	var acc := 0.0
	var cnt := 0
	for py in range(y0, y1, 2):
		for px in range(x0, x1, 2):
			acc += _luma(img.get_pixel(px, py))
			cnt += 1
	return acc / float(maxi(1, cnt))

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	if gs != null:
		gs.set("prologue_seen", true)
		gs.set("full_unlocked", true)
		gs.set("completed_chapters", [0, 1, 2, 3, 4, 5])
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var m: Node = packed.instantiate()
	root.add_child(m)
	for _i in range(4):
		await process_frame

	var chs: Array = ChaptersData.get_all()
	for idx in range(chs.size()):
		m.call("_setup_chapter", idx, false)
		var hud: CanvasLayer = m.get("hud") as CanvasLayer
		if hud != null:
			hud.visible = false
		for _f in range(6):
			await process_frame
		var w: Node = m.get("world")
		var d: Node2D = w.get("defne") as Node2D
		if d != null:
			d.set("paused", true)
		var ch: Dictionary = chs[idx]
		var cid := String(ch.get("id", "ch%d" % (idx + 1)))
		var img: Image = root.get_texture().get_image()
		if img != null and img.get_width() > 0 and img.get_height() > 0:
			var out_path := "%s/contrast_ch%d.png" % [OUT_DIR, idx + 1]
			img.save_png(out_path)
			var iw := img.get_width()
			var ih := img.get_height()
			var canvas_xform: Transform2D = root.get_canvas_transform()
			var defne_scr: Vector2 = canvas_xform * (d.global_position + Vector2(0.0, -56.0)) if d != null else Vector2(iw * 0.4, ih * 0.65)
			var dx := clampi(int(round(defne_scr.x)), 40, iw - 40)
			var dy := clampi(int(round(defne_scr.y)), 40, ih - 40)
			var ground_scr: Vector2 = canvas_xform * (d.global_position + Vector2(96.0, 12.0)) if d != null else Vector2(iw * 0.5, ih * 0.8)
			var gx := clampi(int(round(ground_scr.x)), 40, iw - 40)
			var gy := clampi(int(round(ground_scr.y)), 20, ih - 24)
			var y_player := _sample_rect_luma(img, Rect2i(dx - 24, dy - 36, 48, 72))
			var y_ground := _sample_rect_luma(img, Rect2i(gx - 36, gy - 12, 72, 24))
			var y_bg := _sample_rect_luma(img, Rect2i(int(iw * 0.55), int(ih * 0.14), int(iw * 0.30), int(ih * 0.18)))
			var l1 := maxf(y_player, y_bg)
			var l2 := minf(y_player, y_bg)
			var ratio_pb := (l1 + 0.05) / (l2 + 0.05)
			var diff_gb := absf(y_ground - y_bg)
			print("[CONTRAST_AUDIT] ch=%d(%s) Y_player=%.4f Y_ground=%.4f Y_bg=%.4f ratio_player_bg=%.3f diff_ground_bg=%.4f saved=%s" % [
				idx + 1, cid, y_player, y_ground, y_bg, ratio_pb, diff_gb, out_path
			])
		else:
			print("[CONTRAST_AUDIT] ch=%d(%s) ERROR_EMPTY_IMAGE" % [idx + 1, cid])
		if hud != null:
			hud.visible = true

	m.get_parent().remove_child(m)
	m.queue_free()
	await process_frame
	quit(0)
