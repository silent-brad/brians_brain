#[
  Brian's Brain
  Rules:
    1. On → Dying
    2. Dying → Off
    3. Off → On if exactly 2 neighbors are On
]#

import raylib
import std/[random, strformat]

const
  W = 800
  H = 600
  CellSize = 10
  Cols = W div CellSize
  Rows = H div CellSize
  TickRate = 0.1
  Background = Color(r: 26, g: 26, b: 26, a: 255)
  OnColor = Color(r: 0, g: 217, b: 255, a: 255)
  DyingColor = Color(r: 51, g: 51, b: 204, a: 255)

type Cell = enum on, dying, off

func count_on_neighbors(g: seq[seq[Cell]], r, c: int): int =
  for dr in -1..1:
    for dc in -1..1:
      if dr == 0 and dc == 0: continue
      let nr = r + dr; let nc = c + dc
      if nr in 0..<g.len and nc in 0..<g[0].len and g[nr][nc] == on:
        result += 1

func step(g: seq[seq[Cell]]): seq[seq[Cell]] =
  result = new_seq_with(g.len, new_seq[Cell](g[0].len))
  for r in 0..<g.len:
    for c in 0..<g[0].len:
      result[r][c] = case g[r][c]
        of on: dying
        of dying: off
        of off: (if g.count_on_neighbors(r, c) == 2: on else: off)

proc random_grid(): seq[seq[Cell]] =
  result = new_seq_with(Rows, new_seq[Cell](Cols))
  for r in 0..<Rows:
    for c in 0..<Cols:
      let v = rand(2)
      result[r][c] = if v == 0: on elif v == 1: dying else: off

func count_on(g: seq[seq[Cell]]): int =
  for row in g:
    for c in row:
      if c == on: result += 1

proc main() =
  randomize()
  init_window(W, H, "Brian's Brain")
  defer: close_window()
  set_target_fps(60)

  var grid = random_grid()
  var last = get_time()

  while not window_should_close():
    let now = get_time()
    if now - last >= TickRate:
      grid = step(grid)
      last = now

    begin_drawing()
    clear_background(Background)
    for r in 0..<grid.len:
      for c in 0..<grid[0].len:
        if grid[r][c] != off:
          let col = if grid[r][c] == on: OnColor else: DyingColor
          draw_rectangle(int32(c * CellSize), int32(r * CellSize),
                        int32(CellSize), int32(CellSize), col)
    let text = &"Brian's Brain — {countOn(grid)} on"
    draw_text(text, 8, 8, 20, RayWhite)
    end_drawing()

main()
