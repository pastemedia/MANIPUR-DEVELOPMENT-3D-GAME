shader_type canvas_item;
uniform float phase;
uniform float night;
uniform float damp;
uniform float rain;
uniform float amber;
uniform float mist;
uniform bool street;
float hash(vec2 p){
 vec3 q=fract(p.xyx*.1031);
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
void fragment(){
 vec2 v=UV;
 vec3 tint=mix(vec3(.08,.16,.30),vec3(.67,.73,.74),mist);
 float alpha=street?0.:night*.53+damp*.11+mist*.18;
 if(!street){tint=mix(tint,vec3(.98,.48,.18),amber);alpha+=amber*.105;}
 if(rain>.01){
  vec2 p=vec2((v.x+.13*v.y)*237.,v.y*21.-phase*20.);
  p.y+=hash(vec2(floor(p.x),2.0))*9.;
  float id=hash(floor(p));
  float drops=step(.76,id)*step(abs(fract(p.x)-.5),.103)*smoothstep(.2,.95,fract(p.y))*rain;
  tint=mix(tint,vec3(.83,.91,1.),step(.001,drops));
  alpha+=drops*.48;
 }
 COLOR=vec4(tint,clamp(alpha,0.,.85));
}
