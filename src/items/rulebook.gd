class_name Rulebook
extends DraggableItem


const RETURN_DURATION: float = 0.25
const CORNER_SIZE: Vector2 = Vector2(20.0, 20.0)
const CLICK_DISTANCE: float = 3.0
const LINK_META: StringName = &"rulebook_link"

var _home_position: Vector2
var _bit_maps: Dictionary[Texture2D, BitMap] = {}
var _return_tween: Tween
var _pages: Array[TextureRect] = []
var _page_index: int = 0
var _press_position: Vector2

@onready var book_texture: TextureRect = $Texture
@onready var pages_root: Control = $Pages
@onready var rules_page: RulebookRules = $Pages/Rules
@onready var instructions_page: RulebookInstructions = $Pages/Instructions


func _ready() -> void:
	super()
	for page in pages_root.get_children():
		_pages.append(page as TextureRect)
	_home_position = global_position
	_show_page(0)
	_set_on_desk(false)


func set_rules(rules: Array[EntryGameRule]) -> void:
	rules_page.show_rules(rules)
	instructions_page.show_instructions(rules)


func _set_on_desk(on_desk: bool) -> void:
	super(on_desk)
	book_texture.visible = not on_desk
	pages_root.visible = on_desk
	_use_texture(_pages[_page_index] if on_desk else book_texture)


func _use_texture(rect: TextureRect) -> void:
	texture = rect
	rect.size = rect.texture.get_size()
	size = rect.size
	texture_bit_map = _get_bit_map(rect.texture)


func _show_page(index: int) -> void:
	_page_index = clampi(index, 0, _pages.size() - 1)
	for i in _pages.size():
		_pages[i].visible = i == _page_index
	if is_on_desk:
		_use_texture(_pages[_page_index])


func _show_page_named(page_name: StringName) -> void:
	for i in _pages.size():
		if _pages[i].name == page_name:
			_show_page(i)
			return
	push_warning("Rulebook: no page named '%s'." % page_name)


func _start_drag() -> void:
	if _return_tween:
		_return_tween.kill()
	_press_position = ControllerPointer.global_position(self)
	super()


func _stop_drag() -> void:
	if is_on_desk:
		super()
		if _is_click():
			_click_page()
		return
	is_dragging = false
	set_process(false)
	_return_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_return_tween.tween_property(self, "global_position", _home_position, RETURN_DURATION)


func _play_drop_sound() -> void:
	if not _is_click():
		super()


func _is_click() -> bool:
	return ControllerPointer.global_position(self).distance_to(_press_position) <= CLICK_DISTANCE


func _click_page() -> void:
	var previous_index: int = _page_index
	_navigate_from_click()
	if _page_index != previous_index:
		Audio.play(&"page_flip")


func _navigate_from_click() -> void:
	var mouse: Vector2 = ControllerPointer.global_position(self)
	for link: Control in _pages[_page_index].find_children("*", "Control", true, false):
		if link.has_meta(LINK_META) and link.get_global_rect().has_point(mouse):
			_show_page_named(StringName(link.get_meta(LINK_META)))
			return
	var point: Vector2 = ControllerPointer.local_position(self)
	if Rect2(Vector2(0.0, size.y - CORNER_SIZE.y), CORNER_SIZE).has_point(point):
		_show_page(_page_index - 1)
	elif Rect2(size - CORNER_SIZE, CORNER_SIZE).has_point(point):
		_show_page(_page_index + 1)


func _get_bit_map(book: Texture2D) -> BitMap:
	if not _bit_maps.has(book):
		var bit_map: BitMap = BitMap.new()
		bit_map.create_from_image_alpha(book.get_image())
		_bit_maps[book] = bit_map
	return _bit_maps[book]
