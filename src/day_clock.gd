class_name DayClock
extends TextureProgressBar


@export var blinking_interval: float = 0.5

@onready var timer: Timer = $Timer


func _ready() -> void:
	timer.wait_time = GameManager.day_time
	timer.timeout.connect(_on_timer_timeout)


func _process(_delta: float) -> void:
	value = (timer.wait_time - timer.time_left) / timer.wait_time



func start_clock() -> void:
	timer.start()


func _on_timer_timeout() -> void:
	var tween = create_tween().set_loops()
	tween.tween_property(self, "tint_progress:a", 0.0, 0.0)
	tween.tween_interval(blinking_interval)
	tween.tween_property(self, "tint_progress:a", 1.0, 0.0)
	tween.tween_interval(blinking_interval)
