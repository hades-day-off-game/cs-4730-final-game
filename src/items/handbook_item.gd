class_name HandbookItem
extends DraggableItem

@export var page_edge_width: float = 12.0

var pages: Array[Dictionary] = []
var spread: int = 0

@onready var left_page: Label = $DeskTexture/LeftPage
@onready var right_page: Label = $DeskTexture/RightPage


func set_rules(rules: Array[IntakeRule]) -> void:
	pages.clear()
	var listing: String = "Rules\n"
	for i in rules.size():
		listing += "\n%d. %s" % [i + 1, rules[i].title]
	_paginate(listing)
	for rule in rules:
		_paginate("%s\n\n%s" % [rule.title, rule.description])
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


func _paginate(text: String) -> void:
	left_page.text = text
	left_page.lines_skipped = 0
	left_page.max_lines_visible = -1
	var total: int = left_page.get_line_count()
	var per_page: int = _lines_per_page()
	var page_count: int = maxi(ceili(total / float(per_page)), 1)
	for k in page_count:
		pages.append({ "text": text, "skip": k * per_page })


func _lines_per_page() -> int:
	var spacing: float = left_page.label_settings.line_spacing if left_page.label_settings \
			else float(left_page.get_theme_constant("line_spacing"))
	var line_height: float = left_page.get_line_height()
	return maxi(floori((left_page.size.y + spacing) / (line_height + spacing)), 1)


func _show_spread() -> void:
	var left: int = spread * 2
	_show_page(left_page, left)
	_show_page(right_page, left + 1)


func _show_page(label: Label, index: int) -> void:
	if index >= pages.size():
		label.text = ""
		return
	var page: Dictionary = pages[index]
	label.text = page.text
	label.lines_skipped = page.skip
	label.max_lines_visible = _lines_per_page()
