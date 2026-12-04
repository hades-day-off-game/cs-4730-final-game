extends Control

@onready var story_button: Button = $CenterContainer/VBoxContainer/StoryButton
@onready var exit_button: Button = $CenterContainer/VBoxContainer/ExitButton

func _ready() -> void:
	story_button.pressed.connect(_on_story_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)


func _on_story_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/story_mode.tscn")


func _on_exit_button_pressed() -> void:
	get_tree().quit()
