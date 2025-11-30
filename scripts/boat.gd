class_name Boat
extends RigidBody2D

var boat_state : BOAT_STATE = BOAT_STATE.DEFAULT
var has_engine : bool = false
var has_paddle : bool = false
var in_paddle_cooldown : bool = false
var engine_force : float = 100
var paddle_force : float = 100
var sail_speed : float = 10.0
var tipped : bool = false
var boat_skel_path : String = "res://scenes/Boats/boat_"

@export var base_tilt_force = 100

@onready var skel : BoatSkeleton
@onready var player : PlayerController = $Player
@onready var engine : AnimatedSprite2D = $Engine
@onready var paddle : Sprite2D = $Sprite2D
@onready var paddle_cooldown : Timer = $PaddleCooldown
@onready var sail : AnimatedSprite2D = $Sail

func on_start():
	initialize_boat()
	position = Vector2(0, 0)

func _integrate_forces(state):
	determine_state()
	
	var wave_y = OceanManager.get_wave_height(position.x)
	var transform_up = -transform.y
	
	match boat_state:
		BOAT_STATE.FLOATING:
			var cur_tilt_input = Input.get_action_strength("tilt_right") - Input.get_action_strength("tilt_left")
			
			var wave_normal = OceanManager.get_wave_normal(position.x)
			
			var angle = transform_up.angle_to(wave_normal)
			var wave_difference = sin(angle)
			
			if position.y >= wave_y:
				var percent_submerged : float = (wave_y-global_position.y)/(skel.player_point.global_position.y-global_position.y)
				percent_submerged = clampf(percent_submerged, 0.0, 1.0)
				if (skel.player_point.global_position.y - global_position.y >= 0):
					percent_submerged = 0.5
					wave_normal = Vector2.UP
				
				# Buoyant force upward
				var buoyant_force = OceanManager.fluid_density * gravity_scale * 10 * percent_submerged * skel.boat_stats.mass
				state.apply_central_force(Vector2(0, -buoyant_force))
				
				# Buoyant torque upright
				var range = skel.boat_stats.upright_range
				var upright_difference = sin((PI/range) * clampf(transform_up.angle_to(Vector2.UP), -range * 1.5, range * 1.5))
				var coeff = 0.0
				
				if (abs(transform_up.angle_to(Vector2.UP)) < range * 1.5):
					coeff = skel.boat_stats.righting_coeff
					tipped = false
				else:
					if !tipped:
						tipped = true
						GameManager.player_player._play(-1)
					coeff = skel.boat_stats.tipping_coeff
				state.apply_torque(buoyant_force * upright_difference * coeff)
				
				# Buoyant torque righting towards the wave normal
				state.apply_torque(buoyant_force * wave_difference * skel.boat_stats.water_tilt_force_coeff)
				
				# player input torque
				state.apply_torque(skel.boat_stats.tilt_control * base_tilt_force * cur_tilt_input)
				
				state.linear_velocity.y *= 0.98
				player.lean = lerpf(player.lean, cur_tilt_input, 0.1)
				
				if has_engine:
					if Input.is_action_pressed("propulse"):
						state.apply_central_force(transform.x * engine_force)
						state.apply_torque(-engine_force)
						if engine.animation != "walk":
							engine.set_animation("walk")
					else:
						if engine.animation != "default":
							engine.set_animation("default")
				if has_paddle and !in_paddle_cooldown:
					if Input.is_action_just_pressed("propulse"):
						state.apply_impulse(transform.x * paddle_force)
						state.apply_torque_impulse(-paddle_force)
						paddle_cooldown.start()
						in_paddle_cooldown = true
						player._paddle()
			
			# natural water speed
			state.apply_central_force(Vector2.RIGHT * sail_speed)
			
			if !player.breath_timer.is_stopped():
				player.breath_timer.stop()
			
			state.linear_velocity.x *= 0.99
		BOAT_STATE.IN_AIR:
			#print("in da air")
			player.lean = lerpf(player.lean, 0.0, 0.1)
			if !player.breath_timer.is_stopped():
				player.breath_timer.stop()
				GameManager.player_player.stop()
		BOAT_STATE.UNDERWATER:
			state.linear_velocity.y = 20
			if player.breath_timer.is_stopped():
				player.breath_timer.start()

func determine_state():
	var rad_up = transform.y.angle_to(Vector2.UP)
	if abs(rad_up) >= PI/2:
		if global_position.y <= OceanManager.get_wave_height(global_position.x):
			boat_state = BOAT_STATE.IN_AIR
		else:
			boat_state = BOAT_STATE.FLOATING
	else:
		boat_state = BOAT_STATE.UNDERWATER
	#print(BOAT_STATE.keys()[boat_state])

func initialize_boat():
	var cur_boat_name = GameManager.BOAT.find_key(GameManager.cur_boat)
	var cur_boat_index = cur_boat_name[cur_boat_name.length() - 1]
	skel = load(boat_skel_path + str(cur_boat_index) + ".tscn").instantiate()
	add_child(skel)
	
	wranglePlayer()
	if GameManager.cur_prop == GameManager.PROPELLER.ENGINE:
		has_engine = true
		engine.reparent(skel.engine_point)
		engine.position = Vector2.ZERO
		engine.show()
	elif GameManager.cur_prop == GameManager.PROPELLER.PADDLE:
		has_paddle = true
		paddle.reparent(player.paddle_point)
		paddle.position = Vector2.ZERO
		paddle.show()
		player.paddle = true
	
	sail.show()
	sail.global_position = skel.mast_point.global_position
	match GameManager.cur_sail:
		GameManager.SAIL.SAIL1:
			sail.set_animation("Sail1")
			sail_speed = 12
		GameManager.SAIL.SAIL2:
			sail.set_animation("Sail2")
			sail_speed = 14
		GameManager.SAIL.SAIL3:
			sail.set_animation("Sail3")
			sail_speed = 16
		GameManager.SAIL.SAIL4:
			sail.set_animation("Sail4")
			sail.play()
			sail_speed = 20
		GameManager.SAIL.SAIL0:
			sail.hide()
			sail_speed = 10

func wranglePlayer():
	if skel == null:
		return
	
	player.reparent(skel.player_point)
	player.position = Vector2.ZERO

enum BOAT_STATE {
	DEFAULT,
	FLOATING,
	IN_AIR,
	UNDERWATER,
}

func _on_paddle_cooldown_timeout():
	in_paddle_cooldown = false
