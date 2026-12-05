extends Node
@onready var player: CharacterBody2D = get_parent()
@export var sprite: AnimatedSprite2D
@export var enemy_area: Area2D
var can_animate: bool = true


func _physics_process(delta: float) -> void:
	manage_collision()

func animation(): 
	if can_animate:
		sprite.play("die")
		await sprite.animation_finished
		can_animate = false

func manage_collision(): 
	if enemy_area.get_overlapping_bodies(): 
		animation()
		die()

func die(): 
	get_tree().reload_current_scene()
