class_name StartMenu
extends UIBase

var state = UIManager.UI_STATE.START_MENU

@onready var mute_button = $Mute
@onready var flash_button = $FlashingLights

func _on_button_pressed():
	GameManager.start_run()


func _on_button_2_pressed():
	if GameManager.mute:
		mute_button.text = "Mute: off"
	else:
		mute_button.text = "Mute: on"
	GameManager.mute = !GameManager.mute
	var bus_index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_index, GameManager.mute)


func _on_button_3_pressed():
	if GameManager.no_lightning:
		flash_button.text = "Flashing Lights: on"
	else:
		flash_button.text = "Flashing Lights: off"
	GameManager.no_lightning = !GameManager.no_lightning
