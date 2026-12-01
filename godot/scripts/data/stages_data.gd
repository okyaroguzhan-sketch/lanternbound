class_name StagesData
extends RefCounted

# Mario-style sub-stages: every chapter is played as X-1, X-2, X-3.
# Stage 1 is the original chapter data in ChaptersData. Stages 2 and 3 reuse the chapter's
# world (id, mode, art) and override layout, mood and goals with the dictionaries below.
const STAGE_COUNT := 3

static func overrides(chapter_id: String, stage: int) -> Dictionary:
	match "%s_%d" % [chapter_id, stage]:
		"zeytinlik_2":
			return _zeytinlik_night()
		"zeytinlik_3":
			return _zeytinlik_chase()
		_:
			return {}

static func stage_count(chapter_id: String) -> int:
	var n := 1
	while n < STAGE_COUNT and not overrides(chapter_id, n + 1).is_empty():
		n += 1
	return n

static func has_stage(chapter_id: String, stage: int) -> bool:
	return stage == 1 or not overrides(chapter_id, stage).is_empty()

# Terrain profile per stage (stage 1 uses ChaptersData.height_at's original curves).
static func height_at(chapter_id: String, stage: int, wx: float) -> float:
	match "%s_%d" % [chapter_id, stage]:
		"zeytinlik_2":
			return sin(wx * 0.07) * 0.9 + cos(wx * 0.15) * 0.3
		"zeytinlik_3":
			return sin(wx * 0.05) * 0.7 + maxf(0.0, (wx - 20.0) * 0.022)
		_:
			return 0.0

# ---------------------------------------------------------------------------
# I-2 · Gece Zeytinliği: dark grove, lantern reveals hidden plank bridges.
# ---------------------------------------------------------------------------
static func _zeytinlik_night() -> Dictionary:
	return {
		"stage": 2,
		"title_key": "ch1s2.title",
		"subtitle_key": "ch1s2.subtitle",
		"mission_key": "ch1s2.mission",
		"end_caption_key": "ch1s2.end",
		"length": 250.0,
		"bg_tint": Color("#5f6a9c"),
		"sky_top": Color("#0f1630"),
		"sky_bot": Color("#3b3f6e"),
		"ground_tint": Color("#9aa3c8"),
		"canvas_tint": Color("#3e4878"),
		"required_moments": ["ch1s2_lamp1", "ch1s2_lamp2", "ch1s2_lamp3"],
		"gaps": [
			{"x_start": 30.0, "x_end": 35.0},
			{"x_start": 62.0, "x_end": 69.5},
			{"x_start": 104.0, "x_end": 110.0},
			{"x_start": 150.0, "x_end": 158.0},
			{"x_start": 196.0, "x_end": 202.0},
		],
		"checkpoints": [
			{"id": "ch1s2_cp1", "x": 80.0},
			{"id": "ch1s2_cp2", "x": 168.0},
		],
		"risk_shrines": [],
		# Eylül and Poyraz together: Poyraz holds the rope that lowers a plank, braves the dark
		# bramble only by lantern light, and holds the old gate open while Eylül runs through.
		"switches": [
			{"id": "sw_ch1s2_rope", "x": 44.5, "clue_x": 41.0, "by": "poyraz", "send_radius": 6.0, "hold": 9.0, "done_key": "toast.poyraz_rope"},
			{"id": "sw_ch1s2_fetch", "x": 112.0, "clue_x": 109.0, "by": "poyraz", "send_radius": 5.0, "needs_lantern": true, "done_key": "toast.poyraz_fetch"},
			{"id": "sw_ch1s2_gate", "x": 143.5, "gate_x": 146.5, "clue_x": 141.0, "by": "poyraz", "send_radius": 5.0, "hold": 5.5, "done_key": "toast.poyraz_gate"},
		],
		"choices": [],
		"trails": [
			{"x0": 44.0, "x1": 50.0, "y0": 1.2, "y1": 5.4, "peak": 0.7, "n": 6},
			{"x0": 146.0, "x1": 158.0, "y0": 0.8, "y1": 1.4, "peak": 1.2, "n": 8, "lantern": true},
		],
		"captions": [
			{"at": 4.0, "text_key": "ch1s2.cap1"},
			{"at": 39.0, "text_key": "ch1s2.cap_rope"},
			{"at": 58.0, "text_key": "ch1s2.cap2"},
			{"at": 146.0, "text_key": "ch1s2.cap3"},
			{"at": 226.0, "text_key": "ch1s2.cap4"},
		],
		"moments": [
			{"id": "ch1s2_lamp1", "at": 24.0, "label_key": "prompt.lamp", "caption_key": "ch1s2.lamp1", "kind": "embers", "radius": 2.8},
			{"id": "ch1s2_lamp2", "at": 118.0, "label_key": "prompt.lamp", "caption_key": "ch1s2.lamp2", "kind": "embers", "radius": 2.8},
			{"id": "ch1s2_secret", "at": 186.0, "label_key": "moment.ch1s2_secret.title", "caption_key": "moment.ch1s2_secret.text", "kind": "secret", "radius": 2.6},
			{"id": "ch1s2_lamp3", "at": 236.0, "label_key": "prompt.lamp", "caption_key": "ch1s2.lamp3", "kind": "embers", "radius": 2.8},
		],
		"collectibles": [
			{"id": "c1s2_f1", "x": 14.0, "y": 1.3, "kind": "firefly"},
			{"id": "c1s2_f2", "x": 32.5, "y": 2.1, "kind": "firefly"},
			{"id": "c1s2_f3", "x": 50.0, "y": 5.5, "kind": "firefly"},
			{"id": "c1s2_f4", "x": 65.8, "y": 2.4, "kind": "firefly"},
			{"id": "c1s2_d1", "x": 92.0, "y": 0.25, "kind": "digSpot"},
			{"id": "c1s2_f5", "x": 107.0, "y": 2.4, "kind": "firefly"},
			{"id": "c1s2_f6", "x": 124.0, "y": 2.9, "kind": "firefly"},
			{"id": "c1s2_f7", "x": 154.0, "y": 2.6, "kind": "firefly"},
			{"id": "c1s2_f8", "x": 186.0, "y": 3.4, "kind": "firefly"},
			{"id": "c1s2_d2", "x": 208.0, "y": 0.25, "kind": "digSpot"},
			{"id": "c1s2_f9", "x": 230.0, "y": 1.4, "kind": "firefly"},
		],
		"ledges": [
			{"x": 32.5, "w": 3.6, "h": 1.30, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.36, "floating": true},
			# Grandpa's tree-top seat: only reachable from the plank Poyraz lowers on the rope.
			{"x": 46.4, "w": 3.2, "h": 2.60, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.32, "floating": true, "switch": "sw_ch1s2_rope"},
			{"x": 50.0, "w": 3.6, "h": 5.00, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.36, "floating": true},
			# Hidden plank bridge over the first dark ravine: only the lantern shows (and solidifies) it.
			{"x": 64.0, "w": 3.6, "h": 0.70, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true, "lantern_reveal": true},
			{"x": 67.8, "w": 3.6, "h": 1.30, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true, "lantern_reveal": true},
			{"x": 107.0, "w": 3.6, "h": 1.40, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.36, "floating": true},
			{"x": 124.0, "w": 6.19, "h": 1.50, "tex": "res://assets/ch1/stone_wall.png", "scale": 0.62},
			{"x": 152.2, "w": 3.6, "h": 0.90, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true, "lantern_reveal": true},
			{"x": 156.0, "w": 3.6, "h": 1.60, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true, "lantern_reveal": true},
			{"x": 182.0, "w": 3.6, "h": 1.40, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.36, "floating": true},
			{"x": 186.0, "w": 3.6, "h": 2.50, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.36, "floating": true, "lantern_reveal": true},
			{"x": 199.0, "w": 4.4, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.44, "crumble": true},
		],
		"hazards": [
			{"id": "h1s2_b1", "x": 38.5, "kind": "bramble", "radius": 0.85},
			{"id": "h1s2_b3", "x": 112.0, "kind": "bramble", "radius": 0.9, "light_shy": true},
			{"id": "h1s2_p1", "x": 88.0, "kind": "rolling_stone", "radius": 0.85, "patrol_range": 3.8, "patrol_speed": 2.2},
			{"id": "h1s2_p2", "x": 134.0, "kind": "bramble_patrol", "radius": 0.85, "patrol_range": 4.0, "patrol_speed": 2.0},
			{"id": "h1s2_p3", "x": 176.0, "kind": "rolling_stone", "radius": 0.85, "patrol_range": 4.2, "patrol_speed": 2.4},
			{"id": "h1s2_b2", "x": 222.0, "kind": "bramble", "radius": 0.85},
		],
		"encounters": [
			{
				"id": "enc_ch1s2_owl",
				"at": 140.0,
				"x": 140.0,
				"is_boss": false,
				"mechanic": "skirmish",
				"name_key": "enc.ch1s2_owl.name",
				"desc_key": "enc.ch1s2_owl.desc",
				"max_hp": 52,
				"atk_min": 8,
				"atk_max": 12,
				"tint": Color("#8a9ad6"),
				"sprite": "res://assets/ch1/thorn_wisp.png",
				"victory_key": "toast.skirmish_win",
				"title_key": "enc.ch1s2_owl.name",
			},
			{
				"id": "enc_ch1s2_stalker",
				"at": 212.0,
				"x": 212.0,
				"is_boss": false,
				"mechanic": "skirmish",
				"name_key": "enc.ch1_stalker.name",
				"desc_key": "spirit.ch1.desc",
				"max_hp": 60,
				"atk_min": 8,
				"atk_max": 13,
				"tint": Color("#7380c4"),
				"sprite": "res://assets/ch1/spirit_stalker.png",
				"victory_key": "toast.skirmish_win",
				"title_key": "enc.ch1_stalker.name",
				"sneak": {"period": 4.0, "open": 2.2},
			},
		],
		"props": [
			{"tex": "res://assets/ch1/olive_tree.png", "x": 8.0, "scale": 0.56, "z": -4, "tuck": 26},
			{"tex": "res://assets/ch1/shrine_altar.png", "x": 24.0, "scale": 0.34, "z": -2, "tuck": 16},
			{"tex": "res://assets/ch1/cypress_tree.png", "x": 40.0, "scale": 0.62, "z": -6, "tuck": 24},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 51.5, "scale": 0.82, "z": -4, "tuck": 28, "flip": true},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 96.0, "scale": 0.60, "z": 20, "tuck": -40},
			{"tex": "res://assets/ch1/shrine_altar.png", "x": 118.0, "scale": 0.34, "z": -2, "tuck": 16},
			{"tex": "res://assets/ch1/stone_house.png", "x": 138.0, "scale": 0.66, "z": -7, "tuck": 24, "flip": true},
			{"tex": "res://assets/ch1/cypress_tree.png", "x": 166.0, "scale": 0.62, "z": -5, "tuck": 24},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 190.0, "scale": 0.64, "z": 20, "tuck": -40, "flip": true},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 214.0, "scale": 0.56, "z": -4, "tuck": 26},
			{"tex": "res://assets/ch1/shrine_altar.png", "x": 236.0, "scale": 0.34, "z": -2, "tuck": 16},
			{"tex": "res://assets/ch1/campfire.png", "x": 244.0, "scale": 0.40, "z": -1, "tuck": 14},
		],
	}

# ---------------------------------------------------------------------------
# I-3 · Gölgenin Peşinde: a wall of mist chases Defne up the ridge; boss at the top.
# ---------------------------------------------------------------------------
static func _zeytinlik_chase() -> Dictionary:
	return {
		"stage": 3,
		"title_key": "ch1s3.title",
		"subtitle_key": "ch1s3.subtitle",
		"mission_key": "ch1s3.mission",
		"end_caption_key": "ch1s3.end",
		"length": 236.0,
		"bg_tint": Color("#f0c8b0"),
		"sky_top": Color("#3a2a4e"),
		"sky_bot": Color("#e08a5e"),
		"ground_tint": Color("#e8d6c8"),
		"canvas_tint": Color("#d8c4cc"),
		"chase": {"start_x": -6.0, "speed": 3.25, "delay": 2.5, "stop_x": 206.0,
			"tempo": [{"x": 76.0, "speed": 3.45}, {"x": 150.0, "speed": 3.65}]},
		"required_moments": [],
		"gaps": [
			{"x_start": 26.0, "x_end": 30.5},
			{"x_start": 52.0, "x_end": 57.0},
			{"x_start": 88.0, "x_end": 94.0},
			{"x_start": 128.0, "x_end": 133.0},
			{"x_start": 164.0, "x_end": 178.0},
		],
		"checkpoints": [
			{"id": "ch1s3_cp1", "x": 74.0},
			{"id": "ch1s3_cp2", "x": 148.0},
		],
		"risk_shrines": [],
		"switches": [],
		"choices": [],
		# The ideal line is a song: every jump arc carries sparks that ring higher and higher.
		"trails": [
			{"x0": 23.5, "x1": 33.0, "y0": 0.8, "y1": 0.8, "peak": 1.9, "n": 6},
			{"x0": 37.8, "x1": 42.2, "y0": 0.8, "y1": 0.8, "peak": 1.6, "n": 4},
			{"x0": 50.0, "x1": 59.0, "y0": 0.8, "y1": 0.8, "peak": 1.3, "n": 6},
			{"x0": 86.0, "x1": 96.0, "y0": 0.8, "y1": 0.8, "peak": 2.2, "n": 7},
			{"x0": 99.8, "x1": 104.2, "y0": 0.8, "y1": 0.8, "peak": 1.6, "n": 4},
			{"x0": 126.0, "x1": 135.0, "y0": 0.8, "y1": 0.8, "peak": 1.3, "n": 6},
			{"x0": 164.5, "x1": 178.0, "y0": 0.9, "y1": 0.9, "peak": 0.6, "n": 9},
		],
		"captions": [
			{"at": 3.0, "text_key": "ch1s3.cap1"},
			{"at": 78.0, "text_key": "ch1s3.cap2"},
			{"at": 152.0, "text_key": "ch1s3.cap3"},
			{"at": 204.0, "text_key": "ch1s3.cap4"},
		],
		"moments": [
			{"id": "ch1s3_secret", "at": 112.0, "label_key": "moment.ch1s3_secret.title", "caption_key": "moment.ch1s3_secret.text", "kind": "secret", "radius": 2.6},
		],
		"collectibles": [
			{"id": "c1s3_f1", "x": 18.0, "y": 1.5, "kind": "firefly"},
			{"id": "c1s3_f2", "x": 28.2, "y": 2.2, "kind": "firefly"},
			{"id": "c1s3_f3", "x": 54.5, "y": 2.3, "kind": "firefly"},
			{"id": "c1s3_f4", "x": 91.0, "y": 2.6, "kind": "firefly"},
			{"id": "c1s3_f5", "x": 112.0, "y": 3.2, "kind": "firefly"},
			{"id": "c1s3_f6", "x": 130.5, "y": 2.3, "kind": "firefly"},
			{"id": "c1s3_f7", "x": 171.0, "y": 1.6, "kind": "firefly"},
			{"id": "c1s3_f8", "x": 196.0, "y": 1.5, "kind": "firefly"},
		],
		"ledges": [
			{"x": 28.2, "w": 3.6, "h": 1.20, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true},
			{"x": 54.5, "w": 4.2, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.42, "crumble": true},
			{"x": 89.8, "w": 3.6, "h": 1.10, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true},
			{"x": 92.6, "w": 3.6, "h": 1.70, "tex": "res://assets/ch1/wood_platform.png", "scale": 0.34, "floating": true},
			{"x": 112.0, "w": 6.19, "h": 1.50, "tex": "res://assets/ch1/stone_wall.png", "scale": 0.62},
			{"x": 130.5, "w": 4.2, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.42, "crumble": true},
			# Domino bridge: each plank gives way right behind Eylül. Keep running, don't stop.
			{"x": 165.8, "w": 3.4, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.36, "crumble": true},
			{"x": 169.4, "w": 3.4, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.36, "crumble": true},
			{"x": 173.0, "w": 3.4, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.36, "crumble": true},
			{"x": 176.6, "w": 3.4, "h": 0.08, "tex": "res://assets/ch1/crumble_bridge.png", "scale": 0.36, "crumble": true},
		],
		"hazards": [
			{"id": "h1s3_b1", "x": 40.0, "kind": "bramble", "radius": 0.85},
			{"id": "h1s3_p1", "x": 68.0, "kind": "rolling_stone", "radius": 0.85, "patrol_range": 3.6, "patrol_speed": 2.4},
			{"id": "h1s3_b2", "x": 102.0, "kind": "bramble", "radius": 0.85},
			{"id": "h1s3_p2", "x": 140.0, "kind": "bramble_patrol", "radius": 0.85, "patrol_range": 3.6, "patrol_speed": 2.2},
			{"id": "h1s3_p3", "x": 186.0, "kind": "rolling_stone", "radius": 0.85, "patrol_range": 4.0, "patrol_speed": 2.6},
		],
		"encounters": [
			{
				"id": "enc_ch1s3_shade",
				"at": 218.0,
				"x": 218.0,
				"is_boss": true,
				"mechanic": "phase2_enrage",
				"name_key": "enc.ch1s3_shade.name",
				"desc_key": "enc.ch1s3_shade.desc",
				"max_hp": 96,
				"atk_min": 10,
				"atk_max": 16,
				"tint": Color("#5e6aa8"),
				"sprite": "res://assets/spirits/spirit_mist.png",
				"victory_key": "story.ch1s3.win",
				"title_key": "enc.ch1s3_shade.name",
			},
		],
		"props": [
			{"tex": "res://assets/ch1/olive_tree.png", "x": 10.0, "scale": 0.56, "z": -4, "tuck": 26},
			{"tex": "res://assets/ch1/cypress_tree.png", "x": 36.0, "scale": 0.62, "z": -6, "tuck": 24},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 62.0, "scale": 0.58, "z": -4, "tuck": 26, "flip": true},
			{"tex": "res://assets/ch1/cypress_tree.png", "x": 98.0, "scale": 0.62, "z": -5, "tuck": 24},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 116.0, "scale": 0.64, "z": 20, "tuck": -40},
			{"tex": "res://assets/ch1/olive_tree.png", "x": 156.0, "scale": 0.56, "z": -4, "tuck": 26},
			{"tex": "res://assets/ch1/milestone.png", "x": 200.0, "scale": 0.32, "z": -1, "tuck": 14},
			{"tex": "res://assets/ch1/cypress_tree.png", "x": 226.0, "scale": 0.62, "z": -5, "tuck": 24, "flip": true},
			{"tex": "res://assets/ch1/campfire.png", "x": 230.0, "scale": 0.42, "z": -1, "tuck": 14},
		],
	}
