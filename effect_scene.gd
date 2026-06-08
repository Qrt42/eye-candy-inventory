extends PathFollow2D


@export var progress_offset: float = 0.0
@export var progress_per_second: float = 15.0
var first_time: bool = true


func set_progress_offset() -> void:
	progress_ratio += progress_offset


func _process(delta: float) -> void:
	if first_time:
		set_progress_offset()
		first_time = false

	loop = true
	progress_ratio += progress_per_second / 100.0 * delta
