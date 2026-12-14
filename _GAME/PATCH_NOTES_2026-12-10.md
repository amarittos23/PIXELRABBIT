# PIXELRABBIT — December 10, 2026 Update

## Updated behavior

- Chapters 1–4 now follow **Battle → Rewards → Battle Results** after a win.
- Chapter 5 now follows **Battle → Ending → Battle Results** after defeating VILLIAN. The ending's final buttons open Battle Results or Credits.
- Winning a chapter saves it as completed and unlocks the next chapter. The Adventure Map refreshes each card as **LOCKED**, **AVAILABLE**, or **COMPLETE**, and its ENTER label changes to LOCKED, ENTER, or REPLAY.
- Clicking a locked chapter displays an on-screen message. Continue on the main menu displays a message when there is no saved profile.
- Empty, depleted, or cooling-down skill slots display feedback. A successful skill use plays an impact sound; line clears play the existing line-clear sound.
- The player sprite lookup now follows the actual `PlayerCard/CardBg/Rabbitz` scene path. Each line-clear attack is queued, the attacker plays its attack animation, and the defender plays a supplied hurt/damage animation where one exists. Missing hurt strips use the original sprite with recoil and a red hit flash.
- Skill slots display their current configured key. The tutorial lists the current keys and Settings → Keybinds includes the three editable skill bindings. Default Skill Slot 1/2/3 keys are **1**, **2**, and **3**.
- The chapter dialogue now forms one connected five-chapter story, and the Credits screen acknowledges the website asset creators listed in `CREDITS.md`.
- Fixed the Music Plus setting button so it changes music volume instead of SFX volume.

## Animation asset limitation

The supplied character and enemy sprite resources do not include dedicated hurt-frame strips for Rabbitz or the Chapter 1–3 enemies. Those cases use an in-game recoil/red-hit effect without altering or replacing the original artwork. Supplied hurt animations are used for the Ice Golem and VILLIAN. Attack animations are used when the relevant SpriteFrames resource provides them.

## Static checks

- `python tests/preflight.py` — PASS.
- `python tests/enemy_animation_preflight.py` — PASS.
- The preflight checked 610 resource references and decoded 437 image assets.
- Godot 4.7 is not installed in the build environment, so editor import, runtime parsing, actual scene transitions, audio playback, and animation timing still need to be checked in Godot 4.7. See `tests/OWNER_RUNTIME_TEST_CHECKLIST.md`.
