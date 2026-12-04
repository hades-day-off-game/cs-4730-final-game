class_name MediumWeightCoinRule
extends IntakeRule


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var coin := item as CoinData
		if coin and coin.weight == CoinData.Weight.MEDIUM:
			return ""
	return "No medium weight coin"
