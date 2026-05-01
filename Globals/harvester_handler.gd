extends Node

signal init_complete

var harvesters: Array[HarvesterBase]
var total_spm: int


func init() -> void:
	set_total_spm()
	
	await get_tree().process_frame
	emit_signal("init_complete")


func add_harvester(harvester: HarvesterBase) -> void:
	if harvesters.has(harvester):
		return
	
	check_for_other_harvesters(harvester)
	harvesters.append(harvester)
	set_total_spm()


func check_for_other_harvesters(harvester_arg: HarvesterBase) -> void:
	for harvester in harvesters:
		if harvester_arg.tiles_in_range_pos.has(harvester.tile_pos):
			harvester_arg.reduce_effectiveness()


func set_total_spm() -> void:
	total_spm = 0
	
	for harvester in harvesters:
		total_spm += harvester.spm
	
	UIHandler.set_spm(total_spm)


func siphon_essence(harvester: HarvesterBase) -> void:
	if !harvesters.has(harvester):
		return
	
	harvester.siphon_essence()
