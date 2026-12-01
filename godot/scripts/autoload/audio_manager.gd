extends Node

const SFX_POOL_SIZE := 8
const MUSIC_DEFAULT_DB := -7.0
const AMBIENT_DEFAULT_DB := -5.0
const CROSSFADE_SEC := 0.8

var _music_player: AudioStreamPlayer
var _music_fade_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _ambient_fade_player: AudioStreamPlayer
var _music_tween: Tween
var _ambient_tween: Tween
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0

var _sfx_bank: Dictionary = {}
var _ambient_bank: Dictionary = {}
var _current_ambient_id: String = ""
var _pending_ambient_id: String = ""
var _tree_ticked: bool = false
var _warmup_frames: int = 0
var _muted: bool = false
var _paused: bool = false
var _ever_played: bool = false

func _ready() -> void:
	_ensure_audio_buses()
	_preload_bank()

	var mus_bus := &"Music" if AudioServer.get_bus_index("Music") >= 0 else &"Master"
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = mus_bus
	_music_player.volume_db = MUSIC_DEFAULT_DB
	add_child(_music_player)

	_music_fade_player = AudioStreamPlayer.new()
	_music_fade_player.name = "MusicFadePlayer"
	_music_fade_player.bus = mus_bus
	_music_fade_player.volume_db = -42.0
	add_child(_music_fade_player)

	var amb_bus := &"Ambient" if AudioServer.get_bus_index("Ambient") >= 0 else &"Master"
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.name = "AmbientPlayer"
	_ambient_player.bus = amb_bus
	_ambient_player.volume_db = AMBIENT_DEFAULT_DB
	add_child(_ambient_player)

	_ambient_fade_player = AudioStreamPlayer.new()
	_ambient_fade_player.name = "AmbientFadePlayer"
	_ambient_fade_player.bus = amb_bus
	_ambient_fade_player.volume_db = -42.0
	add_child(_ambient_fade_player)

	var sfx_bus := &"SFX" if AudioServer.get_bus_index("SFX") >= 0 else &"Master"
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		p.bus = sfx_bus
		p.volume_db = -1.5
		add_child(p)
		_sfx_players.append(p)

	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		set_muted(bool(gs.get("muted")))

	var tree := get_tree()
	if tree != null:
		tree.process_frame.connect(_on_first_frame, CONNECT_ONE_SHOT)

func _on_first_frame() -> void:
	_warmup_frames += 1
	if _warmup_frames < 8:
		var tree := get_tree()
		if tree != null:
			tree.process_frame.connect(_on_first_frame, CONNECT_ONE_SHOT)
		return
	_tree_ticked = true
	if _pending_ambient_id != "":
		var cid := _pending_ambient_id
		_pending_ambient_id = ""
		set_chapter_ambient(cid)

func _ensure_audio_buses() -> void:
	if ResourceLoader.exists("res://default_bus_layout.tres") and AudioServer.get_bus_index("Music") < 0:
		var layout := load("res://default_bus_layout.tres") as AudioBusLayout
		if layout != null:
			AudioServer.set_bus_layout(layout)

func _load_wav(path: String, loop: bool = false) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var st := load(path)
	if st is AudioStreamWAV:
		var wav := st as AudioStreamWAV
		var desired := AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
		if wav.loop_mode != desired:
			wav.loop_mode = desired
		if loop and wav.loop_end <= 0:
			var bytes_per_sample := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var channels := 2 if wav.stereo else 1
			var sample_count := int(wav.data.size() / maxi(1, bytes_per_sample * channels))
			if sample_count > 0:
				wav.loop_begin = 0
				wav.loop_end = sample_count
	return st

func _load_ogg(path: String, loop: bool = true) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var st := load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = loop
	elif st is AudioStreamWAV:
		return _load_wav(path, loop)
	return st

func _preload_bank() -> void:
	var sfx_map := {
		"jump": "res://assets/audio/sfx_jump.wav",
		"footstep": "res://assets/audio/sfx_footstep.wav",
		"whistle": "res://assets/audio/sfx_whistle.wav",
		"bark": "res://assets/audio/sfx_bark.wav",
		"collect": "res://assets/audio/sfx_collect.wav",
		"chime": "res://assets/audio/sfx_chime.wav",
		"bump": "res://assets/audio/sfx_bump.wav",
		"beam": "res://assets/audio/sfx_beam.wav",
		"shield": "res://assets/audio/sfx_shield.wav",
		"combo": "res://assets/audio/sfx_combo.wav",
		"victory": "res://assets/audio/sfx_victory.wav",
		"charge": "res://assets/audio/sfx_charge.wav",
		"impact_light": "res://assets/audio/sfx_impact_light.wav",
		"impact_heavy": "res://assets/audio/sfx_impact_heavy.wav",
		"crit": "res://assets/audio/sfx_crit.wav",
		"page_turn": "res://assets/audio/sfx_page_turn.wav",
		"oar": "res://assets/audio/sfx_oar.wav",
		"bell": "res://assets/audio/sfx_bell.wav",
	}
	for k in sfx_map.keys():
		var s := _load_wav(String(sfx_map[k]), false)
		if s != null:
			_sfx_bank[k] = s

	var amb_map := {
		"title": "res://assets/audio/music_title.ogg",
		"battle": "res://assets/audio/music_battle.ogg",
		"zeytinlik": "res://assets/audio/ambient_zeytinlik.ogg",
		"turkuaz": "res://assets/audio/ambient_turkuaz.ogg",
		"perivadisi": "res://assets/audio/ambient_perivadisi.ogg",
		"fenerburnu": "res://assets/audio/ambient_fenerburnu.ogg",
		"doguekspresi": "res://assets/audio/ambient_doguekspresi.ogg",
		"taskasaba": "res://assets/audio/ambient_taskasaba.ogg",
	}
	for k in amb_map.keys():
		var p := String(amb_map[k])
		var s := _load_ogg(p, true)
		if s == null:
			s = _load_wav(p.replace(".ogg", ".wav"), true)
		if s != null:
			_ambient_bank[k] = s

func _play_sfx(key: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if _muted or _paused or _sfx_players.is_empty():
		return
	var st: AudioStream = _sfx_bank.get(key, null)
	if st == null:
		return
	var chosen: AudioStreamPlayer = null
	for i in range(_sfx_players.size()):
		var idx := (_sfx_cursor + i) % _sfx_players.size()
		var candidate := _sfx_players[idx]
		if is_instance_valid(candidate) and not candidate.playing:
			chosen = candidate
			_sfx_cursor = (idx + 1) % _sfx_players.size()
			break
	if chosen == null:
		chosen = _sfx_players[_sfx_cursor % _sfx_players.size()]
		_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	if not is_instance_valid(chosen):
		return
	chosen.stream = st
	chosen.volume_db = -1.5 + vol_db
	chosen.pitch_scale = pitch
	_ever_played = true
	chosen.play()

func play_jump() -> void:
	_play_sfx("jump", -1.0, randf_range(0.97, 1.04))

func play_footstep() -> void:
	_play_sfx("footstep", -6.0, randf_range(0.92, 1.08))

func play_whistle() -> void:
	_play_sfx("whistle", -1.0, randf_range(0.98, 1.03))

func play_bark() -> void:
	_play_sfx("bark", 0.0, randf_range(0.96, 1.04))

func play_collect() -> void:
	_play_sfx("collect", -1.0, randf_range(0.98, 1.04))

func play_chime() -> void:
	_play_sfx("chime", -1.0)

# Rhythm notes: a pentatonic run on the chime, so a clean line of sparks plays a little tune.
const _PENTA := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0, 2.25, 2.5, 3.0]
func play_note(step: int) -> void:
	_play_sfx("chime", -5.0, 0.75 * float(_PENTA[clampi(step, 0, _PENTA.size() - 1)]))

func play_bump() -> void:
	_play_sfx("bump", 0.5)

func play_beam() -> void:
	_play_sfx("beam", 0.0)

func play_shield() -> void:
	_play_sfx("shield", -1.0)

func play_combo() -> void:
	_play_sfx("combo", 0.5)

func play_victory() -> void:
	_play_sfx("victory", 0.5)

func play_charge() -> void:
	_play_sfx("charge", -2.0)

func play_impact(heavy: bool = false) -> void:
	_play_sfx("impact_heavy" if heavy else "impact_light", 1.0 if heavy else 0.0)

func play_crit() -> void:
	_play_sfx("crit", 0.5)

func play_oar() -> void:
	_play_sfx("oar", -4.0, randf_range(0.9, 1.1))

func play_bell() -> void:
	_play_sfx("bell", -3.0)

func play_page_turn() -> void:
	_play_sfx("page_turn", -3.0)

func _kill_fade_tween(is_music: bool) -> void:
	if is_music:
		if _music_tween != null and is_instance_valid(_music_tween):
			_music_tween.kill()
		_music_tween = null
	else:
		if _ambient_tween != null and is_instance_valid(_ambient_tween):
			_ambient_tween.kill()
		_ambient_tween = null

func _stop_fader(is_music: bool) -> void:
	_kill_fade_tween(is_music)
	var fp := _music_fade_player if is_music else _ambient_fade_player
	if is_instance_valid(fp):
		fp.stop()
		fp.stream = null
		fp.volume_db = -42.0

func _crossfade_channel(is_music: bool, target_stream: AudioStream, target_db: float, fade_out_only: bool = false) -> void:
	var primary := _music_player if is_music else _ambient_player
	var fader := _music_fade_player if is_music else _ambient_fade_player
	if not is_instance_valid(primary):
		return
	_stop_fader(is_music)

	if fade_out_only or target_stream == null:
		if primary.playing and primary.stream != null and not _muted and not _paused and is_inside_tree() and is_instance_valid(fader):
			var old_s := primary.stream
			var old_pos := primary.get_playback_position()
			var old_db := primary.volume_db
			primary.stop()
			primary.stream = null
			primary.volume_db = target_db
			fader.stream = old_s
			fader.volume_db = old_db
			fader.play(old_pos)
			var tw := create_tween()
			tw.tween_property(fader, "volume_db", -42.0, CROSSFADE_SEC)
			tw.tween_callback(func():
				if is_instance_valid(fader):
					fader.stop()
					fader.stream = null
			)
			if is_music:
				_music_tween = tw
			else:
				_ambient_tween = tw
		else:
			if primary.playing:
				primary.stop()
			primary.stream = null
			primary.volume_db = target_db
		return

	if primary.stream == target_stream:
		primary.stream_paused = _paused
		if not _muted and not primary.playing:
			primary.volume_db = target_db
			_ever_played = true
			primary.play()
		return

	var should_crossfade := primary.playing and primary.stream != null and not _muted and not _paused and is_inside_tree() and is_instance_valid(fader)
	if should_crossfade:
		var old_s := primary.stream
		var old_pos := primary.get_playback_position()
		var old_db := primary.volume_db
		fader.stream = old_s
		fader.volume_db = old_db
		fader.play(old_pos)
		primary.stream = target_stream
		primary.stream_paused = _paused
		primary.volume_db = -26.0
		_ever_played = true
		primary.play()
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(primary, "volume_db", target_db, CROSSFADE_SEC)
		tw.tween_property(fader, "volume_db", -42.0, CROSSFADE_SEC)
		tw.chain().tween_callback(func():
			if is_instance_valid(fader):
				fader.stop()
				fader.stream = null
		)
		if is_music:
			_music_tween = tw
		else:
			_ambient_tween = tw
	else:
		primary.stream = target_stream
		primary.volume_db = target_db
		primary.stream_paused = _paused
		if not _muted:
			_ever_played = true
			primary.play()

func set_chapter_ambient(chapter_id: String) -> void:
	var cid := chapter_id if _ambient_bank.has(chapter_id) else "zeytinlik"
	if cid == "title" or cid == "battle":
		_crossfade_channel(false, null, AMBIENT_DEFAULT_DB, true)
	if not _tree_ticked:
		_pending_ambient_id = cid
		if cid == "title" or cid == "battle":
			var target_mus: AudioStream = _ambient_bank.get(cid, null)
			if is_instance_valid(_music_player) and _music_player.stream != target_mus:
				_stop_fader(true)
				if _music_player.playing:
					_music_player.stop()
				_music_player.stream = null
		if cid == "title":
			_current_ambient_id = cid
			return
	else:
		_pending_ambient_id = ""
	if _current_ambient_id == cid:
		if (cid == "title" or cid == "battle") and is_instance_valid(_music_player) and _music_player.playing and _music_player.stream == _ambient_bank.get(cid, null):
			return
		if cid != "title" and cid != "battle" and is_instance_valid(_ambient_player) and _ambient_player.playing and _ambient_player.stream == _ambient_bank.get(cid, null):
			return
	_current_ambient_id = cid
	if cid == "title" or cid == "battle":
		var mus_stream: AudioStream = _ambient_bank.get(cid, null)
		_crossfade_channel(true, mus_stream, MUSIC_DEFAULT_DB, false)
	else:
		var amb_stream: AudioStream = _ambient_bank.get(cid, null)
		_crossfade_channel(false, amb_stream, AMBIENT_DEFAULT_DB, false)
		var mus_stream: AudioStream = _ambient_bank.get("title", null)
		_crossfade_channel(true, mus_stream, MUSIC_DEFAULT_DB, false)

func set_muted(muted: bool) -> void:
	_muted = muted
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		AudioServer.set_bus_mute(master_idx, muted)
	if muted:
		_stop_fader(true)
		_stop_fader(false)
		for p in _sfx_players:
			if is_instance_valid(p) and p.playing:
				p.stop()
		if is_instance_valid(_ambient_player):
			_ambient_player.stream_paused = true
		if is_instance_valid(_music_player):
			_music_player.stream_paused = true
	else:
		if is_instance_valid(_ambient_player):
			_ambient_player.volume_db = AMBIENT_DEFAULT_DB
			if _ambient_player.stream != null and not _ambient_player.playing:
				_ever_played = true
				_ambient_player.play()
			_ambient_player.stream_paused = _paused
		if is_instance_valid(_music_player):
			_music_player.volume_db = MUSIC_DEFAULT_DB
			if _music_player.stream != null and not _music_player.playing:
				_ever_played = true
				_music_player.play()
			_music_player.stream_paused = _paused

func set_paused(paused: bool) -> void:
	_paused = paused
	if is_instance_valid(_ambient_player):
		_ambient_player.stream_paused = paused or _muted
	if is_instance_valid(_music_player):
		_music_player.stream_paused = paused or _muted
	if paused:
		_stop_fader(true)
		_stop_fader(false)
		for p in _sfx_players:
			if is_instance_valid(p) and p.playing:
				p.stop()

func shutdown() -> void:
	_stop_fader(true)
	_stop_fader(false)
	AudioServer.lock()
	for p in _sfx_players:
		if is_instance_valid(p):
			p.stop()
	if is_instance_valid(_ambient_player):
		_ambient_player.stop()
	if is_instance_valid(_music_player):
		_music_player.stop()
	AudioServer.unlock()

func release_stream() -> void:
	var should_drain := _ever_played
	_stop_fader(true)
	_stop_fader(false)
	AudioServer.lock()
	for p in _sfx_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	if is_instance_valid(_ambient_player):
		_ambient_player.stop()
		_ambient_player.stream = null
	if is_instance_valid(_music_player):
		_music_player.stop()
		_music_player.stream = null
	if is_instance_valid(_ambient_fade_player):
		_ambient_fade_player.stop()
		_ambient_fade_player.stream = null
	if is_instance_valid(_music_fade_player):
		_music_fade_player.stop()
		_music_fade_player.stream = null
	var t_prev := AudioServer.get_time_since_last_mix()
	AudioServer.unlock()
	if should_drain:
		var start_ms := Time.get_ticks_msec()
		while Time.get_ticks_msec() - start_ms < 150:
			OS.delay_msec(2)
			var t_cur := AudioServer.get_time_since_last_mix()
			if t_cur < t_prev:
				break
			t_prev = t_cur
		_ever_played = false
	_current_ambient_id = ""
	_pending_ambient_id = ""
	_sfx_bank.clear()
	_ambient_bank.clear()

func _exit_tree() -> void:
	release_stream()
