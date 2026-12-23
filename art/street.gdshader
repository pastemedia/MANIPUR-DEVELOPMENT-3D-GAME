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
uniform float travel;
uniform float brake;
uniform bool passenger=false;
uniform float stride=1.;
uniform float wave=0.;
uniform sampler2D portico : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D bazaar : source_color,filter_linear_mipmap,repeat_disable;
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
 if(kind>=11. && kind<=13.){
  float radius=kind==11.?.25:(kind==12.?.333:.46);
  float angle=-(market && MODEL_MATRIX[3].x<0.?travel:traffic)/radius;
  vec2 wheel=VERTEX.xy-vec2(limb,radius);
  VERTEX.xy=vec2(cos(angle)*wheel.x-sin(angle)*wheel.y,sin(angle)*wheel.x+cos(angle)*wheel.y)+vec2(limb,radius);
 }else if(kind<11. && abs(limb)>.5){
  float cycle=phase*6.25+(passenger?0.:MODEL_MATRIX[3].x*.36);
  float step_phase=cycle+(limb<0.?3.141593:0.);
  if(abs(limb)>2.5){
   VERTEX.x+=sin(cycle)*.047*stride*max(0.,.84-VERTEX.y);
  }else{
   bool arm=abs(limb)>1.5;
   float pivot=arm?1.34:.885;
   float swing=sin(step_phase)*stride*(arm?-.36:.31);
   float hinge=arm?1.11:.49;
   if(VERTEX.y<hinge){
    float bend=arm?.31+stride*.14*cos(step_phase):-.7*max(0.,-cos(step_phase))*stride;
    vec2 v=VERTEX.xy-vec2(0.,hinge);
    VERTEX.xy=vec2(v.x*cos(bend)-v.y*sin(bend),v.x*sin(bend)+v.y*cos(bend)+hinge);
   }
   if(limb>1.5)swing+=wave*(2.25+.16*sin(phase*8.));
   float a=VERTEX.y-pivot;
   VERTEX.xy=vec2(VERTEX.x*cos(swing)-sin(swing)*a,VERTEX.x*sin(swing)+cos(swing)*a+pivot);
  }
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
  if(kind>=26.)base=texture(bazaar,storefront-vec2(6.,0.)).rgb*1.25;
  else if(kind>=24.)base=texture(portico,storefront-vec2(4.,0.)).rgb;
  else base=kind>21.5 ? texture(weaves,storefront-vec2(2.,0.)).rgb*1.34 : texture(shops,storefront).rgb*1.14;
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
 }else if(kind==14.){
  light=vec3(1.,.035,.008)*(.22+dark+.99*brake);
 }else if(kind==15.){
  float edge=abs(p.x);
  vec3 grit=texture(asphalt,p.xz*.175).rgb;
  base=mix(base,grit,.74)*(.71+.12*cos(edge*4.8)+noise*.09);
  base*=1.-.32*wet;
  rough=mix(.81,.19,wet);
  float gap=mod(p.z+8.,18.)-9.;
  float pool=exp(-.12*gap*gap-.18*(edge-3.7)*(edge-3.7));
  float streak=exp(-2.3*gap*gap);
  light+=vec3(.68,.39,.13)*dark*(pool*.6+streak*wet*.39);
  float ahead=-p.z-travel;
  float beam=smoothstep(.9,2.1,ahead)*(1.-smoothstep(2.5,10.,ahead));
  light+=vec3(.86,.74,.52)*dark*beam*(1.-smoothstep(.35,.78+.16*ahead,abs(p.x+2.38)));
  base*=1.-.61*exp(-.96*pow(abs(p.x+2.38),2.)-.44*ahead*ahead);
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
