extends Node2D

signal left
signal right
signal up
signal down

@export var target: Node2D
@export var movement: Node
@export var pathfinding_cooldown: Timer
@onready var environment_tiles: TileMapLayer = get_parent().environment_tiles
@onready var enemy: CharacterBody2D = get_parent()
var target_map_position = Vector2i(0, 0)
var enemy_map_position = Vector2i(0, 0)
var a_star_grid = AStarGrid2D.new()
var target_path: PackedVector2Array = []
var scattering: bool = false


func _ready() -> void:
	enemy.player.connect("scatter", on_scatter)
	setup()
	mark_boundaries()

func _physics_process(delta: float) -> void:
	if not scattering:
		update_target_position()
	else: 
		scatter()
	send_movement_signals()
	queue_redraw()

func on_scatter(): 
	scattering = true 
	await get_tree().create_timer(10).timeout
	scattering = false

	
func scatter(): 
	enemy.speed *= 0.9
	enemy_map_position = environment_tiles.local_to_map(
		environment_tiles.to_local(
			get_parent().global_position
		)
	)
	match enemy.name: 
		"Blinky": 
			target_path = a_star_grid.get_id_path(
				enemy_map_position, 
				Vector2i(-19, -10)
			)
			send_movement_signals()
		"Pinky": 
			target_path = a_star_grid.get_id_path(
				enemy_map_position, 
				Vector2i(18, -10)
			)
			send_movement_signals()
		"Inky": 
			target_path = a_star_grid.get_id_path(
				enemy_map_position, 
				Vector2i(-19, 8)
			)
			send_movement_signals()
	if target_path.size() == 0: 
		scattering = false
func update_target_position():
	enemy_map_position = environment_tiles.local_to_map(
		environment_tiles.to_local(
			get_parent().global_position
		)
	)
	target_map_position = environment_tiles.local_to_map(
		environment_tiles.to_local(
			target.global_position
			)
	)
	
	target_path = a_star_grid.get_id_path(
		enemy_map_position,
		target_map_position, 
		true
		)

func send_movement_signals():
	for i in range(target_path.size() - 1):
		var enemy_point = environment_tiles.to_global(
			environment_tiles.map_to_local(target_path[
				target_path.find(enemy_map_position)
				]
			)
		)
		var point2 = environment_tiles.to_global(
			environment_tiles.map_to_local(target_path[
				target_path.find(enemy_map_position) + 1
				]
			)
		)
		a_star_grid.set_point_weight_scale(enemy_map_position - (Vector2i(16, 16) * Vector2i(enemy.velocity.normalized())), 2000)
		match (point2 - enemy_point).normalized():
			var x when x == Vector2(-1, 0):
				left.emit()
			var x when x == Vector2(1, 0):
				right.emit()
			var x when x == Vector2(0, -1):
				up.emit()
			var x when x == Vector2(0, 1):
				down.emit()
		
func _draw() -> void:
	var target_path_length = target_path.size()
	var color: Color = Color.GREEN
	for i in range(target_path_length - 1):
		var point1 = environment_tiles.to_global(
			environment_tiles.map_to_local(target_path[i])
			)
		var point2 = environment_tiles.to_global(
			environment_tiles.map_to_local(target_path[i + 1])
			)
		match get_parent().name: 
			"Blinky": 
				color = Color.RED
			"Pinky": 
				color = Color.PINK
			"Inky": 
				color = Color.DEEP_SKY_BLUE
		
		#draw_line(
			#to_local(point1), 
			#to_local(point2), 
			#color,
			#16
			#)


func setup():
	a_star_grid.region = Rect2i(-320, -191, 638, 333)
	a_star_grid.cell_size = Vector2(16, 16)
	a_star_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	a_star_grid.update()
func mark_boundaries():
	for tile_pos in environment_tiles.get_used_cells():
		var tile = environment_tiles.get_cell_tile_data(tile_pos)
		if tile.get_collision_polygons_count(0):
			a_star_grid.set_point_solid(tile_pos)
