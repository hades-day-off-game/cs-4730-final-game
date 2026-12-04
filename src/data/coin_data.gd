class_name CoinData
extends IntakeItemData

enum Variant { GOOD_1, GOOD_2, GOOD_3, BAD_1, BAD_2, BAD_3 }
enum Weight { LIGHT, MEDIUM, HEAVY }

@export var variant: Variant = Variant.GOOD_1
@export var weight: Weight = Weight.MEDIUM


func is_valid() -> bool:
	return variant < Variant.BAD_1
