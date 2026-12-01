class_name RelicsData
extends RefCounted

# Grandpa's belongings: three per stage. Each relic sits on a spot that is known to be reachable
# (it replaces the firefly at that spot) or is hidden inside an enterable house ("house").
# Finding all three is optional; the end screen shows what is still missing so the stage can be replayed.

const ICON_DIR := "res://assets/ui/icons/"

# key "<chapter_id>_<stage>" -> list of relics
const HANDMADE := {
	"zeytinlik_1": [
		{"icon": "photo", "house": "dede_evi"},
		{"icon": "whistle", "replace": "c1_f6", "lantern": true},
		{"icon": "marble", "replace": "c1_f7"},
	],
	"zeytinlik_2": [
		{"icon": "map", "replace": "c1s2_f4"},
		{"icon": "spoon", "replace": "c1s2_f3"},
		{"icon": "compass", "switch": "sw_ch1s2_fetch"},
	],
	"zeytinlik_3": [
		{"icon": "key", "replace": "c1s3_f3"},
		{"icon": "ring", "replace": "c1s3_f5"},
		{"icon": "bell", "replace": "c1s3_f7"},
	],
}

# Icons for chapters without a handmade list, in order.
const AUTO_ICONS := {
	"turkuaz": ["compass", "bell", "spoon"],
	"perivadisi": ["map", "ring", "whistle"],
	"fenerburnu": ["key", "photo", "compass"],
	"doguekspresi": ["whistle", "map", "ring"],
	"taskasaba": ["marble", "key", "photo"],
}

# Houses that can be entered: id -> room settings. "x" is the door position in world units.
const HOUSES := {
	"zeytinlik_1": [
		{"id": "dede_evi", "x": 6.8, "room": "dede_evi"},
	],
}

static func stage_key(ch: Dictionary) -> String:
	return "%s_%d" % [String(ch.get("id", "")), int(ch.get("stage", 1))]

static func houses_for(ch: Dictionary) -> Array:
	return HOUSES.get(stage_key(ch), [])

# Returns a list of relic dictionaries:
# {id, icon, name_key, clue_key, x, y, house}
static func relics_for(ch: Dictionary) -> Array:
	var key := stage_key(ch)
	var cols: Array = ch.get("collectibles", [])
	var out: Array = []
	var spec: Array = HANDMADE.get(key, [])
	if spec.is_empty():
		spec = _auto_spec(ch, cols)
	var n := 0
	for s in spec:
		var r := {
			"id": "relic_%s_%d" % [key, n],
			"icon": String(s["icon"]),
			"name_key": "relic.%s_%d.name" % [key, n],
			"clue_key": "relic.%s_%d.clue" % [key, n],
			"house": String(s.get("house", "")),
			"x": 0.0,
			"y": 0.0,
			"replace": String(s.get("replace", "")),
			"lantern": bool(s.get("lantern", false)),
			"switch": String(s.get("switch", "")),
		}
		if r["switch"] != "":
			for sw in ch.get("switches", []):
				if String(sw.get("id", "")) == r["switch"]:
					r["x"] = float(sw["x"])
		elif r["house"] != "":
			for h in houses_for(ch):
				if String(h["id"]) == r["house"]:
					r["x"] = float(h["x"])
		else:
			for c in cols:
				if String(c.get("id", "")) == r["replace"]:
					r["x"] = float(c["x"])
					r["y"] = float(c.get("y", 1.2))
		out.append(r)
		n += 1
	return out

# Picks three reachable firefly spots spread over the stage: the highest one in each third.
static func _auto_spec(ch: Dictionary, cols: Array) -> Array:
	var icons: Array = AUTO_ICONS.get(String(ch.get("id", "")), ["compass", "map", "key"])
	var length := float(ch.get("length", 300.0))
	var spec: Array = []
	for third in range(3):
		var lo := length * float(third) / 3.0
		var hi := length * float(third + 1) / 3.0
		var best: Dictionary = {}
		for c in cols:
			if String(c.get("kind", "")) == "digSpot":
				continue
			var cx := float(c.get("x", 0.0))
			if cx < lo or cx >= hi:
				continue
			if best.is_empty() or float(c.get("y", 0.0)) > float(best.get("y", 0.0)):
				best = c
		if not best.is_empty():
			spec.append({"icon": icons[spec.size() % icons.size()], "replace": String(best["id"])})
	return spec

static func icon_path(icon: String) -> String:
	return ICON_DIR + "relic_%s.svg" % icon
