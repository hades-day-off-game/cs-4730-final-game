class_name HandbookItem
extends DraggableItem

@export var page_edge_width: float = 12.0

var pages: Array[String] = []
var spread: int = 0

@onready var left_page: Label = $DeskTexture/LeftPage
@onready var right_page: Label = $DeskTexture/RightPage


func set_rules(rules: Array[IntakeRule]) -> void:
	pages.clear()
	var listing: String = "Rules\n"
	for i in rules.size():
		listing += "\n%d. %s" % [i + 1, rules[i].title]
	pages.append(listing)
	for rule in rules:
		pages.append("%s\n\n%s" % [rule.title, rule.description])
	spread = 0
	_show_spread()


func can_be_handed_over() -> bool:
	return false


func return_to_drawer(home: Vector2) -> void:
	if snap_tween:
		snap_tween.kill()
	_stop_falling()
	is_dragging = false
	z_index = 0
	set_zone(Office.Zone.DRAWER)
	if get_parent() != office.drawer.items:
		reparent(office.drawer.items)
	position = home
	_update_textures()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and click.pressed \
			and zone == Office.Zone.DESK and not is_dragging and not is_falling:
		var x: float = get_local_mouse_position().x
		if x < page_edge_width:
			_turn(-1)
			accept_event()
			return
		if x > size.x - page_edge_width:
			_turn(1)
			accept_event()
			return
	super._gui_input(event)


func _turn(direction: int) -> void:
	var last_spread: int = floori(maxi(pages.size() - 1, 0) / 2.0)
	var new_spread: int = clampi(spread + direction, 0, last_spread)
	if new_spread != spread:
		spread = new_spread
		_show_spread()


func _show_spread() -> void:
	var left: int = spread * 2
	left_page.text = pages[left] if left < pages.size() else ""
	right_page.text = pages[left + 1] if left + 1 < pages.size() else ""
