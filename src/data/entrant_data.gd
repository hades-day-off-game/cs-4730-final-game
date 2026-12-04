class_name EntrantData
extends Resource

enum Override { NONE, FORCE_ACCEPT, FORCE_DENY }

@export var display_name: String = "[Unnamed]"
@export var verdict_override: Override = Override.NONE
@export var items: Array[IntakeItemData] = []
@export var sprite: Texture2D
