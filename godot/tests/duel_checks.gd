extends RefCounted
# Shared checks for the real-time light duel (BattleOverlay). Used by M3 and Tier 5.
# `host` must provide _assert(cond, label) and be inside the scene tree.

var host: Node
var prefix: String

func _init(p_host: Node, p_prefix: String) -> void:
	host = p_host
	prefix = p_prefix

func _ok(cond: bool, label: String) -> void:
	host._assert(cond, "%s %s" % [prefix, label])

func _frames(n: int) -> void:
	for _i in range(n):
		await host.get_tree().process_frame

func _boss(ch: Dictionary) -> Dictionary:
	for e in ch.get("encounters", []):
		if bool(e.get("is_boss", false)):
			return e
	return ch["encounters"][0]

func _skirmish(ch: Dictionary) -> Dictionary:
	for e in ch.get("encounters", []):
		if not bool(e.get("is_boss", false)):
			return e
	return ch["encounters"][0]

func _force_orb(b: BattleOverlay, kind: String, x: float) -> Dictionary:
	b._spawn_orb()
	var o: Dictionary = b._orbs[b._orbs.size() - 1]
	o["kind"] = kind
	o["x"] = x
	return o

func run(main: Node) -> void:
	var b: BattleOverlay = main.battle
	var chs := ChaptersData.get_all()
	var bg := String(chs[0]["bg"])
	var gs_diff := GameState.difficulty

	# D1 every boss opens with its own sprite and a sane mist count
	var sprites := {}
	for ch in chs:
		var e := _boss(ch)
		b.start_encounter(e, 100.0, 35.0, String(ch["bg"]))
		await _frames(1)
		sprites[b.spirit_img.texture] = true
		_ok(b.visible and b.state == BattleOverlay.BattleState.FIGHT, "D1 %s opens in FIGHT" % String(e["id"]))
		_ok(b.enemy_max_hp >= 4 and b.enemy_max_hp <= 15, "D1 %s mist count in range (%d)" % [String(e["id"]), b.enemy_max_hp])
	_ok(sprites.size() >= 5, "D1 bosses use distinct sprites (%d)" % sprites.size())

	# D2 tapping a mist orb bursts it and thins the mist
	b.start_encounter(_skirmish(chs[0]), 100.0, 35.0, bg)
	await _frames(1)
	var vs: Vector2 = b.root.get_viewport_rect().size
	var o := _force_orb(b, "mist", vs.x * 0.6)
	var before := b.enemy_hp
	b._on_orb_pressed(o["node"])
	_ok(b.enemy_hp == before - 1 and b.orbs_burst == 1, "D2 tapping a mist orb bursts it")
	_ok(not b._orbs.has(o), "D2 burst orb removed")

	# D3 thorn: tap does nothing; jumping clears it; standing gets hit
	var t := _force_orb(b, "thorn", vs.x * 0.6)
	b._on_orb_pressed(t["node"])
	_ok(b._orbs.has(t) and b.enemy_hp == before - 1, "D3 thorn cannot be burst by tapping")
	b._clear_orbs()
	var hp0 := b.player_hp
	var hit_x: float = b.defne_actor.position.x + b.defne_actor.size.x * 0.55
	b._do_jump()
	b._jump_t = 0.3
	_force_orb(b, "thorn", hit_x - 1.0)
	b._process(0.016)
	_ok(b.player_hp == hp0, "D3 jumping clears thorn mist (hp %d->%d)" % [hp0, b.player_hp])
	b._clear_orbs()
	b._jump_t = -1.0
	_force_orb(b, "thorn", hit_x + 2.0)
	b._process(0.05)
	_ok(b.player_hp < hp0 and b.hits_taken >= 1, "D3 standing still gets hit by thorn")

	# D4 Light key bursts nearest mist orb; Poyraz clears all with cooldown
	b._clear_orbs()
	b._light_cd = 0.0
	var near := _force_orb(b, "mist", vs.x * 0.45)
	var far := _force_orb(b, "mist", vs.x * 0.7)
	b._do_light()
	_ok(not b._orbs.has(near) and b._orbs.has(far), "D4 Light bursts the nearest mist orb")
	_force_orb(b, "thorn", vs.x * 0.6)
	b._poyraz_cd = 0.0
	b._do_poyraz()
	_ok(b._orbs.is_empty() and b._poyraz_cd > 0.0, "D4 Poyraz clears every orb and starts cooldown")
	_force_orb(b, "mist", vs.x * 0.6)
	b._do_poyraz()
	_ok(b._orbs.size() == 1 and b.btn_poyraz.disabled, "D4 Poyraz ignored during cooldown")

	# D5 story mode never lets the light go out
	GameState.difficulty = "story"
	b.start_encounter(_skirmish(chs[0]), 60.0, 35.0, bg)
	await _frames(1)
	for _i in range(20):
		var oo := _force_orb(b, "mist", 0.0)
		b._orb_hits_eylul(b._orbs.find(oo))
	_ok(b.state == BattleOverlay.BattleState.FIGHT and b.player_hp >= 12, "D5 story mode keeps light >= 12 (hp=%d)" % b.player_hp)

	# D6 challenge: light out -> retry, retry restores entry light
	GameState.difficulty = "challenge"
	b.start_encounter(_skirmish(chs[0]), 70.0, 35.0, bg)
	await _frames(1)
	var entry_hp := b.player_hp
	for _i in range(20):
		if b.state != BattleOverlay.BattleState.FIGHT:
			break
		var oo := _force_orb(b, "mist", 0.0)
		b._orb_hits_eylul(b._orbs.find(oo))
	_ok(b.state == BattleOverlay.BattleState.RESULT and b.btn_retry.visible and not b.btn_continue.visible, "D6 light out shows only retry")
	b.btn_retry.emit_signal("pressed")
	await _frames(1)
	_ok(b.state == BattleOverlay.BattleState.FIGHT and b.player_hp == entry_hp and b._orbs.is_empty(), "D6 retry restarts with entry light and no orbs")

	# D7 win -> continue emits battle_won once and hides
	var got := []
	var cb := func(enc, w): got.append([enc, w])
	b.battle_won.connect(cb)
	while b.state == BattleOverlay.BattleState.FIGHT:
		var oo := _force_orb(b, "mist", vs.x * 0.6)
		b._on_orb_pressed(oo["node"])
	_ok(b.won and b.btn_continue.visible and not b.btn_retry.visible, "D7 bursting all mist wins")
	b.btn_continue.emit_signal("pressed")
	b.btn_continue.emit_signal("pressed")
	_ok(not b.visible and got.size() == 1 and int(got[0][1]) >= 1, "D7 continue emits battle_won once and hides")
	b.battle_won.disconnect(cb)

	# D8 boss gets angry at half mist (phase 2), skirmish never does
	b.start_encounter(_boss(chs[5]), 100.0, 35.0, String(chs[5]["bg"]))
	await _frames(1)
	while b.enemy_hp > b.enemy_max_hp / 2:
		b._on_orb_pressed(_force_orb(b, "mist", vs.x * 0.6)["node"])
	_ok(b._phase2_triggered and b._speed_mult > 1.0, "D8 boss enters phase 2 at half mist")
	b.start_encounter(_skirmish(chs[0]), 100.0, 35.0, bg)
	await _frames(1)
	while b.state == BattleOverlay.BattleState.FIGHT:
		b._on_orb_pressed(_force_orb(b, "mist", vs.x * 0.6)["node"])
	_ok(not b._phase2_triggered, "D8 skirmish has no phase 2")

	# D9 language toggles refresh the duel texts
	b.start_encounter(_skirmish(chs[0]), 100.0, 35.0, bg)
	await _frames(1)
	I18n.set_language("en")
	await _frames(1)
	_ok(b.badge_lbl.text.contains("Light Duel") and b.btn_jump.text == "Jump", "D9 duel refreshes to EN")
	I18n.set_language("tr")
	await _frames(1)
	_ok(b.badge_lbl.text.contains("Işık Düellosu") and b.btn_jump.text == "Zıpla", "D9 duel refreshes to TR")

	# D10 orbs keep spawning on their own and the loop stays bounded
	b._clear_orbs()
	b._spawn_cd = 0.0
	await _frames(90)
	_ok(b._orbs.size() >= 1 and b._orbs.size() <= 12, "D10 orbs spawn over time and stay bounded (%d)" % b._orbs.size())
	b.visible = false
	b._clear_orbs()
	await _frames(2)
	_ok(b.orb_layer.get_child_count() <= 12, "D10 hidden duel leaves no growing orb nodes")
	GameState.difficulty = gs_diff
