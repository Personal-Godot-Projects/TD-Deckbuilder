extends Node

signal init_ui
signal init_map
signal game_init_complete

var ui_layer: UILayer
var map: MapBase
var tiles: Array[TileBase]


var game_init_completed: bool

func _ready() -> void:
	init_order()


func add_tile(tile: TileBase) -> void:
	if !tiles.has(tile):
		tiles.append(tile)


func init_order() -> void:
	#Non global scenes adds themselves to private variable in _ready
	#This is to listen for init_complete signals
	
	await get_tree().process_frame
	
	#Load savefile or start fresh game if savefile is missing
	#SaveManager.start_game()
	#await SaveManager.loading_completed
	
	#Init UI
	emit_signal("init_ui")
	await ui_layer.init_complete
	
	#Init Map
	emit_signal("init_map")
	await map.init_complete
	
	#Init Tiles
	for tile in tiles:
		tile.init()
	
	#Init HarvesterHandler
	HarvesterHandler.init()
	await HarvesterHandler.init_complete
	
	#Everything has been initialized
	emit_signal("game_init_complete")
	game_init_completed = true
