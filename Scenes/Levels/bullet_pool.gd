extends Node2D
class_name BulletPool


const BULLETS = {
	0: preload("res://Scenes/Buildings/Towers/MissileBarrageTower/missile_barrage_bullet.tscn"),
	1: preload("res://Scenes/Buildings/Towers/DeathLaserTower/death_laser_beam.tscn"),
	2: preload("res://Scenes/Buildings/Towers/DeathLaserTower/mini_laser_beam.tscn"),
	3: preload("res://Scenes/Buildings/Towers/Excalibur/excailbur_bullet.tscn"),
}

const MINI_LASER_ORB = preload("res://Scenes/Buildings/Towers/DeathLaserTower/mini_laser_orb.tscn")
const MINI_SWORD = preload("res://Scenes/Buildings/Towers/Excalibur/mini_sword.tscn")

var bullet_pool: Dictionary[int, Array] = {
	0: [],
	1: [],
	2: [],
	3: [],
}


func request_bullet(bullet_id: int, tower: TowerBase) -> BulletBase:
	if !BULLETS.has(bullet_id):
		return null
	
	if bullet_pool[bullet_id].is_empty():
		var new_bullet = BULLETS[bullet_id].instantiate()
		new_bullet.init(self, tower)
		add_child(new_bullet)
		return new_bullet
	
	return bullet_pool[bullet_id].pop_front()


func return_to_pool(bullet: BulletBase) -> void:
	bullet.disable_self()
	bullet.global_position = Vector2(0, 0)
	bullet_pool[bullet.id].append(bullet)


func request_mini_orb(tower: TowerBase, damage: int, enemy: EnemyBase) -> void:
	if enemy.has_mini_orb_p():
		return
	
	var new_orb: MiniLaserOrb = MINI_LASER_ORB.instantiate()
	enemy.main_sprite.add_child(new_orb)
	new_orb.init(self, tower, damage, enemy)
	enemy.toggle_mini_orb(true)


func request_mini_sword(tower: TowerBase, damage: int, enemy: EnemyBase) -> void:
	if enemy.has_mini_sword_p():
		return
	
	var new_sword: MiniSword = MINI_SWORD.instantiate()
	enemy.main_sprite.add_child(new_sword)
	new_sword.init(tower, damage, enemy)
	enemy.toggle_mini_sword(true)
