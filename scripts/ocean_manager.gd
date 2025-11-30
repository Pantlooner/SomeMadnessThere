#class_name OceanManager
extends Node2D

@export var water_width := 1500
@export var wave_step := 10
@export var difficulty_increase_time = 20.0

@export var wave_force : float = 100.0
@export var fluid_density : float = 200.0

var time := 0.0

@onready var ocean : Ocean = $/root/Main/Ocean
@onready var water = $/root/Main/Ocean/WaterLine

var WAVES = [
	{"amp": 2.0, "lambda": 100.0, "speed": 200, "phase": 0.0},
	{"amp": 25.0, "lambda": 500.0,  "speed": 100, "phase": 0.0},
	{"amp": 40.0,  "lambda": 3000.0,  "speed": 200, "phase": 0.0},
	{"amp": 50.0,  "lambda": 1000.0,  "speed": 120, "phase": 0.0},
	{"amp": 60.0,  "lambda": 6000.0,  "speed": 200, "phase": 0.0},
	{"amp": 70.0,  "lambda": 8000.0,  "speed": 100, "phase": 0.0},
	{"amp": 100.0,  "lambda": 2000.0,  "speed": 140, "phase": 0.0},
	
]

func _ready():
	# Configure Line2D
	water.width = 3
	water.points = [] # Let code rebuild dynamically

func _process(delta):
	time += delta
	_update_water()

func _update_water():
	var vp = get_viewport().size
	var zoom := GameManager.camera.zoom
	
	var half_width = (vp.x * zoom.x) * 0.5
	var half_height = (vp.y * zoom.y) * 0.5
	
	var center = GameManager.camera.global_position + GameManager.camera.offset
	
	var left_x  = center.x - half_width - 100
	var right_x = center.x + half_width + 100
	
	water.clear_points()
	water.add_point(Vector2(left_x, 1000))
	
	var x = left_x
	while x <= right_x:
		water.add_point(Vector2(x, get_wave_height(x)))
		x += wave_step
	
	# Ensure final point exactly reaches right_x
	water.add_point(Vector2(right_x, get_wave_height(right_x)))
	water.add_point(Vector2(right_x, 1000))

func get_wave_height(x: float) -> float:
	var approach_stop = (-1.0/35.0) * max(time - 180, 0.0) + 1
	var y = 0.0
	for w in WAVES.size():
		var k = TAU / WAVES[w].lambda
		var omega = WAVES[w].speed * k
		var start = (w-1)*difficulty_increase_time
		var end = w*difficulty_increase_time
		var wave_coeff = clampf((time-start)/(end-start), 0.0, 1.0)
		y -= wave_coeff * approach_stop * WAVES[w].amp * sin(k * x + omega * time + WAVES[w].phase)
	return y

func get_wave_normal(x: float) -> Vector2:
	var dx := 2.0
	var slope = (get_wave_height(x + dx) - get_wave_height(x - dx)) / (2.0 * dx)
	
	var norm_slope = 0
	if (slope != 0):
		norm_slope = -1/slope
	
	var vec : Vector2
	if norm_slope > 0:
		vec = Vector2(-1, -norm_slope)
	elif norm_slope < 0:
		vec = Vector2(1, norm_slope)
	else:
		vec = Vector2(0, -1)
	
	vec = vec.normalized()
	
	# Wave normal can only point upwards!
	
	return vec
