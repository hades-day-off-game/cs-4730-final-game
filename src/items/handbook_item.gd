class_name HandbookItem
extends DraggableItem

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


func _show_spread() -> void:
	var left: int = spread * 2
	left_page.text = pages[left] if left < pages.size() else ""
	right_page.text = pages[left + 1] if left + 1 < pages.size() else ""
