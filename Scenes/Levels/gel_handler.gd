extends Node2D
class_name GelHandler

@export var primordial_con: Node2D
@export var essence_con: Node2D

@onready var PRIMORDIAL = preload("res://Scenes/Gel/primordial_gel.tscn")
@onready var ESSENCE = preload("res://Scenes/Gel/slime_essence.tscn")


func _ready() -> void:
	await Initializer.game_init_complete
	
	GelGlobal.gel_handler = self


func spawn_essence(spawn_pos: Vector2) -> void:
	var harvesters: Array = HarvesterHandler.harvesters
	
	for harvester: HarvesterBase in harvesters:
		var new_essences: SlimeEssence = ESSENCE.instantiate()
		essence_con.add_child(new_essences)
		new_essences.init(spawn_pos, harvester)


func remove_essence(essence: SlimeEssence) -> void:
	if !essence_con.get_children().has(essence):
		return
	
	essence_con.remove_child(essence)
	HarvesterHandler.siphon_essence(essence.target_harvester)
	essence.queue_free()


func spawn_primordial(harvester: HarvesterBase) -> void:
	var new_prim = PRIMORDIAL.instantiate()
	primordial_con.add_child(new_prim)
	var offset = Vector2(randi_range(-10, 10), randi_range(-16, 16))
	new_prim.global_position = harvester.global_position + offset
