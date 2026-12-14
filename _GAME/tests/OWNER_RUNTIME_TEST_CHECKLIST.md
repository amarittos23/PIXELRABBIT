# PIXELRABBIT — Owner Runtime Test Checklist

**Target engine:** Godot 4.7  
**Build status:** Static preflight passed; Godot runtime not executed by the build environment.  
**Save location:** `user://pixelrabbit_save.json`

## Import and startup

- [ ] Extract `PIXELRABBIT_Godot_4.7_READY_FOR_RUNTIME_TEST.zip`.
- [ ] Open Godot 4.7 Project Manager and import `PixelRabbit/project.godot`.
- [ ] Wait for the initial asset import to finish.
- [ ] Press F6/F5 (or use the Run Project button) and confirm the PIXELRABBIT main menu appears.
- [ ] Confirm the official transparent PIXELRABBIT logo is visible and is not clipped.
- [ ] Confirm the Rabbitz and Pigchant animations display without missing-resource warnings.
- [ ] Confirm all six menu actions respond.

## Profile and save data

- [ ] Start a new game and confirm the nickname form is shown.
- [ ] Verify one-character input is rejected.
- [ ] Verify a 2–16 character nickname is accepted and Enter submits it.
- [ ] Confirm the village displays the saved nickname.
- [ ] Quit and relaunch; use Continue and confirm the profile is retained.
- [ ] Inspect `user://pixelrabbit_save.json` through Godot's user data folder if needed.
- [ ] Optional corruption test: back up the save file, replace it with invalid text, relaunch, and confirm defaults are recovered.

## Village, shop and progression

- [ ] Confirm the village exposes exactly two main destinations: Pigchant's Shop and Adventure Map.
- [ ] Enter Pigchant's Shop; inspect the tiled shop wall/floor, shelves, counter, displays, bottles/crates and confirm Pigchant's Idle animation plays.
- [ ] Buy each of the six items and check that the price is deducted once per purchase.
- [ ] Try buying with insufficient currency and confirm no item is added.
- [ ] Equip up to three different purchased items.
- [ ] Confirm duplicate equipment is rejected and a full loadout rejects another item.
- [ ] Clear a slot and equip another item.
- [ ] Leave and reopen the shop; confirm currency, inventory and loadout persist.
- [ ] Confirm only Chapter 1 is initially unlocked.
- [ ] Confirm winning a chapter unlocks the next chapter and losing permits retry.

## Select Level navigation

- [ ] Open Adventure Map and confirm all five chapter cards and enemy artwork are visible.
- [ ] Confirm Chapter 1 is ENTER CHAPTER and Chapters 2–5 are LOCKED on a fresh save.
- [ ] Attempt to click each locked chapter and confirm no story/battle scene opens.
- [ ] Win Chapter 1, return to the map, and confirm Chapter 2 changes to AVAILABLE.
- [ ] Re-enter a completed chapter and confirm its card remains marked COMPLETE while still allowing replay.
- [ ] Confirm Back returns to Village Hub.

## Story and characters

- [ ] Enter each chapter and confirm Mantiquest Talk plays, the correct image-backed environment loads, the correct opponent artwork appears for Chapters 1–4, and the original Villain appears for Chapter 5.
- [ ] Verify each chapter's opponent name and target score.
- [ ] Verify Rabbitz Idle/Walk/Run/Attack SpriteFrames exist and play correctly where used.
- [ ] Verify Pigchant Idle/Walk and Mantiquest Idle/Talk.
- [ ] Verify Villain Idle/Walk/Attack/Death; final boss death should play on Chapter 5 victory.
- [ ] Verify Ice Elemental Idle/Move/Sleep/Attack/Jump/Damage/Death from its imported SpriteFrames resource.
- [ ] Confirm no character art has been substituted with generated placeholder characters.

## Tetris boards and input

- [ ] Confirm player and bot have separate 10×20 boards.
- [ ] Confirm both boards render the seven individual single-square gem PNGs (cyan I, blue J, orange L, gold O, green S, purple T, red Z) inside the board art; no TileMap/TileSet is used for gameplay cells.
- [ ] Test all seven tetromino shapes.
- [ ] Test left/right movement, clockwise rotation, wall kicks and rotation near both walls.
- [ ] Test gravity, soft drop, hard drop and piece locking.
- [ ] Test HOLD once, reject a second HOLD before the next lock, then allow HOLD after lock/spawn.
- [ ] Confirm the NEXT preview changes and HOLD preview shows the held piece silhouette.
- [ ] Confirm cleared rows collapse and the board accepts new pieces.
- [ ] Confirm bot places pieces on its own board and its board never mirrors the player's board.
- [ ] Confirm the bot makes different placements as the board fills.

## Scoring, timer and outcomes

- [ ] Verify Single = 80, Double = 160, Triple = 200, Tetris = 400.
- [ ] Verify the timer starts at 180 seconds and counts down.
- [ ] Verify target scores: Chapter 1 = 1,500; Chapter 2 = 2,000; Chapter 3 = 2,500; Chapter 4 = 3,000; Chapter 5 = 3,500.
- [ ] Verify reaching the target immediately determines the winner after queued attack animations finish.
- [ ] Verify timeout selects the higher score and equal scores produce a draw.
- [ ] Verify player board overflow results in defeat and bot board overflow results in victory.
- [ ] Confirm no HP/health value is used for victory.
- [ ] Confirm each cleared line queues one sequential attack animation.

## Battle items

- [ ] Curse Potion reduces the opponent's next two clear scores by 25%, one clear at a time.
- [ ] Smoke Bomb slows the opponent placement tempo for its configured duration.
- [ ] Ice Trap prevents opponent board movement/turns for its configured duration.
- [ ] Guardian Shield blocks one incoming hostile item effect.
- [ ] Focus Potion applies the configured 10% score bonus during its duration.
- [ ] Lucky Clover adds 40 points to the next clear, then expires.
- [ ] Confirm charges decrease on use, cooldowns prevent immediate re-use and inventory persists after use.
- [ ] Confirm effects refresh/stack according to each item's catalogue policy.

## Screens and final progression

- [ ] Test Tutorial, Settings and Credits navigation.
- [ ] In Tutorial, confirm the right-side HOW TO PLAY panel lists the current keys, score values and 3-minute/target rules; complete move, rotate, soft drop, hold and hard drop practice in order.
- [ ] In Settings, rebind each action including Pause/Resume, confirm duplicate bindings are rejected, save, restart the game and verify every binding persists; test Reset Keys.
- [ ] Change Background Music and SFX volumes and confirm values persist.
- [ ] Verify UI click/hover, purchase, book/door, impact, line-clear, block-lock, victory and defeat cues play.
- [ ] Confirm The Arplands loops continuously and the Music volume setting mutes/unmutes it. Confirm UI/SFX and victory/defeat cues still play.
- [ ] Test the scene-authored Battle Pause overlay, resume and quit-to-village.
- [ ] Confirm Battle Pause resumes without a signal/type error and the currently configured Pause/Resume key opens/closes it.
- [ ] Test the separate Rewards scene after victory and verify coin amount/total.
- [ ] Open `scenes/previews/enemy_art_gallery.tscn` and confirm the four imported enemy sprites and their editable AnimationPlayer idle tracks are visible.
- [ ] Verify distinct victory, defeat and draw result text and score display.
- [ ] Verify retry returns to the same chapter.
- [ ] Verify Chapter 5 victory leads to Ending, then Credits/Village.

## Visual/content details to inspect during runtime review

- Five separate chapter background scenes are present. Chapters 3 and 5 use Kenney Background Elements Redux layers; the Adventure Map uses Kenney Cartography parchment and landmark art. Inspect their scaling, composition and alignment at 1280×720.
- Moss Slime, Cave Wraith, Ruin Goblin and Ice Golem use the frame-by-frame SpriteFrames listed in `ENEMY_ANIMATION_INVENTORY.md`; VILLIAN remains the Chapter 5 boss.
- Six separate imported item PNGs are connected to the catalogue. Lucky Clover now uses Pixor’s true four-leaf clover sprite sheet with eight directional spin animations.
- Seven separate imported tetromino PNGs are used by both boards and NEXT/HOLD previews.
- The k0mbuch.art shop-interior tileset is arranged as editable TextureRect/Sprite2D nodes in `shop.tscn`.
- The Arplands OGG track loops through AudioManager; Kenney UI/RPG/impact sound effects and short victory/defeat jingles are integrated. Additional location-specific tracks are optional polish.
- The principal screen layouts are scene-authored. Character and chapter backgrounds are instantiated from existing editable PackedScenes by helper functions; dynamic gameplay board cells are texture nodes positioned by gameplay logic, as allowed by the prompt.
- Hollowbit is configured as the Theme font; verify it renders correctly after Godot imports the TTF.

## Report runtime issues

For each issue, record:

1. Scene/screen where it occurred.
2. Exact steps to reproduce.
3. Expected behaviour.
4. Actual behaviour.
5. The complete Godot Output panel error/warning text.
6. Screenshot of the affected game window, if practical.

Do not delete or overwrite the original character source files when adjusting imported frame resources.


## Godot editor editability

- Open `scenes/ui/main_menu.tscn` and confirm the valley background, PIXELRABBIT logo, original Rabbitz/Pigchant sprites and six TextureButtons are visible in the 2D editor.
- Open each `scenes/characters/*.tscn`; select its AnimatedSprite2D and inspect the connected SpriteFrames resource.
- Run `scenes/previews/character_animation_gallery.tscn` with F6; use keys 1–4 and Left/Right to preview character animations.
- Open each `scenes/backgrounds/*.tscn`; select and move/replace individual image layers.
- Replace a block or item PNG and verify the board/shop references remain valid.


## Chapter enemy animation follow-up — 2026-12-10

- [ ] Open Story Dialogue for Chapters 1–5 and verify the matching enemy appears in the enemy card.
- [ ] Confirm each chapter uses its own background and the enemy card preview is centered without clipping.
- [ ] Chapter 1: verify Moss Slime Idle, Walk, Run, Attack and Jump.
- [ ] Chapter 2: verify Cave Wraith Idle, Walk, Run and Attack.
- [ ] Chapter 3: verify Ruin Goblin Idle, Back, Walk and Attack.
- [ ] Chapter 4: verify Ice Golem Idle, Walk, Attack, Hurt and Death.
- [ ] Chapter 5: verify VILLIAN remains the boss.
- [ ] Clear one or more rows as Rabbitz and confirm the enemy attack plays for its full animation while the enemy reacts.
- [ ] Clear one or more rows as the bot and confirm Rabbitz reacts with a hurt animation or hit-flash.
- [ ] Use a skill and confirm its feedback message disappears after about 1.25 seconds.
- [ ] Confirm no enemy sprite is oversized or clipped on Adventure Map, Story Dialogue or Battle Arena.
