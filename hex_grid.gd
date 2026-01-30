extends Node2D

var mid_search = [[-1, -1],[-1, 0],
				  [ 0, -1],        [ 0, 1],
				  [ 1, -1],[ 1, 0]]

var top_search = [[-1, -1],[-1, 0],
				  [ 0, -1],        [ 0, 1],
						   [ 1, 0],[ 1, 1]]

var bot_search = [         [-1, 0],[-1, 1],
				 [ 0, -1],        [ 0, 1],
				 [ 1, -1],[ 1, 0]]

@export var top_row_size = 10
@export var mine_no = 20
@export var cellScene : PackedScene
@export var num_cells : int
@export var height : int
@export var width : int
@export var grid : Array


func hexagon_generate(length: int) -> Array:
	"""
	Generates a hexagon-shaped array structure.
	Returns an array containing: [grid_array, d_height, d_width, no_cells]
	"""
	var d_height: float = length * sin(20.0)
	var d_width: float = 2 * length * cos(20.0)

	var no_rows: int = abs(round(d_height))
	var hexagon_grid: Array = []
	var no_cells: int = 0
	var row_width: int = 0

	# Generate the top half of the shape
	for i in range(no_rows):
		row_width = length + i
		no_cells += row_width
		
		# Create a new row filled with "0"
		var row: Array = []
		for j in range(row_width): # In GDScript, we loop to create a filled array
			row.append(0)
		
		hexagon_grid.append(row)

	# Calculate total cells: double the top half minus the middle row
	# The last `row_width` value from the loop corresponds to the middle row.
	no_cells = 2 * no_cells - row_width

	# Create the bottom half by mirroring the top
	var bottom_half: Array = hexagon_grid.duplicate(true) # Equivalent to copy.deepcopy()

	# Python's `bottom[:-1][::-1]` is a slice and reverse operation.
	# In GDScript, we do this in two steps:
	# 1. Remove the last element (the middle row that we don't want to repeat)
	bottom_half.pop_back()
	# 2. Reverse the remaining rows
	bottom_half.reverse()
	
	# Append the reversed bottom part to the main grid
	hexagon_grid.append_array(bottom_half)
	
	for i in range(hexagon_grid.size()):
		var row = hexagon_grid[i]
		for j in range(row.size()):
			var new_cell = cellScene.instantiate()
			new_cell.zero.connect(_on_honeycomb_cell_zero)
			new_cell.x = j
			new_cell.y = i
			new_cell.position = Vector2(0.3*new_cell.image_width * new_cell.x, 0.3*new_cell.image_height * new_cell.y)
			add_child(new_cell)
			hexagon_grid[i][j] = new_cell
	# GDScript functions return a single value. To return multiple values,
	# we package them into an Array or Dictionary.
	return [hexagon_grid, no_rows, d_width, no_cells]


func place_mines(no_mines: int, grid: Array, size: int):
	var indexes : Array
	for mine in range(no_mines):
		var location = null
		while (location == null) or (location in indexes):
			location = randi_range(0, size - 1)
		indexes.append(location)
	
	for mine in indexes:
		grid[mine].value = "M"
	
	
	return indexes
		
func count_mines(grid: Array):
	var y = 0
	var search_area = null
	var mine_count = 0
	for row in grid:
		if y < height - 1:
			search_area = top_search
		elif y == height - 1:
			search_area = mid_search
		else:
			search_area = bot_search
		for cell in row:
			if cell.value != "M":
				mine_count = 0
				for mod in search_area:
					var y_mod = mod[0] + cell.y
					var x_mod = mod[1] + cell.x
					if y_mod >= 0 and x_mod >= 0:
						if y_mod <= grid.size() - 1:
							if x_mod <= grid[y_mod].size() - 1:
								if grid[y_mod][x_mod].value == "M":
									mine_count += 1
				cell.value = str(mine_count)
		y += 1
	pass

func layout_cells(grid: Array):
	var i = 0
	for row in grid:
		var offset = width - row.size() 
		for cell in row:
			cell.position[0] += offset * 0.15 * cell.image_width
			cell.position[1] -= 0.09 * i * cell.image_width
		i += 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var hex = hexagon_generate(top_row_size)
	var honey_comb = hex[0]
	var flat_honey_comb = []
	for row in honey_comb:
		for cell in row:
			flat_honey_comb.append(cell)
	height = hex[1]
	width = hex[2]
	num_cells = hex[3]
	var mine_index = place_mines(mine_no, flat_honey_comb, num_cells)
	count_mines(honey_comb)
	layout_cells(honey_comb)
	grid = honey_comb

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass

func flood_fill(cell):
	if cell.value == "0" and not cell.searched:
		cell.searched = true
		var search_area
		if cell.y < height - 1:
			search_area = top_search
		elif cell.y == height - 1:
			search_area = mid_search
		else:
			search_area = bot_search
		for mod in search_area:
			var y_mod = mod[0] + cell.y
			var x_mod = mod[1] + cell.x
			if y_mod >= 0 and x_mod >= 0:
				if y_mod <= grid.size() - 1:
					if x_mod <= grid[y_mod].size() - 1: 
						var surrounding_cell = grid[y_mod][x_mod]
						if not surrounding_cell.ignore:
							flood_fill(surrounding_cell)
	cell.get_node("AnimatedSprite2D").animation = "open"
	cell.get_node("ConnectedMines").show()

func _on_honeycomb_cell_zero(cell: Variant) -> void:
	flood_fill(cell)
