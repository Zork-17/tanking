extends TankBody

@export var path_refresh := 0.4      # seconds between path recalculations
@export var waypoint_reach := 40.0   # px: close enough to count as arrived
@export var keep_distance := 500.0   # px: stop chasing when this close

# --- Shooting parameters (tweak per level) ---
@export var fire_range := 600.0      # max distance to shoot
@export var aim_error_deg := 5.0     # max aim error in degrees
@export var reaction_time := 0.3     # seconds to acquire target before shooting
@export var fire_rate := 0.1         # seconds between shots

@export var speed_scale := 0.5

var _target: Node2D
var _map: Node
var _path := PackedVector2Array()
var _path_index := 0
var _timer := 0.0
var _shoot_timer := 0.0
var _acquire_timer := 0.0

func _ready() -> void:
	max_speed *= speed_scale
	$Health.died.connect(_on_died)
	_target = get_tree().get_first_node_in_group("player")
	_map = get_tree().get_first_node_in_group("map")
	
func _on_died() -> void:
	await get_tree().create_timer(0.4).timeout
	get_tree().call_group("game_ui", "show_win")
	queue_free()

func _physics_process(delta: float) -> void:
		# --- Dodging ---
	var dodge_dir = _get_dodge_direction()
	if dodge_dir != Vector2.ZERO:
		move_input = dodge_dir
		super(delta)
		return
		
	if not is_instance_valid(_target):
		move_input = Vector2.ZERO
		super(delta)
		return
	

	# --- Pathfinding (unchanged) ---
	_timer -= delta
	if _timer <= 0.0:
		_timer = path_refresh
		_path = _map.find_path(global_position, _target.global_position)
		_path_index = 1

	while _path_index < _path.size() and global_position.distance_to(_path[_path_index]) < waypoint_reach:
		_path_index += 1

	if _path_index >= _path.size() or global_position.distance_to(_target.global_position) < keep_distance:
		move_input = Vector2.ZERO
	else:
		var dir := (_path[_path_index] - global_position).normalized()
		var forward := Vector2.UP.rotated(rotation)
		var throttle := clampf(forward.dot(dir), 0.1, 1.0)
		move_input = dir * throttle

	# --- Shooting logic ---
	_shoot_timer = maxf(_shoot_timer - delta, 0.0)
	_acquire_timer = maxf(_acquire_timer - delta, 0.0)

	if _can_see_target():
		# Aim toward the player with some random error
		var aim_dir = (_target.global_position - global_position).normalized()
		var error_rad = deg_to_rad(randf_range(-aim_error_deg, aim_error_deg))
		aim_dir = aim_dir.rotated(error_rad)
		# Turn the tank to face the aim direction (body handles rotation via move_input)
		# But we can directly set rotation for aiming? The body only rotates when moving.
		# For simplicity, we'll rotate instantly toward the aim direction when shooting.
		# Alternatively, let the body rotate gradually; but then aim is off. We'll snap rotation when firing.
		rotation = aim_dir.angle() + PI/2

		# Wait for reaction time before firing
		if _acquire_timer <= 0.0 and _shoot_timer <= 0.0:
			shoot()
			_shoot_timer = fire_rate
	else:
		_acquire_timer = reaction_time

	super(delta)
	
func _get_dodge_direction() -> Vector2:
	var dodge_radius = 250.0
	var dodge_strength = 0.8  # how hard to strafe
	var threat_dir = Vector2.ZERO

	for bullet in get_tree().get_nodes_in_group("bullets"):
		if not is_instance_valid(bullet):
			continue
		var to_bullet = bullet.global_position - global_position
		if to_bullet.length() > dodge_radius:
			continue
		# Check if the bullet is heading roughly toward us
		var bullet_dir = bullet.direction.normalized()
		var to_us = -to_bullet.normalized()
		if bullet_dir.dot(to_us) > 0.7:  # bullet is coming at us
			# Strafe perpendicular to bullet direction
			threat_dir += bullet_dir.rotated(PI/2)  # choose one side
			# Alternatively choose the side that moves away from walls, but keep it simple.

	if threat_dir.length() > 0.0:
		return threat_dir.normalized() * dodge_strength
	return Vector2.ZERO
	
func _can_see_target() -> bool:
	# Simple raycast to check line of sight (walls block)
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, _target.global_position)
	query.exclude = [self, _target]  # ignore self and target
	var result = space_state.intersect_ray(query)
	return result.is_empty()  # no walls in the way
