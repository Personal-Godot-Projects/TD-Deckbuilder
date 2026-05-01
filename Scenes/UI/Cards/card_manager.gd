extends Control
class_name CardManager

@export var card_con: Control
@export var mouse_area: Control

const CARD_BASE = preload("res://Scenes/UI/Cards/card_base.tscn")

const LASER_TOWER = preload("res://Scenes/Buildings/Towers/DeathLaserTower/death_laser_tower.tscn")
const MISSILE_TOWER = preload("res://Scenes/Buildings/Towers/MissileBarrageTower/missile_barrage_tower.tscn")
const THUMPER_TOWER = preload("res://Scenes/Buildings/Towers/ThumperTower/thumper_tower.tscn")
const EXCALIBUR_TOWER = preload("res://Scenes/Buildings/Towers/Excalibur/excalibur_tower.tscn")
const CLOCK_TOWER = preload("res://Scenes/Buildings/Towers/ClockTower/clock_tower.tscn")
const HARVESTER_BASE = preload("res://Scenes/Buildings/Harvesters/NeoDrill/neo_drill.tscn")

const even_active_positions = {
	8: [Vector2(18.0, 248.0), Vector2(94.0, 248.0), Vector2(170.0, 248.0), Vector2(246.0, 248.0), Vector2(322.0, 248.0), Vector2(398.0, 248.0), Vector2(474.0, 248.0), Vector2(550.0, 248.0)],
	6: [Vector2(94.0, 248.0), Vector2(170.0, 248.0), Vector2(246.0, 248.0), Vector2(322.0, 248.0), Vector2(398.0, 248.0), Vector2(474.0, 248.0)],
	4: [Vector2(170.0, 248.0), Vector2(246.0, 248.0), Vector2(322.0, 248.0), Vector2(398.0, 248.0)],
	2: [Vector2(246.0, 248.0), Vector2(322.0, 248.0)],
}

const even_inactive_positions = {
	8: [Vector2(238.0, 336.0), Vector2(251.0, 336.0), Vector2(264.0, 336.0), Vector2(277.0, 336.0), Vector2(290.0, 336.0), Vector2(303.0, 336.0), Vector2(316.0, 336.0), Vector2(329.0, 336.0)],
	6: [Vector2(251.0, 336.0), Vector2(264.0, 336.0), Vector2(277.0, 336.0), Vector2(290.0, 336.0), Vector2(303.0, 336.0), Vector2(316.0, 336.0)],
	4: [Vector2(264.0, 336.0), Vector2(277.0, 336.0), Vector2(290.0, 336.0), Vector2(303.0, 336.0)],
	2: [Vector2(277.0, 336.0), Vector2(290.0, 336.0)],
}

const odd_inactive_positions = {
	7: [Vector2(245.0, 336.0), Vector2(258.0, 336.0), Vector2(271.0, 336.0), Vector2(284.0, 336.0), Vector2(297.0, 336.0), Vector2(310.0, 336.0), Vector2(323.0, 336.0)],
	5: [Vector2(258.0, 336.0), Vector2(271.0, 336.0), Vector2(284.0, 336.0), Vector2(297.0, 336.0), Vector2(310.0, 336.0)],
	3: [Vector2(271.0, 336.0), Vector2(284.0, 336.0), Vector2(297.0, 336.0)],
	1: [Vector2(284.0, 336.0)],
}

const odd_active_positions = {
	7: [Vector2(56.0, 248.0), Vector2(132.0, 248.0), Vector2(208.0, 248.0), Vector2(284.0, 248.0), Vector2(360.0, 248.0), Vector2(436.0, 248.0), Vector2(512.0, 248.0)],
	5: [Vector2(132.0, 248.0), Vector2(208.0, 248.0), Vector2(284.0, 248.0), Vector2(360.0, 248.0), Vector2(436.0, 248.0)],
	3: [Vector2(208.0, 248.0), Vector2(284.0, 248.0), Vector2(360.0, 248.0)],
	1: [Vector2(284.0, 248.0)],
}

const CARDS_BASE_AMOUNT: int = 3

var start_pos: Vector2

var in_preview: bool = false
var cards_are_active: bool = false
var clicked_card: CardBase
var cards_moving: bool = false

enum cards {MISSILE, LASER, THUMPER, EXCALIBUR, HARVESTER, CLOCK}
var cards_to_be_loaded: Array[cards] = [
	cards.MISSILE,
	cards.LASER,
	cards.THUMPER,
	cards.EXCALIBUR,
	cards.HARVESTER,
	cards.CLOCK,
]

var active_cards: Array[CardBase]


func _ready() -> void:
	UIHandler.card_manager = self
	start_pos = card_con.global_position
	load_cards()
	move_cards_to_hidden()


func _unhandled_input(event: InputEvent) -> void:
	if clicked_card and clicked_card.building.in_preview:
		return
	
	if (event.is_action_pressed("Left_Mouse") or event.is_action_pressed("Right_Mouse")) and !cards_moving:
		cards_are_active = false
		in_preview = false
		clicked_card = null
		move_cards_to_hidden()


func load_new_cards() -> void:
	get_random_cards(CARDS_BASE_AMOUNT)
	load_cards()
	move_cards_to_hidden()


func get_random_cards(amount: int) -> void:
	for i in amount:
		var card: cards = cards.values().pick_random()
		cards_to_be_loaded.append(card)


func load_cards() -> void:
	for card in cards_to_be_loaded:
		var new_card: CardBase = CARD_BASE.instantiate()
		var building: BuildingBase
		
		match card:
			cards.MISSILE:
				building = MISSILE_TOWER.instantiate()
			cards.LASER:
				building = LASER_TOWER.instantiate()
			cards.THUMPER:
				building = THUMPER_TOWER.instantiate()
			cards.EXCALIBUR:
				building = EXCALIBUR_TOWER.instantiate()
			cards.HARVESTER:
				building = HARVESTER_BASE.instantiate()
			cards.CLOCK:
				building = CLOCK_TOWER.instantiate()
	
		active_cards.append(new_card)
		card_con.add_child(new_card)
		new_card.init(self, building, card)


func card_clicked(card: CardBase) -> void:
	in_preview = true
	clicked_card = card
	cards_are_active = false
	move_cards_to_hidden()


func card_aborted() -> void:
	clicked_card = null
	cards_are_active = true
	move_cards_to_active()


func building_placed() -> void:
	#Kanske kan skapa problem med att kort inte dissolvar
	if !clicked_card:
		return
	
	card_used(clicked_card)
	clicked_card.dissolve()
	clicked_card = null


func card_used(card_to_remove: CardBase) -> void:
	if !card_con.get_children().has(card_to_remove):
		return
	
	var new_pos = card_to_remove.building.global_position - card_to_remove.size / 2
	var tween = create_tween()
	tween.tween_method(_set_card_position.bind(card_to_remove), card_to_remove.global_position, new_pos, 0.2)
	
	active_cards.erase(card_to_remove)
	cards_are_active = true
	move_cards_to_active()


func remove_card(card_to_remove: CardBase) -> void:
	card_con.remove_child(card_to_remove)


func remove_all_active_cards() -> void:
	for card: CardBase in active_cards:
		card.dissolve()
	
	await get_tree().create_timer(0.6).timeout
	active_cards.clear()
	
	cards_to_be_loaded.clear()


func move_cards_to_hidden() -> void:
	if active_cards.is_empty():
		return
	
	tween_position(get_pos_list())
	mouse_area.visible = true


func move_cards_to_active() -> void:
	if active_cards.is_empty():
		return
	
	tween_position(get_pos_list())


func toggle_cards_clickable(value: bool) -> void:
	for card: CardBase in active_cards:
		card.toggle_clickable(value)


func get_pos_list() -> Array:
	var count = active_cards.size()
	var is_even = count % 2 == 0
	var dict
	
	if is_even:
		dict = even_active_positions if cards_are_active else even_inactive_positions
	else:
		dict = odd_active_positions if cards_are_active else odd_inactive_positions
	
	return dict[count]


func tween_position(pos_list: Array) -> void:
	if active_cards.is_empty():
		return
	
	var i = 0
	cards_moving = true
	for card: CardBase in active_cards:
		await get_tree().create_timer(0.05).timeout
		var new_pos = pos_list[i]
		var tween = create_tween()
		tween.tween_method(_set_card_position.bind(card), card.global_position, new_pos, 0.2)
		i += 1
	
	#await get_tree().create_timer(0.1).timeout
	cards_moving = false


func _set_card_position(value: Vector2, card: CardBase) -> void:
	card.global_position = value


func _on_mouse_area_mouse_entered() -> void:
	if !in_preview:
		mouse_area.visible = false
		cards_are_active = true
		move_cards_to_active()


func _on_mouse_area_mouse_exited() -> void:
	pass
