extends RefCounted
class_name ChapterData

## Single source of truth for chapter presentation + difficulty.
## Target score increases by 500 every chapter (1500 base).
## Battle duration is 3 minutes (180s) for every chapter.

const BATTLE_TIME := 180.0
const BASE_TARGET := 1500
const TARGET_STEP := 500

const NAMES: Array[String] = [
	"Whispering Woods",
	"Hollow Cave",
	"Forgotten Village",
	"Frostfall Shrine",
	"Dark Keep",
]

const ENEMIES: Array[String] = [
	"Moss Slime",
	"Cave Wraith",
	"Ruin Goblin",
	"Ice Golem",
	"VILLIAN",
]

## Enemy scene per chapter (all AnimatedSprite2D sprite-sheet scenes).
const ENEMY_SCENES: Array[String] = [
	"res://scenes/enemies/moss_slime.tscn",
	"res://scenes/enemies/cave_wraith.tscn",
	"res://scenes/enemies/ruin_goblin.tscn",
	"res://scenes/enemies/ice_elemental.tscn",
	"res://scenes/characters/villian.tscn",
]

## Full-screen battle/story background per chapter.
## Chapter 1 reuses the finished Whispering Woods art; 2-5 use the
## "battle arena background & tetris grid" set.
const BACKGROUNDS: Array[String] = [
	"res://assets/environment/e90b03bb-e822-4602-a921-aef0a642bec8.webp",
	"res://assets/battle/bg/chapter2_hollow_cave_bg.webp",
	"res://assets/battle/bg/chapter3_forgotten_village_bg.webp",
	"res://assets/battle/bg/chapter4_frostfall_shrine_bg.webp",
	"res://assets/battle/bg/chapter5_dark_keep_bg.webp",
]

## Editable layered background scenes for the story/dialogue screens.
const BACKGROUND_SCENES: Array[String] = [
	"res://scenes/backgrounds/chapter1_whispering_woods.tscn",
	"res://scenes/backgrounds/chapter2_hollow_cave.tscn",
	"res://scenes/backgrounds/chapter3_forgotten_village.tscn",
	"res://scenes/backgrounds/chapter4_frostfall_shrine.tscn",
	"res://scenes/backgrounds/chapter5_dark_keep.tscn",
]

## Tetris grid panel art per chapter (includes HOLD/NEXT side boxes).
const GRID_PANELS: Array[String] = [
	"res://assets/battle/grid/chapter1_whispering_woods_grid.webp",
	"res://assets/battle/grid/chapter2_hollow_cave_grid.webp",
	"res://assets/battle/grid/chapter3_forgotten_village_grid.webp",
	"res://assets/battle/grid/chapter4_frostfall_shrine_grid.webp",
	"res://assets/battle/grid/chapter5_dark_keep_grid.webp",
]

## Shared code-drawn Tetris frame layout.
## These proportions are based on Chapter 1's 335 x 414 PanelArt Transform.
## Every chapter uses the same 10 x 20 playfield and preview rectangles.
const PANEL_ART_POSITION := Vector2(0.0, 63.0)
const PANEL_ART_SIZE := Vector2(335.0, 414.0)
const GRID_RECT := Rect2(0.196, 0.112, 0.608, 0.790)
const HOLD_RECT := Rect2(0.018, 0.162, 0.120, 0.058)
const NEXT_RECT := Rect2(0.862, 0.162, 0.122, 0.058)
const TITLE_RECT := Rect2(0.300, 0.043, 0.400, 0.058)

const SHARED_PANEL_LAYOUT: Dictionary = {
	"grid": GRID_RECT,
	"hold": HOLD_RECT,
	"next": NEXT_RECT,
	"title": TITLE_RECT,
}

const STORY: Array[String] = [
	"The Whispering Woods have gone quiet. A Moss Slime is spreading strange moss across the forest paths. Clear the board and reach 1,500 points to reopen the road.",
	"Deep under the hills, a Cave Wraith has awakened in the Hollow Cave. Its cold mist creeps toward Greenhaven. Reach 2,000 points to push it back into the dark.",
	"A Ruin Goblin squats in the Forgotten Village, hoarding what little light the broken watchtower has left. Reach 2,500 points to restore the village path.",
	"At the Frostfall Shrine, an Ice Golem guards the sealed gate. Reach 3,000 points and the frozen shrine will awaken — if you can outlast the cold.",
	"At last, the Dark Keep. VILLIAN waits beyond its burning gates, the shadow over the whole valley. Reach 3,500 points and end his darkness for good.",
]

## Bot difficulty per chapter (index 0..4).
## place_interval: seconds between bot placements (lower = faster).
## gravity_mult: bot gravity multiplier (higher = faster fall).
## mistake_chance: 0..1 chance to pick a random legal placement instead of best.
## item_interval: seconds between bot skill attempts (lower = more aggressive).
const BOT: Array[Dictionary] = [
	{"place_interval": 1.55, "gravity_mult": 0.95, "mistake_chance": 0.28, "item_interval": 16.0},
	{"place_interval": 1.38, "gravity_mult": 1.02, "mistake_chance": 0.22, "item_interval": 14.5},
	{"place_interval": 1.22, "gravity_mult": 1.10, "mistake_chance": 0.16, "item_interval": 13.0},
	{"place_interval": 1.08, "gravity_mult": 1.18, "mistake_chance": 0.10, "item_interval": 11.5},
	{"place_interval": 0.95, "gravity_mult": 1.28, "mistake_chance": 0.05, "item_interval": 10.0},
]


static func target_for(chapter: int) -> int:
	return BASE_TARGET + TARGET_STEP * (clampi(chapter, 1, 5) - 1)


static func name_for(chapter: int) -> String:
	return NAMES[clampi(chapter, 1, 5) - 1]


static func enemy_for(chapter: int) -> String:
	return ENEMIES[clampi(chapter, 1, 5) - 1]


static func background_for(chapter: int) -> String:
	return BACKGROUNDS[clampi(chapter, 1, 5) - 1]


static func background_scene_for(chapter: int) -> String:
	return BACKGROUND_SCENES[clampi(chapter, 1, 5) - 1]


static func grid_panel_for(chapter: int) -> String:
	return GRID_PANELS[clampi(chapter, 1, 5) - 1]


static func layout_for(_chapter: int) -> Dictionary:
	# The decorative frame theme changes by chapter, but its geometry never does.
	return SHARED_PANEL_LAYOUT.duplicate()


static func bot_for(chapter: int) -> Dictionary:
	return BOT[clampi(chapter, 1, 5) - 1]


static func story_for(chapter: int) -> String:
	return STORY[clampi(chapter, 1, 5) - 1]
