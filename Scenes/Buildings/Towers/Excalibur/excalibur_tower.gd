extends TowerBase
class_name ExcaliburTower


var bullet: ExcaliburBullet


func set_bullet() -> void:
	bullet = bullet_pool.request_bullet(bullet_id, self)
	bullet.set_damage(data.damage)
	bullet.disable_self()
	bullet.visible = true


func fire() -> void:
	sprite.play("Fire")
	cable_cover.play("Fire")
	
	var hits = 3 if multi_hit_check() else 1
	
	for i in hits:
		var rand_enemy = get_random_enemy()
		if rand_enemy == null:
			super()
			reload()
			return
		
		enemy_list.erase(rand_enemy)
		set_bullet()
		bullet.set_target(rand_enemy)
		bullet.enable_self()
		bullet.engage_target()
		await get_tree().create_timer(0.25).timeout
	
	super()


func reload() -> void:
	sprite.play("Reload")
	cable_cover.play("Reload")
	bullet = null


func _on_sprite_2d_animation_finished() -> void:
	if sprite.animation == "Fire":
		reload()
		return
	
	if sprite.animation == "Reload":
		sprite.play("Idle")
		cable_cover.play("Idle")
