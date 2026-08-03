# CLAUDE.md

## Project

Vanilla JS Tetris — three files ([index.html](index.html), [style.css](style.css), [game.js](game.js)), no dependencies, no build step, no tests, no `package.json`. User-facing text is in Spanish.

## Running

```bash
open index.html            # macOS — works directly, no server needed
python3 -m http.server 8000  # or any static server
```

There is nothing to build, lint, or test. Verification is manual: open the page and play.

## Architecture

All logic lives in [game.js](game.js) as top-level functions over a single block of module-scoped mutable state (`board, current, next, score, lines, level, paused, gameOver, lastTime, dropAccum, dropInterval, animId`, declared at [game.js:43](game.js#L43)). There are no classes, modules, or event bus — functions read and write those globals directly.

Key coupling points to be aware of when editing:

- **Board model**: `board` is a `ROWS × COLS` array of ints, where `0` is empty and `1–12` index into both `COLORS` and `PIECES`. The same int is the piece type, the color index, and the cell value — changing one array's ordering breaks the others.
- **Piece pool**: `1–7` are the standard tetrominoes (the only ones `randomType()` picks by default), `8–10` are the pentominoes `+`/`U`/`Y` (~12% combined), `11` is the 1×1 single — never random, only pushed onto `pending` by `clearLines` as a Tetris reward — and `12` is the hollow 3×3 challenge (~4%, gated behind `HOLLOW_MIN_LEVEL`). `pending` is a FIFO of forced types that outranks the random roll; it must be reset in `init()` before the first `randomPiece()`.
- **Canvas size is duplicated**: `COLS * BLOCK × ROWS * BLOCK` in [game.js](game.js#L3-L5) must match the hardcoded `width`/`height` on `<canvas id="board">` in [index.html:12](index.html#L12). Same for `#next-canvas` (120×120 = 4 cells at `NB = 30` in `drawNext`).
- **DOM handles are resolved at load time** ([game.js:31-41](game.js#L31-L41)), so `game.js` must stay a plain `<script>` at the end of `<body>` — moving it to `<head>` or adding `defer`-dependent assumptions requires re-checking those lookups.
- **Rendering only happens inside `loop()`** via `draw()`. When paused or game-over the rAF loop is cancelled, so nothing repaints — any state change made while stopped is invisible until `loop()` restarts. The HUD is the exception: `updateHUD()` writes the DOM directly and is called ad hoc from `clearLines`, `softDrop`, the `keydown` handler, and `init`.
- **`clearLines` mutates `board` by splice/unshift** and compensates with `r++` after a removal — the loop runs bottom-up and re-checks the shifted row.
- **Rotation** is transpose-plus-reverse (`rotateCW`) with a simple kick list `[0, -1, 1, -2, 2]` in `tryRotate` — not SRS. Pieces are stored as square matrices so rotation stays in place.
- **Game over** is detected only in `spawn()`, when the newly promoted piece already collides.
