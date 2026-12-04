extends TankBody

func _ready() -> void:
	add_to_group("player")
	$Health.died.connect(_on_died)
	print("player brain running on: ", get_path())   # remove once everything works

func _physics_process(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if Input.is_action_just_pressed("shoot"):
		shoot()
	super(delta)

func _on_died() -> void:
	set_physics_process(false)   # stop the corpse from responding to input
	get_tree().call_group("game_ui", "show_lose")
