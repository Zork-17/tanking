extends Node2D

@onready var bar: ProgressBar = $ProgressBar
var _hide_timer: float = 0.0

func _ready() -> void:
	# Make sure the health bar draws ON TOP of the tank and the map
	z_index = 10
	
	# Look up to the tank we are attached to and find its Health node
	var health_node = get_parent().get_node_or_null("Health") as Health
	if health_node:
		health_node.changed.connect(_on_health_changed)
		bar.max_value = health_node.max_health
		bar.value = health_node.current
		bar.hide() # Hide it at the start
	else:
		print("ERROR: HealthBar could not find 'Health' node on ", get_parent().name)

func _process(delta: float) -> void:
	# Counter-rotate so the health bar always faces upright
	global_rotation = 0.0

	# Hide the bar after 3 seconds of not taking damage
	if bar.visible and _hide_timer > 0.0:
		_hide_timer -= delta
		if _hide_timer <= 0.0:
			bar.hide()

func _on_health_changed(current: int, maximum: int) -> void:
	bar.max_value = maximum
	bar.value = current
	bar.show()
	_hide_timer = 3.0 # Reset the 3-second timer
