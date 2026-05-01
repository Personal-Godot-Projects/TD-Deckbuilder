extends BulletBase
class_name ExcaliburBullet

@export var swords_con: Node2D
@export var strike_delay: Timer
@export var laser: Line2D

const SPEED: float = 4500

var current_targets: Array[EnemyBase]

var i = 0
var swords: Array
var particles: Array
var targeting: bool = true
var fading: bool = false

var sword_mask: int = 0
var sword_count
var all_ready


func enable_self() -> void:
	set_process(true)
	targeting = true
	strike_delay.start()
	set_sword_sprites()
	
	sword_count = swords.size()
	all_ready = (1 << sword_count) - 1


func disable_self() -> void:
	set_process(false)


func set_sword_sprites() -> void:
	swords = swords_con.get_children()
	for sword: Sprite2D in swords:
		sword.frame = randi_range(0, 2)


func _process(delta: float) -> void:
	if targeting and target:
		global_position = target.global_position
		return
	
	if sword_mask == all_ready and !fading:
		deal_damage()
		fade_swords()
		return
	
	if !is_sword_ready(i) and to_local(swords[i].global_position).y < 0:
		swords[i].global_position.y += delta * (SPEED - (i * 500))
	
	if !is_sword_ready(i) and to_local(swords[i].global_position).y > 0:
		swords[i].global_position.y = global_position.y + randi_range(-9, 9)
		swords[i].toggle_particles(true)
		#deal_damage()
		set_sword_ready(i)
	
	i += 1
	if i > swords.size() - 1:
		i = 0


func set_sword_ready(index: int):
	sword_mask |= (1 << index)


func is_sword_ready(index: int) -> bool:
	return (sword_mask & (1 << index)) != 0


func _on_strike_delay_timeout() -> void:
	laser.modulate.a = 0.0
	targeting = false


#func deal_damage() -> void:
	#if current_targets.is_empty():
		#return
	#
	#var n = current_targets.size() - 1
	#if is_instance_valid(current_targets[n]): 
		#current_targets[n].stats.take_damage(damage)
		#tower.mini_orb([current_targets[n]])
		#tower.knock_up(current_targets[n])
	#else:
		#current_targets.erase(current_targets[i])


func deal_damage() -> void:
	if current_targets.is_empty():
		return
	
	for enemy: EnemyBase in current_targets:
		if !enemy:
			current_targets.erase(enemy)
			continue
		
		enemy.stats.take_damage(damage)
		tower.mini_orb([enemy])
	
	tower.knock_up(current_targets.front())


func fade_swords() -> void:
	fading = true
	var tween = create_tween()
	tween.tween_property(swords_con, "modulate:a", 0.0, 0.7).from(1.0).set_delay(0.65)
	await tween.finished
	
	reset()


func reset() -> void:
	for sword in swords:
		sword.global_position.y = swords_con.global_position.y
	
	laser.modulate.a = 1.0
	sword_mask = 0
	swords_con.modulate.a = 1.0
	fading = false
	bullet_pool.return_to_pool(self)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is EnemyBase and !current_targets.has(body):
		current_targets.append(body)


func _on_hitbox_body_exited(body: Node2D) -> void:
	if body is EnemyBase and current_targets.has(body):
		current_targets.erase(body)
