shader_type canvas_item;
uniform float aspect=1.5;
void fragment(){
 vec2 uv=UV;
 uv.x=.5+(uv.x-.5)*min(1.,aspect/1.5);
 uv.y=.47+(uv.y-.47)*min(1.,1.5/aspect);
 float depth=smoothstep(.59,.94,uv.y);
 float waves=sin(uv.y*334.+TIME*2.+4.*sin(uv.x*19.+TIME))+.62*sin(uv.y*511.-TIME*2.4+uv.x*44.);
 uv.x+=depth*.0025*waves;
 uv.y+=depth*.0014*waves;
 COLOR=texture(TEXTURE,uv);
 COLOR.rgb+=depth*.015*waves;
}
