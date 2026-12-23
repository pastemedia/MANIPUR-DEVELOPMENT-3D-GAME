shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D original : source_color,filter_linear_mipmap,repeat_disable;
uniform float night;
uniform float wet;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec3 rgb=texture(original,UV).rgb * COLOR.r;
 float shade=.46+.54*max(0.,NORMAL.z);
 ALBEDO=rgb*(.73-.17*wet);
 EMISSION=rgb*(.34-.24*night)*shade + vec3(1.,.66,.32)*night*rgb*(.39+.40*pow(abs(cos(pos.x*.54)),4.));
 ROUGHNESS=.9-.32*wet;
}
