extends CanvasLayer


signal finished

@export var cover_duration: float = 0.6
@export var reveal_duration: float = 0.6

var is_wiping: bool = false

@onready var wipe: ColorRect = $Wipe
@onready var _material: ShaderMaterial = wipe.material


func _ready() -> void:
	_set_edges(0.0, 0.0)
	wipe.hide()


func change_scene_to_file(path: String) -> void:
	if is_wiping:
		return
	is_wiping = true
	wipe.show()

	var tween: Tween = _create_wipe_tween()
	tween.tween_method(_set_edges.bind(0.0), 0.0, 1.0, cover_duration)
	await tween.finished

	get_tree().change_scene_to_file(path)
	await get_tree().scene_changed

	tween = _create_wipe_tween()
	tween.tween_method(func(reveal: float) -> void: _set_edges(1.0, reveal),
			0.0, 1.0, reveal_duration)
	await tween.finished

	wipe.hide()
	is_wiping = false
	finished.emit()


func _create_wipe_tween() -> Tween:
	return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_edges(cover: float, reveal: float) -> void:
	_material.set_shader_parameter("cover_edge", cover)
	_material.set_shader_parameter("reveal_edge", reveal)
