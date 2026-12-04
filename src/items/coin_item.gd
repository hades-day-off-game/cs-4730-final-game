class_name CoinItem
extends DraggableItem

const DESK_TEXTURES: Dictionary[CoinData.Variant, Texture2D] = {
	CoinData.Variant.GOOD_1: preload("res://assets/intake_items/coins/large_good_coin_1.png"),
	CoinData.Variant.GOOD_2: preload("res://assets/intake_items/coins/large_good_coin_2.png"),
	CoinData.Variant.GOOD_3: preload("res://assets/intake_items/coins/large_good_coin_3.png"),
	CoinData.Variant.BAD_1: preload("res://assets/intake_items/coins/large_bad_coin_1.png"),
	CoinData.Variant.BAD_2: preload("res://assets/intake_items/coins/large_bad_coin_2.png"),
	CoinData.Variant.BAD_3: preload("res://assets/intake_items/coins/large_bad_coin_3.png"),
}


func _apply_data() -> void:
	var coin := data as CoinData
	if coin == null:
		return
	var texture: Texture2D = DESK_TEXTURES[coin.variant]
	desk_texture.texture = texture
	desk_shadow_texture.texture = texture
	_build_hit_mask(desk_texture)
