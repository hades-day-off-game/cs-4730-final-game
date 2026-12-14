extends Control


enum Verdict { NONE, ACCEPT, DENY }

const WAX_BLOB_SCENE: PackedScene = preload("res://scenes/wax_blob.tscn")
const UNKNOWN_QUESTION_CUE: String = "ask_unknown"

@export var fallback_day_data: EntryGameDayData

@onready var background: Node2D = $Background
@onready var default_background: Node = $Background/DefaultBackground
@onready var day_clock: DayClock = $DayClock
@onready var desk_camera: DeskCamera = $DeskCamera
@onready var input_blocker: InputBlocker = %InputBlocker
@onready var entrant_queue: EntrantQueue = %EntrantQueue
@onready var desk_texture: TextureRect = $DeskTexture
@onready var intake_item_tray: IntakeItemTray = %IntakeItemTray
@onready var rulebook: Rulebook = %Rulebook
@onready var stamp_branch: StampBranch = %StampBranch
@onready var loose_items: Control = %LooseItems
@onready var entry_game_dialogue: EntryGameDialogue = %EntryGameDialogue
@onready var current_date: Label = $CurrentDate
@onready var desk_surface: Control = %DeskSurface
@onready var discrepancy_check: DiscrepancyCheck = %DiscrepancyCheck
@onready var state_chart: StateChart = %StateChart
@onready var arriving_state: StateChartState = %Arriving
@onready var serving_state: StateChartState = %Serving
@onready var greeting_state: StateChartState = %Greeting
@onready var inspecting_state: StateChartState = %Inspecting
@onready var questioning_state: StateChartState = %Questioning
@onready var leaving_state: StateChartState = %Leaving
@onready var interrupted_state: StateChartState = %Interrupted
@onready var day_over_state: StateChartState = %DayOver

var _is_day_clock_finished: bool = false
#TODO: Add to _try_dismiss() when we add story relevant characters
var _all_story_entrants_met: bool = false
var _verdict: Verdict = Verdict.NONE
var _sealed_items: Dictionary[IntakeItemData, bool] = {}
var _day_data: EntryGameDayData
var _day_result: DayResult
var _encounter: EntrantEncounter
var _pending_question: StringName = &""
var _presented_entrants: Array[EntrantData] = []


func _ready() -> void:
	GameManager.desk_bounds = desk_texture.get_global_rect()
	desk_surface.position.y = GameManager.desk_y
	desk_surface.size.y = desk_texture.get_global_rect().end.y - GameManager.desk_y
	
	day_clock.timer.timeout.connect(func() -> void: _is_day_clock_finished = true)
	arriving_state.state_entered.connect(_reset_encounter)
	arriving_state.state_entered.connect(entrant_queue.call_next_entrant)
	arriving_state.state_entered.connect(stamp_branch.put_away)
	greeting_state.state_entered.connect(_on_greeting_entered)
	inspecting_state.state_entered.connect(_on_inspecting_entered)
	inspecting_state.state_exited.connect(discrepancy_check.set_enabled.bind(false))
	questioning_state.state_entered.connect(_on_questioning_entered)
	leaving_state.state_entered.connect(_stop_dialogue)
	leaving_state.state_entered.connect(entrant_queue.dismiss_current_entrant)
	interrupted_state.state_entered.connect(_on_interrupted_entered)
	day_over_state.state_entered.connect(_on_day_over_entered)
	entrant_queue.entrant_arrived.connect(
		func(_entrant: Entrant) -> void: state_chart.send_event("arrived")
	)
	entrant_queue.entrant_left.connect(
		func(_entrant: Entrant) -> void: state_chart.send_event("left")
	)
	intake_item_tray.all_items_returned.connect(_try_dismiss)
	stamp_branch.wax_pressed.connect(_on_wax_pressed)
	stamp_branch.stamped.connect(_on_stamped)
	discrepancy_check.checked.connect(_on_clues_checked)

	var current: EntryGameDayData = GameManager.get_current_entry_game_day()
	var day_data: EntryGameDayData = current if current else fallback_day_data
	if not day_data:
		push_error("UnderworldEntryGame: no EntryGameDayData to play.")
		return
	start_day(day_data)
	state_chart.send_event.call_deferred("next")


func start_day(day_data: EntryGameDayData) -> void:
	_day_data = day_data
	_day_result = DayResult.new(GameManager.get_current_day_number())
	rulebook.set_rules(day_data.rules)
	if day_data.current_date:
		current_date.text = day_data.current_date.format()
	if day_data.background:
		default_background.queue_free()
		var day_background: Node = day_data.background.instantiate()
		background.add_child(day_background)
		background.move_child(day_background, 0)
	if day_data.presenter:
		var presenter_line: Array[EntrantData] = [day_data.presenter]
		entrant_queue.setup_queue(presenter_line)
		entrant_queue.place_front_at(day_data.presenter_position)
		_presented_entrants = day_data.entrants.duplicate()
	else:
		entrant_queue.setup_queue(day_data.entrants)
	day_clock.visible = day_data.show_day_clock
	if day_data.show_day_clock:
		day_clock.start_clock()


func ask(question_id: StringName) -> bool:
	if not inspecting_state.active or _verdict != Verdict.NONE:
		return false
	_pending_question = question_id
	state_chart.send_event("question")
	return true


func _reset_encounter() -> void:
	_stop_dialogue()
	entry_game_dialogue.clear()
	intake_item_tray.disable_returns()
	_encounter = null


func _on_greeting_entered() -> void:
	_verdict = Verdict.NONE
	_sealed_items.clear()
	var entrant_data: EntrantData = (
		_presented_entrants.pop_front() if _day_data.presenter
		else entrant_queue.get_current_entrant().entrant_data
	)
	var encounter: EntrantEncounter = EntrantEncounter.new(entrant_data, intake_item_tray)
	_encounter = encounter
	await entry_game_dialogue.play(entrant_data.dialogue, entrant_data.greeting_cue, [encounter])
	if _encounter != encounter or not greeting_state.active:
		return
	if not entrant_data.dialogue and not encounter.has_given_anything():
		await encounter.give_items()
	if _encounter == encounter and greeting_state.active:
		state_chart.send_event("greeted")


func _on_inspecting_entered() -> void:
	if _verdict != Verdict.NONE:
		return
	var desk_clues: Array[Clue] = []
	if _day_data.current_date:
		desk_clues.append(Clue.new(Clue.CURRENT_DATE, _day_data.current_date, current_date))
	var entrant: Entrant = entrant_queue.get_current_entrant()
	# A presenter hands over other people's documents, so their name would always mismatch.
	if entrant and not _day_data.presenter:
		desk_clues.append(Clue.new(
			Clue.ENTRANT, entrant.entrant_data.first_name, entrant, entrant.entrant_data, &"name"
		))
	desk_clues.append(Clue.new(Clue.DESK, null, desk_surface))
	discrepancy_check.set_desk_clues(desk_clues)
	discrepancy_check.set_enabled(true)


func _on_clues_checked(a: Clue, b: Clue) -> void:
	ask(_day_data.find_discrepancy(a, b, _encounter.get_given_items()))


func _on_questioning_entered() -> void:
	var encounter: EntrantEncounter = _encounter
	var cue: String = "ask_%s" % _pending_question
	_pending_question = &""
	var resource: DialogueResource = _find_cue_resource(encounter.entrant_data.dialogue, cue)
	if not resource:
		resource = entry_game_dialogue.dialogue_resource
		cue = UNKNOWN_QUESTION_CUE
	await entry_game_dialogue.play(resource, cue, [encounter])
	if _encounter == encounter and questioning_state.active:
		state_chart.send_event("answered")


func _find_cue_resource(entrant_dialogue: DialogueResource, cue: String) -> DialogueResource:
	for resource: DialogueResource in [entrant_dialogue, entry_game_dialogue.dialogue_resource]:
		if resource and resource.get_cues().has(cue):
			return resource
	return null


func _stop_dialogue() -> void:
	entry_game_dialogue.stop()


func _set_verdict(verdict: Verdict) -> void:
	_verdict = verdict
	print("Verdict: ", Verdict.keys()[verdict])
	discrepancy_check.set_enabled(false)
	intake_item_tray.enable_returns(entrant_queue.get_current_entrant())
	if not inspecting_state.active:
		_stop_dialogue()
		state_chart.send_event("verdict")
	_try_dismiss()


func _try_dismiss() -> void:
	if not inspecting_state.active or _verdict == Verdict.NONE:
		return
	if not intake_item_tray.has_all_items_returned():
		return
	_evaluate_verdict()
	if _day_data.presenter:
		if _presented_entrants.is_empty():
			_finish_day()
		else:
			_reset_encounter()
			state_chart.send_event("present")
		return
	#TODO: Currently, day ends when either there are no entrants left or when the day clock timesout
	# When story characters are added and the player needs to meet them, add _all_story_entrants_met
	# to boolean expression
	if entrant_queue.has_waiting_entrants() and not _is_day_clock_finished:
		state_chart.send_event("next")
	else:
		_finish_day()


func _finish_day() -> void:
	state_chart.send_event("interrupt" if _day_data.ending_dialogue else "finish")


func _evaluate_verdict() -> void:
	var entrant_data: EntrantData = _encounter.entrant_data
	var violations: Array[String] = _day_data.get_violations(
		entrant_data, _encounter.get_given_items()
	)
	var should_accept: bool = violations.is_empty()
	var correct: bool = (_verdict == Verdict.ACCEPT) == should_accept
	_day_result.record_verdict(correct)
	if correct:
		print("Correct verdict for %s" % entrant_data.first_name)
		return

	if should_accept:
		print("Mistake: %s was denied with no violations" % entrant_data.first_name)
		return
	print("Mistake: %s was accepted with violations:" % entrant_data.first_name)
	for violation in violations:
		print("  - %s" % violation)


func _on_interrupted_entered() -> void:
	input_blocker.block()
	day_clock.timer.paused = true
	await entry_game_dialogue.play(_day_data.ending_dialogue, _day_data.ending_cue, [self])
	state_chart.send_event("finish")


func shake_screen() -> void:
	await desk_camera.shake()


func _on_day_over_entered() -> void:
	print("Day %d over" % GameManager.get_current_day_number())
	print("Correct: %d, longest streak: %d, mistakes: %d" % [
		_day_result.correct_count, _day_result.longest_streak, _day_result.mistake_count
	])
	await get_tree().create_timer(1.0).timeout
	GameManager.last_day_result = _day_result
	if _day_data.show_score_screen:
		ScreenWipe.change_scene_to_file(GameManager.SCORE_SCREEN_SCENE_PATH)
	else:
		GameManager.advance_scene()


func _on_wax_pressed() -> void:
	var wax_blob: WaxBlob = WAX_BLOB_SCENE.instantiate()
	loose_items.add_child(wax_blob)
	wax_blob.wax_source = stamp_branch.wax
	wax_blob.sealed_item.connect(_on_wax_sealed_item)
	wax_blob.start_drag()


func _on_stamped(approved: bool, global_point: Vector2) -> void:
	var wax_blob: WaxBlob = WaxBlob.find_at(get_tree(), global_point)
	if wax_blob:
		wax_blob.apply_seal(approved)


func _on_wax_sealed_item(item: IntakeItem, approved: bool) -> void:
	if not serving_state.active:
		return
	_sealed_items[item.item_data] = approved
	var required: Array[IntakeItemData] = _encounter.get_given_items().filter(
		func(data: IntakeItemData) -> bool: return data.requires_seal
	)
	# Without required items, any seal decides so the entrant can't get stuck.
	if required.is_empty():
		_set_verdict(Verdict.ACCEPT if approved else Verdict.DENY)
		return
	var all_approved: bool = true
	for data in required:
		if not _sealed_items.has(data):
			return
		all_approved = all_approved and _sealed_items[data]
	_set_verdict(Verdict.ACCEPT if all_approved else Verdict.DENY)
