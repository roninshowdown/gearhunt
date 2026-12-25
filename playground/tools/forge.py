"""Erlenfurt: original vertex-painted kit. Run with bpy 5.3.1."""
from pathlib import Path
from math import sin, cos, tau
from random import uniform as u, seed, choice
import bpy, bmesh
from mathutils import Vector
seed(241)
out = Path(__file__).resolve().parents[1]/'models'
out.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bm=bmesh.new()
paint=bm.loops.layers.float_color.new('Pigment')

def part(color,p,size,kind=1,rough: float=0,axis=(0,0,1),tilt: float=0):
    if kind==0:
        vv=bmesh.ops.create_cube(bm,size=2)['verts']
    elif kind<0:
        vv=bmesh.ops.create_cone(bm,cap_ends=True,segments=-kind,radius1=1,radius2=tilt or 1,depth=2)['verts']
    else:
        vv=bmesh.ops.create_icosphere(bm,subdivisions=kind,radius=1)['verts']
    q=Vector(axis).to_track_quat('Z','Y')
    rgb=[(c/255)**2.2 for c in bytes.fromhex(color)]
    for v in vv:
        v.co=Vector(p)+q@(Vector([a*b for a,b in zip(v.co,size)])*u(1-rough,1+rough))
    for face in {f for v in vv for f in v.link_faces}:
        face.normal_update()
        light=u(.89,1.08)*(.86+.14*face.normal.z)
        for loop in face.loops: loop[paint]=(*[min(1,c*light) for c in rgb],1)

def twig(a,b,r,c,ratio=.45,n=7):
    d=Vector(b)-Vector(a)
    part(c,Vector(a)+d*.5,(r,r,d.length*.5),-n,0,d,ratio)

def save(name):
    global bm,paint
    mesh=bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    mesh.color_attributes.active_color_index=0
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_vertex_color='ACTIVE',export_materials='NONE',export_yup=True)
    bpy.data.objects.remove(obj,do_unlink=True)
    bm.free()
    bm=bmesh.new()
    paint=bm.loops.layers.float_color.new('Pigment')

for name,colors in [('oak',['234a38','467533','739934','a4bd42']),('elm',['163c38','265d45','489053','82af49'])]:
    twig((0,0,-.2),(.26,0,1.8),.54,'63402b',.64,10)
    twig((.26,0,1.68),(-.25,.12,3.8),.36,'805232')
    for i in range(12):
        a=i*2.4
        x,y=cos(a),sin(a)
        twig((0,0,.68),(x,y,.04),.27,'774629',.12)
        z=2.2+i*.19
        end=Vector((x,y,0))*u(.72,1.55)*(1-i*.045)+Vector((0,0,z))
        twig((.13,0,z-.95),end,.19,'72422d')
        part(colors[0],end,(1,.96,.65),2,.17)
        for j in range(9):
            c=end+Vector((u(-.78,.78),u(-.78,.78),u(.12,.65)))
            part(colors[1+(i>6)],c,(.66,.61,.48),1,.23)
            for k in range(5):
                b=c+Vector((u(-.47,.47),u(-.47,.47),u(.23,.44)))
                part(choice(colors[1 if i<6 else 2:]),b,(.36,.26,.18),1,.18)
    save(name)
part('757878',(0,0,.19),(1,.81,.76),2,.24)
part('657736',(-.12,.06,.71),(.75,.59,.22),2,.14)
save('rock')
for i in range(14):
    a=i*2.4
    twig((u(-.2,.2),u(-.2,.2),-.04),(.38*cos(a),.38*sin(a),u(.16,.55)),.057,choice(['7caa36','477438','b3be45']),.01,3)
save('grass')
for i in range(10):
    a=i*2.4
    tip=Vector((cos(a),sin(a),u(.4,1.3)))*u(.5,.96)
    twig((0,0,0),tip,.028,'699637')
    for j in range(1,8):
        for s in [-1,1]:
            v=tip*(j/8)
            twig(v,v+Vector((cos(a+s),sin(a+s),.26))*(.36-j*.032),.07,'6baf41' if j>4 else '348044',.02,4)
save('fern')
for i in range(6):
    p=Vector((u(-.38,.38),u(-.38,.38),u(.18,.52)))
    twig((p.x,p.y,0),p,.015,'6a9237')
    for j in range(5):part('ffefe1',p+Vector((cos(j*1.257),sin(j*1.257),0))*.069,(.065,.065,.037))
    part('ffc12d',p+Vector((0,0,.04)),(.049,)*3)
save('bloom')
# Armour: local forward +Y in Blender, -Z in Godot
steel='b2cfe0'; gold='ffc054'; iron='26384c'; blue='1260e0'
part(iron,(0,0,0),(.35,.34,.36),2)
part(steel,(0,0,.095),(.36,.35,.32),2)
part(gold,(0,0,.02),(.38,.37,.045),-12)
part(iron,(0,.24,-.06),(.29,.145,.096),2)
part('60faff',(0,.366,-.06),(.21,.024,.025),1)
part(gold,(0,.36,-.09),(.045,.044,.18),1)
for i in range(8):part(blue,(0,-.068*i,.42+i*.028-i*i*.009),(.094,.14,.15-i*.009),2)
save('helm')
part(iron,(0,0,.98),(.4,.26,.46),-9,0,(0,0,1),1.25)
part(steel,(0,0,1.17),(.57,.35,.39),2)
part('663a2a',(0,0,.83),(.465,.33,.109),-10)
part(gold,(0,.33,.84),(.115,.05,.097),0)
part(blue,(0,0,1.45),(.46,.395,.15),2)
for s in [-1,1]:
    for i in range(3):
        part([iron,gold,steel][i],(s*.51,0,1.28+i*.069),(.317-.021*i,.383-.02*i,.16),2)
    part(iron,(s*.554,.09,1.04),(.15,.16,.29),2)
    part(gold,(s*.564,.18,.97),(.18,.19,.067),-8)
    part('593120',(s*.564,.22,.85),(.158,.168,.17),2)
save('body')
for i in range(8):
    part(blue if i!=6 else gold,(0,-.34-i*.07,-.123*i),(.385+i*.026,.066,.094),-8)
save('cloak')
part(iron,(0,0,-.3),(.176,.18,.32),-8)
part(gold,(0,0,-.36),(.19,.19,.05),-8)
part('48303a',(0,.06,-.6),(.201,.29,.125),-8)
part(steel,(0,.175,-.36),(.15,.09,.16),1)
save('leg')
twig((0,0,-.34),(0,0,1.53),.046,'622c25',1)
part(gold,(0,0,-.33),(.095,)*3)
part(gold,(0,0,.21),(.39,.085,.064),-8)
part(steel,(0,0,.89),(.235,.066,.69),-6,0,(0,0,1),.69)
part('f7ffff',(0,0,1.56),(.16,.047,.18),-6,0,(0,0,1),.01)
part(iron,(0,0,.78),(.065,.078,.55),1)
part('22ffff',(0,0,.35),(.11,.097,.132),1)
save('blade')
