extends SceneTree
func _initialize(): call_deferred("verify")
func verify():
    var stage = load("res://main.tscn").instantiate()
    root.add_child(stage)
    await process_frame
    var eye: Camera3D=stage.camera
    var px=eye.unproject_position(Vector3.ZERO).y-eye.unproject_position(Vector3.UP*2.35*stage.hero.scale.y).y
    var ratio=px/root.get_visible_rect().size.y
    print("Hero height: ",ratio)
    if ratio<.07 or ratio>.105:
        quit(1)
        return
    var key:=InputEventKey.new()
    key.keycode=KEY_D
    key.pressed=true
    Input.parse_input_event(key)
    for i in 120: await physics_frame
    key.pressed=false
    Input.parse_input_event(key)
    print("Position after bridge: ",stage.world.pos)
    quit(0 if stage.world.pos.x>9 else 2)
