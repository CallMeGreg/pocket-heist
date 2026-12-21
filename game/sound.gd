extends Node

const Profile := preload("res://game/profile.gd")
const TRACK := preload("res://assets/audio/caper.ogg")
const SOUNDS := {
	"tap": preload("res://assets/audio/tap.wav"),
	"coin": preload("res://assets/audio/coin.wav"),
	"gem": preload("res://assets/audio/gem.wav"),
	"combo": preload("res://assets/audio/combo.wav"),
	"supply": preload("res://assets/audio/supply.wav"),
	"hire": preload("res://assets/audio/hire.wav"),
	"promote": preload("res://assets/audio/promote.wav"),
	"warning": preload("res://assets/audio/warning.wav"),
	"bonk": preload("res://assets/audio/bonk.wav"),
	"rescue": preload("res://assets/audio/rescue.wav"),
	"vault": preload("res://assets/audio/vault.wav"),
	"escape": preload("res://assets/audio/escape.wav"),
	"busted": preload("res://assets/audio/busted.wav"),
}

var profile: Profile
var music := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var last_pickup := -100
var next_voice := 0
var focused := true
var has_output := not silent_session()


static func silent_session() -> bool:
	return (OS.has_feature("silent_preview") or AudioServer.get_driver_name() == "Dummy"
		or OS.get_environment("POCKET_HEIST_SILENT") == "1")


func setup(data: Profile) -> void:
	profile = data
	if not has_output:
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
	music.stream = TRACK
	music.volume_db = -11.0
	add_child(music)
	for i in 10:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	if not OS.has_feature("web"):
		update_music()


func update_music() -> void:
	if not has_output:
		return
	if not focused or not profile.music:
		music.stream_paused = true
	else:
		music.stream_paused = false
		if not music.playing:
			music.play()


func _exit_tree() -> void:
	music.stop()
	music.stream = null
	for voice in voices:
		voice.stop()
		voice.stream = null


func _process(delta: float) -> void:
	var target := 0.96
	if profile.active != null:
		target = 1.0 + profile.active.heat_level() * 0.025
	music.pitch_scale = move_toward(music.pitch_scale, target, delta * 0.06)


func cue(key: String, streak := 0) -> void:
	if not focused:
		return
	var now := Time.get_ticks_msec()
	if key == "coin" and now - last_pickup < 45:
		return
	if key in ["coin", "gem"]:
		last_pickup = now
	if profile.haptics and OS.has_feature("mobile"):
		if key in ["hire", "bonk", "gem", "rescue", "combo"]:
			Input.vibrate_handheld(18)
		elif key in ["vault", "escape", "busted", "warning"]:
			Input.vibrate_handheld(48)
	if not has_output or not profile.sound or not SOUNDS.has(key):
		return
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % voices.size()
	voice.stream = SOUNDS[key]
	voice.volume_db = -6.5 if key in ["tap", "coin"] else -3.5
	voice.pitch_scale = 1.0 + mini(12, streak) * 0.028 if key == "coin" else 1.0
	voice.play()
