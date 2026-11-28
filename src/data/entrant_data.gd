class_name EntrantData
extends Resource

@export var display_name: String = "[Unnamed]"
@export var expected_verdict: Day.Verdict = Day.Verdict.DENY
@export var items: Array[IntakeItemData] = []
@export var sprite: Texture2D
