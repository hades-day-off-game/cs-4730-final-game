class_name EntryGameDialogue
extends Control


signal finished

const SPEECH_BUBBLE_SCENE: PackedScene = preload("res://scenes/entry_game_speech_bubble.tscn")

@export var dialogue_resource: DialogueResource
@export var start_cue: String = ""
@export var auto_start: bool = true
@export var player_character: String = "Persephone"
@export var line_delay: float = 1.5
@export var bubble_text_width: float = 160.0
@export var max_bubbles: int = 20

var _is_playing: bool = false
var _playback_id: int = 0

@onready var lines: VBoxContainer = %Lines


func _ready() -> void:
	if auto_start:
		play()


func is_playing() -> bool:
	return _is_playing


func play(
	resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []
) -> void:
	if _is_playing:
		push_warning("EntryGameDialogue: play() while already playing")
		return
	var playing_resource: DialogueResource = resource if resource else dialogue_resource
	var playing_cue: String = cue if not cue.is_empty() else start_cue
	_is_playing = true
	_playback_id += 1
	var playback_id: int = _playback_id

	var line: DialogueLine = await playing_resource.get_next_dialogue_line(
		playing_cue, extra_game_states
	)
	while line and _is_current(playback_id):
		var bubble: EntryGameSpeechBubble = _add_bubble(line)
		await bubble.finished_typing
		await get_tree().create_timer(line_delay).timeout
		if not _is_current(playback_id):
			break
		line = await playing_resource.get_next_dialogue_line(line.next_id, extra_game_states)

	if not _is_current(playback_id):
		return
	_is_playing = false
	finished.emit()


func stop() -> void:
	_playback_id += 1
	_is_playing = false


func clear() -> void:
	for bubble in lines.get_children():
		lines.remove_child(bubble)
		bubble.queue_free()


func _is_current(playback_id: int) -> bool:
	return is_inside_tree() and playback_id == _playback_id


func _add_bubble(line: DialogueLine) -> EntryGameSpeechBubble:
	var bubble: EntryGameSpeechBubble = SPEECH_BUBBLE_SCENE.instantiate()
	bubble.max_text_width = bubble_text_width
	bubble.size_flags_horizontal = (
		Control.SIZE_SHRINK_END if line.character == player_character
		else Control.SIZE_SHRINK_BEGIN
	)
	lines.add_child(bubble)
	bubble.show_line(line)

	while lines.get_child_count() > max_bubbles:
		var oldest: Node = lines.get_child(0)
		lines.remove_child(oldest)
		oldest.queue_free()
	return bubble
