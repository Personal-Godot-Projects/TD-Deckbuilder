extends Node2D
class_name BulletBase

@export var id: int
@export var main_sprite: Sprite2D

var bullet_pool: BulletPool
var target: EnemyBase
var starting_rotation: float
var damage: int
var tower: TowerBase


func init(bullet_pool_arg: BulletPool, tower_arg: TowerBase) -> void:
	bullet_pool = bullet_pool_arg
	starting_rotation = rotation
	tower = tower_arg


func set_damage(damage_arg: int) -> void:
	damage = damage_arg


func enable_self() -> void:
	main_sprite.visible = true
	set_process(true)


func disable_self() -> void:
	main_sprite.visible = false
	set_process(false)


func set_target(new_target: EnemyBase) -> void:
	target = new_target


func engage_target() -> void:
	pass


func target_hit() -> void:
	if !target:
		return
	target.stats.take_damage(damage)
