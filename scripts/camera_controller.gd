class_name CameraController
extends Camera2D

# "scaling up" means moving up/right and increasing viewport
# this means the player appears nearly stationary

@onready var target : Node2D = $"../CameraTarget"

func _physics_process(delta):
	if GameManager.boat != null:
		target.global_position = GameManager.boat.player.global_position
	
	global_position = target.global_position
