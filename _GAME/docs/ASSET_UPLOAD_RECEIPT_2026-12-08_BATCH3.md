# ASSETS 3 additional.zip — Integration receipt

**Upload inspected:** `ASSETS 3 additional.zip`

**ZIP integrity:** passed (5 entries total; both nested ZIPs passed CRC checks).

## Integrated assets

1. **Kenney Background Elements Redux** (CC0): extracted background samples, separate default/retina PNG elements and license to `assets/third_party/kenney_background_elements_redux/`. Added editable image layers to Chapter 3 Forgotten Village and Chapter 5 Dark Keep scenes.
2. **Kenney Cartography Pack** (CC0): extracted parchment textures and default/retina map PNGs to `assets/third_party/kenney_cartography_pack/`. Replaced the Adventure Map's scenic background with parchment and added scene-authored compass, map landmarks, route pieces, flag and bridge textures.
3. **Pixor four-leaf clover (32px, 8 sides)** (CC0): original sheet preserved; 64 individual 32×32 frames extracted into `assets/ui/items/clover_frames/`; eight spin animations added to `assets/ui/items/clover_sprite_frames.tres`; shop Card6 icon now displays the south-facing spin animation.
4. **Elthen Ice Elemental Sprite Sheet**: original sheet preserved at `assets/enemies/ice_elemental_sheet_original.png`; frame crops saved at `assets/enemies/ice_elemental_frames/`; a native SpriteFrames resource includes Idle, Move, Sleep, Attack, Jump, Damage and Death. The enemy scene, story scene, map cards, battle arena and enemy art gallery use AnimatedSprite2D for this sprite.

## Animation extraction note

The Ice Elemental source is a 288×448 9-column by 14-row sheet of 32×32 cells. The seven advertised actions were extracted as pairs of adjacent rows, in the listing order (Idle, Move, Sleep, Attack, Jump, Damage, Death), retaining source frame order and original per-frame dimensions. This row grouping is based on the sheet layout because the uploaded bundle did not include a separate JSON layout file.

## License note

The two Kenney ZIPs each include their CC0 `License.txt`. Pixor's asset page marks the sprite sheet CC0. Elthen's listing states the asset can be used in commercial/non-commercial projects; the uploaded PNG did not include an additional license file, so the source URL and creator attribution are retained.
