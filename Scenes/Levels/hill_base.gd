extends StaticBody2D
class_name HillBase

@export var main_sprite: Sprite2D

var tile_pos: Vector2i

func _ready() -> void:
	await Initializer.game_init_complete
	
	tile_pos = TileManager.get_tile_pos_from_local(position)
	TileManager.tile_set_occupied(tile_pos, true)
	set_height()


func set_height() -> void:
	var value = tile_pos.x + tile_pos.y
	value = sqrt(value)
	var result = value - floor(value)
	
	if result > 0.66:
		main_sprite.frame = 2
	elif result > 0.33:
		main_sprite.frame = 1
	else:
		main_sprite.frame = 0
