class_name Shop
extends UIBase

var state : UIManager.UI_STATE = UIManager.UI_STATE.SHOP_UI

@onready var Vbox = $VBoxContainer
@onready var sails_box = $VBoxContainer/HboxSails
@onready var boat_box = $VBoxContainer/HBoxBoats
@onready var propeller_box = $VBoxContainer/HBoxProppelers
@onready var dollar_counter = $VBoxContainer/Panel/HBoxContainer/Label
@onready var animator : AnimationPlayer = $AnimationPlayer


func init_shop():
	var sail_purchs = sails_box.get_children()
	for i in sail_purchs.size():
		var purch = sail_purchs[i]
		if purch is Purchaseable:
			purch.update_visual()
			purch.my_shop = self
	
	var boat_purchs = boat_box.get_children()
	for i in boat_purchs.size():
		var purch = boat_purchs[i]
		if purch is Purchaseable:
			purch.update_visual()
			purch.my_shop = self
	
	var prop_purchs = propeller_box.get_children()
	for i in prop_purchs.size():
		var purch = prop_purchs[i]
		if purch is Purchaseable:
			purch.update_visual()
			purch.my_shop = self
	
	dollar_counter.text = str(GameManager.sand_dollars)
	
	animator.play("fade_in")

func buy(item : GameManager.ITEM, index : int):
	GameManager.shop_ching_player.play()
	match item:
		GameManager.ITEM.BOAT:
			buy_boat(index)
		GameManager.ITEM.SAIL:
			buy_sail(index)
		GameManager.ITEM.PROPELLER:
			buy_propeller(index)
	dollar_counter.text = str(GameManager.sand_dollars)

func buy_boat(boat : GameManager.BOAT):
	var boat_name = GameManager.BOAT.find_key(boat)
	var bought_boat_index = boat_name[boat_name.length() - 1]
	var cur_boat_name = GameManager.BOAT.find_key(GameManager.cur_boat)
	var cur_boat_index = cur_boat_name[cur_boat_name.length() - 1]
	if bought_boat_index > cur_boat_index:
		GameManager.cur_boat = boat

func buy_sail(sail : GameManager.SAIL):
	var sail_name = GameManager.SAIL.find_key(sail)
	var bought_sail_index = sail_name[sail_name.length() - 1]
	var cur_sail_name = GameManager.SAIL.find_key(GameManager.cur_sail)
	var cur_sail_index = cur_sail_name[cur_sail_name.length() - 1]
	if bought_sail_index > cur_sail_index:
		GameManager.cur_sail = sail

func buy_propeller(prop : GameManager.PROPELLER):
	match prop:
		GameManager.PROPELLER.PADDLE:
			if GameManager.cur_prop == GameManager.PROPELLER.NONE:
				GameManager.cur_prop = prop
		GameManager.PROPELLER.ENGINE:
			GameManager.cur_prop = prop

func _on_button_pressed():
	GameManager.start_run()
