class_name Clue
extends RefCounted


const FIELD_META: StringName = &"clue_field"
const GROUP_META: StringName = &"clue_group"
const RULE_META: StringName = &"clue_rule"
const RULE: StringName = &"rule"
const CURRENT_DATE: StringName = &"current_date"
const ENTRANT: StringName = &"entrant"
const DESK: StringName = &"desk"

var field: StringName
var value: Variant
var group: StringName
var source: Object
var control: Control


func _init(
	new_field: StringName, new_value: Variant, new_control: Control,
	new_source: Object = null, new_group: StringName = &""
) -> void:
	field = new_field
	value = new_value
	control = new_control
	source = new_source
	group = new_group


static func is_tagged(node: Node) -> bool:
	return node.has_meta(FIELD_META) or node.has_meta(RULE_META)


static func from_control(tagged: Control) -> Clue:
	if tagged.has_meta(RULE_META):
		var rule: EntryGameRule = tagged.get_meta(RULE_META)
		return Clue.new(RULE, rule, tagged, rule)
	var item: IntakeItem = _find_item(tagged)
	if not item or not item.item_data:
		return null
	var item_field: StringName = StringName(tagged.get_meta(FIELD_META))
	var item_group: StringName = StringName(tagged.get_meta(GROUP_META, &""))
	return Clue.new(item_field, item.item_data.get(item_field), tagged, item.item_data, item_group)


func is_rule(rule: EntryGameRule) -> bool:
	return field == RULE and value == rule


func has_same_value(other: Clue) -> bool:
	if value is Date and other.value is Date:
		return (value as Date).is_same_as(other.value)
	if value is String and other.value is String:
		return (value as String).strip_edges().to_lower() \
				== (other.value as String).strip_edges().to_lower()
	return value == other.value


static func _find_item(node: Node) -> IntakeItem:
	while node and node is not IntakeItem:
		node = node.get_parent()
	return node as IntakeItem
