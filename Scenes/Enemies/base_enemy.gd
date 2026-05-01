extends CharacterBody2D
class_name EnemyBase

@export_category("Nodes")
@export var main_sprite: AnimatedSprite2D
@export var shadow_sprite: Sprite2D
@export var hit_splat: GPUParticles2D
@export var state_machine: EnemeyStateMachine
@export var stats: EnemyStats
@export var slime_ball: SlimeBall
@export var hat_sprite: AnimatedSprite2D

@export_category("Stats")
@export var base_health: int = 20
@export var base_damage: int = 3
@export var base_speed: int = 18

var enemy_spawner: EnemySpawner
var bounce_tween: Tween
var hit_tween: Tween
var target: BuildingBase

var has_mini_orb: bool = false
var has_mini_sword: bool = false

var is_dead: bool = false


func init(spawner: EnemySpawner) -> void:
	enemy_spawner = spawner
	state_machine.init(self)
	stats.init(base_health, base_damage, self)


func add_bonus_stats(bonus_stats: Dictionary) -> void:
	base_health += bonus_stats["Health"]
	base_damage += bonus_stats["Damage"]
	base_speed += bonus_stats["Speed"]


func _process(delta: float) -> void:
	state_machine.process(delta)


func _physics_process(delta: float) -> void:
	state_machine.process_physics(delta)


func _on_main_sprite_animation_finished() -> void:
	state_machine.animation_finished()


func hurt() -> void:
	state_machine.hurt()


func dead() -> void:
	is_dead = true
	state_machine.dead()


func bounce() -> void:
	if !is_dead:
		state_machine.change_state(state_machine.hurt_state)
	if bounce_tween:
		return
	
	shadow_sprite.visible = true
	shadow_sprite.offset.y -= 7
	bounce_tween = create_tween()
	bounce_tween.tween_property(main_sprite, "position:y", -19, 0.15).set_ease(Tween.EASE_OUT)
	bounce_tween.parallel().tween_property(hat_sprite, "position:y", -21, 0.15).set_ease(Tween.EASE_OUT)
	bounce_tween.parallel().tween_property(shadow_sprite, "offset:y", 0.0, 0.4).set_delay(0.2)
	bounce_tween.parallel().tween_property(main_sprite, "position:y", 0, 0.25).set_delay(0.25).set_ease(Tween.EASE_IN)
	bounce_tween.parallel().tween_property(hat_sprite, "position:y", 0, 0.25).set_delay(0.25).set_ease(Tween.EASE_IN)
	await bounce_tween.finished
	shadow_sprite.visible = false
	bounce_tween = null


func toggle_mini_orb(value: bool) -> void:
	has_mini_orb = value


func toggle_mini_sword(value: bool) -> void:
	has_mini_sword = value


func has_mini_orb_p() -> bool:
	return has_mini_orb


func has_mini_sword_p() -> bool:
	return has_mini_sword
