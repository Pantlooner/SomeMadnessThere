class_name Purchaseable
extends PanelContainer

@export var purchaseable_info : PurchaseableInfo

var my_shop : Shop

@onready var display : TextureRect = $MarginContainer/VBoxContainer/Display
@onready var label : Label = $MarginContainer/VBoxContainer/Label
@onready var button : Button = $MarginContainer/VBoxContainer/Button

func update_visual():
	display.texture = purchaseable_info.image
	label.text = purchaseable_info.name
	if purchaseable_info.bought:
		button.text = "bought"
	else:
		button.text = str(purchaseable_info.price)

func attempt_purchase():
	if purchaseable_info.bought:
		return
	if GameManager.sand_dollars >= purchaseable_info.price:
		GameManager.sand_dollars -= purchaseable_info.price
		purchaseable_info.bought = true
		if my_shop != null:
			my_shop.buy(purchaseable_info.item, purchaseable_info.item_index)
		update_visual()

func _on_button_pressed():
	attempt_purchase()
