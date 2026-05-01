extends BulletBase
class_name DeathLaserBeam

@export var outer_line: Line2D
@export var inner_line: Line2D
@export var sparks: GPUParticles2D

var current_b: Vector2
var tower_pos


func enable_self() -> void:
	visible = true
	sparks.visible = true
	set_process(true)


func disable_self() -> void:
	visible = false
	sparks.visible = false
	set_process(false)


func set_tower_pos(tower_pos_arg: Vector2) -> void:
	tower_pos = tower_pos_arg


func engage_target() -> void:
	if !target or target.is_dead:
		bullet_pool.return_to_pool(self)
		return
	
	sparks.restart()
	setup_line(to_local(global_position), to_local(target.global_position), 15)
	
	await get_tree().create_timer(0.3).timeout
	bullet_pool.return_to_pool(self)


func setup_line(from: Vector2, to: Vector2, offset: float):
	var new_rotation = sparks.global_rotation
	var dir = (to - to_local(tower_pos)).normalized()
	current_b = to
	to = to + dir * offset
	
	inner_line.points = [from, to]
	outer_line.points = [from, to]
	target_hit()
	
	var tween = create_tween()
	tween.tween_method(update_line.bind(from, new_rotation), current_b, to, 0.3).set_ease(Tween.EASE_IN)


func update_line(new_b: Vector2, from: Vector2, new_rotation):
	current_b = new_b
	inner_line.points = [from, current_b]
	outer_line.points = [from, current_b]
	sparks.position = current_b
	sparks.global_rotation = new_rotation
