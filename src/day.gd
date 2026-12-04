class_name Day
extends RefCounted

enum Verdict { ACCEPT, DENY, NONE }

signal entrant_arrived(entrant: EntrantData)
signal entrant_resolved(entrant: EntrantData, verdict: Verdict, correct: bool, reasons: Array[String])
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
	var reasons: Array[String] = evaluate(entrant)
	entrant_resolved.emit(entrant, verdict, verdict == expected_verdict(entrant), reasons)
	_advance()


func evaluate(entrant: EntrantData) -> Array[String]:
	var reasons: Array[String] = []
	for rule in data.rules:
		var reason: String = rule.check(entrant)
		if not reason.is_empty():
			reasons.append(reason)
	return reasons


func expected_verdict(entrant: EntrantData) -> Verdict:
	match entrant.verdict_override:
		EntrantData.Override.FORCE_ACCEPT:
			return Verdict.ACCEPT
		EntrantData.Override.FORCE_DENY:
			return Verdict.DENY
	return Verdict.ACCEPT if evaluate(entrant).is_empty() else Verdict.DENY


func mistake_count() -> int:
	var mistakes: int = 0
	for i in verdicts.size():
		if verdicts[i] != expected_verdict(data.entrants[i]):
			mistakes += 1
	return mistakes


func _advance() -> void:
	current_index += 1
	if current_index >= data.entrants.size():
		day_ended.emit()
	else:
		entrant_arrived.emit(data.entrants[current_index])
