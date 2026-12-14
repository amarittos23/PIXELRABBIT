extends Control
class_name BattleGridFrame

## Fully code-drawn Battle Arena frame.
## All chapters use the Chapter 1 reference geometry. Only the palette and
## decorative accents change between environments. No frame image is required.

const PANEL_SIZE := Vector2(335.0, 414.0)
const GRID_RECT := Rect2(0.196, 0.112, 0.608, 0.790)
const HOLD_RECT := Rect2(0.018, 0.162, 0.120, 0.058)
const NEXT_RECT := Rect2(0.862, 0.162, 0.122, 0.058)

const THEMES: Array[Dictionary] = [
	{ # Chapter 1 - Whispering Woods
		"dark": Color("302016"), "frame": Color("8b542d"),
		"light": Color("d49a54"), "accent": Color("76a94d"),
		"leaf": Color("91c65c"), "grid": Color(0.025, 0.12, 0.15, 0.24),
		"line": Color(0.30, 0.72, 0.70, 0.22), "text": Color("ffe0a0")
	},
	{ # Chapter 2 - Hollow Cave
		"dark": Color("172a36"), "frame": Color("526b79"),
		"light": Color("a6c0cb"), "accent": Color("50b8d0"),
		"leaf": Color("91d9e5"), "grid": Color(0.015, 0.10, 0.16, 0.25),
		"line": Color(0.36, 0.78, 0.90, 0.20), "text": Color("d7f3ff")
	},
	{ # Chapter 3 - Forgotten Village
		"dark": Color("26251a"), "frame": Color("75613a"),
		"light": Color("c2a66a"), "accent": Color("79934a"),
		"leaf": Color("b0c96a"), "grid": Color(0.035, 0.11, 0.08, 0.24),
		"line": Color(0.52, 0.72, 0.48, 0.20), "text": Color("f2dfa6")
	},
	{ # Chapter 4 - Frostfall Shrine
		"dark": Color("263b50"), "frame": Color("7795ad"),
		"light": Color("d2efff"), "accent": Color("8bd5f0"),
		"leaf": Color("c6f1ff"), "grid": Color(0.04, 0.13, 0.21, 0.23),
		"line": Color(0.55, 0.82, 1.0, 0.23), "text": Color("e7f8ff")
	},
	{ # Chapter 5 - Dark Keep
		"dark": Color("24191d"), "frame": Color("554148"),
		"light": Color("b07869"), "accent": Color("b84d50"),
		"leaf": Color("df7770"), "grid": Color(0.10, 0.035, 0.055, 0.24),
		"line": Color(0.80, 0.34, 0.36, 0.20), "text": Color("ffe0d4")
	}
]

var chapter_index: int = 1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = PANEL_SIZE
	queue_redraw()


func configure_for_chapter(value: int) -> void:
	chapter_index = clampi(value, 1, 5)
	custom_minimum_size = PANEL_SIZE
	size = PANEL_SIZE
	queue_redraw()


func _scaled_rect(rect: Rect2) -> Rect2:
	return Rect2(
		Vector2(size.x * rect.position.x, size.y * rect.position.y),
		Vector2(size.x * rect.size.x, size.y * rect.size.y)
	)


func _draw() -> void:
	var palette: Dictionary = THEMES[chapter_index - 1]
	var grid: Rect2 = _scaled_rect(GRID_RECT)
	var hold: Rect2 = _scaled_rect(HOLD_RECT)
	var next: Rect2 = _scaled_rect(NEXT_RECT)

	# Lightly tinted, transparent playfield. The environment remains visible;
	# there is intentionally no solid black board background.
	draw_rect(grid, palette["grid"], true)
	for column: int in range(TetrisBoard.WIDTH + 1):
		var x: float = grid.position.x + grid.size.x * float(column) / float(TetrisBoard.WIDTH)
		draw_line(Vector2(x, grid.position.y), Vector2(x, grid.end.y), palette["line"], 1.0)
	for row: int in range(TetrisBoard.HEIGHT + 1):
		var y: float = grid.position.y + grid.size.y * float(row) / float(TetrisBoard.HEIGHT)
		draw_line(Vector2(grid.position.x, y), Vector2(grid.end.x, y), palette["line"], 1.0)

	# Thick rails match the same exact Chapter 1 opening on all five chapters.
	var rail: float = 7.0
	var top: Rect2 = Rect2(grid.position - Vector2(rail, rail), Vector2(grid.size.x + rail * 2.0, rail))
	var bottom: Rect2 = Rect2(Vector2(grid.position.x - rail, grid.end.y), Vector2(grid.size.x + rail * 2.0, rail))
	var left: Rect2 = Rect2(Vector2(grid.position.x - rail, grid.position.y), Vector2(rail, grid.size.y))
	var right: Rect2 = Rect2(Vector2(grid.end.x, grid.position.y), Vector2(rail, grid.size.y))
	for rail_rect: Rect2 in [top, bottom, left, right]:
		draw_rect(rail_rect, palette["dark"], true)
		draw_rect(rail_rect.grow(-1.5), palette["frame"], true)
		draw_rect(rail_rect, palette["light"], false, 1.2)

	# Inner and outer outlines keep the playfield edge crisp.
	draw_rect(grid.grow(1.0), palette["dark"], false, 2.0)
	draw_rect(grid.grow(-1.0), palette["light"], false, 1.0)

	# Four corner rivets / stones.
	var corners: Array[Vector2] = [
		grid.position - Vector2(3.0, 3.0),
		Vector2(grid.end.x + 3.0, grid.position.y - 3.0),
		Vector2(grid.position.x - 3.0, grid.end.y + 3.0),
		grid.end + Vector2(3.0, 3.0)
	]
	for corner: Vector2 in corners:
		draw_circle(corner, 2.4, palette["dark"])
		draw_circle(corner - Vector2(0.5, 0.5), 1.0, palette["light"])

	# Chapter-specific decorative accents along the same standardized rails.
	match chapter_index:
		1, 3:
			_draw_vines(grid, palette)
		2:
			_draw_cave_crystals(grid, palette)
		4:
			_draw_ice_crystals(grid, palette)
		5:
			_draw_iron_studs(grid, palette)

	# HOLD and NEXT frames. Preview Controls sit inside these same rectangles.
	_draw_preview_box(hold, "HOLD", palette)
	_draw_preview_box(next, "NEXT", palette)


func _draw_preview_box(inner: Rect2, caption: String, palette: Dictionary) -> void:
	var outer: Rect2 = inner.grow(3.0)
	draw_rect(outer, palette["dark"], true)
	draw_rect(outer.grow(-1.5), palette["frame"], true)
	draw_rect(inner, palette["grid"], true)
	draw_rect(outer, palette["light"], false, 1.0)
	var font: Font = ThemeDB.fallback_font
	if font != null:
		draw_string(
			font,
			Vector2(outer.position.x, outer.position.y - 2.0),
			caption,
			HORIZONTAL_ALIGNMENT_CENTER,
			outer.size.x,
			8,
			palette["text"]
		)


func _draw_vines(grid: Rect2, palette: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var rail_x: float = grid.position.x - 5.0 if side < 0.0 else grid.end.x + 5.0
		var previous: Vector2 = Vector2(rail_x, grid.position.y + 5.0)
		for segment: int in range(1, 15):
			var y: float = grid.position.y + grid.size.y * float(segment) / 15.0
			var x: float = rail_x + sin(float(segment) * 1.7) * 3.0 * side
			var current: Vector2 = Vector2(x, y)
			draw_line(previous, current, palette["accent"], 2.0)
			if segment % 3 == 0:
				var leaf_side: float = -1.0 if segment % 2 == 0 else 1.0
				var leaf_center: Vector2 = current + Vector2(leaf_side * 3.5, -1.0)
				var leaf: PackedVector2Array = PackedVector2Array([
					leaf_center,
					leaf_center + Vector2(leaf_side * 5.0, -3.0),
					leaf_center + Vector2(leaf_side * 4.0, 3.0)
				])
				draw_colored_polygon(leaf, palette["leaf"])
			previous = current


func _draw_cave_crystals(grid: Rect2, palette: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = grid.position.x - 7.0 if side < 0.0 else grid.end.x + 7.0
		for i: int in range(4):
			var y: float = grid.position.y + 30.0 + float(i) * 75.0
			var points: PackedVector2Array = PackedVector2Array([
				Vector2(x, y - 7.0),
				Vector2(x + side * 5.0, y),
				Vector2(x, y + 9.0),
				Vector2(x - side * 3.0, y + 2.0)
			])
			draw_colored_polygon(points, palette["accent"])
			draw_line(Vector2(x, y - 5.0), Vector2(x, y + 6.0), palette["light"], 1.0)


func _draw_ice_crystals(grid: Rect2, palette: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = grid.position.x - 7.0 if side < 0.0 else grid.end.x + 7.0
		for i: int in range(3):
			var y: float = grid.position.y + 45.0 + float(i) * 105.0
			var crystal: PackedVector2Array = PackedVector2Array([
				Vector2(x, y - 9.0),
				Vector2(x + side * 4.0, y),
				Vector2(x, y + 10.0),
				Vector2(x - side * 4.0, y)
			])
			draw_colored_polygon(crystal, palette["accent"])
			draw_line(Vector2(x, y - 6.0), Vector2(x, y + 6.0), palette["light"], 1.0)


func _draw_iron_studs(grid: Rect2, palette: Dictionary) -> void:
	for x: float in [grid.position.x - 4.0, grid.end.x + 4.0]:
		for y: float in [grid.position.y + 8.0, grid.position.y + grid.size.y * 0.5, grid.end.y - 8.0]:
			draw_circle(Vector2(x, y), 2.7, palette["dark"])
			draw_circle(Vector2(x - 0.5, y - 0.5), 1.1, palette["light"])
