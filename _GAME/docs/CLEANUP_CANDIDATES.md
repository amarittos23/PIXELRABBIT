# PIXELRABBIT — Cleanup Candidates (No Files Deleted)

This is an inventory for owner review only. The cleanup pass did **not** delete, move or overwrite any candidate. A file not referenced directly by a `.gd`, `.tscn`, `.tres` or `project.godot` file may still be an original source, atlas, licensing dependency, future art asset, or input to another external workflow.

## Candidate files

### Earlier block color/cluster artwork

- `assets/blocks/block_L_teal.png` — earlier L-piece color variant; the current board uses `block_L_orange.png`.
- `assets/blocks/block_T_bronze.png` — earlier T-piece color variant; the current board uses `block_T_purple.png`.
- `assets/blocks/block_Z_lime.png` — earlier Z-piece color variant; the current board uses `block_Z_red.png`.
- `assets/blocks/colors/tile_cyan.png`
- `assets/blocks/colors/tile_blue.png`
- `assets/blocks/colors/tile_orange.png`
- `assets/blocks/colors/tile_gold.png`
- `assets/blocks/colors/tile_green.png`
- `assets/blocks/colors/tile_purple.png`
- `assets/blocks/colors/tile_red.png`

The seven `tile_*.png` images are older multi-cell/cluster visuals. They are no longer used as a texture for each individual board cell. Retain them until the owner confirms they are not needed elsewhere.

### Original source/atlas and mockup images

- `assets/fonts/Hollowbit.fnt`
- `assets/environment/hollow_cave_mockup.png`
- `assets/environment/snow_pine_sprites.png`
- `assets/environment/castle_roof_piece.png`
- `assets/environment/snow_rock_sprites.png`
- `assets/environment/castle_window_wall_piece.png`
- `assets/environment/castle_pillar_piece.png`
- `assets/environment/castle_roof_wall_segment.png`
- `assets/ui/items/clover_8_sides_sheet_original.png`
- `assets/ui/items/items_atlas_original.png`
- `assets/ui/items/item_lucky_clover_leaf_motif.png`
- `assets/ui/items/PIGCHANT.png`
- `assets/third_party/kenney_background_elements_redux/Backgrounds/backgroundCastles.png`
- `assets/third_party/kenney_background_elements_redux/Backgrounds/backgroundColorFall.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/castleSmallAlt.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/treeDead.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/treeOrange.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/moonFull.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/house1.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/cloud2.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/treeLongOrange.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/cloud6.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/towerAlt.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/houseSmallAlt1.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/fence.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/castleWallAlt.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/towerSmall.png`
- `assets/third_party/kenney_background_elements_redux/PNG/Retina/bushOrange2.png`

## Before approving deletion

1. Confirm whether the file is part of an original source archive or an asset license/attribution package.
2. Search the Godot editor for references, including imported resources and inherited scenes.
3. Open the relevant gallery, character, background and shop scenes to verify nothing disappears.
4. Make a backup and remove only the individually approved files in a separate cleanup change.

**No cleanup candidate is required for the current game to run according to the static resource scan.** That statement does not mean the files are disposable; they are intentionally retained for owner review.
