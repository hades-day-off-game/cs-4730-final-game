class_name Coin
extends IntakeItem


func _apply_item_data() -> void:
	var coin_data: CoinData = item_data
	desk_texture.texture = coin_data.DESK_TEXTURES[coin_data.variant]
	small_texture.texture = coin_data.SMALL_TEXTURE
