# Second Asset Bundle Inventory — ANOTHER ASSETS.zip

## Archive validation
- File: `assets/source_archives/ANOTHER_ASSETS_original.zip`
- 99 ZIP entries; CRC check passed.
- Original extracted packs retained under `assets/third_party/`.

## Almacén / Storefront Interior — k0mbuch.art
- `tileset.png`: 384×128 RGBA, 32×32 top-down tiles.
- `mockup.png`: 320×320 RGBA example room.
- Individual crops in `assets/environment/shop/` (wall, floor, counter, fridge, shelf, bottle and crate tiles).
- Readme and license retained in `assets/third_party/almacen_interior_k0mbuch/`.
- Used by `scenes/ui/shop.tscn` as actual TextureRect/Sprite2D scene nodes.

## Free Pixel RPG Monsters — 20 Sprite Sampler — kinoko
- 19 static 64×64 enemies and one boss, with 2× exports, sprite sheets, JSON frame metadata and shared palette.
- Transparent 128×128 2× selected sprites copied to `assets/enemies/`: `acid_ooze` for Moss Slime, `ghost_wisp` for Cave Wraith, `goblin` for Ruin Goblin and `water_elemental` as the closest blue sprite in this sampler (initial Ice Elemental stand-in only).
- The sampler readme explicitly states commercial use/modification are allowed; do not resell/redistribute as stock. It discloses AI-assisted base artwork with manual cleanup, cutout and palette work.
- Four individual Sprite2D scenes are under `scenes/enemies/`.

## The Arplands — LordZintick
- `the_arplands.ogg` (1,602,666 bytes) and WAV version supplied.
- CC0 per OpenGameArt source page; author requests optional credit/notification.
- OGG installed as `assets/audio/bgm/the_arplands.ogg` and configured to loop.
- WAV is not duplicated to keep project size down; the original ZIP is retained.

## Limitations
- The enemy sampler has static sprites, not animations.
- The original kinoko archive contains a water-elemental static sprite only. It has been superseded in the game by Elthen’s animated Ice Elemental sheet from `ASSETS 3 additional.zip`; the old water-elemental source remains preserved in the third-party pack.
- The shop pack has tile art and a mockup; the scene is assembled from real crop textures and Sprite2D nodes, not drawn with code.
