class_name AtLeastOneCoinRule
extends IntakeRule


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var coin := item as CoinData
		if coin:
			return ""
	return "No coin"
