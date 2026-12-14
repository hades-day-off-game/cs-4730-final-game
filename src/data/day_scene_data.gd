class_name DaySceneData
extends Resource


func get_scene_path() -> String:
	push_error("DaySceneData: get_scene_path() not overridden in %s." % resource_path)
	return ""
