class_name MediumWeightCoinRule
extends IntakeRule


func _init() -> void:
	title = "Medium Weight"
	description = "At least one coin must be medium weight. Use the scale."


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var coin := item as CoinData
		if coin and coin.weight == CoinData.Weight.MEDIUM:
			return ""
	return "No medium weight coin"
