class_name RulebookRules
extends RulebookListPage


@onready var rule_lists: Array[VBoxContainer] = [%LeftRuleList, %RightRuleList]


func show_rules(rules: Array[EntryGameRule]) -> void:
	var texts: Array[String] = []
	for rule in rules:
		texts.append("- " + rule.description)
	if texts.is_empty():
		texts.append("No rules today")
		_fill_columns(rule_lists, texts)
		return
	var labels: Array[Label] = _fill_columns(rule_lists, texts)
	for i in labels.size():
		labels[i].set_meta(Clue.RULE_META, rules[i])
