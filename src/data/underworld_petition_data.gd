class_name UnderworldPetitionData
extends IntakeItemData


const UNDERWORLD_PETITION_SCENE_PATH: String = "res://scenes/entry_game_items/underworld_petition.tscn"
const SMALL_TEXTURE: Texture2D = preload("res://assets/textures/intake_items/entry_permit/wip_small_entry_permit.png")
const DESK_TEXTURE: Texture2D = preload("res://assets/textures/intake_items/entry_permit/wip_entry_permit_2.png")

@export var expiration_date: Date = Date.new(31, 12, 2000)
@export var petition_title: String = "[Untitled]"
@export var petitioner_name: String = "[Unnamed]"
@export var edition: Date = Date.new(31, 12, 2000)


func get_item_scene() -> PackedScene:
	return load(UNDERWORLD_PETITION_SCENE_PATH)
