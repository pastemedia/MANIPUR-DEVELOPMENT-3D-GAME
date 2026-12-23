shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D timber:repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 uv=vec2(p.y+p.z,p.x+p.z*.05)*.54;
 float grain=texture(timber,uv).r;
 float shade=clamp(.68+grain*1.6,.63,1.25);
 float waterline=smoothstep(0.,.5,p.y);
 ALBEDO=COLOR.rgb*shade*mix(.67,1.,waterline);
}
