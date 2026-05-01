extends EnemyState
class_name IdleState

@export var walk_state: WalkState
@export var hurt_state: HurtState


func enter() -> void:
	super()


func exit() -> void:
	super()


func process(_delta) -> void:
	look_for_target()


func process_physics(_delta: float) -> EnemyState:
	if next_state:
		return next_state
	
	return null


func look_for_target() -> void:
	if parent.target:
		return
	
	var harvesters = get_tree().get_nodes_in_group("Harvesters")
	if !harvesters:
		return
	
	parent.target = harvesters.pick_random()
	next_state = walk_state


func hurt() -> void:
	next_state = hurt_state
