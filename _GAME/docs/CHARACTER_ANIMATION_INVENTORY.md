# Character Animation Inventory

All four characters preserve the exact supplied original designs. The game uses individual extracted PNG frames via Godot SpriteFrames resources; original source sheets and packs remain in `assets/characters/source/`.

| Character | Required animations | Included animations / notes |
|---|---|---|
| RABBITZ | Idle, Walk, Run, Attack | idle (4), walk (6), run (6), attack (12); Jump (7) also supplied |
| PIGCHANT | Idle, Walk | idle (8), walk (8) |
| MANTIQUEST | Idle, Talk | idle (4), talk (4) |
| VILLIAN | Idle, Walk, Attack, Death | idle (5), walk (8), attack (6), death (5); Run (6), Jump (4), Hurt (4) also supplied |

## Godot resource locations

- Scenes: `scenes/characters/*.tscn`
- SpriteFrames: `assets/characters/sprite_frames/*_frames.tres`
- Extracted frame PNGs: `assets/characters/frames/<character>/<animation>/`
- Untouched originals/source packs: `assets/characters/source/`

Each character scene is an AnimatedSprite2D referencing a SpriteFrames resource and starts its idle animation automatically. The scenes, PNG frame paths, animation names, frame order, playback speed and loop setting are editable in the Godot editor.

For a convenient preview, open `scenes/previews/character_animation_gallery.tscn` and press F6. Use keys 1–4 to select a character and Left/Right to change the animation.
