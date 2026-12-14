class_name DayResult
extends RefCounted
## Verdict tally for one day at the entry desk, and the score it earns.


var day_number: int = 0
var correct_count: int = 0
var mistake_count: int = 0
var current_streak: int = 0
var longest_streak: int = 0


func _init(new_day_number: int = 0) -> void:
	day_number = new_day_number


func record_verdict(correct: bool) -> void:
	if correct:
		correct_count += 1
		current_streak += 1
		longest_streak = maxi(longest_streak, current_streak)
	else:
		mistake_count += 1
		current_streak = 0


func get_correct_points() -> int:
	return correct_count * GameManager.points_per_correct


func get_streak_bonus() -> int:
	return longest_streak * GameManager.streak_bonus_per_verdict


func get_mistake_penalty() -> int:
	return mistake_count * GameManager.points_per_mistake


func get_total() -> int:
	return maxi(0, get_correct_points() + get_streak_bonus() - get_mistake_penalty())
