# Lull

A sleep app for Apple Watch: last night's sleep, sleep stages, overnight vitals, a bedtime routine and a 1 minute guided breathing exercise before bed.

## In this repository

| Folder | What it is |
|---|---|
| `watchos/` | The native watch-only SwiftUI app. See `watchos/README.md` to open it in Xcode. |
| `web-prototype/` | The interactive prototype: open `web-prototype/index.html` in a browser. |
| `design/canvas/` | The design screens the prototype runs (`*.dc.html`) and the canvas layout (`canvas.json`). |
| `design/icon/` | The app icon: `icon.svg`, a 1024 px PNG, and separate layers for Apple's Icon Composer. |

## Rebuild the web prototype

After changing a screen in `design/canvas/`, run:

```
python3 web-prototype/build.py
```

It bundles every screen into the single file `web-prototype/index.html`. To publish it with GitHub Pages, turn Pages on for this repository with the `main` branch and the root folder. The prototype is then at `/web-prototype/` on the Pages address.

## Data and privacy

Lull reads sleep stages and overnight vitals from HealthKit on the watch. It doesn't write to Health, and it doesn't send data anywhere.
