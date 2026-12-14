extends Control


@export var reveal_delay: float = 0.6
@export var fade_duration: float = 0.25

@onready var title_label: Label = %TitleLabel
@onready var correct_row: Control = %CorrectRow
@onready var correct_label: Label = %CorrectLabel
@onready var correct_value: Label = %CorrectValue
@onready var streak_row: Control = %StreakRow
@onready var streak_label: Label = %StreakLabel
@onready var streak_value: Label = %StreakValue
@onready var mistakes_row: Control = %MistakesRow
@onready var mistakes_label: Label = %MistakesLabel
@onready var mistakes_value: Label = %MistakesValue
@onready var total_separator: Control = %TotalSeparator
@onready var total_row: Control = %TotalRow
@onready var total_value: Label = %TotalValue
@onready var continue_button: Button = %ContinueButton
@onready var all_days_complete_label: Label = %AllDaysCompleteLabel


func _ready() -> void:
	var result: DayResult = GameManager.last_day_result
	if not result:
		result = _make_sample_result()
	_fill_labels(result)
	continue_button.pressed.connect(_on_continue_pressed)
	_hide_rows()
	if ScreenWipe.is_wiping:
		await ScreenWipe.finished
	_reveal()


func _fill_labels(result: DayResult) -> void:
	title_label.text = "Day %d Complete" % result.day_number
	correct_label.text = "Correct verdicts x%d" % result.correct_count
	correct_value.text = "+%d" % result.get_correct_points()
	streak_label.text = "Longest streak x%d" % result.longest_streak
	streak_value.text = "+%d" % result.get_streak_bonus()
	mistakes_label.text = "Mistakes x%d" % result.mistake_count
	mistakes_value.text = "-%d" % result.get_mistake_penalty()
	total_value.text = "%d" % result.get_total()


func _get_reveal_rows() -> Array[Control]:
	return [correct_row, streak_row, mistakes_row, total_separator, total_row]


func _hide_rows() -> void:
	for row in _get_reveal_rows():
		row.modulate.a = 0.0


func _reveal() -> void:
	var tween: Tween = create_tween()
	for row in _get_reveal_rows():
		tween.tween_interval(reveal_delay if row != total_row else 0.0)
		tween.tween_property(row, "modulate:a", 1.0, fade_duration)
	tween.tween_interval(reveal_delay)
	tween.tween_callback(_show_exit)


func _show_exit() -> void:
	if GameManager.has_next_scene():
		continue_button.show()
		continue_button.grab_focus()
	else:
		all_days_complete_label.show()


func _on_continue_pressed() -> void:
	continue_button.disabled = true
	GameManager.advance_scene()


func _make_sample_result() -> DayResult:
	var result: DayResult = DayResult.new(GameManager.get_current_day_number())
	for correct: bool in [true, true, false, true]:
		result.record_verdict(correct)
	return result
