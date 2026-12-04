class_name CoinData
extends IntakeItemData

enum Variant { GOOD_1, GOOD_2, GOOD_3, BAD_1, BAD_2, BAD_3 }

@export var variant: Variant = Variant.GOOD_1


func is_counterfeit() -> bool:
	return variant >= Variant.BAD_1
