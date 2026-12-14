class_name RulebookInstructions
extends RulebookListPage


const STAMP_INSTRUCTION: String = "At least one official document must be stamped."

@onready var lists: Array[VBoxContainer] = [$LeftList, $RightList]


func show_instructions(rules: Array[EntryGameRule]) -> void:
	var instructions: Array[String] = [STAMP_INSTRUCTION]
	for rule in rules:
		if not rule.instruction.is_empty():
			instructions.append(rule.instruction)
	var texts: Array[String] = []
	for i in instructions.size():
		texts.append("%d. %s" % [i + 1, instructions[i]])
	_fill_columns(lists, texts)
