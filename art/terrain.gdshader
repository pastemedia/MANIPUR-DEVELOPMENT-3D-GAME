shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D valley : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D east : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D hills : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D lake : filter_linear_mipmap,repeat_disable;
uniform float view_size=42.;
varying vec3 p;
varying float inside;
void vertex(){
 p=VERTEX;
 inside=COLOR.r;
}
float wave(vec2 pos){
 return sin(pos.x*72.+sin(pos.y*29.+TIME)*1.3+TIME*1.4)*sin(pos.y*165.+pos.x*23.+TIME);
}
void fragment(){
 vec2 uv=(p.xz+vec2(49.692,35.298))/vec2(67.064,70.818);
 vec2 edge=min(uv,1.-uv);
 float fade=smoothstep(.003,.105,min(edge.x,edge.y));
 vec3 sat=texture(valley,uv).rgb;
 vec2 euv=(p.xz-vec2(6.262,-35.298))/vec2(99.788,70.818);
 float side=smoothstep(.006,.086,euv.x);
 sat=mix(sat,texture(east,euv).rgb,side);
 fade=smoothstep(.004,.09,min(min(uv.x,1.-euv.x),edge.y));
 vec3 high=texture(hills,p.xz/270.+.5).rgb;
 vec3 n=normalize(cross(dFdx(p),dFdy(p)));
 if(n.y<0.) n=-n;
 float sunlight=dot(n,normalize(vec3(-.68,.86,.24)));
 float shade=.82+.34*sunlight;
 vec3 forest=vec3(.056,.138,.102);
 vec3 dry=vec3(.58,.60,.29);
 sat=mix(sat, mix(forest,dry,smoothstep(.19,.57,sat.g)),.28);
 sat=sat*vec3(1.10,1.17,1.07)+vec3(.025,.058,.053);
 vec3 land=mix(high,sat,fade)*shade;
 vec2 lakeuv=(p.xz+vec2(25.,0.))/32.;
 float mask=texture(lake,lakeuv).r;
 float m=mask*step(0.,min(min(lakeuv.x,lakeuv.y),min(1.-lakeuv.x,1.-lakeuv.y)));
 float open=1.-smoothstep(.18,.43,sat.g);
 float glint=wave(p.xz)*.018*(1.-smoothstep(6.,20.,view_size))+sin(p.z*6.+sin(p.x*3.+TIME*.4))*.014;
 vec3 water=mix(vec3(.15,.43,.45),vec3(.07,.31,.39),open)+vec3(glint);
 land=mix(land,water,m*(.16+.72*open));
 land=mix(vec3(.105,.217,.25)*shade,land,smoothstep(.0,.8,inside));
 float haze=clamp((p.y*.013)+.035,0.,.26);
 ALBEDO=mix(land,vec3(.55,.68,.79),haze);
}
