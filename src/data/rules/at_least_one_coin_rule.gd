class_name AtLeastOneCoinRule
extends IntakeRule


func _init() -> void:
	title = "Coin Required"
	description = "Every entrant must present at least one coin."


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var coin := item as CoinData
		if coin:
			return ""
	return "No coin"
