extends Control

@export var deadzone := 0.15     
# ignore tiny wobbles near the center
@export var max_radius := 80.0   
# how far the knob can travel from center

@onready var base: Control = $Base
@onready var knob: Control = $Knob

var output := Vector2.ZERO

var _touch_index := -1       
var _center := Vector2.ZERO   

func _ready() -> void:
	_center = base.get_global_rect().get_center()
	_reset_knob()

func _input(event: InputEvent) -> void:
	print(event)
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1 \
				and base.get_global_rect().has_point(event.position):
			_touch_index = event.index
			_update_knob(event.position)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			output = Vector2.ZERO
			_reset_knob()

	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_knob(event.position)

func _update_knob(touch_pos: Vector2) -> void:
	var offset := (touch_pos - _center).limit_length(max_radius)
	knob.global_position = _center + offset - knob.size / 2.0

	var raw := offset / max_radius          
	raw.x = _apply_deadzone(raw.x)
	raw.y = _apply_deadzone(raw.y)

	output = Vector2(raw.x, -raw.y)

func _apply_deadzone(v: float) -> float:
	if absf(v) < deadzone:
		return 0.0
	return signf(v) * (absf(v) - deadzone) / (1.0 - deadzone)

func _reset_knob() -> void:
	knob.global_position = _center - knob.size / 2.0
