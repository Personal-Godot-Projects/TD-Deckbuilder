extends Node2D
class_name MiniLaserOrb

@export var spawn: Marker2D
@export var cooldown: Timer
@export var death_timer: Timer

var bullet_pool: BulletPool
var bullet: BulletBase
var tower: TowerBase
var damage: int
var parent: EnemyBase

var enemies_in_range: Array[EnemyBase]


func init(pool: BulletPool, tower_arg: TowerBase, damage_arg: int, enemy: EnemyBase) -> void:
	bullet_pool = pool
	tower = tower_arg
	damage = damage_arg
	parent = enemy


func _physics_process(_delta: float) -> void:
	if cooldown.is_stopped():
		fire()
		cooldown.start()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == parent:
		return
	
	if body is EnemyBase and !enemies_in_range.has(body):
		enemies_in_range.append(body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is EnemyBase and enemies_in_range.has(body):
		enemies_in_range.erase(body)


func get_random_enemy() -> EnemyBase:
	if enemies_in_range.is_empty():
		return null
	
	return enemies_in_range.pick_random()


func set_bullet() -> void:
	bullet = bullet_pool.request_bullet(2, tower)
	bullet.set_orb(self)
	bullet.set_damage(damage)
	bullet.global_position = spawn.global_position
	bullet.disable_self()
	bullet.visible = true


func fire() -> void:
	var rand_enemy = get_random_enemy()
	if rand_enemy == null:
		return
	
	set_bullet()
	
	bullet.set_target(rand_enemy)
	bullet.enable_self()
	bullet.set_tower_pos(self.global_position)
	bullet.engage_target()
	await get_tree().create_timer(0.15).timeout


func _on_death_timer_timeout() -> void:
	cooldown.paused = true
	await get_tree().create_timer(0.15).timeout
	
	if parent:
		parent.toggle_mini_orb(false)
	queue_free()
