extends Node

const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"

@export var days: Array[DayData] = []
@export var cutscenes: Array[CutsceneData] = []
@export var day_end_delay: float = 1.0

@onready var office: Office = $Office
@onready var cutscene: Cutscene = $Cutscene


func _ready() -> void:
	_run()


func _run() -> void:
	for i in maxi(days.size(), cutscenes.size()):
		if i < cutscenes.size():
			office.hide()
			cutscene.play(cutscenes[i])
			await cutscene.finished
		if i < days.size():
			office.show()
			office.start_day(days[i])
			await office.day_finished
			await get_tree().create_timer(day_end_delay).timeout
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
