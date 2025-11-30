extends Line2D

@onready var body : Polygon2D = $WaterBody
@onready var secondary_bod : Polygon2D = $SecondBody

func _physics_process(delta):
	update_polygons()

func update_polygons():
	body.polygon = points
	secondary_bod.polygon = points
