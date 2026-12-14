class_name PermitNotExpiredRule
extends EntryGameRule


func _init() -> void:
	description = "Entry permits must not be past their expiration date."
	instruction = "Compare each entry permit's expiration date with today's date."


func check(_entrant_data: EntrantData, items: Array[IntakeItemData], current_date: Date) -> String:
	for item in items:
		var permit := item as EntryIntakeFormData
		if permit and permit.expiration_date.is_before(current_date):
			return "Permit expired"
	return ""


func find_discrepancy(
	clue: Clue, other: Clue, _given_items: Array[IntakeItemData], current_date: Date
) -> StringName:
	if clue.field != &"expiration_date" or clue.source is not EntryIntakeFormData:
		return &""
	if other.field != Clue.CURRENT_DATE and not other.is_rule(self):
		return &""
	return &"permit_expired" if (clue.value as Date).is_before(current_date) else &""
