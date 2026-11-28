class_name Day
extends RefCounted

enum Verdict { ACCEPT, DENY }

signal entrant_arrived(entrant: EntrantData)
signal entrant_resolved(entrant: EntrantData, verdict: Verdict, correct: bool)
signal day_ended

var data: DayData
var current_index: int = -1
var verdicts: Array[Verdict] = []


func _init(day_data: DayData) -> void:
	data = day_data


func start() -> void:
	current_index = -1
	verdicts.clear()
	_advance()


func current_entrant() -> EntrantData:
	if current_index < 0 or current_index >= data.entrants.size():
		return null
	return data.entrants[current_index]


func resolve(verdict: Verdict) -> void:
	var entrant: EntrantData = current_entrant()
	assert(entrant, "Day.resolve called with no current entrant")
	verdicts.append(verdict)
	entrant_resolved.emit(entrant, verdict, verdict == entrant.expected_verdict)
	_advance()


func mistake_count() -> int:
	var mistakes: int = 0
	for i in verdicts.size():
		if verdicts[i] != data.entrants[i].expected_verdict:
			mistakes += 1
	return mistakes


func _advance() -> void:
	current_index += 1
	if current_index >= data.entrants.size():
		day_ended.emit()
	else:
		entrant_arrived.emit(data.entrants[current_index])
