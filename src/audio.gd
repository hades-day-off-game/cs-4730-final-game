extends Node


const NARRATOR_VOICE: StringName = &"voice_narrator"
const DEFAULT_VOICE: StringName = &"voice_default"

@export var library: SoundLibrary
@export var player_count: int = 8
@export var voice_letter_interval: int = 2

var _players: Array[AudioStreamPlayer] = []
var _next_steal: int = 0
var _voice_player: AudioStreamPlayer


func _ready() -> void:
	for i in player_count:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_voice_player = AudioStreamPlayer.new()
	add_child(_voice_player)


func play(sound_id: StringName) -> void:
	if not library or not library.sounds.has(sound_id):
		push_warning("Audio: no sound named '%s' in the library." % sound_id)
		return
	var stream: AudioStream = library.sounds[sound_id]
	if not stream:
		return
	var player: AudioStreamPlayer = _get_free_player()
	player.stream = stream
	player.volume_db = -15.0 if sound_id == &"rulebook_drop" else 0.0 ## make book drop quieter
	player.play()


func play_voice(character: String, letter: String, letter_index: int) -> void:
	if letter_index % voice_letter_interval != 0 or letter.to_upper() == letter.to_lower():
		return
	var stream: AudioStream = _get_voice(character)
	if not stream:
		return
	_voice_player.stream = stream
	_voice_player.play()


# "Hecate" uses voice_hecate; speakers without their own slot fall back to voice_default.
func _get_voice(character: String) -> AudioStream:
	if not library:
		return null
	var sound_id: StringName = (
		NARRATOR_VOICE if character.is_empty()
		else StringName("voice_" + character.to_snake_case())
	)
	if not library.sounds.has(sound_id):
		sound_id = DEFAULT_VOICE
	return library.sounds.get(sound_id)


func _get_free_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	var stolen: AudioStreamPlayer = _players[_next_steal]
	_next_steal = (_next_steal + 1) % _players.size()
	return stolen
