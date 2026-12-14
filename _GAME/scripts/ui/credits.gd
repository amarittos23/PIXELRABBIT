extends Control

const SCROLL_DURATION: float = 25.0
const SCROLL_PAUSE: float = 1.0

@onready var back_button: BaseButton = $BackButton
@onready var scroll: ScrollContainer = $Scroll
@onready var credits_text: RichTextLabel = $Scroll/CreditsText

var scroll_tween: Tween
"res://scripts/ui/credits.gd"


func _ready() -> void:
	back_button.pressed.connect(_back)
	_setup_credits()
	await get_tree().process_frame
	_start_auto_scroll()


func _setup_credits() -> void:
	credits_text.bbcode_enabled = true
	credits_text.fit_content = true
	credits_text.scroll_active = false
	credits_text.text = """
[center]
[font_size=30][b]PIXELRABBIT![/b][/font_size]
[font_size=16]GAME CREDITS[/font_size]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[font_size=20][b]GAME DEVELOPMENT[/b][/font_size]
[font_size=17]KENT JOHN G. QUIMZON[/font_size]

[font_size=20][b]GAME LAYOUT DESIGN[/b][/font_size]
[font_size=17]JOEY ANDY DACUMA[/font_size]

[font_size=20][b]STORY DESIGN[/b][/font_size]
[font_size=17]Amare Stoudemire Mapalo[/font_size]

[font_size=20][b]CHARACTER PLAN DESIGN[/b][/font_size]
[font_size=17]John Vincent Martisano[/font_size]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[font_size=30][b]ORIGINAL CHARACTER ART[/b][/font_size]
[font_size=17]RABBITZ • PIGCHANT • MANTIQUEST • VILLIAN[/font_size]
[font_size=14]Original character designs and [/font_size]
[font_size=14]sprite sheets supplied for PIXELRABBIT.[/font_size]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[font_size=30][b]EXTERNAL ASSET CREATORS[/b][/font_size]
[font_size=16]With thanks to the artists and [/font_size]
[font_size=16]creators whose work is used in PIXELRABBIT:[/font_size]

[left]
			  • Kenney / Kenney Vleugels — Platformer Art: 
  			    Pixel, Background Elements Redux,
				Cartography Pack, Impact Sounds,
				RPG Audio, UI Audio and 
			    Music Jingles (CC0)

			  • Jana Ochse / 2D-Retroperspectives — 
  			    Forest Tileset and Snow Tileset (CC BY 4.0)

			  • k0mbuch.art — Almacén / 
			    Storefront Interior tileset

			  • kinoko — Free Pixel RPG Monsters — 
			    20 Sprite Sampler

			  • LordZintick — “The Arplands” 
			    adventure soundtrack (CC0)

			  • Pixor — Four Leaf Clover 
			    sprite sheet and animation (CC0)

			  • Elthen's Pixel Art Shop — 
			    Ice Elemental sprite sheet

			  • fcidade — Hollowbit pixel font
			
			  • Talon S. — Tetris Battle OST 
				(Extended Version),
				Battle Arena Background Music
				(YouTube)
				
[/left]

[font_size=14]Asset sources and license details are[/font_size]
[font_size=14]documented in ASSET_CREDITS.md, [/font_size]
[font_size=14]SOURCES.md and LICENSES.md.[/font_size]


━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[font_size=30][b]THANK YOU FOR PLAYING![/b][/font_size]
[font_size=20]PIXELRABBIT[/font_size]
[/center]
"""


func _start_auto_scroll() -> void:
	if scroll_tween != null and scroll_tween.is_running():
		scroll_tween.kill()

	scroll.scroll_vertical = 0
	await get_tree().process_frame
	await get_tree().process_frame

	var scrollbar := scroll.get_v_scroll_bar()
	var max_scroll := maxf(0.0, scrollbar.max_value - scrollbar.page)
	if max_scroll <= 0.0:
		return

	scroll_tween = create_tween()
	scroll_tween.set_loops()
	scroll_tween.tween_property(scroll, "scroll_vertical", int(max_scroll), SCROLL_DURATION).set_trans(Tween.TRANS_LINEAR)
	scroll_tween.tween_callback(func() -> void: scroll.scroll_vertical = 0)
	scroll_tween.tween_interval(SCROLL_PAUSE)


func _back() -> void:
	if scroll_tween != null and scroll_tween.is_running():
		scroll_tween.kill()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
