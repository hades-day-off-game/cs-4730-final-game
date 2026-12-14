class_name DeskCamera
extends Camera2D


@export var shake_strength: float = 6.0
@export var shake_duration: float = 7.0
@export var shake_sound: StringName = &"rock_rumble"

var at_desk_bottom: bool = false
var desk_bottom: float = 170.0
var active_tween: Tween

@onready var _base_offset: Vector2 = offset


func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventKey and event is not InputEventMouseButton:
		return
	
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event and mouse_event.pressed:
		if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP and at_desk_bottom:
			_move_camera(0.0, false)
		elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN and not at_desk_bottom:
			_move_camera(desk_bottom, true)
	
	var key_event: InputEventKey = event as InputEventKey
	if not key_event or not key_event.pressed or key_event.echo:
		return
	
	if key_event.keycode == KEY_S and not at_desk_bottom:
		_move_camera(desk_bottom, true)
	elif key_event.keycode == KEY_W and at_desk_bottom:
		_move_camera(0.0, false)


func shake(strength: float = shake_strength, duration: float = shake_duration) -> void:
	if not shake_sound.is_empty():
		Audio.play(shake_sound)
	var tween: Tween = create_tween()
	tween.tween_method(
		func(t: float) -> void:
			offset = _base_offset + (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
					* strength * (1.0 - t)).round(),
		0.0, 1.0, duration
	)
	tween.tween_callback(func() -> void: offset = _base_offset)
	await tween.finished


func _move_camera(target_y: float, going_down: bool) -> void:
	if active_tween and active_tween.is_valid():
		active_tween.kill()
	
	active_tween = create_tween()
	active_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	active_tween.tween_property(self, "position:y", target_y, 0.25)
	at_desk_bottom = going_down
