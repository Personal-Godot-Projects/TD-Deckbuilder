extends HarvesterBase

@export var main_sprite: Sprite2D
@export var max_essence: float

var accumulated_essence: int = 0


func init() -> void:
	super()
	main_sprite.frame = 0


func take_damage(damage: int) -> void:
	if is_dead:
		return
	
	current_health = clamp(current_health - damage, 0, max_health)
	if current_health == 0:
		damaged_3.emitting = true
		main_sprite.frame = 11
		is_dead = true
	elif current_health / max_health < 0.33:
		damaged_2.emitting = true
	elif current_health / max_health < 0.66:
		damaged_1.emitting = true


func siphon_essence() -> void:
	accumulated_essence = min(accumulated_essence + 1, max_essence)
	set_fill_frame()


func set_fill_frame() -> void:
	var frame_percentage = floor(max_essence / main_sprite.hframes)
	main_sprite.frame = floor(accumulated_essence / frame_percentage)
