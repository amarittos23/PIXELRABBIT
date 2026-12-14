# Chapter Panel Standardization

This patch applies the Chapter 1 PanelArt Inspector transform to both battle boards for all five chapters:

- Position: (0, 63)
- Size: 335 x 414 px
- TextureRect stretch mode: Scale
- Texture filter: Nearest

Each chapter retains its own Hollow Cave / Forgotten Village / Frostfall Shrine / Dark Keep frame artwork. The panel textures are cropped to their visible alpha bounds before being stretched into the common PanelArt rectangle. Their layout centers are remapped to the cropped texture coordinates. The grid, HOLD, NEXT, and nameplate sizes use the Chapter 1 reference dimensions.

Files changed: `scripts/core/chapter_data.gd`, `scripts/gameplay/battle_arena.gd`, `scenes/gameplay/battle_arena.tscn`, plus five normalized panel texture assets. Original source panel textures are retained unchanged.
