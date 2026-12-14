extends SceneTree

const TetrisBoardScript = preload("res://scripts/gameplay/tetris_board.gd")
const ScoreRulesScript = preload("res://scripts/gameplay/score_rules.gd")
const BoardViewScript = preload("res://scripts/gameplay/board_view.gd")
const ItemCatalogScript = preload("res://scripts/core/item_catalog.gd")
const ChapterDataScript = preload("res://scripts/core/chapter_data.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var board := TetrisBoardScript.new(731)
    assert(board.grid.size() == TetrisBoardScript.HEIGHT, "Board height should be 20 rows")
    assert(board.grid[0].size() == TetrisBoardScript.WIDTH, "Board width should be 10 columns")
    assert(board.next_queue.size() == 5, "NEXT queue should be prefilled")
    assert(board.active_type in TetrisBoardScript.SHAPES.keys(), "Active tetromino must be one of seven pieces")
    assert(board.active_color == TetrisBoardScript.color_index_for_piece(board.active_type), "A piece must keep its reference-image color")
    var expected_colors := {"I":0, "J":1, "L":2, "O":3, "S":4, "T":5, "Z":6}
    for piece in expected_colors:
        assert(TetrisBoardScript.color_index_for_piece(piece) == expected_colors[piece], "Tetromino color mapping must match the reference image")
        assert(BoardViewScript.texture_for_piece(piece) != null, "Every tetromino must have a single-cell image texture")

    # Repeated movement must stop at both walls without any cell leaving the grid.
    var wall_board := TetrisBoardScript.new(731)
    while wall_board.move(-1, 0):
        pass
    for cell in wall_board.get_active_cells():
        assert(wall_board.origin.x + cell.x >= 0, "Active tetromino must remain inside the left wall")
    while wall_board.move(1, 0):
        pass
    for cell in wall_board.get_active_cells():
        assert(wall_board.origin.x + cell.x < TetrisBoardScript.WIDTH, "Active tetromino must remain inside the right wall")

    # A shuffled seven-bag must contain each tetromino exactly once.
    board._refill_bag()
    var pieces: Array = board.bag.duplicate()
    pieces.sort()
    assert(pieces == ["I", "J", "L", "O", "S", "T", "Z"], "Seven-bag must contain all seven unique shapes")

    # Independent boards must not share grid rows or active-piece state.
    var opponent := TetrisBoardScript.new(199)
    var opponent_origin := opponent.origin
    board.move(1, 0)
    assert(opponent.origin == opponent_origin, "Player movement must not move opponent board")
    board.grid[0][0] = "I"
    assert(str(opponent.grid[0][0]) == "", "Mutating the player grid must not mutate the opponent grid")

    # AI must find a legal placement on an empty board and lock it.
    var ai_plan: Dictionary = opponent.best_ai_placement()
    assert(bool(ai_plan.get("valid", false)), "AI should find a legal opening placement")
    var ai_result: Dictionary = opponent.apply_ai_plan(ai_plan)
    assert(not bool(ai_result.get("overflow", true)), "AI opening placement should not overflow")


    # A falling piece's ghost must reach the bottom playable row, and hard drop
    # must lock its cells against that row instead of leaving them suspended.
    var falling_board := TetrisBoardScript.new(887)
    var spawn_y: int = falling_board.origin.y
    for _step in range(3):
        falling_board.tick(TetrisBoardScript.GRAVITY_INTERVAL, 1.0)
    assert(falling_board.origin.y > spawn_y, "Normal gravity must move the active piece down from the top spawn row")
    var ghost_origin: Vector2i = falling_board.get_ghost_origin()
    var lowest_cell_y := -1
    for cell: Vector2i in falling_board.get_active_cells():
        lowest_cell_y = maxi(lowest_cell_y, ghost_origin.y + cell.y)
    assert(lowest_cell_y == TetrisBoardScript.HEIGHT - 1, "Ghost landing must reach the last row of the Tetris grid")
    var landing_result: Dictionary = falling_board.hard_drop()
    assert(not bool(landing_result.get("overflow", true)), "Hard drop at the ghost landing must not overflow")
    var bottom_has_piece := false
    for value in falling_board.grid[TetrisBoardScript.HEIGHT - 1]:
        if str(value) != "":
            bottom_has_piece = true
            break
    assert(bottom_has_piece, "Hard-dropped tetromino must lock on the bottom row")
    var locked_count := 0
    for row in falling_board.grid:
        for value in row:
            if str(value) != "":
                locked_count += 1
    assert(locked_count == 4, "A locked tetromino must occupy exactly four unique grid cells")

    # HOLD/NEXT previews must size every gem within the available preview box.
    var preview_box := Control.new()
    preview_box.size = Vector2(32.0, 40.0)
    root.add_child(preview_box)
    for preview_piece in TetrisBoardScript.SHAPES.keys():
        BoardViewScript.render_piece_preview(preview_box, str(preview_piece), 16.0)
        var preview_gems := preview_box.get_children()
        assert(preview_gems.size() == TetrisBoardScript.SHAPES[preview_piece].size(), "Preview should render one gem per tetromino cell")
        for gem in preview_gems:
            var gem_rect := Rect2(gem.position, gem.size)
            assert(gem_rect.position.x >= 0.0 and gem_rect.position.y >= 0.0, "Preview gems must not start outside their box")
            assert(gem_rect.end.x <= preview_box.size.x and gem_rect.end.y <= preview_box.size.y, "Preview gems must fit completely inside HOLD/NEXT boxes")
            assert(is_equal_approx(gem.size.x, gem.size.y), "Each preview gem must remain square")
        # Neighboring preview cells must meet edge-to-edge without gutters.
        var piece_cells: Array = TetrisBoardScript.SHAPES[preview_piece]
        for i in range(piece_cells.size()):
            for j in range(i + 1, piece_cells.size()):
                var logical_a: Vector2i = piece_cells[i]
                var logical_b: Vector2i = piece_cells[j]
                if abs(logical_a.x - logical_b.x) + abs(logical_a.y - logical_b.y) == 1:
                    var gem_a := preview_gems[i] as TextureRect
                    var gem_b := preview_gems[j] as TextureRect
                    if logical_a.x != logical_b.x:
                        var left_gem: TextureRect = gem_a if logical_a.x < logical_b.x else gem_b
                        var right_gem: TextureRect = gem_b if logical_a.x < logical_b.x else gem_a
                        assert(is_equal_approx(left_gem.position.x + left_gem.size.x, right_gem.position.x), "Adjacent preview cells must touch horizontally")
                    else:
                        var top_gem: TextureRect = gem_a if logical_a.y < logical_b.y else gem_b
                        var bottom_gem: TextureRect = gem_b if logical_a.y < logical_b.y else gem_a
                        assert(is_equal_approx(top_gem.position.y + top_gem.size.y, bottom_gem.position.y), "Adjacent preview cells must touch vertically")
    preview_box.queue_free()

    # The live board renderer also fills exactly one square grid cell per gem.
    var rendered_board = BoardViewScript.new()
    rendered_board.set("cell_size", 14.0)
    root.add_child(rendered_board)
    var rendered_cells = rendered_board.get("locked_nodes")
    assert(rendered_cells.size() == TetrisBoardScript.WIDTH * TetrisBoardScript.HEIGHT, "Board renderer must create one visual cell per logical grid cell")
    var first_rendered_cell := rendered_cells[0] as TextureRect
    assert(is_equal_approx(first_rendered_cell.size.x, 14.0), "Board gem width must equal one grid cell")
    assert(is_equal_approx(first_rendered_cell.size.y, 14.0), "Board gem height must equal one grid cell")

    # Rectangular fractional cell dimensions must still meet exactly edge-to-edge.
    rendered_board.set("cell_dimensions", Vector2(13.5, 17.5))
    var top_left := rendered_cells[0] as TextureRect
    var top_right := rendered_cells[1] as TextureRect
    var below := rendered_cells[TetrisBoardScript.WIDTH] as TextureRect
    assert(is_equal_approx(top_left.position.x + top_left.size.x, top_right.position.x), "Board cells must not leave horizontal hairline gaps")
    assert(is_equal_approx(top_left.position.y + top_left.size.y, below.position.y), "Board cells must not leave vertical hairline gaps")
    assert(is_equal_approx(rendered_board.size.x, 135.0), "Ten fractional-width columns must exactly fill the board view")
    assert(is_equal_approx(rendered_board.size.y, 350.0), "Twenty fractional-height rows must exactly fill the board view")
    rendered_board.queue_free()

    # All five chapters have their own panel, measured grid/preview areas and 500-point target step.
    for chapter in range(1, 6):
        assert(ResourceLoader.exists(ChapterDataScript.grid_panel_for(chapter)), "Chapter grid panel is missing")
        assert(ResourceLoader.exists(ChapterDataScript.background_for(chapter)), "Chapter background is missing")
        var panel_layout: Dictionary = ChapterDataScript.layout_for(chapter)
        assert(panel_layout.has("title"), "Chapter panel needs a nameplate layout")
        for region_name in ["grid", "hold", "next"]:
            var region: Rect2 = panel_layout[region_name]
            assert(region.position.x >= 0.0 and region.position.y >= 0.0, "Panel region must begin inside artwork")
            assert(region.end.x <= 1.0 and region.end.y <= 1.0, "Panel region must fit inside artwork")
        assert(not ChapterDataScript.story_for(chapter).is_empty(), "Each chapter needs a story introduction")
        assert(ChapterDataScript.target_for(chapter) == 1500 + (chapter - 1) * 500, "Chapter target score progression mismatch")

    # Rotation, hold, hard drop, line scoring and timeout results.
    assert(board.rotate_piece(), "An empty board should allow a legal rotation")
    assert(board.hold_piece(), "First HOLD should work")
    assert(not board.hold_piece(), "Second HOLD before locking must be rejected")
    var drop_result: Dictionary = board.hard_drop()
    assert(drop_result.has("lines") and drop_result.has("overflow"), "Hard drop must return line and overflow state")
    assert(not bool(drop_result["overflow"]), "An empty board should not overflow on first drop")

    var line_test := TetrisBoardScript.new(17)
    for x in range(TetrisBoardScript.WIDTH):
        line_test.grid[TetrisBoardScript.HEIGHT - 1][x] = "I"
    line_test.grid[TetrisBoardScript.HEIGHT - 2][2] = "T:5"
    assert(line_test._clear_lines() == 1, "Full row should clear exactly once")
    for value in line_test.grid[TetrisBoardScript.HEIGHT - 1]:
        if str(value) != "T:5":
            assert(str(value) == "", "Cleared row should be replaced by an empty row")
    assert(str(line_test.grid[TetrisBoardScript.HEIGHT - 1][2]) == "T:5", "Blocks above a cleared row must fall down by one grid row")

    assert(ScoreRulesScript.score_for_lines(1) == 80, "Single score mismatch")
    assert(ScoreRulesScript.score_for_lines(2) == 160, "Double score mismatch")
    assert(ScoreRulesScript.score_for_lines(3) == 200, "Triple score mismatch")
    assert(ScoreRulesScript.score_for_lines(4) == 400, "Tetris score mismatch")
    assert(ScoreRulesScript.timeout_result(120, 100) == "victory", "Higher player score should win timeout")
    assert(ScoreRulesScript.timeout_result(100, 120) == "defeat", "Higher opponent score should win timeout")
    assert(ScoreRulesScript.timeout_result(100, 100) == "draw", "Equal timeout score should draw")
    assert(ScoreRulesScript.player_reached_target(1500, 1500), "Target must be inclusive")
    assert(not ScoreRulesScript.player_reached_target(1499, 1500), "Target must not trigger early")

    # Every named shop item must have a shared, data-driven battle definition.
    var required_items := ["curse_potion", "smoke_bomb", "ice_trap", "guardian_shield", "focus_potion", "lucky_clover"]
    for item_id in required_items:
        var definition: Dictionary = ItemCatalogScript.get_by_id(item_id)
        assert(not definition.is_empty(), "Item catalogue missing %s" % item_id)
        assert(definition.has("cooldown"), "%s requires a cooldown" % item_id)
        assert(definition.has("effect"), "%s requires an effect" % item_id)
        assert(definition.has("stack_mode"), "%s requires a stack mode" % item_id)
    assert(str(ItemCatalogScript.get_by_id("curse_potion").get("stack_mode", "")) == "add_capped", "Curse Potion must increment its affected-clear counter")
    assert(int(ItemCatalogScript.get_by_id("curse_potion").get("affected_clears", 0)) == 2, "Curse Potion must affect the next two clears")

    print("PIXELRABBIT LOGIC SMOKE TEST PASSED")
    quit(0)
