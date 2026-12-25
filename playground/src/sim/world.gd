extends RefCounted
var pos := Vector2.ZERO
var obstacles: Array[Vector3] = []
var facing := Vector2(0.7,-0.7)
var walking := false

func valid(p: Vector2) -> bool:
    if absf(p.x-2) > 14 or absf(p.y)>9: return false
    if absf(p.x-5)<2.05 and absf(p.y)>1.16: return false
    for o in obstacles:
        if p.distance_squared_to(Vector2(o.x,o.y)) < o.z*o.z: return false
    return true

func step(move: Vector2, aim := Vector2.ZERO):
    if not move.is_finite() or not aim.is_finite(): return
    var old := pos
    var delta := move.limit_length()*5.0/60
    for d in [Vector2(delta.x,0), Vector2(0,delta.y)]:
        if valid(pos+d): pos+=d
    walking = old!=pos
    if aim.length_squared()>0.01: facing=aim.normalized()
    elif walking: facing=(pos-old).normalized()
