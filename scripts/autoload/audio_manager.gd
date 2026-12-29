extends Node
## AudioManager — Lightweight procedural UI & storytelling sound cues for THE PITCH.
## Uses original synthesized tones (no copyrighted audio assets). Safely respects mute/volume.

var _player: AudioStreamPlayer
var _last_blip_time: float = 0.0


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	add_child(_player)


func is_muted() -> bool:
	return bool(GameState.settings.get("audio_muted", false))


func get_volume_linear() -> float:
	return clampf(float(GameState.settings.get("sfx_volume", 0.55)), 0.0, 1.0)


func play_hover() -> void:
	_play_tone(520.0, 0.035, 0.08)


func play_click() -> void:
	_play_tone(420.0, 0.055, 0.14)


func play_dialogue_blip() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_blip_time < 0.065:
		return
	_last_blip_time = now
	_play_tone(340.0 + randf_range(-25.0, 35.0), 0.025, 0.05)


func play_positive() -> void:
	_play_tone(587.33, 0.11, 0.16)


func play_reveal() -> void:
	_play_tone(440.0, 0.18, 0.18)


func _play_tone(freq: float, duration: float, amp: float) -> void:
	if is_muted() or _player == null:
		return
	var vol := get_volume_linear()
	if vol <= 0.01:
		return
	# Web audio requires user gesture first; skip silently if AudioServer is unavailable.
	var mix_rate := 22050.0
	var samples := int(mix_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / mix_rate
		var env := 1.0 - (float(i) / float(max(samples, 1)))
		var val := sin(TAU * freq * t) * amp * vol * env
		var pcm := clampi(int(val * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = int(mix_rate)
	wav.stereo = false
	wav.data = data
	_player.stream = wav
	_player.play()
