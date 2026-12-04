class_name RequiresDocumentRule
extends IntakeRule


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		if item is DocumentData:
			return ""
	return "Missing document"
