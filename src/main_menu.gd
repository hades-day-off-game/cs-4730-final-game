extends Control


@onready var story_button: Button = %StoryButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	story_button.pressed.connect(_on_story_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	story_button.grab_focus()


func _on_story_pressed() -> void:
	story_button.disabled = true
	exit_button.disabled = true
	GameManager.go_to_current_scene()


func _on_exit_pressed() -> void:
	get_tree().quit()
