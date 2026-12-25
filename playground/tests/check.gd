extends SceneTree
func _initialize():
    if not ResourceLoader.exists("res://src/sim/world.gd"):
        print("FAIL: no playable crossing")
        quit(1)
        return
    var world = load("res://src/sim/world.gd").new()
    world.step(Vector2(1,1))
    assert(is_equal_approx(world.pos.length(), 5.0/60))
    world.pos = Vector2(0,4)
    for i in 100: world.step(Vector2.RIGHT)
    assert(world.pos.x < 3.1)
    world.pos = Vector2.ZERO
    for i in 120: world.step(Vector2.RIGHT)
    assert(world.pos.x > 9.5)
    world.step(Vector2(NAN, INF))
    assert(world.pos.is_finite())
    print("PASS crossing and movement")
    quit()
