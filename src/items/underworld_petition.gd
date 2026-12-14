class_name UnderworldPetition
extends IntakeItem


@onready var expiration_date: Label = $DeskTexture/ExpirationField/ExpirationDate
@onready var petition_title: Label = $DeskTexture/PetitionTitleField/PetitionTitle
@onready var petitioner_name: Label = $DeskTexture/PetitionerField/PetitionerName
@onready var edition: Label = $DeskTexture/EditionField/Edition


func _apply_item_data() -> void:
	var data: UnderworldPetitionData = item_data
	desk_texture.texture = data.DESK_TEXTURE
	small_texture.texture = data.SMALL_TEXTURE

	expiration_date.text = Date.format_or_blank(data.expiration_date)
	petition_title.text = data.petition_title
	petitioner_name.text = data.petitioner_name
	edition.text = Date.format_or_blank(data.edition)
