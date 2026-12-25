shader_type spatial;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=min(1.0,max(0.,VERTEX.y))*.052*sin(TIME*1.95+p.z*.8+p.x*.72);
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=.94;}
