shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
uniform sampler2D shops : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D weaves : source_color,filter_linear_mipmap,repeat_disable;
varying vec2 storefront;
uniform sampler2D asphalt : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D brick_map : source_color,filter_linear_mipmap,repeat_enable;
uniform bool market=false;
uniform float dark;
uniform float wet;
uniform float phase;
uniform float traffic;
varying vec3 p;
varying vec3 n;
varying flat float kind;
float grain(vec2 s){
 vec3 q=fract(vec3(s.xyx)*.1031);
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
void vertex(){
 kind=UV.x;
 storefront=vec2(UV.x-20.,UV.y);
 float limb=UV.y;
 if(kind<20. && abs(limb)>.5){
  float pivot=abs(limb)>1.5?1.33:.87;
  float swing=sin(phase*6.25+MODEL_MATRIX[3].z*1.25)*sign(limb)*(abs(limb)>1.5?-.37:.40);
  float a=VERTEX.y-pivot;
  VERTEX.xy=vec2(VERTEX.x*cos(swing)-sin(swing)*a,VERTEX.x*sin(swing)+cos(swing)*a+pivot);
  if(abs(limb)<1.5) VERTEX.x-=max(0.,.45-VERTEX.y)*max(0.,sin(swing*3.));
 }
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=mat3(MODEL_MATRIX)*NORMAL;
}
void fragment(){
 NORMAL=normalize(NORMAL);
 vec3 base=COLOR.rgb;
 vec3 light=vec3(0.);
 float rough=.82;
 vec2 uv=abs(n.y)>.65?p.xz:vec2(p.x+p.z,p.y);
 float noise=grain(floor(uv*48.0))-.5;
 base*=1.+noise*.085;
 if(kind>=20.){
  base=kind>21.5 ? texture(weaves,storefront-vec2(2.,0.)).rgb*1.34 : texture(shops,storefront).rgb*1.14;
  light+=base*(.18+dark*.44);
 }else if(kind==1. || kind==9.){
  float lit=step(.32,grain(floor(p.xy*.34)));
  base*=.56+.25*VIEW.y;
  rough=.28;
  if(kind==9.){
   float sheen=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
   vec3 reflection=texture(shops,vec2(fract(.12*p.x+.15*p.z+.4*VIEW.x),.39-.10*sin(p.y*3.))).rgb;
   light+=(1.-dark)*(.13+.25*sheen)*reflection;
  }
  light+=dark*mix(vec3(.018,.024,.042),vec3(1.,.57,.19),lit)*(kind==1.?1.:.105);
  light+=vec3(.09,.15,.19)*(1.-dark)*(1.-smoothstep(.05,.64,abs(NORMAL.z)));
 }else if(kind==2.){
  light=COLOR.rgb*(.3+dark*1.75);
 }else if(kind==3.){
  float lane=abs(p.z-15.5);
  base=mix(base,texture(asphalt,uv*.15).rgb,.72)*(.88+.11*sin(lane*3.7));
  rough=mix(.82,.16,wet);
  base*=1.-.36*wet;
  float gap=mod(p.x+1.,15.)-7.5;
  float lamps=exp(-.104*gap*gap-.17*(lane-4.)*(lane-4.));
  light+=vec3(.42,.26,.094)*dark*lamps*(.62+wet);
  float stream=p.z<15.5?p.x:-p.x-18.;
  float head=mod(stream-traffic+10.,20.);
  float lateral=abs(lane-2.35);
  float cone=smoothstep(1.8,2.9,head)*(1.-smoothstep(3.,9.,head));
  light+=vec3(.49,.43,.31)*dark*cone*(1.-smoothstep(.51,1.+head*.16,lateral));
  light+=vec3(.19,.13,.056)*wet*dark*exp(-gap*gap*1.9)*(.9+noise);
 }else if(kind==4.){
  vec2 brick=uv*vec2(2.8,7.);
  brick.x+=.5*mod(floor(brick.y),2.);
  base=mix(base,texture(brick_map,uv*vec2(.21,-.21)).rgb,.65);
  if(min(fract(brick.x),fract(brick.y))<.047)base*=.89;
 }else if(kind==5.){
  float leaves=grain(floor(uv*9.))*.4+grain(floor(uv*2.4))*.34;
  base*=.67+leaves;
  light+=base*.22*(1.-dark);
 }else if(kind==6.){
  base*=.73+.14*grain(floor(uv*1.14));
  if(min(fract(uv.x*1.14),fract(uv.y*1.14))<.015)base*=.66;
  rough=.75-.4*wet;
 }else if(kind==7.){
  light+=vec3(.092,.13,.16)*(1.-dark);
 }else if(kind==8.){
  METALLIC=.35;
  rough=.31;
  light+=dark*vec3(.55,.28,.029);
 }
 if(p.y>.3 && (market ? abs(p.x)>5.3 : p.z<5.3) && kind!=7.){
  light+=dark*base*vec3(.83,.55,.29)*(.27+.73*pow(abs(cos(.41*(market?p.z:p.x))),4.))*exp(-.085*p.y);
 }
 ALBEDO=base;
 EMISSION=light;
 ROUGHNESS=rough;
}
