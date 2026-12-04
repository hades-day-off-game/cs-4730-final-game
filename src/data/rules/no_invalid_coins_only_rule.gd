class_name NoInvalidCoinsOnlyRule
extends IntakeRule


func _init() -> void:
	title = "No Counterfeits"
	description = "At least one coin must be genuine."


func check(entrant: EntrantData) -> String:
	var has_valid_coin: bool = false
	for item in entrant.items:
		var coin := item as CoinData
		if coin and coin.is_valid():
			has_valid_coin = true
	return "" if has_valid_coin else "Invalid Coin"
