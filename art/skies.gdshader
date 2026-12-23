shader_type sky;
uniform float dark;
uniform float damp;
uniform float dusk;
uniform float phase;
float rand(vec2 p){
 vec3 q=fract(p.xyx*.1031);
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float cloud(vec2 v){
 vec2 p=floor(v), f=smoothstep(vec2(0.),vec2(1.),fract(v));
 return mix(mix(rand(p),rand(p+vec2(1,0)),f.x),mix(rand(p+vec2(0,1)),rand(p+vec2(1)),f.x),f.y);
}
void sky(){
 float altitude=max(EYEDIR.y,.0);
 vec3 h=mix(vec3(.84,.92,.97),vec3(.22,.52,.83),smoothstep(0.,.55,altitude));
 h=mix(h,vec3(1.,.51,.24),dusk*exp(-altitude*3.));
 h=mix(h,vec3(.025,.051,.114)+.105*exp(-altitude*6.),dark);
 vec2 coord=EYEDIR.xz*1.32/(.07+altitude)+vec2(phase*.017,0);
 float c=.56*cloud(coord)+.29*cloud(coord*2.7)+.15*cloud(coord*6.);
 float amount=smoothstep(.48-.3*damp,.73,c);
 h=mix(h,mix(vec3(.99,.98,.97),vec3(.40,.47,.54),damp)*(1.-.82*dark),amount);
 h+=vec3(.7)*step(.9974,rand(floor(EYEDIR.xy*430.)))*dark*(1.-amount)*smoothstep(.0,.18,altitude);
 COLOR=h;
}
