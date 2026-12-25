shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform bool stream=false;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float n(vec2 v){return texture(noise_tex,v).r;}
void fragment(){
 float fine=n(p*.36); float m=n(p*.085); float k=n(p*.024);
 float bank=abs(p.x-5.)+.45*(m-.5);
 if(stream){
    vec2 v=p*vec2(.085,.24);
    float eddy=n(v+vec2(.0,TIME*.11)+.04*m)+.42*n(v*1.6-vec2(TIME*.04,TIME*.08));
    float foam=smoothstep(.87,.91,eddy+max(0.,bank-1.28));
    ALBEDO=mix(mix(vec3(.009,.17,.22),vec3(.029,.53,.49),smoothstep(.15,1.7,bank)),vec3(.51,.89,.76),foam*.86);
    ROUGHNESS=.29;
 }else{
    float dist=min(abs(p.y-1.36*sin((p.x-5.)*.46)),abs(p.x+1.9+p.y*.85));
    dist=min(dist,length(p)-1.5);
    float road=smoothstep(1.05,1.63,dist+(m-.5)*1.48+fine*.4);
    vec3 soil=mix(vec3(.27,.115,.049),vec3(.71,.445,.18),m*.95+fine*.23);
    vec3 grass=mix(vec3(.04,.125,.043),vec3(.34,.48,.072),smoothstep(.18,.84,m*.73+k*.32));
    vec3 base=mix(soil,grass,road);
    base*=.79+fine*.4;
    base*=mix(.54,1.,smoothstep(1.55,2.38,bank));
    ALBEDO=base*mix(.68,1.12,smoothstep(.37,.52,k));
    ROUGHNESS=1.;
 }
}
