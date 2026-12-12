#!/usr/bin/env python3
"""Build web-prototype/index.html from the design canvas screens in design/canvas/."""
import json, pathlib
here = pathlib.Path(__file__).resolve().parent
canvas = here.parent / 'design' / 'canvas'
board = json.loads((canvas / 'canvas.json').read_text())
# The prototype starts at first launch; the app icon board is design reference only.
# The large-text screens are accessibility documentation for the presentation, not part of the flow.
skip = ('AppIcon.dc.html', 'Intro.dc.html', 'StagesLarge.dc.html', 'VitalsLarge.dc.html')
order = ['Intro.dc.html'] + [n for n in board['order'] if n not in skip]
screens = {n: (canvas / n).read_text() for n in order}
titles = {n: board['boards'][n]['title'] for n in order}
safe = lambda o: json.dumps(o, ensure_ascii=False).replace('</', '<\\/')
html = (here / 'shell.html').read_text()
html = html.replace('__SCREENS__', safe(screens)).replace('__TITLES__', safe(titles)).replace('__RUNTIME__', (here / 'runtime.js').read_text())
(here / 'index.html').write_text(html)
print('wrote', here / 'index.html', len(html), 'bytes,', len(order), 'screens')
