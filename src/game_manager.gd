extends Node


const ENTRY_GAME_SCENE_PATH: String = "res://scenes/underworld_entry_game.tscn"
const SCORE_SCREEN_SCENE_PATH: String = "res://scenes/score_screen.tscn"
const VISUAL_NOVEL_SCENE_PATH: String = "res://scenes/visual_novel.tscn"

## Days in play order. Day number = index + 1.
@export var days: Array[DayData] = []

@export_group("Scoring")
@export var points_per_correct: int = 100
@export var streak_bonus_per_verdict: int = 50
@export var points_per_mistake: int = 50

var last_day_result: DayResult
var desk_y: float = 142.0
var desk_bounds: Rect2 = Rect2(0, 0, 640, 360)
var current_day_index: int = 0
var current_scene_index: int = 0
var day_time: float = 600.0


func is_on_desk(point: Vector2) -> bool:
	return point.y >= desk_y


func get_current_day_number() -> int:
	return current_day_index + 1


func get_current_scene_data() -> DaySceneData:
	if current_day_index < 0 or current_day_index >= days.size():
		push_error(
			"GameManager: no day at index %d (%d configured)." % [current_day_index, days.size()]
		)
		return null
	var scenes: Array[DaySceneData] = days[current_day_index].scenes
	if current_scene_index < 0 or current_scene_index >= scenes.size():
		push_error(
			"GameManager: day %d has no scene at index %d (%d configured)."
			% [get_current_day_number(), current_scene_index, scenes.size()]
		)
		return null
	return scenes[current_scene_index]


func get_current_entry_game_day() -> EntryGameDayData:
	return get_current_scene_data() as EntryGameDayData


func get_current_visual_novel() -> VisualNovelData:
	return get_current_scene_data() as VisualNovelData


func has_next_scene() -> bool:
	if current_day_index >= days.size():
		return false
	if current_scene_index + 1 < days[current_day_index].scenes.size():
		return true
	for day_index in range(current_day_index + 1, days.size()):
		if not days[day_index].scenes.is_empty():
			return true
	return false


func advance_scene() -> void:
	if not has_next_scene():
		print("GameManager: no scenes left.")
		return
	current_scene_index += 1
	while (
		current_day_index < days.size()
		and current_scene_index >= days[current_day_index].scenes.size()
	):
		current_day_index += 1
		current_scene_index = 0
	go_to_current_scene()


func go_to_current_scene() -> void:
	var scene_data: DaySceneData = get_current_scene_data()
	if scene_data:
		ScreenWipe.change_scene_to_file(scene_data.get_scene_path())
