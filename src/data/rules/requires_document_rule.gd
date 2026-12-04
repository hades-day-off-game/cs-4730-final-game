class_name RequiresDocumentRule
extends IntakeRule


func _init() -> void:
	title = "Document Required"
	description = "Every entrant must present a document."


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		if item is DocumentData:
			return ""
	return "Missing document"
