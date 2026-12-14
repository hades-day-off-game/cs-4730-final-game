class_name CoinData
extends IntakeItemData


enum Variant { GOOD_1, GOOD_2, GOOD_3, BAD_1, BAD_2, BAD_3 }
enum Weight { LIGHT, MEDIUM, HEAVY }

const COIN_SCENE_PATH: String = "res://scenes/entry_game_items/coin.tscn"
const SMALL_TEXTURE: Texture2D = preload("res://assets/textures/intake_items/coins/small_coin_generic.png")
const DESK_TEXTURES: Dictionary[Variant, Texture2D] = {
	Variant.GOOD_1: preload("res://assets/textures/intake_items/coins/good_coin_1.png"),
	Variant.GOOD_2: preload("res://assets/textures/intake_items/coins/good_coin_2.png"),
	Variant.GOOD_3: preload("res://assets/textures/intake_items/coins/good_coin_3.png"),
	Variant.BAD_1: preload("res://assets/textures/intake_items/coins/bad_coin_1.png"),
	Variant.BAD_2: preload("res://assets/textures/intake_items/coins/bad_coin_2.png"),
	Variant.BAD_3: preload("res://assets/textures/intake_items/coins/bad_coin_3.png")
}

@export var variant: Variant = Variant.GOOD_1
@export var weight: Weight = Weight.MEDIUM


func get_item_scene() -> PackedScene:
	return load(COIN_SCENE_PATH)


func is_good_variant() -> bool:
	return variant < Variant.BAD_1
