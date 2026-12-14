class_name EntryGameDayData
extends DaySceneData


@export var background: PackedScene
@export var current_date: Date
@export var rules: Array[EntryGameRule] = []
@export var entrants: Array[EntrantData] = []
@export var presenter: EntrantData
@export var presenter_position: Vector2
@export var show_day_clock: bool = true

@export_group("Ending")
@export var ending_dialogue: DialogueResource
@export var ending_cue: String = ""
@export var show_score_screen: bool = true


func get_scene_path() -> String:
	return GameManager.ENTRY_GAME_SCENE_PATH


func get_violations(entrant_data: EntrantData, items: Array[IntakeItemData]) -> Array[String]:
	var violations: Array[String] = []
	for rule in rules:
		var violation: String = rule.check(entrant_data, items, current_date)
		if not violation.is_empty():
			violations.append(violation)
	return violations


func find_discrepancy(a: Clue, b: Clue, given_items: Array[IntakeItemData]) -> StringName:
	for rule in rules:
		var question: StringName = rule.find_discrepancy(a, b, given_items, current_date)
		if question.is_empty():
			question = rule.find_discrepancy(b, a, given_items, current_date)
		if not question.is_empty():
			return question
	if not a.group.is_empty() and a.group == b.group and not a.has_same_value(b):
		return StringName("%s_mismatch" % a.group)
	return &"no_discrepancy"
