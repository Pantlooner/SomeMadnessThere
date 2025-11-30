#class_name GameManager
extends Node

var game_state : GAME_STATE = GAME_STATE.DEFAULT;
var boat_path : String = "res://scenes/Boats/boat.tscn"
var boat : Boat
var swap_background_clouds : bool = false
var lightninging : bool = false
var no_lightning : bool = false
var mute : bool = false
var last_strike_time = 0.0

var sand_dollars : int = 0

var cur_boat : BOAT = BOAT.BOAT1
var cur_sail : SAIL = SAIL.SAIL0
var cur_prop : PROPELLER = PROPELLER.NONE

@onready var camera : CameraController = $/root/Main/CameraHolder/Camera2D
@onready var background_1 : ParallaxLayer = $/root/Main/ParallaxBackground/ParallaxLayer
@onready var background_2 : ParallaxLayer = $/root/Main/ParallaxBackground/ParallaxLayer2
@onready var water_1 : Polygon2D = $/root/Main/Ocean/WaterLine/WaterBody
@onready var water_2 : Polygon2D = $/root/Main/Ocean/WaterLine/SecondBody
@onready var rain_holder : Node2D = $/root/Main/RainHolder
@onready var rain_maker : CPUParticles2D = $/root/Main/RainHolder/CPUParticles2D
@onready var thunder_player : RandomAudioPlayer = $/root/Main/RainHolder/ThunderPlayer
@onready var ocean_sound_player : AudioStreamPlayer2D = $/root/Main/RainHolder/OceanPlayer
@onready var rain_sound_player : AudioStreamPlayer2D = $/root/Main/RainHolder/RainPlayer
@onready var music_player : AudioStreamPlayer2D = $/root/Main/RainHolder/MusicPlayer
@onready var shop_music_player : AudioStreamPlayer2D = $/root/Main/RainHolder/ShopPlayer
@onready var player_player : RandomAudioPlayer = $/root/Main/RainHolder/PlayerPlayer
@onready var narrator_player : AudioStreamPlayer2D = $/root/Main/RainHolder/NarratorPlayer
@onready var shop_ching_player : AudioStreamPlayer2D = $/root/Main/RainHolder/ShopChingPlayer

func _ready():
	game_state = GAME_STATE.MENU
	UIManager.set_state(UIManager.UI_STATE.START_MENU)

func _process(delta):
	var darkness = -0.01 * OceanManager.time + 1
	var rain_life = 1.5 + (998.5) * pow(0.01, OceanManager.time / 100)
	if !lightninging:
		background_1.modulate = Color(darkness, darkness, darkness)
		background_2.modulate = Color(darkness, darkness, darkness)
		water_1.modulate = Color(darkness, darkness, darkness)
		water_2.modulate = Color(darkness, darkness, darkness)
		if boat != null:
			boat.modulate = Color(max(darkness, 0.1), max(darkness, 0.1), max(darkness, 0.1))
	var starkness = max((1 - (2 * (darkness - 1))), 0.8)
	
	rain_maker.modulate = Color(starkness, starkness, starkness)
	rain_maker.lifetime = rain_life
	rain_maker.direction.x = max(darkness - 1, -1.0)
	if !swap_background_clouds:
		if OceanManager.time >= 100:
			background_1.get_node("Sprite2D").texture = load("res://resources/background_stormy.png")
			background_2.get_node("Sprite2D").texture = load("res://resources/super_clouds.png")
	
	var prob_lightning = 1-exp((-1.0/8.0) * delta)
	if randf() <= prob_lightning and OceanManager.time >= 100 and !no_lightning:
		lightninging = true
		background_1.modulate = Color.WHITE
		background_2.modulate = Color.WHITE
		water_1.modulate = Color.WHITE
		water_2.modulate = Color.WHITE
		if boat != null:
			boat.modulate = Color.WHITE
		last_strike_time = OceanManager.time
		thunder_player._play(-1)
	
	if lightninging:
		var d = lerpf(1.0, 0.0, (OceanManager.time - last_strike_time) * 0.5)
		background_1.modulate = Color(d, d, d)
		background_2.modulate = Color(d, d, d)
		if boat != null:
			boat.modulate = Color(max(d, 0.1), max(d, 0.1), max(d, 0.1))
		d = d/5
		water_1.modulate = Color(d, d, d)
		water_2.modulate = Color(d, d, d)
		if OceanManager.time - last_strike_time >= 3.0:
			lightninging = false
	
	rain_holder.position.x = camera.position.x
	if UIManager.ui_state != UIManager.UI_STATE.PLAY_UI:
		OceanManager.time = 0.0
	
	if OceanManager.time >= 245:
		#player wins
		print("win")

func start_run():
	narrator_player.play()
	music_player.play()
	shop_music_player.stop()
	game_state = GAME_STATE.PLAY
	UIManager.set_state(UIManager.UI_STATE.PLAY_UI)
	background_1.get_node("Sprite2D").texture = load("res://resources/background.png")
	background_2.get_node("Sprite2D").texture = load("res://resources/clouds.png")
	swap_background_clouds = false
	lightninging = false
	
	boat = load(boat_path).instantiate()
	get_node("/root/Main").add_child(boat)
	boat.on_start()
	boat.player.on_death.connect(end_run)
	OceanManager.time = 0
	
	
	background_1.modulate = Color.WHITE
	background_2.modulate = Color.WHITE
	water_1.modulate = Color.WHITE
	water_2.modulate = Color.WHITE
	if boat != null:
		boat.modulate = Color.WHITE

func end_run():
	sand_dollars += round(boat.position.x * 0.1)
	boat.queue_free()
	enter_shop()
	camera.position = Vector2.ZERO
	lightninging = false

func enter_shop():
	music_player.stop()
	shop_music_player.play()
	game_state = GAME_STATE.SHOP
	UIManager.set_state(UIManager.UI_STATE.SHOP_UI)
	var shop = UIManager.UIs[1]
	if shop is Shop:
		shop.init_shop()

enum GAME_STATE {
	SHOP,
	PLAY,
	MENU,
	DEFAULT,
}

enum ITEM {
	BOAT,
	SAIL,
	PROPELLER,
}

enum BOAT {
	BOAT1,
	BOAT2,
	BOAT3,
	BOAT4,
	BOAT5,
}

enum SAIL {
	SAIL0,
	SAIL1,
	SAIL2,
	SAIL3,
	SAIL4,
}

enum PROPELLER {
	PADDLE,
	ENGINE,
	NONE,
}
