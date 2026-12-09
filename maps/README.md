# Map images

The renderer's map backgrounds: `maps.json` (name, image file, `spaceName`,
`spaceSize`) and `assets/`, in tactics-suite's `seed/maps` format. They are
the suite's polished renders (water and land layers flattened by its
`scripts/import-maps.mjs`), not the raw minimaps, so they are kept here rather
than extracted from the game. Only live maps are copied; the renderer skips
archived ones.

Refresh from a suite checkout when the suite's images change:

```bash
scripts/sync-maps.sh <tactics-suite dir>
```

`scripts/build-data.sh` copies this directory into `<data>/maps`.

The map artwork is derived from World of Warships game files and belongs to
Wargaming; it is not covered by this repository's license. Keep the
repository private.
