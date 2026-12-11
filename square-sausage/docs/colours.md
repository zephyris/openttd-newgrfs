# Square Sausage Colour & Recolour System

All `pixelbuilding` YAML building definitions in `buildings/` use a single standardised set of OpenTTD 8bpp palette ranges. Keeping every material role on its own non-overlapping palette ramp allows NML recolour tables in `newgrf/nml/common/switches_houserecolour.pnml` to recolour walls, trim, woodwork, metalwork, roofs, and glass independently.

## Standard YAML Colour Ranges

Every building YAML should declare these ranges under `colours:`:

| Material Role | YAML Palette Range | Notes |
|---|---|---|
| `wall_1` | `0x20..0x27;0x10..0x17` | Primary wall (dithered across two independent 8-shade ramps: range 1 `0x20..0x27`, range 2 `0x10..0x17`) |
| `wall_2` | `0x70..0x77` | Secondary wall / trim / chimneys / accents |
| `roof_1` | `0x01..0x08` | Primary roof (slate / dark grey) |
| `roof_2` | `0x46..0x4D` | Secondary roof (terracotta / corrugated / accents) |
| `woodwork` | `0xC6..0xCD` | Window frames, doors, fascias (1CC blue range in source sprite) |
| `metalwork` | `0x28..0x2F` | Drainpipes, railings, ironwork |
| `glass` | `0x80..0x87` | Window glass |

For buildings that sit on base-set climate grass, also include:
- `grass: 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00` (transparent blue mask so OpenTTD's climate-specific grass/snow shows through).

```yaml
colours:
  wall_1: 0x20..0x27;0x10..0x17
  wall_2: 0x70..0x77
  roof_1: 0x01..0x08
  roof_2: 0x46..0x4D
  woodwork: 0xC6..0xCD
  metalwork: 0x28..0x2F
  glass: 0x80..0x87
```

## Default Recolour Mapping

The base/default recolour (`recolour_identity`) leaves all palette indices unmodified (`0x00..0xFF -> 0x00..0xFF`), **except** for three standard remaps:

| Material Role | Source Range | Default Target Range | Result |
|---|---|---|---|
| `woodwork` | `0xC6..0xCD` | `0x05..0x0C` | Light grey woodwork |
| `metalwork` | `0x28..0x2F` | `0x01..0x08` | Dark grey / black ironwork |
| `wall_1` (range 2) | `0x10..0x17` | `0x04..0x0B` | Stone grey (dithered with buff `0x20..0x27`) |

## Recolour Groups

Recolour tables in `newgrf/nml/common/switches_houserecolour.pnml` build on the standard ranges:

- **`recolour_house_stone` (3 variants):** Buff/grey Scottish stone, blue-grey granite, and dark grey/buff stone.
- **`recolour_house_brick` (3 variants):** Red-brown brick variants with sandstone or grey trim.
- **`recolour_house_painted` (3 variants):** White, cream/beige, and pale grey harling/render.
- **`recolour_house_painted_colourful` (6 variants):** Colourful painted facades (red, blue, green, turquoise, yellow, pink).
- **`recolour_skyscraper_*` / `recolour_superstore_brands`:** Commercial facade and glass remaps using the same standard `wall_1`, `wall_2`, `woodwork`, `metalwork`, and `glass` ranges.
