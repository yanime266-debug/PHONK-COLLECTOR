extends Node

var music_player: AudioStreamPlayer = null
var current_phonk_id: int = -1

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -5.0
	add_child(music_player)

func play_phonk(phonk_id: int) -> void:
	if current_phonk_id == phonk_id and music_player.playing:
		return
	var path = "res://assets/audio/phonks/phonk_%d.ogg" % phonk_id
	if not ResourceLoader.exists(path):
		
		return
	var stream = load(path)
	if stream == null:
		return
	music_player.stream     = stream
	music_player.play()
	current_phonk_id = phonk_id

func stop_music() -> void:
	if music_player.playing:
		music_player.stop()
	current_phonk_id = -1

func play_sfx(sfx_name: String) -> void:
	var path = "res://assets/audio/sfx/%s.ogg" % sfx_name
	if not ResourceLoader.exists(path):
		return
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = load(path)
	player.play()
	await player.finished
	player.queue_free()

func set_volume(db: float) -> void:
	music_player.volume_db = db
