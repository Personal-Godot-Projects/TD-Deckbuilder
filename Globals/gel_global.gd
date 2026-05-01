extends Node

var gel_handler: GelHandler


func spawn_essence(spawn_pos: Vector2) -> void:
	gel_handler.spawn_essence(spawn_pos)


func remove_essence(essence: SlimeEssence) -> void:
	gel_handler.remove_essence(essence)


func spawn_primordial(harvester: HarvesterBase) -> void:
	gel_handler.spawn_primordial(harvester)
