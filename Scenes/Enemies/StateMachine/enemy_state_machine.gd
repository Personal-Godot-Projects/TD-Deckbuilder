extends Node2D
class_name EnemeyStateMachine

@export var starting_state: EnemyState
@export var idle_state: EnemyState
@export var walk_state: EnemyState
@export var hurt_state: EnemyState
@export var dead_state: EnemyState

var current_state: EnemyState
var parent: EnemyBase


func init(parent_parameter: EnemyBase) -> void:
	parent = parent_parameter
	for child in get_children():
		child.parent = parent_parameter
	
	change_state(starting_state)


func process(delta):
	current_state.process(delta)


func process_physics(delta: float) -> void:
	var new_state = current_state.process_physics(delta)
	if new_state:
		change_state(new_state)


func process_input(event: InputEvent) -> void:
	var new_state = current_state.process_input(event)
	if new_state:
		change_state(new_state)


func animation_finished():
	if current_state:
		current_state.animation_finished()


func change_state(new_state: EnemyState) -> void:
	if current_state:
		current_state.exit()
	
	current_state = new_state
	current_state.enter()


func hurt() -> void:
	if current_state:
		current_state.hurt()


func dead() -> void:
	if current_state == dead_state:
		return
	
	change_state(dead_state)
