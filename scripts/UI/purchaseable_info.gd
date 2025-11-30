class_name PurchaseableInfo
extends Resource

@export var item : GameManager.ITEM
@export var item_index : int

@export var name : String = "name"
@export var image : CompressedTexture2D
@export var price : int = 0

var bought : bool
