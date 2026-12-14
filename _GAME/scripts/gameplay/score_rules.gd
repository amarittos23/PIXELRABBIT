extends RefCounted
class_name PixelScoreRules

## Line-clear scoring (owner spec):
## Single 80, Double 160, Triple 200, Tetris (4 lines) 400.
const SCORE_TABLE := {
	1: 80,
	2: 160,
	3: 200,
	4: 400,
}

static func score_for_lines(lines: int) -> int:
	return int(SCORE_TABLE.get(clampi(lines, 0, 4), 0))

static func timeout_result(player_score: int, opponent_score: int) -> String:
	if player_score > opponent_score:
		return "victory"
	if player_score < opponent_score:
		return "defeat"
	return "draw"

static func player_reached_target(score: int, target: int) -> bool:
	return score >= target
