extends Node2D
class_name SlimeEssence

@export var gpu_particles_2d: GPUParticles2D

const SPEED: float = 80
const MULTIPLIER: float = 1.02

var target_harvester: HarvesterBase
var target_pos: Vector2 = Vector2.ZERO
var current_speed: float


func init(spawn_pos: Vector2, harvester: HarvesterBase) -> void:
	current_speed = SPEED
	global_position = spawn_pos
	target_harvester = harvester
	target_pos = target_harvester.cable_pos.global_position


func _process(delta: float) -> void:
	current_speed *= MULTIPLIER
	var dir = global_position.direction_to(target_pos)
	global_position += dir * current_speed * delta
	
	if global_position.distance_to(target_pos) < 3:
		GelGlobal.remove_essence(self)
