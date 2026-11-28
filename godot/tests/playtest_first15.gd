extends SceneTree
# First-15-minutes playtest bot. Plays a fresh save like a first-time player
# (reads slides, walks right, jumps obstacles, fights, picks choices) and logs
# a per-second timeline of what is on screen. Run with --fixed-fps 60.

const HARNESS := "res://tests/e2e/e2e_harness.gd"
const READ_SLIDE := 6.0      # seconds a first-time player spends on a story slide
const READ_CHOICE := 5.0
const MAX_GAME_SEC := 1200.0

var h
var t := 0.0
var events: Array = []
var last := {}
var text_busy := {}         # second -> number of simultaneous text elements
var first := {}

func _initialize() -> void:
	_run.call_deferred()

func log_ev(kind: String, txt: String) -> void:
	events.append("%6.1f  %-10s %s" % [t, kind, txt.substr(0, 90).replace("\n", " ")])
	if not first.has(kind):
		first[kind] = t

func tick() -> void:
	await process_frame
	t += 1.0 / 60.0
	var hud = h.get_hud()
	var m = h.get_main()
	var watch := {
		"caption": hud.caption_lbl.visible and hud.caption_lbl.text != "",
		"toast": hud.toast_lbl.visible,
		"card": hud.story_card_panel.visible,
		"hint": hud.hint_panel.visible,
		"slide": h.get_storybook().visible,
		"modal": hud.modal_backdrop.visible,
		"battle": h.get_battle().visible,
		"end": hud.end_panel.visible,
	}
	var texts := {"caption": hud.caption_lbl.text, "toast": hud.toast_lbl.text, "card": hud.story_card_title.text,
		"hint": "", "slide": "", "modal": hud.modal_title.text, "battle": "", "end": hud.end_lbl.text}
	for k in watch:
		var on: bool = watch[k]
		var key := "%s|%s" % [k, texts[k]]
		if on and not last.get(key, false):
			log_ev(k, String(texts[k]))
		last[key] = on
	var n := 0
	for k in ["caption", "toast", "card", "hint"]:
		if watch[k]:
			n += 1
	var sec := int(t)
	text_busy[sec] = maxi(int(text_busy.get(sec, 0)), n)

func wait_sec(s: float) -> void:
	var end := t + s
	while t < end:
		await tick()

func _run() -> void:
	h = load(HARNESS).new(self)
	h.reset_clean_save({"prologue_seen": false, "tutorial_seen": false, "difficulty": "story"})
	await h.boot_main()
	var m = h.get_main()
	var hud = h.get_hud()
	await wait_sec(3.0)
	log_ev("action", "tap Begin the Walk")
	h.tap_control(hud.title_btn_play)
	await tick()
	var stage_target := 3
	var control_logged := false
	var stall := 0.0
	var last_x := -1.0
	var next_dbg := 0.0
	var max_x := 0.0
	var max_x_t := 0.0
	var last_warmth := 100.0
	var last_ko := 0
	while t < MAX_GAME_SEC:
		if t >= next_dbg:
			next_dbg = t + 60.0
			var dd = m.world.defne
			log_ev("dbg", "x=%.1f paused=%s mom=%s choice=%s stage=%d" % [dd.get_progress_x(), str(dd.paused), str(m._nearest_moment().get("id","")), str(m._nearest_choice().get("id","")), int(m.current_stage)])
		var sb = h.get_storybook()
		if sb.visible:
			await wait_sec(READ_SLIDE)
			if sb.visible:
				h.tap_control(sb.btn_next)
			await tick()
			continue
		if hud.modal_backdrop.visible:
			await wait_sec(READ_CHOICE)
			var ba = hud.find_child("BtnChoice_a", true, false)
			if ba != null and ba.is_visible_in_tree():
				log_ev("action", "choose A")
				h.tap_control(ba)
			else:
				h.tap_control(hud.modal_close)
			await tick()
			continue
		if h.get_battle().visible:
			log_ev("action", "battle start")
			var t0 := t
			var bt0 := Time.get_ticks_msec()
			await h.fight_battle_to_win(40, false)
			# fight_battle_to_win advances real frames; approximate game time from wall-clock
			t = t0 + float(Time.get_ticks_msec() - bt0) / 1000.0
			log_ev("action", "battle end (%.0fs)" % (t - t0))
			continue
		if hud.end_panel.visible:
			log_ev("action", "stage clear %s" % String(m.chapter.get("roman", "")))
			if int(m.current_stage) >= stage_target:
				break
			await wait_sec(4.0)
			h.tap_control(hud.btn_end_next)
			max_x = 0.0
			max_x_t = t
			last_warmth = 100.0
			await tick()
			continue
		var d = m.world.defne
		if d == null or d.paused:
			await tick()
			continue
		if not control_logged:
			control_logged = true
			log_ev("CONTROL", "player can move")
		var px: float = d.get_progress_x()
		if px > max_x + 0.5:
			max_x = px
			max_x_t = t
		elif t - max_x_t > 12.0:
			log_ev("STUCK", "no progress past x=%.1f for 12s -> skip ahead" % max_x)
			h.place_defne_at_world_x(max_x + 7.0)
			max_x += 7.0
			max_x_t = t
		var wnow := float(m.warmth)
		if wnow < last_warmth - 1.0:
			log_ev("hurt", "warmth %.0f -> %.0f at x=%.1f" % [last_warmth, wnow, px])
		last_warmth = wnow
		if int(m.knockout_count) > last_ko:
			last_ko = int(m.knockout_count)
			log_ev("KO", "knocked out at x=%.1f" % px)
		# interact with moments / choices when in range
		if not m._nearest_moment().is_empty() or not m._nearest_choice().is_empty():
			h.release_action("move_right")
			await wait_sec(0.4)
			h.tap_action("interact", 2)
			await wait_sec(0.6)
			continue
		h.press_action("move_right")
		var ch: Dictionary = m.chapter
		var need_jump := false
		for g in ch.get("gaps", []):
			var gs := float(g["x_start"])
			if gs - px > 0.0 and gs - px < 1.4:
				need_jump = true
		for hz in ch.get("hazards", []):
			var hx := float(hz["x"])
			if hx - px > 0.0 and hx - px < 1.8:
				need_jump = true
		if absf(px - last_x) < 0.01:
			stall += 1.0 / 60.0
		else:
			stall = 0.0
		last_x = px
		if stall > 0.8:
			need_jump = true
		if stall > 4.0:
			log_ev("STUCK", "x=%.1f -> nudged" % px)
			h.place_defne_at_world_x(px + 4.0)
			stall = 0.0
		if need_jump and d.is_on_floor():
			h.tap_action("jump", 6)
		await tick()
	h.release_action("move_right")
	print("=== TIMELINE ===")
	for e in events:
		print(e)
	print("=== FIRSTS ===")
	for k in first:
		print("%-10s %6.1f" % [k, first[k]])
	var busy2 := 0
	var busy3 := 0
	for s in text_busy:
		if int(text_busy[s]) >= 2:
			busy2 += 1
		if int(text_busy[s]) >= 3:
			busy3 += 1
	print("TEXT_OVERLAP seconds>=2: %d  >=3: %d  total: %.0f" % [busy2, busy3, t])
	quit(0)
