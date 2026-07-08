import std/unittest
import nim2d/types
import nim2d/ysort

# The queue is pure ordering logic with no GPU device, so it tests headlessly.
# The draw proc just records the order items come out in; its Nim2d argument is
# unused and passed as nil.

proc drained[T](q: DrawQueue[T]): seq[T] =
  var order: seq[T]
  q.flush(nil) do(nim2d: Nim2d, item: T):
    order.add item
  order

suite "depth order":
  test "a larger y draws later, so it lands in front":
    let q = newDrawQueue[int]()
    q.add(30.0, 3)
    q.add(10.0, 1)
    q.add(20.0, 2)
    check q.drained() == @[1, 2, 3]

  test "items level with each other keep insertion order":
    let q = newDrawQueue[string]()
    q.add(5.0, "a")
    q.add(5.0, "b")
    q.add(5.0, "c")
    check q.drained() == @["a", "b", "c"]

  test "layers draw in bands, y sorts within a band":
    let q = newDrawQueue[string]()
    q.add(1, 100.0, "fg-high")
    q.add(0, 50.0, "bg-low")
    q.add(1, 10.0, "fg-low")
    q.add(0, 90.0, "bg-high")
    check q.drained() == @["bg-low", "bg-high", "fg-low", "fg-high"]

  test "the layerless add lands in layer 0, below a higher band":
    let q = newDrawQueue[string]()
    q.add(1, 5.0, "over")
    q.add(999.0, "under")
    check q.drained() == @["under", "over"]

suite "queue housekeeping":
  test "flush empties the queue":
    let q = newDrawQueue[int]()
    q.add(1.0, 1)
    q.add(2.0, 2)
    check q.len == 2
    discard q.drained()
    check q.len == 0

  test "clear drops items so flush draws nothing":
    let q = newDrawQueue[int]()
    q.add(1.0, 1)
    q.clear()
    check q.len == 0
    var drew = 0
    q.flush(nil) do(nim2d: Nim2d, item: int):
      inc drew
    check drew == 0
