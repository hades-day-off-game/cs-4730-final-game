class_name NameMatchesDocumentRule
extends IntakeRule


func check(entrant: EntrantData) -> String:
	for item in entrant.items:
		var document := item as DocumentData
		if document and document.holder_name != entrant.display_name:
			return "Name doesn't match document"
	return ""
