# PIXELRABBIT — Remaining Asset and Presentation Gaps

Updated: 2026-12-08 after `ASSETS 3 additional.zip` integration.

## Required asset gaps closed by supplied bundles

| Requirement | Current project assets | Status |
|---|---|---|
| Five chapter environments | Five separate editable scenes under `scenes/backgrounds/`; Chapter 3 and Chapter 5 now use Kenney Background Elements Redux layers; Chapter 1 and 4 have forest/snow foregrounds; Chapter 2 has cave artwork | Implemented as five different compositions. Further bespoke illustration polish is optional. |
| Adventure map artwork | Kenney Cartography parchment, map marks/paths, landmarks, compass, bridge and flag are separate scene image nodes | Implemented; editable in `scenes/ui/adventure_map.tscn`. |
| Pigchant shop interior | k0mbuch.art shop interior wall/floor/counter/shelves/display case/register/props, individual image nodes and Pigchant scene | Implemented; editable in `scenes/ui/shop.tscn`. |
| Six battle item icons | Six individual image assets are connected to the item catalogue; Lucky Clover uses Pixor’s actual four-leaf-clover frame | Implemented. |
| Lucky Clover animation | Eight directional spin animations and 64 separate 32×32 frame PNGs | Implemented in `assets/ui/items/clover_sprite_frames.tres`. |
| Ice Elemental animation | Idle, Move, Sleep, Attack, Jump, Damage and Death, with frame PNGs | Implemented in `assets/enemies/ice_elemental_frames.tres`; sheet grouping is documented in the batch-3 receipt. |
| Chapter enemy animations | Moss Slime, Cave Wraith, Ruin Goblin and Ice Golem frame sheets | Implemented from the user's supplied sprite sheets; see `ENEMY_ANIMATION_INVENTORY.md`. Chapter 3 uses side-view knife frames for its attack because the supplied goblin sheet has no separate attack row. |
| Music and SFX | Looping The Arplands OGG, Kenney UI/RPG/impact effects and victory/defeat cues; music/SFX volumes persist | Implemented. Additional location-specific tracks are optional polish. |
| Tetris block textures | Seven separate imported block PNGs, used by both boards and piece previews | Implemented. |
| Original character assets | Owner-supplied Rabbitz, Pigchant, Mantiquest and Villain original art/sprite sheets are retained with SpriteFrames resources | Implemented; no replacement character artwork used. |
| Official game logo | Owner-supplied transparent PIXELRABBIT logo image | Implemented. |

## Remaining non-asset work / owner-side verification

1. Godot 4.7 import, parser and runtime verification is intentionally assigned to the owner. This environment does not have the Godot executable.
2. Capture real in-game screenshots after the owner runs each major screen. No runtime screenshots are claimed by this build.
3. Godot 4.7 runtime testing of the newly integrated enemy SpriteFrames remains pending.
4. Optional: add additional location-specific background music tracks. The current continuous looping adventure BGM and sound cues satisfy the implemented audio path.
5. Final visual tuning (positioning, scaling, margins, timings) must be checked in Godot at 1280×720 and adjusted by the owner or from their runtime feedback.

## Attribution and rights notes

- Kenney Background Elements Redux and Cartography Pack include CC0 license files in their extracted folders.
- Pixor's four-leaf-clover listing identifies the asset as CC0.
- Elthen's Ice Elemental listing permits commercial and non-commercial game use; no separate license file was included in the uploaded archive, so its source URL and attribution are retained.
- k0mbuch.art, kinoko, LordZintick, 2D-Retroperspectives, fcidade and Kenney are credited in `ASSET_CREDITS.md`, `LICENSES.md`, `SOURCES.md` and in-game Credits.
- Some owner-supplied atlas crops do not have an independently supplied license file. Original archive copies are retained; the owner should confirm redistribution rights before public release.

No additional asset ZIP is currently required to cover the listed master-prompt visual assets. Optional enemy frame sheets and extra soundtrack tracks may be supplied later, but the project can proceed to owner-side Godot testing without them.
