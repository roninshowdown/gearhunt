extends Node3D
var meshes := {}
var batches := {}
var mats := {}
var rng := RandomNumberGenerator.new()
var low := false
var trunks: Array[Node3D] = []
var gate := Node3D.new()

func pigment(tint: String):
    if not mats.has(tint):
        var paint := StandardMaterial3D.new()
        paint.albedo_color=Color(tint) if tint!="paint" else Color.WHITE
        paint.vertex_color_use_as_albedo=tint=="paint"
        if tint=="42efff":
            paint.emission_enabled=true
            paint.emission=Color(tint)
            paint.emission_energy_multiplier=3
        mats[tint]=paint
    return mats[tint]

func model(id: String) -> Mesh:
    if not meshes.has(id):
        var scene = load("res://models/"+id+".glb").instantiate()
        var part = scene if scene is MeshInstance3D else scene.find_children("*","MeshInstance3D",true,false)[0]
        meshes[id]=part.mesh
        scene.free()
    return meshes[id]

func show_mesh(parent,mesh: Mesh,p: Vector3,tint="paint") -> MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.mesh=mesh
    item.position=p
    item.material_override=pigment(tint)
    parent.add_child(item)
    return item

func stamp(id: String, p: Vector3, size: Vector3, yaw=0.0):
    if not batches.has(id): batches[id]=[]
    batches[id].append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p))

func bake():
    var wind := ShaderMaterial.new()
    wind.shader=preload("leaves.gdshader")
    for id in batches:
        var group:=MultiMeshInstance3D.new()
        var batch:=MultiMesh.new()
        batch.transform_format=MultiMesh.TRANSFORM_3D
        batch.mesh=BoxMesh.new() if id.begins_with("#") else model(id)
        batch.instance_count=batches[id].size()
        for i in batch.instance_count: batch.set_instance_transform(i,batches[id][i])
        group.multimesh=batch
        group.material_override=pigment(id) if id.begins_with("#") else pigment("paint")
        if id in ["grass","fern","bloom"]:
            group.material_override=wind
            group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(group)
    for oak in trunks: oak.material_override=wind

func ground():
    var source:=FastNoiseLite.new()
    source.frequency=.025
    source.fractal_octaves=4
    var tex:=ImageTexture.create_from_image(source.get_seamless_image(512,512))
    for river in [false,true]:
        var mesh:=PlaneMesh.new()
        mesh.size=Vector2(3.55,90) if river else Vector2(110,90)
        var surface:=ShaderMaterial.new()
        surface.shader=preload("ground.gdshader")
        surface.set_shader_parameter("noise_tex",tex)
        surface.set_shader_parameter("stream",river)
        show_mesh(self,mesh,Vector3(5,.015 if river else 0,0)).material_override=surface

func arch():
    add_child(gate)
    gate.position=Vector3(-4,1.94,-3.6)
    gate.rotation.y=.36
    for i in 20:
        var a:=TAU*i/20
        var block=show_mesh(gate,BoxMesh.new(),Vector3(sin(a),cos(a),0)*1.85,"c29244" if i%5==0 else "999381")
        block.rotation.z=-a
        block.scale=Vector3(.54,.77,.71) if i%5==0 else Vector3(.54,.48,.53)
        var rune=show_mesh(gate,BoxMesh.new(),block.position+Vector3(0,0,.37),"42efff")
        rune.rotation.z=-a+.785
        rune.scale=Vector3(.11,.11,.08)
    for i in 3:
        var hoop:=TorusMesh.new()
        hoop.outer_radius=1.36+i*.1
        hoop.inner_radius=hoop.outer_radius-.035
        show_mesh(gate,hoop,Vector3.ZERO,"42efff").rotation.x=PI/2
    var gem:=SphereMesh.new()
    gem.radial_segments=5
    gem.rings=2
    show_mesh(gate,gem,Vector3.ZERO,"42efff").name="Core"
    var light:=OmniLight3D.new()
    light.light_color=Color("3adfff")
    light.light_energy=3
    light.omni_range=5
    gate.add_child(light)

func build(small: bool):
    low=small
    rng.seed=416
    ground()
    arch()
    var walls: Array[Vector3]=[Vector3(-4,-3.6,2.12)]
    for i in 12:
        var x:=2.25+i*.5
        for j in 3:
            stamp("#af9877" if (i+j)%3 else "#93806b",Vector3(x,.067,j-1),Vector3(.477,.135,.99))
        for side in [-1,1]:
            stamp("#746459",Vector3(x,.22,side*1.62),Vector3(.485,.46,.32))
            if i%5==0:
                stamp("#655a47",Vector3(x,.52,side*1.62),Vector3(.46,1.04,.46))
                stamp("#c8af88",Vector3(x,1,side*1.62),Vector3(.59,.19,.59))
    for p in [Vector2(-7,-3),Vector2(-6,-6),Vector2(-2,-6.7),Vector2(10,3),Vector2(13,3)]:
        walls.append(Vector3(p.x,p.y,.98))
        var h:=rng.randi_range(2,6)
        for i in h:
            var width:=1.34 if i==0 or i==h-1 else 1.02
            stamp("#988e7a" if i%2 else "#b2a68a",Vector3(p.x,.29+i*.6,p.y),Vector3(width,.58,width),.25+randf_range_local(.08))
        stamp("#668338",Vector3(p.x,.6*h,p.y),Vector3(1.34,.12,1.34),.23)
    for i in 146:
        var z:=randf_range_local(21)
        if absf(z)>1.65:
            stamp("rock",Vector3(5+(1.82+randf_range_local(.24))*(-1 if i%2 else 1),-.09,z),Vector3.ONE*rng.randf_range(.27,.69),z)
    for x in range(-24,30,3):
        for z in range(-20,21,3):
            var p:=Vector3(x+randf_range_local(1),0,z+randf_range_local(1))
            if absf(p.x-5)<2.8 or (absf(p.x-2)<14 and absf(p.z)<9): continue
            if low and (x+z)%2==0: continue
            if absf(p.x-2)<15 and absf(p.z)<10: continue
            var tree=show_mesh(self,model("oak" if rng.randf()<.6 else "elm"),p)
            tree.rotation.y=p.z
            tree.scale=Vector3.ONE*rng.randf_range(.82,1.35)
            trunks.append(tree)
    for v in [Vector2(-8,2),Vector2(-5,5),Vector2(1,-5),Vector2(1.5,8),Vector2(-11,-4),Vector2(9,-4),Vector2(13,-6),Vector2(11,6)]:
        var tree=show_mesh(self,model("elm" if v.x<0 else "oak"),Vector3(v.x,0,v.y))
        trunks.append(tree)
        walls.append(Vector3(v.x,v.y,1.12))
        for j in 7: stamp("fern",tree.position+Vector3(randf_range_local(1.2),0,randf_range_local(1.2)),Vector3.ONE,j)
    for i in (2600 if low else 8200):
        var p:=Vector3(2+randf_range_local(20),0,randf_range_local(14))
        if absf(p.x-5)<2 or (absf(p.z)<1.9 and absf(p.x-5)<3.35): continue
        var road:=minf(absf(p.z-1.36*sin((p.x-5)*.46)),absf(p.x+1.9+p.z*.85))
        if road<1.38 or p.length()<2.65:
            if i%5==0: stamp("rock",p,Vector3(.14,.038,.1),p.x)
            continue
        var plant:="fern" if i%16==0 else ("bloom" if i%13==0 else "grass")
        stamp(plant,p,Vector3.ONE*rng.randf_range(.28,1.03),p.z)
    bake()
    return walls

func randf_range_local(amount: float) -> float:
    return rng.randf_range(-amount,amount)
