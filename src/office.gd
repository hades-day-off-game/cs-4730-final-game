class_name Office
extends Control

enum Zone { VISITOR, DESK }

@onready var visitor_zone: ReferenceRect = $VisitorZone
@onready var desk_zone: ReferenceRect = $DeskZone
@onready var intake_items: Control = $IntakeItems


func _ready() -> void:
	var x: float = 20.0
	for item in intake_items.get_children():
		if item is DraggableItem:
			item.office = self
			item.set_zone(Zone.VISITOR)
			item.global_position = visitor_zone.global_position + Vector2(x, 20)
			item.returned_to_visitor.connect(_on_item_returned)
			x += item.size.x + 10.0


func zone_at(point: Vector2) -> Zone:
	if visitor_zone.get_global_rect().has_point(point):
		return Zone.VISITOR
	return Zone.DESK


func get_zone_rect(zone: Zone) -> Rect2:
	if zone == Zone.VISITOR:
		return visitor_zone.get_global_rect()
	return desk_zone.get_global_rect()


func _on_item_returned(item: DraggableItem) -> void:
	print("%s was returned" % item.title)
