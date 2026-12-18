shader_type spatial;
// Plan de contrôle de 12 m. Coordonnées UV communes aux deux sols.
uniform sampler2D terre_col : source_color, filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D terre_n : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D terre_orm : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D herbe_col : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D herbe_n : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D herbe_orm : filter_linear_mipmap_anisotropic,repeat_enable;

float hash2(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float terre(vec2 p){
 vec2 i=floor(p);
 vec2 t=fract(p);
 t=t*t*(3.0-2.0*t);
 return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),t.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.)),t.x),t.y)-.5;
}
void fragment(){
 vec2 p=(UV-.5)*12.;
 vec2 st=UV*3.;
 vec3 c=texture(herbe_col,st).rgb;
 vec3 o=texture(herbe_orm,st).rgb;
 float bord=p.x-.19*p.y+.29*sin(p.y*3.1+.8)+.72*terre(p*1.9+5.)+.34*terre(p*5.6)+.16*terre(p*14.5);
 float w=smoothstep(-.31,.27,bord+clamp((c.g-.104)*1.4,-.11,.21)+.19*(o.g-.65));
 ALBEDO=mix(texture(terre_col,st).rgb,c,w);
 NORMAL_MAP=mix(texture(terre_n,st).rgb,texture(herbe_n,st).rgb,w);
 vec3 packed_orm=mix(texture(terre_orm,st).rgb,o,w);
 AO=packed_orm.r;
 AO_LIGHT_AFFECT=.32;
 ROUGHNESS=packed_orm.g;
 METALLIC=packed_orm.b;
}
