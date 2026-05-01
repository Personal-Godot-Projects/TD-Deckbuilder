extends TowerBase
class_name MissileBarrageTower

@export var spawn_points_con: Node2D

var bullets: Array[BulletBase]


func set_bullets() -> void:
	var spawn_points = spawn_points_con.get_children()
	for point in spawn_points:
		var bullet = bullet_pool.request_bullet(bullet_id, self)
		bullet.set_damage(data.damage)
		bullet.global_position = point.global_position
		bullet.disable_self()
		bullet.main_sprite.visible = true
		bullets.append(bullet)


func fire() -> void:
	set_bullets()
	await get_tree().create_timer(0.3).timeout
	
	for bullet in bullets:
		bullet.set_target(get_random_enemy())
		if !bullet.target:
			bullet.bullet_pool.return_to_pool(bullet)
			continue
		bullet.enable_self()
		bullet.engage_target()
		await get_tree().create_timer(0.15).timeout
	
	bullets.clear()
	reload()
	super()


func reload() -> void:
	await get_tree().create_timer(0.5).timeout
	sprite.play("Reload")
	cable_cover.play("Reload")
