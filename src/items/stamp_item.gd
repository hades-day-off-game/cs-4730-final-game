class_name StampItem
extends DraggableItem

@export var verdict: Day.Verdict = Day.Verdict.ACCEPT
@export var stamped_texture: Texture2D
@export var caption: String = "Accept"


func _ready() -> void:
	super._ready()
	for label: Label in [$VisitorTexture/Caption, $DeskTexture/Caption]:
		label.text = caption


func can_be_handed_over() -> bool:
	return false


## Point the stamp's face presses down on.
func get_stamp_point() -> Vector2:
	var rect: Rect2 = get_global_rect()
	return Vector2(rect.get_center().x, rect.end.y - 4.0)


func _end_drag() -> void:
	super._end_drag()
	if zone == Office.Zone.DESK:
		office.try_stamp(self)
