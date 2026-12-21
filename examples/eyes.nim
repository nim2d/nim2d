import std/[math]
import nim2d

const
  W = 530
  H = 400

let n2d =
  newNim2d("nim2d - eyes", 100, 100, W.cint, H.cint, (0'u8, 0'u8, 0'u8, 255'u8))

n2d.draw = proc(nim2d: Nim2d) =
    proc drawEye(eyeX, eyeY: float) =
        var distanceX: float = mouseX() - eyeX
        var distanceY: float = mouseY() - eyeY
        var distance: float = min(math.sqrt(distanceX^2 + distanceY^2), 30)
        var angle: float = arctan2(distanceY, distanceX)

        var pupilX: float = eyeX + (cos(angle) * distance)
        var pupilY: float = eyeY + (sin(angle) * distance)

        nim2d.setColor(255, 255, 255)
        nim2d.circle(eyeX, eyeY, 50, true)

        nim2d.setColor(0, 0, 102)
        nim2d.circle(pupilX, pupilY, 15, true)

    drawEye(200, 200)
    drawEye(330, 200)

n2d.play()
