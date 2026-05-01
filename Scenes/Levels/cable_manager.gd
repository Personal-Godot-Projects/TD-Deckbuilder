extends Node2D
class_name CableManager

@export var preview_cables: Node2D
@export var active_cables: Node2D

const CABLE = preload("res://Scenes/Buildings/cable_base.tscn")

enum power {MULTI_HIT, LASER_ORB, KNOCK_UP, EXECUTION, TIME_ACC}

var preview_cables_list: Array[CableBase]
var temp_network_element: Dictionary
var temp_present_buildings: Array[BuildingBase]

var network: Dictionary


func _ready() -> void:
	await Initializer.game_init_complete
	
	reset_temp_network_element()


func set_cable(new_building: BuildingBase) -> void:
	for child: CableBase in preview_cables.get_children():
		child.reparent(active_cables)
		child.modulate.a = 1.0
		
		if preview_cables_list.has(child):
			preview_cables_list.erase(child)
	
	for child: CableBase in active_cables.get_children():
		child.toggle_direction(false)
	
	network[new_building] = temp_network_element.duplicate(true)
	increment_cables()


func set_preview_cables(present_building: BuildingBase, new_building: BuildingBase) -> void:
	var cable: CableBase
	if preview_cables_list.is_empty():
		cable = CABLE.instantiate()
	else:
		cable = preview_cables_list.pop_front()
	
	new_building.set_proc_scaling()
	preview_cables.add_child(cable)
	cable.init(present_building, new_building, hex_distance(present_building.tile_pos, new_building.tile_pos))
	cable.modulate.a = 0.4
	
	Helpers.append_uinque(temp_present_buildings, present_building)
	
	create_temp_network_element(present_building)
	new_building.building_tooltip.set_tooltip(new_building, self)


func hex_distance(a: Vector2i, b: Vector2i) -> int:
	var dq = a.x - b.x
	var dr = a.y - b.y
	return (abs(dq) + abs(dr) + abs(dq + dr)) / 2


func create_temp_network_element(present_building: BuildingBase) -> void:
	if !network.has(present_building):
		return
	
	temp_network_element["Missile"] += network[present_building]["Missile"]
	temp_network_element["Laser"] += network[present_building]["Laser"]
	temp_network_element["Thumper"] += network[present_building]["Thumper"]
	temp_network_element["Harvester"] += network[present_building]["Harvester"]
	temp_network_element["Excalibur"] += network[present_building]["Excalibur"]
	temp_network_element["Clock"] += network[present_building]["Clock"]
	
	if present_building.building_data.building_type == "Missile Swarm":
		temp_network_element["Missile"] += 1
	if present_building.building_data.building_type == "Malevolent Gaze":
		temp_network_element["Laser"] += 1
	if present_building.building_data.building_type == "Thumper":
		temp_network_element["Thumper"] += 1
	if present_building.building_data.building_type == "Harvester":
		temp_network_element["Harvester"] += 1
	if present_building.building_data.building_type == "Excalibur":
		temp_network_element["Excalibur"] += 1
	if present_building.building_data.building_type == "Chrono Engine":
		temp_network_element["Clock"] += 1


func remove_preview_cables() -> void:
	for child in preview_cables.get_children():
		preview_cables.remove_child(child)
		preview_cables_list.append(child)


func toggle_all_directions(value: bool) -> void:
	for child: CableBase in active_cables.get_children():
		child.toggle_direction(value)


func increment_cables() -> void:
	for building: BuildingBase in temp_present_buildings:
		building.increment_cable_count()
	
	temp_present_buildings.clear()


func reset_temp_network_element() -> void:
	temp_network_element.clear()
	temp_network_element["Missile"] = 0
	temp_network_element["Laser"] = 0
	temp_network_element["Thumper"] = 0
	temp_network_element["Harvester"] = 0
	temp_network_element["Excalibur"] = 0
	temp_network_element["Clock"] = 0


func get_inherited_stacks(building: BuildingBase, power_arg: power) -> int:
	match power_arg:
		power.MULTI_HIT: return network[building]["Missile"]
		power.LASER_ORB: return network[building]["Laser"]
		power.KNOCK_UP: return network[building]["Thumper"]
		power.EXECUTION: return network[building]["Excalibur"]
		power.TIME_ACC: return network[building]["Clock"]
	return 0


func get_all_iherited_temp_stacks() -> Dictionary:
	if !temp_network_element:
		return {}
	return temp_network_element
