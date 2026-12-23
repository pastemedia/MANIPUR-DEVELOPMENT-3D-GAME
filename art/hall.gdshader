shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D cloth : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D fruit : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D wood : source_color,filter_linear_mipmap,repeat_enable;
uniform float selection=-12.;
varying vec3 p;
varying vec3 n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=mat3(MODEL_MATRIX)*NORMAL;
}
void fragment(){
 vec3 base=COLOR.rgb;
 float photo=0.;
 if(UV.x>=11.){
  base=texture(fruit,UV-vec2(11.,0.)).rgb;
  photo=1.;
 }else if(UV.x>=10.){
  base=texture(cloth,UV-vec2(10.,0.)).rgb;
  photo=1.;
 }else if(UV.x==1.){
  base*=.5+2.5*texture(wood,p.yz+p.zx*.51).r;
 }else if(UV.x==2.){
  vec2 tile=fract(p.xz*.7);
  base*=.54+texture(fruit,vec2(.409,.32)+tile*.108).r;
  base*=smoothstep(.0,.018,min(tile.x,tile.y))*.29+.71;
  base*=.48+.52*smoothstep(.66,1.62,abs(p.z-.4));
 }
 if(UV.x==4.){
  base*=.63+.7*texture(fruit,vec2(.25,.39)+fract(p.xz*3.2)*.064).r;
 }else if(UV.x==5.){
  base*=.54+.72*texture(fruit,vec2(.617,.814)+fract(p.xz*2.1)*.075).r;
 }
 float dx=mod(p.x+1.2,2.4)-1.2;
 vec3 lamp=vec3(-dx,2.76-p.y,.08-p.z);
 float diffuse=abs(dot(n,normalize(lamp)));
 float pool=1./(1.+.25*dot(lamp,lamp));
 vec3 shade=vec3(.38,.42,.46)+vec3(.84,.7,.51)*(.39+diffuse)*pool;
 shade+=vec3(.26,.22,.19)*photo;
 shade*=.71+.29*smoothstep(.0,.58,p.y);
 if(UV.x==1. && p.y>.84 && p.y<.86)shade*=.72;
 if(UV.x==4.||UV.x==5.)shade*=.54+.56*smoothstep(.9,1.16,p.y);
 if(UV.x==2.)shade*=.63+.37*smoothstep(.7,1.6,abs(p.z-.45));
 shade+=vec3(.14,.12,.09)*(1.-smoothstep(.84,1.15,abs(p.x-selection)));
 if(UV.x==3.)shade=vec3(1.6);
 ALBEDO=base*shade;
}
