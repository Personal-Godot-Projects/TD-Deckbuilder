extends EnemyState
class_name WalkState

@export var hurt_state: HurtState
@export var idle_state: IdleState
@export var nav_agent: NavigationAgent2D
@export var attack_state: AttackState

var speed: float
var direction: Vector2


func enter() -> void:
	super()
	speed = parent.base_speed
	set_movement_target(parent.target.global_position)


func exit() -> void:
	super()


func set_movement_target(movement_target: Vector2):
	nav_agent.set_target_position(movement_target)


func process_physics(_delta: float) -> EnemyState:
	# Do not query when the map has never synchronized and is empty.
	if NavigationServer2D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		return
	
	if nav_agent.is_navigation_finished():
		next_state = attack_state
	
	if next_state:
		return next_state
	
	var next_path_position: Vector2 = nav_agent.get_next_path_position()
	var new_velocity: Vector2 = global_position.direction_to(next_path_position) * speed
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)
	
	return null


func _on_velocity_computed(safe_velocity: Vector2):
	parent.velocity = safe_velocity
	parent.move_and_slide()


func check_distance_to_target() -> void:
	var diff = parent.global_position - parent.target.global_position
	diff.y *= 2.0
	if diff.length() < 25:
		next_state = idle_state


func hurt() -> void:
	#next_state = hurt_state
	handle_hurt()
