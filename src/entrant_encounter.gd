class_name EntrantEncounter
extends RefCounted
## Runtime state for the entrant currently at the desk.
##
## Passed to dialogue as an extra game state, so dialogue files can call its methods directly:
## [codeblock]
## do give_items()              # hand over the "default" group
## do give_items("coin")        # hand over a withheld group
## if has_given("coin")
## [/codeblock]


var entrant_data: EntrantData
var entrant_name: String:
	get:
		return entrant_data.first_name

var _tray: IntakeItemTray
var _given_handoffs: Array[StringName] = []
var _given_items: Array[IntakeItemData] = []


func _init(new_entrant_data: EntrantData, tray: IntakeItemTray) -> void:
	entrant_data = new_entrant_data
	_tray = tray


func give_items(handoff: String = IntakeItemData.DEFAULT_HANDOFF) -> void:
	var handoff_name: StringName = StringName(handoff)
	if has_given(handoff_name):
		return
	_given_handoffs.append(handoff_name)
	var items: Array[IntakeItemData] = entrant_data.get_items_for_handoff(handoff_name)
	if items.is_empty():
		push_warning("EntrantEncounter: %s has no items in hand-off group '%s'."
				% [entrant_name, handoff_name])
		return
	_given_items.append_array(items)
	await _tray.present_items(items)


func has_given(handoff: String = IntakeItemData.DEFAULT_HANDOFF) -> bool:
	return _given_handoffs.has(StringName(handoff))


func has_given_anything() -> bool:
	return not _given_handoffs.is_empty()


func get_given_items() -> Array[IntakeItemData]:
	return _given_items.duplicate()
