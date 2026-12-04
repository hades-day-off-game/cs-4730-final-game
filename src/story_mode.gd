extends Node

@export var days: Array[DayData] = []
@export var cutscenes: Array[CutsceneData] = []

@onready var office: Office = $Office
@onready var cutscene: Cutscene = $Cutscene


func _ready() -> void:
	office.hide()
	cutscene.play(cutscenes[0])
	await cutscene.finished
	office.show()
	office.start_day(days[0])
