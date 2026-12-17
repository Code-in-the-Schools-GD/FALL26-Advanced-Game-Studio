extends Node
## Manages functions and variables for sounds
class_name SoundManagerScript


## Path to the audio that plays in [member play_music]
const MUSIC_PATH = "res://Sounds/Music/%s.mp3"


var current_music_player: AudioStreamPlayer = null


## Determines if [member play_music] keeps looping
var do_music = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Plays a sound from a path using a specified bus and volume (in percent) [br]
## DON'T USE FOR MUSIC
func play_sfx(audio_path: String, loop: bool = false, volume_percent: float = 100.0, bus: String = "SFX"):
	var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(audio_player)
	audio_player.stream = load(audio_path)
	audio_player.add_to_group("SFX")
	audio_player.bus = bus
	audio_player.volume_linear = volume_percent / 100
	audio_player.play()
	while audio_player.stream.get_length() >= audio_player.get_playback_position() + AudioServer.get_time_since_last_mix():
		await get_tree().process_frame
	audio_player.queue_free()
	if loop:
		play_sfx(audio_path, loop, volume_percent, bus)


## Plays audio at [member music path] in a loop until [member do_music] is false [br]
## Takes in a bus and volume (in percent)
func play_music(music: String, volume_percent: float = 100.0, bus: String = "Music"):
	if is_instance_valid(current_music_player):
		current_music_player.queue_free()
	var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
	current_music_player = audio_player
	add_child(audio_player)
	audio_player.stream = load(MUSIC_PATH % music)
	audio_player.add_to_group("Music")
	audio_player.bus = bus
	audio_player.volume_linear = volume_percent / 100
	audio_player.play()
	while audio_player.playing:
		if current_music_player != audio_player:
			audio_player.queue_free()
			return
		await get_tree().process_frame
		if not is_instance_valid(audio_player):
			return
	audio_player.queue_free()
	if do_music:
		play_music(music, volume_percent, bus)
