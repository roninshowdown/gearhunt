extends Node3D
const World = preload("res://src/sim/world.gd")
var world := World.new()
var kit := preload("res://src/view/kit.gd").new()
var hero := Node3D.new()
var body := Node3D.new()
var camera := Camera3D.new()
var info := Label.new()
var low := "--low" in OS.get_cmdline_user_args()
var tilt := 57.0
var zoom := 28.0
var t := 0.0
var stride := 0.0
var swing := 0.0
var target := Vector3.ZERO
var capture := "--shot" in OS.get_cmdline_user_args()
var ticks := 0

func _ready():
    if low:
        Engine.max_fps=30
        get_window().size=Vector2i(1200,800)
        get_viewport().msaa_3d=Viewport.MSAA_DISABLED
    add_child(kit)
    world.obstacles=kit.build(low)
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-53,-42,0)
    sun.light_color=Color("fff0cb")
    sun.light_energy=1.06
    sun.shadow_enabled=not low
    sun.directional_shadow_max_distance=58
    add_child(sun)
    var env:=Environment.new()
    env.background_mode=Environment.BG_COLOR
    env.background_color=Color("89aead")
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("cedaff")
    env.ambient_light_energy=.48
    env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
    env.glow_enabled=not low
    env.glow_intensity=.39
    env.ssao_enabled=not low
    env.ssao_radius=1.4
    env.ssao_intensity=3
    camera.environment=env
    camera.fov=34
    add_child(camera)
    add_child(hero)
    hero.add_child(body)
    for id in ["body","helm","leg","leg2","cloak","blade"]:
        kit.show_mesh(body,kit.model("leg" if id=="leg2" else id),Vector3.ZERO).name=id
    body.get_node("helm").position.y=1.83
    body.get_node("cloak").position.y=1.48
    body.get_node("blade").position=Vector3(.58,.85,-.22)
    var ring:=TorusMesh.new()
    ring.inner_radius=.82
    ring.outer_radius=.855
    kit.show_mesh(hero,ring,Vector3.UP*.04,"42efff")
    info.position=Vector2(20,16)
    info.add_theme_constant_override("outline_size",6)
    info.add_theme_color_override("font_outline_color",Color("152326"))
    add_child(info)
    frame_camera()

func frame_camera():
    var a:=deg_to_rad(tilt)
    camera.position=target+Vector3(0,sin(a),cos(a))*zoom
    camera.look_at(target)

func _unhandled_input(e):
    if e is InputEventMouseButton and e.pressed:
        if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom=maxf(13,zoom-1)
        if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom=minf(33,zoom+1)
    if e is InputEventKey and e.pressed:
        match e.keycode:
            KEY_ESCAPE: get_tree().quit()
            KEY_F1: info.visible=not info.visible
            KEY_F11: get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
            KEY_R: zoom=28; tilt=57

func axis(a,b): return float(Input.is_key_pressed(a))-float(Input.is_key_pressed(b))

func _physics_process(dt):
    var move:=Vector2(axis(KEY_D,KEY_A),axis(KEY_S,KEY_W))
    var aim:=Vector2.ZERO
    tilt=clampf(tilt+axis(KEY_E,KEY_Q)*dt*30,45,72)
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        var mouse:=get_viewport().get_mouse_position()
        var p=Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
        if p!=null: aim=Vector2(p.x,p.z)-world.pos
        if swing<=0: swing=.52
    if capture: move=Vector2.ZERO
    world.step(move,aim)

func _process(dt):
    t+=dt
    ticks+=1
    swing=maxf(0,swing-dt)
    var p:=world.pos
    var deck:=.14*(1.-smoothstep(2.77,3.43,absf(p.x-5))) if absf(p.y)<1.55 else 0.
    hero.position=Vector3(p.x,deck,p.y)
    target=target.lerp(hero.position,1-exp(-11*dt))
    frame_camera()
    hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-world.facing.x,-world.facing.y),1-exp(-18*dt))
    if world.walking: stride+=dt*13
    var gait:=sin(stride) if world.walking else 0.
    body.position.y=.024*sin(t*3)+.09*absf(gait)
    for side in [-1,1]:
        var leg=body.get_node("leg" if side<0 else "leg2")
        leg.position=Vector3(.216*side,.73,0)
        leg.rotation.x=gait*side*.63
    body.get_node("cloak").rotation.x=-.1+.08*sin(t*6)-(.32 if world.walking else 0.)
    var cut:=sin(PI*swing/.52)
    body.get_node("blade").rotation=Vector3(-.6-cut*1.1,cut*1.85,-.84+cut)
    body.rotation.y=cut*.5
    kit.gate.get_node("Core").rotation.y=t
    kit.gate.get_node("Core").position.y=.19*sin(t*2.7)
    for tree in kit.trunks:
        var d=tree.position-hero.position
        tree.visible=not (absf(d.x)<2.35 and d.z>-.25 and d.z<5.4)
    info.text=tr("ERLENFURT    /    %s     •     %d FPS     •     %d°") % ["Surface" if low else "Forward+",Engine.get_frames_per_second(),tilt]
    if capture and ticks==50:
        await RenderingServer.frame_post_draw
        var file:=OS.get_user_data_dir()+"/"+("low" if low else "high")+".png"
        var err:=get_viewport().get_texture().get_image().save_png(file)
        print(file," ",err)
        get_tree().quit(err)
