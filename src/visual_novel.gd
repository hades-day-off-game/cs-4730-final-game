extends Control


const BACKGROUND_FADE_DURATION: float = 0.6

@export var fallback_data: VisualNovelData

var _data: VisualNovelData
var _line: DialogueLine
var _is_advancing: bool = false
var _is_finished: bool = false

@onready var background: TextureRect = %Background
@onready var character: TextureRect = %Character
@onready var dialogue_box: Control = %DialogueBox
@onready var name_bubble: Control = %NameBubble
@onready var name_label: Label = %NameLabel
@onready var dialogue_label: DialogueLabel = %DialogueLabel


func _ready() -> void:
	add_to_group(&"controller_story_dialogue")
	var current: VisualNovelData = GameManager.get_current_visual_novel()
	_data = current if current else fallback_data
	dialogue_box.hide()
	DialogueManager.mutated.connect(_on_mutated)
	dialogue_label.spoke.connect(_on_spoke)
	if not _data:
		push_error("VisualNovel: no VisualNovelData to play.")
		return

	background.texture = _data.background
	character.texture = _data.character
	character.visible = _data.character != null

	if ScreenWipe.is_wiping:
		await ScreenWipe.finished
	if not _data.dialogue:
		push_error("VisualNovel: VisualNovelData has no dialogue.")
		_finish()
		return
	_is_advancing = true
	_show_line(await _data.dialogue.get_next_dialogue_line(_data.start_cue, [self]))
	_is_advancing = false


func _unhandled_input(event: InputEvent) -> void:
	var is_click: bool = (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
	)
	if not is_click and not event.is_action_pressed("ui_accept"):
		return
	get_viewport().set_input_as_handled()
	if not _line or _is_advancing or _is_finished:
		return
	if dialogue_label.is_typing:
		dialogue_label.skip_typing()
	else:
		_advance()


func _advance() -> void:
	if not _line.responses.is_empty():
		push_warning("VisualNovel: responses aren't supported; skipping them.")
	_is_advancing = true
	_show_line(await _data.dialogue.get_next_dialogue_line(_line.next_id, [self]))
	_is_advancing = false


func show_character(character_name: String) -> void:
	if not _data.characters.has(character_name):
		push_error("VisualNovel: no character named '%s'." % character_name)
		return
	character.texture = _data.characters[character_name]
	character.show()


func hide_character() -> void:
	character.hide()


func show_background(background_name: String, duration: float = BACKGROUND_FADE_DURATION) -> void:
	if not _data.backgrounds.has(background_name):
		push_error("VisualNovel: no background named '%s'." % background_name)
		return
	var texture: Texture2D = _data.backgrounds[background_name]
	if duration <= 0.0:
		background.texture = texture
		return

	dialogue_box.hide()
	var overlay: TextureRect = background.duplicate() as TextureRect
	overlay.texture = texture
	overlay.modulate.a = 0.0
	background.add_sibling(overlay)
	var tween: Tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 1.0, duration)
	await tween.finished
	background.texture = texture
	overlay.queue_free()


func _on_spoke(letter: String, letter_index: int, _speed: float) -> void:
	Audio.play_voice(_line.character, letter, letter_index)


func _on_mutated(mutation: Dictionary) -> void:
	if mutation.get("is_inline", false):
		return
	var expression: Array = mutation.get("expression", [])
	if expression.is_empty() or expression[0].get("function") not in [&"wait", &"Wait"]:
		return
	dialogue_box.hide()


func _show_line(line: DialogueLine) -> void:
	_line = line
	if not line:
		_finish()
		return
	dialogue_box.show()
	name_bubble.visible = not line.character.is_empty()
	name_label.text = line.character
	name_bubble.reset_size()
	dialogue_label.dialogue_line = line
	dialogue_label.type_out()


func _finish() -> void:
	if _is_finished:
		return
	_is_finished = true
	GameManager.advance_scene()
