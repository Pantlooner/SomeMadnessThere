#class_name UIManager
extends Control

var ui_state : UI_STATE = UI_STATE.DEFAULT
var UIs : Array

@onready var canvas : CanvasLayer = $/root/Main/CanvasLayer

func _ready():
	UIs = canvas.get_children()
	for i in UIs:
		if !i is UIBase:
			UIs.erase(i)

func set_state(state : UI_STATE):
	ui_state = state;
	for i in UIs:
		if i.state == state:
			i.show()
		else:
			i.hide()

enum UI_STATE {
	START_MENU,
	PLAY_UI,
	SHOP_UI,
	DEFAULT,
}
