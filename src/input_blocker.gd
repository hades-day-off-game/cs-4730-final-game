class_name InputBlocker
extends Node


var is_blocking: bool = false


func block() -> void:
	is_blocking = true


func unblock() -> void:
	is_blocking = false


func _input(_event: InputEvent) -> void:
	if is_blocking:
		get_viewport().set_input_as_handled()
