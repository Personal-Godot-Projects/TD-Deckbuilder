extends TowerBase
class_name DeathLaserTower

@export var spawn: Marker2D

var bullet: DeathLaserBeam


func set_bullet() -> void:
	bullet = bullet_pool.request_bullet(bullet_id, self)
	bullet.set_damage(data.damage)
	bullet.global_position = spawn.global_position
	bullet.disable_self()
	bullet.visible = true


func fire() -> void:
	var hits = 3 if multi_hit_check() else 1
	
	for i in hits:
		var rand_enemy = get_random_enemy()
		if rand_enemy == null:
			super()
			reload()
			return
		
		set_bullet()
		sprite.play("Fire")
		cable_cover.play("Fire")
		
		bullet.set_target(rand_enemy)
		bullet.enable_self()
		bullet.set_tower_pos(self.global_position)
		bullet.engage_target()
		knock_up(rand_enemy)
		mini_sword([rand_enemy])
		await get_tree().create_timer(0.2).timeout
	
	await get_tree().create_timer(0.15).timeout
	
	reload()
	super()


func reload() -> void:
	bullet = null
