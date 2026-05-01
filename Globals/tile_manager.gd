extends Node

var nav_region: NavigationRegion2D
var tile_range_overlay: TileRangeOverlay
var tile_map_layer: TileMapLayer

var all_tiles: Dictionary[Vector2i, TileBase]


func get_tile_pos_from_local(local_pos: Vector2) -> Vector2i:
	return tile_map_layer.local_to_map(local_pos)


func add_tile(key: Vector2i, tile: TileBase) -> void:
	if !all_tiles.has(key):
		all_tiles[key] = tile


func get_tile(key: Vector2i) -> TileBase:
	if !all_tiles.has(key):
		return null
	
	return all_tiles[key]


func clear_overlay() -> void:
	tile_range_overlay.clear_overlay()


func _offset_to_axial(pos: Vector2i) -> Vector2i:
	var q = pos.x - floor((pos.y - (pos.y & 1)) / 2.0)
	var r = pos.y
	return Vector2i(q, r)


func _axial_to_offset(hex: Vector2i) -> Vector2i:
	var col = hex.x + floor((hex.y - (hex.y & 1)) / 2.0)
	var row = hex.y
	return Vector2i(col, row)


func get_neighbouring_tiles(radius:int, center_pos:Vector2i) -> Array[Vector2i]:
	var results:Array[Vector2i] = []
	var center_axial = _offset_to_axial(center_pos)
	
	for i in radius:
		i += 1
		for q in range(-i, i+1):
			for r in range(-i, i+1):
				if abs(q+r) <= i and abs(q) <= i and abs(r) <= i:
					if max(abs(q), abs(r), abs(-q-r)) == i:
						var axial = center_axial + Vector2i(q,r)
						results.append(_axial_to_offset(axial))
	
	return results


func set_tile_range_overlay(tiles: Array[Vector2i]) -> void:
	tile_range_overlay.clear_overlay()
	
	for tile: Vector2i in tiles:
		tile_range_overlay.add_overlay(tile_map_layer.map_to_local(tile))


func tile_set_occupied(key: Vector2i, is_occupied: bool) -> void:
	if !all_tiles.has(key):
		return
		
	var tile: TileBase = all_tiles[key]
	tile.set_occupied(is_occupied)


func tile_is_occupied_occupied_p(key: Vector2i) -> bool:
	if !all_tiles.has(key):
		return true
	
	var tile: TileBase = all_tiles[key]
	return tile.tile_is_occupied_p()
