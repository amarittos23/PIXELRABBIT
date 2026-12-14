extends Control
class_name TetrisBoardView

## Image-based Tetris renderer. The board model always uses integer grid cells;
## this view maps each logical cell to the exact measured rectangle in the chapter art.

const BLOCK_TEXTURES := {
	"I": preload("res://assets/blocks/block_I_cyan.png"),
	"J": preload("res://assets/blocks/block_J_blue.png"),
	"L": preload("res://assets/blocks/block_L_orange.png"),
	"O": preload("res://assets/blocks/block_O_gold.png"),
	"S": preload("res://assets/blocks/block_S_green.png"),
	"T": preload("res://assets/blocks/block_T_purple.png"),
	"Z": preload("res://assets/blocks/block_Z_red.png"),
}

static func texture_for_piece(piece: String) -> Texture2D:
	return BLOCK_TEXTURES.get(piece, BLOCK_TEXTURES["I"]) as Texture2D


## Render a HOLD/NEXT preview with the same one-cell gem texture used by the board.
## The whole shape is centered and fitted within the supplied box.
static func render_piece_preview(container: Control, piece_type: String, max_cell_size: float = 16.0) -> void:
	if not is_instance_valid(container):
		return
	container.clip_contents = true
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
	if piece_type == "" or not TetrisBoard.SHAPES.has(piece_type):
		return

	var cells: Array = TetrisBoard.SHAPES[piece_type]
	var min_x := 999
	var max_x := -999
	var min_y := 999
	var max_y := -999
	for cell: Vector2i in cells:
		min_x = mini(min_x, cell.x)
		max_x = maxi(max_x, cell.x)
		min_y = mini(min_y, cell.y)
		max_y = maxi(max_y, cell.y)

	var shape_width := max_x - min_x + 1
	var shape_height := max_y - min_y + 1
	var available := container.size
	if available.x <= 2.0 or available.y <= 2.0:
		return

	var padding := minf(3.0, minf(available.x, available.y) * 0.08)
	var fit_width := maxf(1.0, available.x - padding * 2.0)
	var fit_height := maxf(1.0, available.y - padding * 2.0)
	var fit_cell := minf(fit_width / float(shape_width), fit_height / float(shape_height))
	var cell_size := maxf(1.0, minf(floorf(fit_cell), max_cell_size))
	var total_width := shape_width * cell_size
	var total_height := shape_height * cell_size
	var origin := Vector2((available.x - total_width) * 0.5, (available.y - total_height) * 0.5)
	var texture := texture_for_piece(piece_type)

	for cell: Vector2i in cells:
		var gem := TextureRect.new()
		gem.texture = texture
		gem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gem.stretch_mode = TextureRect.STRETCH_SCALE
		gem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gem.position = origin + Vector2((cell.x - min_x) * cell_size, (cell.y - min_y) * cell_size)
		gem.size = Vector2(cell_size, cell_size)
		container.add_child(gem)


var model: TetrisBoard

# Backward-compatible square cell property used by older tests/tutorial code.
var cell_size: float = 24.0:
	set(value):
		cell_size = maxf(1.0, value)
		cell_dimensions = Vector2(cell_size, cell_size)

# The chapter grid art may use slightly rectangular cells. This Vector2 maps
# each logical cell to the measured grid cell width/height so every image fills it.
var cell_dimensions: Vector2 = Vector2(24.0, 24.0):
	set(value):
		cell_dimensions = Vector2(maxf(1.0, value.x), maxf(1.0, value.y))
		_layout_cells()

var show_ghost: bool = true
var locked_nodes: Array[TextureRect] = []
var active_nodes: Array[TextureRect] = []
var ghost_nodes: Array[TextureRect] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	for y in range(TetrisBoard.HEIGHT):
		for x in range(TetrisBoard.WIDTH):
			var cell := _new_cell()
			add_child(cell)
			locked_nodes.append(cell)
	for _i in range(4):
		var active := _new_cell()
		add_child(active)
		active_nodes.append(active)
	for _i in range(4):
		var ghost := _new_cell()
		ghost.modulate = Color(1.0, 1.0, 1.0, 0.22)
		add_child(ghost)
		ghost_nodes.append(ghost)
	_layout_cells()
	refresh()


func set_model(value: TetrisBoard) -> void:
	model = value
	refresh()


func _cell_rect(grid_x: int, grid_y: int) -> Rect2:
	# Round each edge independently. Fractional cell sizes are distributed
	# across the row/column without leaving hairline gaps or exceeding the grid.
	var left := roundi(float(grid_x) * cell_dimensions.x)
	var right := roundi(float(grid_x + 1) * cell_dimensions.x)
	var top := roundi(float(grid_y) * cell_dimensions.y)
	var bottom := roundi(float(grid_y + 1) * cell_dimensions.y)
	return Rect2(Vector2(left, top), Vector2(right - left, bottom - top))


func _place_cell(node: TextureRect, grid_x: int, grid_y: int) -> void:
	var rect := _cell_rect(grid_x, grid_y)
	node.position = rect.position
	node.size = rect.size


func _layout_cells() -> void:
	if locked_nodes.is_empty():
		return
	custom_minimum_size = Vector2(
		roundf(cell_dimensions.x * TetrisBoard.WIDTH),
		roundf(cell_dimensions.y * TetrisBoard.HEIGHT)
	)
	size = custom_minimum_size
	for y in range(TetrisBoard.HEIGHT):
		for x in range(TetrisBoard.WIDTH):
			var node: TextureRect = locked_nodes[y * TetrisBoard.WIDTH + x]
			_place_cell(node, x, y)
	for node in active_nodes + ghost_nodes:
		node.size = Vector2(cell_dimensions.x, cell_dimensions.y)


func refresh() -> void:
	if model == null or locked_nodes.is_empty():
		return
	for y in range(TetrisBoard.HEIGHT):
		for x in range(TetrisBoard.WIDTH):
			var value := str(model.grid[y][x])
			var node: TextureRect = locked_nodes[y * TetrisBoard.WIDTH + x]
			node.visible = value != ""
			if value != "":
				node.texture = _texture_for_value(value)
				node.modulate = Color.WHITE
	for node in active_nodes:
		node.visible = false
	for node in ghost_nodes:
		node.visible = false
	if model.active_type == "" or model.overflow:
		return

	var texture: Texture2D = texture_for_piece(model.active_type)
	if show_ghost:
		var ghost_origin := model.get_ghost_origin()
		var ghost_cells := model.get_active_cells()
		if ghost_origin != model.origin:
			for i in range(mini(ghost_cells.size(), ghost_nodes.size())):
				var point: Vector2i = ghost_origin + ghost_cells[i]
				if point.y < 0 or point.y >= TetrisBoard.HEIGHT or point.x < 0 or point.x >= TetrisBoard.WIDTH:
					continue
				var node: TextureRect = ghost_nodes[i]
				_place_cell(node, point.x, point.y)
				node.texture = texture
				node.visible = true

	var active_cells := model.get_active_cells()
	for i in range(mini(active_cells.size(), active_nodes.size())):
		var point: Vector2i = model.origin + active_cells[i]
		if point.y < 0 or point.y >= TetrisBoard.HEIGHT or point.x < 0 or point.x >= TetrisBoard.WIDTH:
			continue
		var node: TextureRect = active_nodes[i]
		_place_cell(node, point.x, point.y)
		node.texture = texture
		node.modulate = Color.WHITE
		node.visible = true


func _texture_for_value(value: String) -> Texture2D:
	return texture_for_piece(TetrisBoard.base_type(value))


func _new_cell() -> TextureRect:
	var node := TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_SCALE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.visible = false
	return node
