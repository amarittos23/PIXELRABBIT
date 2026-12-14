# PIXELRABBIT — December 10 Runtime Checklist

Run these checks in Godot 4.7 after opening `project.godot`.

## Progression and results

- [ ] Start with no save/profile and select CONTINUE. Confirm the main-menu feedback appears and the scene does not change.
- [ ] Create a profile, open the Adventure Map, and confirm Chapter 1 is AVAILABLE while Chapters 2–5 are LOCKED.
- [ ] Click a locked chapter. Confirm the map shows a locked-chapter message and does not open its story.
- [ ] Win Chapter 1. Confirm the order is Rewards → Battle Results.
- [ ] Return to the Adventure Map. Confirm Chapter 1 is COMPLETE, Chapter 2 is AVAILABLE, and Chapters 3–5 remain LOCKED.
- [ ] Repeat through Chapters 2–4. Each win should unlock only the next chapter and use Rewards → Battle Results.
- [ ] Win Chapter 5. Confirm the VILLIAN death animation, Ending dialogue, then Battle Results. Confirm no Victory scene appears in the win flow.
- [ ] Use Retry Chapter and Adventure Map from Battle Results. Confirm each destination opens the correct chapter/scene.

## Battle animations and audio

- [ ] Clear a line as Rabbitz. Confirm Rabbitz plays `attack`, the enemy reacts, and both return to idle.
- [ ] Allow the enemy to clear a line. Confirm the enemy plays `attack`, Rabbitz reacts, and both return to idle.
- [ ] Confirm the line-clear sound plays for each clear event and the impact sound plays for each queued attack.
- [ ] Confirm the skill-use sound plays after a successful skill activation.
- [ ] Confirm Ice Golem and VILLIAN use their provided hurt animations when hit. Rabbitz and Chapters 1–3 enemies should show the recoil/red-hit fallback because their supplied sheets do not contain hurt frames.

## Skills, settings, and credits

- [ ] Use Skill Slot 1, 2, or 3 when empty. Confirm an on-screen “NO SKILL EQUIPPED” message.
- [ ] Use a slot with no charges or an active cooldown. Confirm explanatory feedback appears.
- [ ] Confirm the default skill keys are 1, 2, and 3 in the Tutorial and Settings → Keybinds.
- [ ] Rebind a skill slot in Settings. Confirm the new key appears in Settings, Tutorial, and the battle skill slot, and activates the correct slot.
- [ ] Open Credits and confirm all four team credits and the external asset creator acknowledgements are present.

## Audio/settings regression

- [ ] Use Music + and Music −. Confirm only music volume changes.
- [ ] Use SFX + and SFX −. Confirm only sound-effect volume changes.
