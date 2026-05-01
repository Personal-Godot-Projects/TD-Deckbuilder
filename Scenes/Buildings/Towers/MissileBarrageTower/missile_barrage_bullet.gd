extends BulletBase
class_name MissileBarrageBullet

@export var launch_particle: GPUParticles2D
@export var trail_particle: GPUParticles2D
@export var impact_particle: GPUParticles2D
@export var trail_delay: Timer

const MIN_HEIGHT: int = 80
const ACCELERATION: float = 1.0016

var ROTATION_SPEED: float = 8.0

var initial_height: int
var velocity: float = 400
var current_speed: float = 0
var is_homing: bool = false
var direction: Vector2


func _process(delta: float) -> void:
	if !is_instance_valid(target) or !target or target.is_dead:
		target = tower.get_random_enemy()
		ROTATION_SPEED = 48.0
		if !target:
			reset()
			return
	
	if global_position.distance_to(target.global_position) < 2 and is_homing:
		enemy_hit()
	
	if global_position.y > initial_height and !is_homing:
		current_speed *= 0.9992
		global_position.y -= current_speed * delta
	else:
		is_homing = true
		rotation += 1.0 * delta
		global_position += Vector2.RIGHT.rotated(rotation) * current_speed * delta
		
		var target_position = target.global_position
		var target_direction = (target_position - position).normalized()
		var target_angle = target_direction.angle()
		
		var angle_dif = wrapf(target_angle - rotation, -PI, PI)
		
		if abs(angle_dif) > 0.01:  # Small threshold to consider "facing the target"
			rotation += sign(angle_dif) * min(abs(angle_dif), 5 * delta)
		else:
			current_speed *= ACCELERATION


func engage_target() -> void:
	current_speed = velocity * ACCELERATION
	is_homing = false
	initial_height = min(global_position.y - MIN_HEIGHT, target.global_position.y - MIN_HEIGHT)
	launch_particle.restart()
	trail_delay.start()
	return


func enemy_hit() -> void:
	if !target:
		return
	
	impact_particle.restart()
	await get_tree().process_frame
	reset()
	target_hit()
	tower.mini_orb([target])
	tower.knock_up(target)
	tower.mini_sword([target])


func reset() -> void:
	ROTATION_SPEED = 8.0
	global_rotation = starting_rotation
	bullet_pool.return_to_pool(self)


func _on_trail_delay_timeout() -> void:
	trail_particle.restart()


func _on_disengage_timer_timeout() -> void:
	reset()
