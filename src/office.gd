class_name Office
extends Control

enum Zone { VISITOR, DESK, DRAWER }

const ITEM_LAYOUT_GAP: float = 20.0

signal day_finished(day: Day)

@export var day_data: DayData
@export var autostart: bool = true

var day: Day
var current_items: Array[DraggableItem] = []
var awaiting_verdict: bool = false
var handbook_home: Vector2

@onready var visitor_zone: ReferenceRect = $VisitorZone
@onready var desk_zone: ReferenceRect = $DeskZone
@onready var hands_zone: ReferenceRect = $HandsZone
@onready var intake_items: Control = $IntakeItems
@onready var entrant_label: Label = $EntrantLabel
@onready var entrant_line: EntrantLine = $EntrantLine
@onready var drawer: Drawer = $Drawer
@onready var weighing_scale: WeighingScale = $Drawer/WeighingScale
@onready var handbook: HandbookItem = $Drawer/Items/Handbook


func _ready() -> void:
	handbook.office = self
	handbook_home = handbook.position
	handbook.set_zone(Zone.DRAWER)
	if autostart:
		start_day(day_data)


func start_day(data: DayData) -> void:
	assert(data, "Office.start_day called without a DayData")
	day_data = data
	awaiting_verdict = false
	_clear_items()
	entrant_label.text = ""
	handbook.return_to_drawer(handbook_home)
	if drawer.is_open:
		drawer.toggle()
	day = Day.new(day_data)
	day.entrant_arrived.connect(_on_entrant_arrived)
	day.entrant_resolved.connect(_on_entrant_resolved)
	day.day_ended.connect(_on_day_ended)
	handbook.set_rules(day_data.rules)
	entrant_line.setup(day_data.entrants)
	day.start()


# TEST: debug verdict keys until the real accept/deny UI exists.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_A:
			try_resolve(Day.Verdict.ACCEPT)
		KEY_D:
			try_resolve(Day.Verdict.DENY)


func zone_at(point: Vector2) -> Zone:
	if drawer.get_zone_rect().has_point(point):
		return Zone.DRAWER
	if visitor_zone.get_global_rect().has_point(point):
		return Zone.VISITOR
	return Zone.DESK


func get_zone_rect(zone: Zone) -> Rect2:
	match zone:
		Zone.VISITOR:
			return visitor_zone.get_global_rect()
		Zone.DRAWER:
			return drawer.get_zone_rect()
	return desk_zone.get_global_rect()


func get_hands_rect() -> Rect2:
	return hands_zone.get_global_rect()


func is_in_hands(item: DraggableItem) -> bool:
	return get_hands_rect().has_point(item.get_global_rect().get_center())


func try_place_on_scale(item: DraggableItem) -> bool:
	var coin := item.data as CoinData
	if coin == null or not weighing_scale.accepts_drop(item.get_global_rect().get_center()):
		return false
	item.set_zone(Zone.DRAWER)
	item.reparent(drawer.items)
	return weighing_scale.place(item, coin.weight)


func remove_from_scale(item: DraggableItem) -> void:
	weighing_scale.remove(item)


func all_items_returned() -> bool:
	return current_items.all(func(item: DraggableItem) -> bool: return item.is_returned())


func try_resolve(verdict: Day.Verdict) -> bool:
	if not awaiting_verdict or day.current_entrant() == null:
		return false
	if not all_items_returned():
		print("Can't resolve: hand all items back to the visitor first")
		return false
	awaiting_verdict = false
	_clear_items()
	entrant_label.text = ""
	entrant_line.send_off_current()
	day.resolve(verdict)
	return true


func _on_entrant_arrived(entrant: EntrantData) -> void:
	await entrant_line.walk_up_next()
	entrant_label.text = entrant.display_name
	for item_data in entrant.items:
		_spawn_item(item_data)
	_layout_items()
	awaiting_verdict = true


func _on_entrant_resolved(entrant: EntrantData, verdict: Day.Verdict, correct: bool,
		reasons: Array[String]) -> void:
	var detail: String = ", ".join(reasons) if not reasons.is_empty() else "no violations"
	print("%s: %s (%s: %s)" % [entrant.display_name, Day.Verdict.keys()[verdict],
			"correct" if correct else "WRONG", detail])


func _on_day_ended() -> void:
	entrant_label.text = ""
	print("Day %d over" % day_data.day_number)
	for i in day.verdicts.size():
		print("  %s: %s" % [day_data.entrants[i].display_name, Day.Verdict.keys()[day.verdicts[i]]])
	print("  mistakes: %d/%d" % [day.mistake_count(), day.verdicts.size()])
	handbook.return_to_drawer(handbook_home)
	if drawer.is_open:
		drawer.toggle()
	day_finished.emit(day)


func _on_item_returned(item: DraggableItem) -> void:
	print("%s was returned" % item.title)


func _spawn_item(item_data: IntakeItemData) -> void:
	assert(item_data.scene, "IntakeItemData is missing a scene")
	var item := item_data.scene.instantiate() as DraggableItem
	assert(item, "%s is not a DraggableItem scene" % item_data.scene.resource_path)
	intake_items.add_child(item)
	item.office = self
	item.apply_data(item_data)
	item.set_zone(Zone.VISITOR)
	item.returned_to_visitor.connect(_on_item_returned)
	current_items.append(item)


func _layout_items() -> void:
	var hands: Rect2 = get_hands_rect()
	var row_width: float = ITEM_LAYOUT_GAP * maxf(current_items.size() - 1, 0)
	for item in current_items:
		row_width += item.get_global_rect().size.x
	var x: float = hands.get_center().x - row_width / 2.0
	for item in current_items:
		var item_size: Vector2 = item.get_global_rect().size
		item.global_position = Vector2(x, hands.get_center().y - item_size.y / 2.0)
		x += item_size.x + ITEM_LAYOUT_GAP


func _clear_items() -> void:
	for item in current_items:
		item.queue_free()
	current_items.clear()
