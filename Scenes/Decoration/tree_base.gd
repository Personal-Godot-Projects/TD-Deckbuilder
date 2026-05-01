extends StaticBody2D
class_name TreeBase


func _ready() -> void:
	await Initializer.game_init_complete
	
	var tile_pos = TileManager.get_tile_pos_from_local(position)
	TileManager.tile_set_occupied(tile_pos, true)
