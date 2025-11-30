class_name RandomAudioPlayer
extends AudioStreamPlayer2D

@export var random_sfx : Array[AudioStream]

func _play(index : int):
	if index == -1:
		index = randi_range(0, random_sfx.size() - 1)
	
	if !playing:
		stream = random_sfx[index]
		play()
