class_name EntryIntakeForm
extends IntakeItem


@onready var expiration_date: Label = $DeskTexture/ExpirationField/ExpirationDate
@onready var entrant_name: Label = $DeskTexture/NameField/EntrantName
@onready var entrant_date_of_birth: Label = $DeskTexture/DateOfBirthField/EntrantDateOfBirth
@onready var entrant_date_of_death: Label = $DeskTexture/DateOfDeathField/EntrantDateOfDeath
@onready var entrant_region: Label = $DeskTexture/RegionField/EntrantRegion
@onready var entrant_city: Label = $DeskTexture/CityField/EntrantCity
@onready var enter_by_date: Label = $DeskTexture/EnterByDateField/EnterByDate
@onready var edition: Label = $DeskTexture/EditionField/Edition



func _apply_item_data() -> void:
	var data: EntryIntakeFormData = item_data
	desk_texture.texture = data.DESK_TEXTURE
	small_texture.texture = data.SMALL_TEXTURE
	
	expiration_date.text = Date.format_or_blank(data.expiration_date)
	entrant_name.text = data.entrant_name
	entrant_date_of_birth.text = Date.format_or_blank(data.entrant_date_of_birth)
	entrant_date_of_death.text = Date.format_or_blank(data.entrant_date_of_death)
	entrant_region.text = data.entrant_region
	entrant_city.text = data.entrant_city
	enter_by_date.text = Date.format_or_blank(data.enter_by_date)
	edition.text = Date.format_or_blank(data.edition)
