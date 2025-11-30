class_name BoatSkeleton
extends Node2D

@export var boat_stats : BoatStats

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var mast_point : Node2D = $MastPoint
@onready var player_point : Node2D = $PlayerPoint
@onready var engine_point : Node2D = $EnginePoint
