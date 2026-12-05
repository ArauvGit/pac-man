extends Node2D

@onready var player: CharacterBody2D = get_parent().player
var pinky_adder: int = 96
var pinky_can_change: bool = true


func _physics_process(delta: float) -> void:
	match get_parent().name:
		"Blinky":
			blinky_logic()
		"Inky":
			inky_logic()
		"Pinky":
			pinky_target()
			pinky_logic()
		"Clyde":
			clyde_logic()


func blinky_logic():
	self.global_position = player.global_position
	return self.global_position
func get_blinky():
	return get_parent().get_parent().get_child(0)
func inky_logic():
	var blinky_position = blinky_logic()
	var velocity_multiplier = player.velocity.normalized() 
	var adder = Vector2(48, 48) * velocity_multiplier 
	var pivot_point: Vector2 = player.global_position + adder
	var invisible_line = pivot_point - blinky_position
	self.global_position = pivot_point + invisible_line
func pinky_target(): 
	var timer: float = 5
	if pinky_can_change:
		pinky_can_change = false
		await get_tree().create_timer(timer).timeout
		var pick = randi_range(0, 1)
		if pick == 0:
			pinky_adder = 96
			timer = 5
			print(pinky_adder)
		else: 
			pinky_adder = -96
			print(pinky_adder) 
			timer = 5 
		pinky_can_change = true

func pinky_logic():
	var adder = Vector2(0, pinky_adder)
	if self.global_position.distance_to(player.global_position) >= adder.x:
		self.global_position = player.global_position + adder
	else:
		self.global_position = player.global_position 
		
func clyde_logic():
	pass
