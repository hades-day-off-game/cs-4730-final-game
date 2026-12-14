class_name PetitionNotExpiredRule
extends EntryGameRule


func _init() -> void:
	description = "Underworld petitions must not be past their expiration date."
	instruction = "Compare each petition's expiration date with today's date."


func check(_entrant_data: EntrantData, items: Array[IntakeItemData], current_date: Date) -> String:
	for item in items:
		var petition := item as UnderworldPetitionData
		if petition and petition.expiration_date.is_before(current_date):
			return "Petition expired"
	return ""


func find_discrepancy(
	clue: Clue, other: Clue, _given_items: Array[IntakeItemData], current_date: Date
) -> StringName:
	if clue.field != &"expiration_date" or clue.source is not UnderworldPetitionData:
		return &""
	if other.field != Clue.CURRENT_DATE and not other.is_rule(self):
		return &""
	return &"petition_expired" if (clue.value as Date).is_before(current_date) else &""
