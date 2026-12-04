@abstract
class_name IntakeRule
extends Resource

@export var title: String = ""
@export_multiline var description: String = ""


@abstract
func check(_entrant: EntrantData) -> String
