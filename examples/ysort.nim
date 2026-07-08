## Y-sort depth ordering for a top-down scene. A player and a few wandering
## critters move through a field of trees. Everything draws in order of its feet,
## the point where it meets the ground, so a character passes behind a tree that
## is lower on the screen and in front of one that is higher up, and the
## characters sort against each other the same way. Move the player with WASD or
## the arrow keys. Space toggles the sorting so you can see it break and work.
## Esc quits.
##
## Needs `import nim2d/ysort`.

import std/[math, os]
import nim2d
import nim2d/ysort

const
  W = 820
  H = 600

type
  Kind = enum
    kTree
    kChar

  Sprite = object
    x, y: float ## x, and y is the feet, where the sprite meets the ground
    h: float ## height in pixels
    color: Color
    kind: Kind
    vx, vy: float ## nonzero for a wandering critter

proc drawSprite(nim2d: Nim2d, s: Sprite) =
  nim2d.setColor(0, 0, 0, 70) # a soft shadow grounds the sprite
  nim2d.ellipse(s.x, s.y, s.h * 0.26, s.h * 0.1, filled = true)
  case s.kind
  of kTree:
    nim2d.setColor(96, 64, 40) # a tall, visible trunk
    nim2d.rectangle(
      s.x - 6, s.y - s.h * 0.55, 12, s.h * 0.55, filled = true, roundness = 3
    )
    # the canopy sits up high, so a character behind the tree still shows below it
    nim2d.setColor(s.color)
    nim2d.circle(s.x, s.y - s.h * 0.66, s.h * 0.33, filled = true)
    nim2d.setColor(255, 255, 255, 26) # a touch of highlight
    nim2d.circle(s.x - s.h * 0.12, s.y - s.h * 0.74, s.h * 0.12, filled = true)
  of kChar:
    nim2d.setColor(s.color) # body
    nim2d.rectangle(
      s.x - 11, s.y - s.h * 0.6, 22, s.h * 0.6, filled = true, roundness = 8
    )
    nim2d.setColor(250, 224, 190) # head
    nim2d.circle(s.x, s.y - s.h * 0.74, s.h * 0.2, filled = true)

var
  sprites: seq[Sprite]
  playerIdx = 0
  sorted = true
  font: Font

let n2d = newNim2d("nim2d - ysort", 100, 60, W.cint, H.cint, rgb(70, 92, 66))
let queue = newDrawQueue[Sprite]()

n2d.load = proc(nim2d: Nim2d) =
  font = newFont(getAppDir() / "font.ttf", 18)
  # A field of trees in loose rows so there is a clear front and back. Trees go
  # in first, so drawing in plain array order (sorting off) puts every character
  # on top of every tree, which is the wrong look the sort exists to fix.
  for row in 0 ..< 3:
    for col in 0 ..< 5:
      let jitter = float((row * 7 + col * 13) mod 40) - 20
      sprites.add Sprite(
        x: 90.0 + col.float * 155 + jitter,
        y: 160.0 + row.float * 150 + jitter,
        h: 104.0 + float((row * 5 + col * 11) mod 44),
        kind: kTree,
        color: rgb(40, 120 + (row * 9 + col * 7) mod 90, 52),
      )
  playerIdx = sprites.len
  sprites.add Sprite(x: W / 2, y: H / 2, h: 78, kind: kChar, color: rgb(235, 90, 70))
  sprites.add Sprite(
    x: 150, y: 230, h: 66, kind: kChar, color: rgb(240, 190, 70), vx: 74, vy: 48
  )
  sprites.add Sprite(
    x: 660, y: 360, h: 66, kind: kChar, color: rgb(90, 160, 235), vx: -60, vy: 66
  )
  sprites.add Sprite(
    x: 420, y: 520, h: 66, kind: kChar, color: rgb(195, 120, 230), vx: 68, vy: -54
  )

n2d.update = proc(nim2d: Nim2d, dt: float) =
  let step = 250.0 * dt
  var dx, dy = 0.0
  if isDown(Key.a) or isDown(Key.left):
    dx -= step
  if isDown(Key.d) or isDown(Key.right):
    dx += step
  if isDown(Key.w) or isDown(Key.up):
    dy -= step
  if isDown(Key.s) or isDown(Key.down):
    dy += step
  sprites[playerIdx].x = clamp(sprites[playerIdx].x + dx, 24.0, W.float - 24)
  sprites[playerIdx].y = clamp(sprites[playerIdx].y + dy, 96.0, H.float - 24)
  for s in sprites.mitems: # bounce the wandering critters off the field edges
    if s.vx == 0 and s.vy == 0:
      continue
    s.x += s.vx * dt
    s.y += s.vy * dt
    if s.x < 40 or s.x > W.float - 40:
      s.vx = -s.vx
    if s.y < 116 or s.y > H.float - 30:
      s.vy = -s.vy

n2d.keydown = proc(nim2d: Nim2d, key: Key) =
  if key == Key.space:
    sorted = not sorted
  elif key == Key.escape:
    nim2d.running = false

n2d.draw = proc(nim2d: Nim2d) =
  if sorted:
    for s in sprites:
      queue.add(s.y, s) # queued by feet Y, drawn back to front
    queue.flush(nim2d, drawSprite)
  else:
    for s in sprites:
      drawSprite(nim2d, s)
  nim2d.font = font
  let label =
    (if sorted: "Y-sort ON" else: "Y-sort OFF") & "    Space toggles, WASD moves"
  nim2d.setColor(
    if sorted:
      rgb(150, 235, 150)
    else:
      rgb(235, 160, 150)
  )
  nim2d.print(label, 18, 14)

n2d.play()
