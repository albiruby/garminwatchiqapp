# Fonts

**Pixelify Sans** by Stefie Justprince - The Pixelify Sans Project Authors.
Licensed under the SIL Open Font License, Version 1.1 (see `src/OFL.txt`).
Source: https://github.com/eifetx/Pixelify-Sans

## Files

- `src/PixelifySans.ttf` - variable font source (weight axis)
- `src/OFL.txt` - license text, must stay with the font

## How it is used

Connect IQ does not render the TTF directly. `tools/make-fonts.py` bakes it into
BMFont resources with antialiasing off, so glyph edges stay pixel-sharp:

| Resource | Size | Weight | Use |
|---|---|---|---|
| `PixS` | 20 px | 500 | small text, footers, sublabels |
| `PixM` | 26 px | 500 | list titles, large numbers |
| `PixL` | 34 px | 600 | card and picker headlines |

The base canvas is 390 x 390 (Forerunner 165 / 165m). `SCREENS` in
`tools/make-fonts.py` is empty because Mushroom Tales targets only those two
watches; add other resolutions there if the device list grows.

Generated output lives in `resources/fonts/` (`pixs`, `pixm`, `pixl` + `fonts.xml`).

## Regenerate

```powershell
python -I tools/make-fonts.py
```

Requires Python 3 and Pillow.

## Attribution

Keep the font notice in the README and the Connect IQ Store listing:

> Font: Pixelify Sans by Stefie Justprince, SIL Open Font License 1.1.
