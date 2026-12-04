class_name NameMatchesDocumentRule
extends IntakeRule


func _init() -> void:
	title = "Matching Names"
	description = "The name on the document must match the entrant's name."


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var document := item as DocumentData
		if document and document.holder_name != entrant.display_name:
			return "Name doesn't match document"
	return ""
