class_name EntryIntakeFormData
extends IntakeItemData


const ENTRY_INTAKE_FORM_SCENE_PATH: String = "res://scenes/entry_game_items/entry_intake_form.tscn"
const SMALL_TEXTURE: Texture2D = preload("res://assets/textures/intake_items/entry_permit/wip_small_entry_permit.png")
const DESK_TEXTURE: Texture2D = preload("res://assets/textures/intake_items/entry_permit/wip_entry_permit_2.png")

@export var expiration_date: Date = Date.new(31, 12, 2000)
@export var entrant_name: String = "[Unnamed]"
@export var entrant_date_of_birth: Date = Date.new(31, 12, 2000)
@export var entrant_date_of_death: Date = Date.new(31, 12, 2000)
@export var entrant_region: String = "[Region]"
@export var entrant_city: String = "[City]"
@export var enter_by_date: Date = Date.new(31, 12, 2000)
@export var edition: Date = Date.new(31, 12, 2000)


func _init() -> void:
	requires_seal = true


func get_item_scene() -> PackedScene:
	return load(ENTRY_INTAKE_FORM_SCENE_PATH)
