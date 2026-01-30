extends Node2D

@export var cell_scene: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	'''for i in range(10):
		var cell = cell_scene.instantiate()
		var x = cell.get_node("AnimatedSprite2D").get_scale()[0] * cell.image_width
		cell.position = Vector2(x + x*i, 500)
		add_child(cell)'''
	pass
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
