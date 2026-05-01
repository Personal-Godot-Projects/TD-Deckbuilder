extends Node2D
class_name TileBase

@export var sprite: AnimatedSprite2D
@export var tile_is_occupied: bool = false

var tile_map_layer: TileMapLayer
var tile_pos: Vector2i 

var quake_tween: Tween
var enemies_on_tile: Array[EnemyBase]


func _ready() -> void:
	Initializer.add_tile(self)


func init() -> void:
	tile_pos = TileManager.get_tile_pos_from_local(position)
	TileManager.add_tile(tile_pos, self)
	tile_is_occupied = false


func set_occupied(is_occupied: bool) -> void:
	tile_is_occupied = is_occupied


func tile_is_occupied_p() -> bool:
	return tile_is_occupied


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is EnemyBase and !enemies_on_tile.has(body):
		enemies_on_tile.append(body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is EnemyBase and enemies_on_tile.has(body):
		enemies_on_tile.erase(body)


func get_enemies_on_tile() -> Array[EnemyBase]:
	return enemies_on_tile


func quake(damage: int) -> void:
	if quake_tween:
		return
	
	for enemy in enemies_on_tile:
		enemy.stats.take_damage(damage)
		enemy.bounce()
	quake_tween = create_tween()
	quake_tween.tween_property(sprite, "offset:y", -3, 0.1)
	quake_tween.tween_property(sprite, "offset:y", 4.5, 0.5).set_ease(Tween.EASE_OUT)
	await quake_tween.finished
	quake_tween = null
