class_name PlayerController
extends Node2D

var lean : float = 0.0
var paddle : bool = false

@export var drown_sound : AudioStream

@onready var breath_timer : Timer = $BreathTimer
@onready var paddle_timer : Timer = $PaddleTimer
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var anim_tree : AnimationTree = $AnimationTree
@onready var paddle_point : Node2D = $AnimatedSprite2D/PaddlePoint

signal on_death

func _process(delta):
	if !breath_timer.is_stopped():
		if sprite.animation != "death":
			GameManager.player_player.stream = drown_sound
			GameManager.player_player.play()
			sprite.play("death")
			anim_tree.set("parameters/base_state/current", "death")
			anim_tree.set("parameters/BlendSpace1D/blend_position", 0.0)
	elif !paddle:
		sprite.play("default")
		anim_tree.set("parameters/base_state/current", "idle")
		anim_tree.set("parameters/BlendSpace1D/blend_position", lean)
	elif paddle_timer.is_stopped():
		sprite.play("paddle_idle")
		anim_tree.set("parameters/base_state/current", "paddle_idle")
		anim_tree.set("parameters/BlendSpace1D/blend_position", lean)

func _paddle():
	# Play the stroke animation once
	anim_tree.set("parameters/Blend2 2/blend_amount", 0.0)
	sprite.play("paddle")
	paddle_timer.start()

func _on_breath_timer_timeout():
	GameManager.player_player.stop()
	on_death.emit()

func _on_paddle_timer_timeout():
	sprite.play("paddle_idle")
	anim_tree.set("parameters/Blend2 2/blend_amount", 1.0)
	paddle_timer.stop()
