class_name EntryGameSpeechBubble
extends PanelContainer


signal finished_typing

@export var max_text_width: float = 240.0

var is_typing: bool:
	get:
		return dialogue_label.is_typing

@onready var dialogue_label: DialogueLabel = %DialogueLabel


func _ready() -> void:
	dialogue_label.finished_typing.connect(finished_typing.emit)
	dialogue_label.spoke.connect(_on_spoke)


func show_line(line: DialogueLine) -> void:
	dialogue_label.dialogue_line = line
	_fit_text_width()
	dialogue_label.type_out()


func skip_typing() -> void:
	dialogue_label.skip_typing()


func _on_spoke(letter: String, letter_index: int, _speed: float) -> void:
	Audio.play_voice(dialogue_label.dialogue_line.character, letter, letter_index)


func _fit_text_width() -> void:
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	dialogue_label.custom_minimum_size.x = 0.0
	if dialogue_label.get_content_width() > max_text_width:
		dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dialogue_label.custom_minimum_size.x = max_text_width
