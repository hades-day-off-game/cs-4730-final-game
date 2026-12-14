class_name VisualNovelData
extends DaySceneData


@export var background: Texture2D
@export var backgrounds: Dictionary[String, Texture2D] = {}
@export var character: Texture2D
@export var characters: Dictionary[String, Texture2D] = {}
@export var dialogue: DialogueResource
@export var start_cue: String = "start"


func get_scene_path() -> String:
	return GameManager.VISUAL_NOVEL_SCENE_PATH
