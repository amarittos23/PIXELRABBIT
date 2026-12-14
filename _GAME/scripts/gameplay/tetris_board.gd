extends RefCounted
class_name TetrisBoard

const WIDTH := 10
const HEIGHT := 20
const GRAVITY_INTERVAL := 0.72
const LOCK_DELAY := 0.45
## Shape colors match the supplied seven-piece reference image.
## Each tetromino keeps its own color for active, ghost, held and locked views.
const COLORS: Array[String] = ["cyan", "blue", "orange", "gold", "green", "purple", "red"]
const COLOR_INDEX_BY_PIECE := {"I": 0, "J": 1, "L": 2, "O": 3, "S": 4, "T": 5, "Z": 6}

static func color_index_for_piece(piece: String) -> int:
	return int(COLOR_INDEX_BY_PIECE.get(piece, 0))
const SHAPES := {
	"I": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)],
	"O": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1)],
	"T": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	"S": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	"Z": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
	"J": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	"L": [Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
}

var grid: Array = []
var active_type := ""
var active_color := 0 ## index into COLORS, fixed by the spawned tetromino shape
var rotation := 0
var origin := Vector2i(3, 0)
var next_queue: Array[String] = []
var next_colors: Array[int] = []
var bag: Array[String] = []
var held_type := ""
var held_color := -1
var can_hold := true
var gravity_clock := 0.0
var lock_clock := 0.0
var overflow := false
var rng := RandomNumberGenerator.new()

func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	reset()

func reset() -> void:
	grid.clear()
	for y in range(HEIGHT):
		var row: Array[String] = []
		for x in range(WIDTH):
			row.append("")
		grid.append(row)
	next_queue.clear()
	next_colors.clear()
	bag.clear()
	held_type = ""
	held_color = -1
	can_hold = true
	gravity_clock = 0.0
	lock_clock = 0.0
	overflow = false
	for i in range(5):
		var piece := _pull_piece()
		next_queue.append(piece)
		next_colors.append(color_index_for_piece(piece))
	_spawn_piece()

func _refill_bag() -> void:
	bag = ["I", "O", "T", "S", "Z", "J", "L"]
	# Seeded Fisher–Yates keeps the independent board randomizers reproducible.
	for index in range(bag.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var temporary: String = bag[index]
		bag[index] = bag[swap_index]
		bag[swap_index] = temporary

func _pull_piece() -> String:
	if bag.is_empty():
		_refill_bag()
	return bag.pop_back()

func _take_next() -> Array:
	if next_queue.is_empty():
		var piece := _pull_piece()
		next_queue.append(piece)
		next_colors.append(color_index_for_piece(piece))
	var result: String = next_queue.pop_front()
	var result_color: int = next_colors.pop_front()
	var following_piece := _pull_piece()
	next_queue.append(following_piece)
	next_colors.append(color_index_for_piece(following_piece))
	return [result, result_color]

## Next piece info for previews: {"type": String, "color": int}.
func get_next_info() -> Dictionary:
	if next_queue.is_empty():
		return {}
	return {"type": next_queue[0], "color": next_colors[0]}

func _spawn_piece() -> bool:
	var taken := _take_next()
	active_type = str(taken[0])
	active_color = color_index_for_piece(active_type)
	rotation = 0
	origin = Vector2i(3, 0)
	gravity_clock = 0.0
	lock_clock = 0.0
	can_hold = true
	overflow = _collides(grid, _cells(active_type, rotation), origin)
	return not overflow

func get_active_cells() -> Array[Vector2i]:
	return _cells(active_type, rotation)

## Type part of a stored grid value ("I:3" -> "I", plain kinds unchanged).
static func base_type(value: String) -> String:
	return value.get_slice(":", 0)

## Color index of a stored grid value, or -1 when it carries no color.
static func color_of(value: String) -> int:
	if value.contains(":"):
		return clampi(int(value.get_slice(":", 1)), 0, COLORS.size() - 1)
	return -1

## Where the active piece would land (ghost / tutorial helper).
func get_ghost_origin() -> Vector2i:
	var result := origin
	var cells := _cells(active_type, rotation)
	while not _collides(grid, cells, result + Vector2i.DOWN):
		result += Vector2i.DOWN
	return result

func _cells(piece: String, rot: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not SHAPES.has(piece):
		return result
	for cell in SHAPES[piece]:
		result.append(cell)
	for i in range(posmod(rot, 4)):
		var rotated: Array[Vector2i] = []
		for cell in result:
			rotated.append(Vector2i(-cell.y, cell.x))
		result = rotated
	var min_x := 999
	var min_y := 999
	for cell in result:
		min_x = mini(min_x, cell.x)
		min_y = mini(min_y, cell.y)
	for i in range(result.size()):
		result[i] -= Vector2i(min_x, min_y)
	return result

func _collides(board: Array, cells: Array[Vector2i], at: Vector2i) -> bool:
	for cell in cells:
		var point := at + cell
		if point.x < 0 or point.x >= WIDTH or point.y >= HEIGHT:
			return true
		if point.y >= 0 and str(board[point.y][point.x]) != "":
			return true
	return false

func move(dx: int, dy: int) -> bool:
	if overflow or active_type == "":
		return false
	var candidate := origin + Vector2i(dx, dy)
	if _collides(grid, _cells(active_type, rotation), candidate):
		return false
	origin = candidate
	if dy > 0:
		lock_clock = 0.0
	return true

func rotate_piece() -> bool:
	if overflow or active_type == "":
		return false
	var next_rotation := (rotation + 1) % 4
	var offsets := [0, -1, 1, -2, 2]
	for dx in offsets:
		var candidate := origin + Vector2i(dx, 0)
		if not _collides(grid, _cells(active_type, next_rotation), candidate):
			origin = candidate
			rotation = next_rotation
			return true
	return false

func tick(delta: float, gravity_multiplier: float = 1.0) -> Dictionary:
	if overflow:
		return {"lines":0, "overflow":true}
	gravity_clock += delta
	var interval := GRAVITY_INTERVAL / maxf(0.1, gravity_multiplier)
	if gravity_clock >= interval:
		gravity_clock = fmod(gravity_clock, interval)
		move(0, 1)
	if _collides(grid, _cells(active_type, rotation), origin + Vector2i.DOWN):
		lock_clock += delta
		if lock_clock >= LOCK_DELAY:
			return _lock_and_spawn()
	else:
		lock_clock = 0.0
	return {"lines":0, "overflow":false}

func soft_drop() -> bool:
	return move(0, 1)

func hard_drop() -> Dictionary:
	if overflow:
		return {"lines":0, "overflow":true}
	while move(0, 1):
		pass
	return _lock_and_spawn()

func hold_piece() -> bool:
	if not can_hold or overflow:
		return false
	var previous := held_type
	var previous_color := held_color
	held_type = active_type
	held_color = active_color
	if previous == "":
		_spawn_piece()
	else:
		active_type = previous
		active_color = previous_color
		rotation = 0
		origin = Vector2i(3, 0)
		gravity_clock = 0.0
		lock_clock = 0.0
		overflow = _collides(grid, _cells(active_type, rotation), origin)
	can_hold = false
	return not overflow

func _lock_and_spawn() -> Dictionary:
	for cell in _cells(active_type, rotation):
		var point := origin + cell
		if point.y < 0:
			overflow = true
			return {"lines":0, "overflow":true}
		if point.y < HEIGHT and point.x >= 0 and point.x < WIDTH:
			grid[point.y][point.x] = "%s:%d" % [active_type, active_color]
	var cleared := _clear_lines()
	var spawned := _spawn_piece()
	return {"lines":cleared, "overflow":not spawned}

func _clear_lines() -> int:
	var kept: Array = []
	var cleared := 0
	for row in grid:
		var full := true
		for value in row:
			if str(value) == "":
				full = false
				break
		if full:
			cleared += 1
		else:
			kept.append(row)
	while kept.size() < HEIGHT:
		var new_row: Array[String] = []
		for x in range(WIDTH):
			new_row.append("")
		kept.push_front(new_row)
	grid = kept
	return cleared

func best_ai_placement(mistake_chance: float = 0.0) -> Dictionary:
	var best := {"x": origin.x, "rotation": 0, "cost": INF, "valid": false}
	var candidates: Array[Dictionary] = []
	for rot in range(4):
		var cells := _cells(active_type, rot)
		for x in range(-2, WIDTH):
			var landing := _find_landing(grid, cells, Vector2i(x, 0))
			if landing.y < 0 or _collides(grid, cells, landing):
				continue
			var sim := _simulate_place(grid, cells, landing)
			if sim.is_empty():
				continue
			var cost := _evaluate(sim["grid"], int(sim["lines"]))
			candidates.append({"x": x, "rotation": rot, "cost": cost, "valid": true})
			if cost < float(best["cost"]):
				best = {"x":x, "rotation":rot, "cost":cost, "valid":true}
	# Lower chapters are sloppier: sometimes take a random legal placement.
	if mistake_chance > 0.0 and not candidates.is_empty() and rng.randf() < mistake_chance:
		return candidates[rng.randi_range(0, candidates.size() - 1)]
	return best

func _find_landing(board: Array, cells: Array[Vector2i], at: Vector2i) -> Vector2i:
	if _collides(board, cells, at):
		return Vector2i(-1, -1)
	var y := at.y
	while not _collides(board, cells, Vector2i(at.x, y + 1)):
		y += 1
	for cell in cells:
		if y + cell.y < 0:
			return Vector2i(-1, -1)
	return Vector2i(at.x, y)

func _simulate_place(board: Array, cells: Array[Vector2i], at: Vector2i) -> Dictionary:
	var sim: Array = board.duplicate(true)
	for cell in cells:
		var point := at + cell
		if point.x < 0 or point.x >= WIDTH or point.y < 0 or point.y >= HEIGHT:
			return {}
		if str(sim[point.y][point.x]) != "":
			return {}
		sim[point.y][point.x] = "AI"
	var kept: Array = []
	var lines := 0
	for row in sim:
		var full := true
		for value in row:
			if str(value) == "":
				full = false
				break
		if full:
			lines += 1
		else:
			kept.append(row)
	while kept.size() < HEIGHT:
		var empty: Array[String] = []
		for x in range(WIDTH): empty.append("")
		kept.push_front(empty)
	return {"grid":kept, "lines":lines}

func _evaluate(board: Array, lines: int) -> float:
	var heights: Array[int] = []
	var holes := 0
	var aggregate := 0
	for x in range(WIDTH):
		var top := HEIGHT
		for y in range(HEIGHT):
			if str(board[y][x]) != "":
				top = y
				break
		var h := HEIGHT - top if top < HEIGHT else 0
		heights.append(h)
		aggregate += h
		if top < HEIGHT:
			for y in range(top + 1, HEIGHT):
				if str(board[y][x]) == "": holes += 1
	var bump := 0
	for x in range(WIDTH - 1): bump += absi(heights[x] - heights[x + 1])
	return float(aggregate) * 0.5 + float(holes) * 8.0 + float(bump) * 0.35 - float(lines) * 16.0

func apply_ai_plan(plan: Dictionary) -> Dictionary:
	if not bool(plan.get("valid", false)):
		overflow = true
		return {"lines":0, "overflow":true}
	var target_rotation := int(plan.get("rotation", 0)) % 4
	var target_x := int(plan.get("x", origin.x))
	var target_cells := _cells(active_type, target_rotation)
	var target_origin := Vector2i(target_x, 0)
	# The planner evaluates a legal spawn-column/rotation pair and its exact
	# landing. Apply that verified pair atomically so the bot never deviates
	# from its own chosen placement due to a failed intermediate wall kick.
	if _collides(grid, target_cells, target_origin):
		overflow = true
		return {"lines":0, "overflow":true}
	rotation = target_rotation
	origin = target_origin
	return hard_drop()
