extends RigidBody2D
signal mine
signal zero(cell)
signal number

@export var image_width: int
@export var image_height: int
@export var value: String
@export var x: int
@export var y: int
@export var i: int
@export var searched : bool
@export var ignore : bool
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimatedSprite2D.animation = "closed"
	$ConnectedMines.hide()
	searched = false
	ignore = false
	#pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if value == "0":
		$ConnectedMines.hide()
	$ConnectedMines.text = value
	pass


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not ignore:
		$AnimatedSprite2D.animation = "open"
		$ConnectedMines.text = value
		$ConnectedMines.show()
		print("click")
		if value == "M":
			mine.emit()
		if value == "0":
			zero.emit(self)
			print("zero")
		else:
			number.emit()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if $AnimatedSprite2D.animation == "queen":
			$AnimatedSprite2D.animation = "closed"
			ignore = false
		elif $AnimatedSprite2D.animation == "closed":
			$AnimatedSprite2D.animation = "queen"
			ignore = true
