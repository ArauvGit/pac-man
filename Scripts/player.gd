extends CharacterBody2D
signal update_score(score_adder: int)
signal scatter
@export var environment_tiles: TileMapLayer
@export var collect_tiles: TileMapLayer
var speed: int = 100
var max_speed: int = 100
