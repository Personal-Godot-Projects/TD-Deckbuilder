extends TowerBase
class_name ThumperTower

@export var dust: GPUParticles2D


func fire() -> void:
	sprite.play("Fire")
	cable_cover.play("Fire")

	await get_tree().create_timer(0.3).timeout
	
	reload()
	super()


func reload() -> void:
	tile_quake()
	sprite.play("Reload")
	dust.restart()
	cable_cover.play("Reload")
	pass


func tile_quake() -> void:
	var inner_tiles: Array[TileBase]
	for pos in TileManager.get_neighbouring_tiles(1, tile_pos):
		var tile = TileManager.get_tile(pos)
		if tile is TileBase and !tile.tile_is_occupied_p():
			inner_tiles.append(tile)
	
	var outer_tiles: Array[TileBase]
	for pos in TileManager.get_neighbouring_tiles(2, tile_pos):
		var tile = TileManager.get_tile(pos)
		if tile is TileBase and !tile.tile_is_occupied_p() and !inner_tiles.has(tile) and tile.tile_pos != tile_pos:
			outer_tiles.append(tile)
	
	var enemies_hit: Array[EnemyBase]
	
	await get_tree().create_timer(0.1).timeout
	for tile: TileBase in inner_tiles:
		tile.quake(data.damage)
		enemies_hit.append_array(tile.enemies_on_tile)
	
	await get_tree().create_timer(0.2).timeout
	for tile: TileBase in outer_tiles:
		tile.quake(floori(data.damage / 2.0))
		enemies_hit.append_array(tile.enemies_on_tile)
	
	mini_orb(enemies_hit)
	mini_sword(enemies_hit)


func _on_sprite_2d_animation_finished() -> void:
	if sprite.animation == "Reload":
		sprite.play("Idle")
		cable_cover.play("Idle")
