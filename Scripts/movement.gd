extends Node
signal turn
signal position_update


var character_back: float = 0
var character_peak: float = 0

@onready var player: CharacterBody2D = get_parent()

@onready var speed: int = player.speed
@onready var maximum_speed: int = player.max_speed

@onready var tiles: TileMapLayer = player.environment_tiles

@export var sprite: AnimatedSprite2D  
@export var tile_collision_detector: RayCast2D

var velocity = Vector2(0, 0)
var collision_test_running: bool = false

enum States {
	LEFT,
	RIGHT, 
	UP,
	DOWN
}
var state = States.LEFT
func _ready() -> void:
	while speed < maximum_speed: 
		speed *= 1.1 
		await get_tree().create_timer(1).timeout


func _physics_process(delta: float) -> void:
	if speed > maximum_speed: 
		speed = maximum_speed
	character_back = -8 * player.velocity.normalized().x
	character_peak = -8 * player.velocity.normalized().y
	if collision_test_running: 
		test_collision()
	
	player.velocity = velocity
	player.move_and_slide()
	

func snap_tile(): 
	var tile = tiles.local_to_map(tiles.to_local(player.global_position) + Vector2(3,3)* player.velocity.normalized())
	var tile_global_pos = tiles.to_global(tiles.map_to_local(tile))
	player.global_position = tile_global_pos


		
func test_collision(): 
	if not tile_collision_detector.is_colliding(): 
		turn.emit()
		collision_test_running = false
		return


func state_machine(): 
	match state: 
		States.LEFT: 
			sprite.flip_h = true
			sprite.play("run")
			create_tween().tween_property(
					sprite,
					"rotation_degrees",
					0,
					0.1
				)
			velocity = Vector2(-1 * speed, 0)
		States.RIGHT: 
			sprite.play("run")
			sprite.flip_h = false
			create_tween().tween_property(
					sprite,
					"rotation_degrees",
					0,
					0.1
				)
			velocity = Vector2(1 * speed, 0)
		States.UP:
			sprite.flip_h = false
			if player.name == "Player":
				create_tween().tween_property(
					sprite,
					"rotation_degrees",
					-90,
					0.1
				)
				sprite.play("run")
			else: 
				sprite.play("up")
			velocity = Vector2(0, -1 * speed)
		States.DOWN:
			sprite.flip_h = false
			if player.name == "Player":
				create_tween().tween_property(
					sprite,
					"rotation_degrees",
					90,
					0.1
				)
				sprite.play("run")
			else: 
				sprite.play("down")
			velocity = Vector2(0, speed)
	

func left() -> void:
	if tile_collision_detector.target_position != Vector2(-16, character_peak):
		tile_collision_detector.target_position = Vector2(-16, character_peak) 
		collision_test_running = true
		await turn
		snap_tile()
		state = States.LEFT 
		state_machine()


func right() -> void:
	if tile_collision_detector.target_position != Vector2(16, character_peak): 
		tile_collision_detector.target_position = Vector2(16, character_peak)
		collision_test_running = true
		await turn
		snap_tile()
		state = States.RIGHT
		state_machine() 


func up() -> void:
	if tile_collision_detector.target_position != Vector2(character_back, -16):
		tile_collision_detector.target_position = Vector2(character_back, -16)
		collision_test_running = true
		await turn
		snap_tile()
		state = States.UP
		state_machine()


func down() -> void:
	if tile_collision_detector.target_position != Vector2(character_back, 16):
		tile_collision_detector.target_position = Vector2(character_back, 16)
		collision_test_running = true
		await turn
		snap_tile()
		state = States.DOWN
		state_machine()
