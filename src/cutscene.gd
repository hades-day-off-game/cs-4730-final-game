class_name Cutscene
extends Control

signal finished

var _lines: Array[String] = []
var _index: int = 0

@onready var label: Label = $Label


func play(data: CutsceneData) -> void:
	_lines = data.lines if data else ([] as Array[String])
	_index = 0
	if _lines.is_empty():
		hide()
		finished.emit.call_deferred()
		return
	show()
	label.text = _lines[_index]


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var click := event as InputEventMouseButton
	var clicked: bool = click != null and click.button_index == MOUSE_BUTTON_LEFT and click.pressed
	if clicked or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	_index += 1
	if _index < _lines.size():
		label.text = _lines[_index]
		return
	hide()
	finished.emit()
