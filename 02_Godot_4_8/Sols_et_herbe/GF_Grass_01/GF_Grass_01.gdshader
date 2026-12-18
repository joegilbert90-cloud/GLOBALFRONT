shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
instance uniform float intensite : hint_range(0.,2.,.01) = 1.;
instance uniform vec2 direction = vec2(.92,.38);
instance uniform float vitesse : hint_range(0.,3.,.01) = 1.;
instance uniform float rafales : hint_range(0.,2.,.01) = 1.;
instance uniform float frequence_feuilles : hint_range(0.,6.,.01) = 2.2;
instance uniform float phase_locale : hint_range(0.,6.2832,.01) = 0.;
uniform sampler2D brins : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 extinction_m = vec2(16.,26.);
varying float seuil;
varying vec3 nuance;
void vertex(){
 vec3 origine=MODEL_MATRIX[3].xyz;
 float dist=distance(CAMERA_POSITION_WORLD,origine);
 float loin=smoothstep(extinction_m.x,extinction_m.y,dist);
 vec2 axe=direction/max(length(direction),.0001);
 vec3 d=vec3(axe.x,0.,axe.y);
 vec2 vent=vec2(dot(d,normalize(MODEL_MATRIX[0].xyz)),dot(d,normalize(MODEL_MATRIX[2].xyz)));
 float alea=fract(dot(origine.xz,vec2(.0713,.1371))+.618034*float(INSTANCE_ID));
 float phase=TAU*alea+phase_locale;
 float t=TIME*vitesse;
 float vague=t-dot(origine.xz,axe)*.39+phase_locale;
 float souffle=sin(vague*.92)+.42*sin(vague*1.47+.42);
 float rafale=rafales*smoothstep(.46,1.32,souffle);
 float f=UV2.x;
 float p=UV2.y*TAU+.68*phase;
 float oscillation=.50+.38*sin(3.1*vague+.4*phase+.25*p)+.15*sin(5.6*t+p);
 float rapide=sin(TAU*frequence_feuilles*t+p);
 float a=intensite*f*f*(.66+.86*rafale);
 vec2 decal=vent*(.044*oscillation+.0045*rapide)+vec2(-vent.y,vent.x)*.011*sin(t*3.85+p);
 decal*=a;
 VERTEX.xz+=decal;
 VERTEX.y-=min(.055,dot(decal,decal)*2.25);
 VERTEX.y*=1.-loin;
 NORMAL=normalize(NORMAL+vec3(decal.x,0.,decal.y)*1.45);
 seuil=mix(.415,.22,smoothstep(1.,14.,dist))+.83*loin;
 nuance=mix(vec3(.88,.91,.78),vec3(1.08,1.,.92),alea)*mix(.55,.84,smoothstep(0.,.82,f));
}
void fragment(){
 vec4 c=texture(brins,UV);
 ALPHA=c.a;
 ALPHA_SCISSOR_THRESHOLD=seuil;
 vec3 teinte=mix(c.rgb,vec3(dot(c.rgb,vec3(.25,.61,.14))),.19);
 ALBEDO=teinte*nuance;
 NORMAL=normalize(NORMAL* (FRONT_FACING ? 1. : -1.) + VIEW_MATRIX[1].xyz*2.4);
 ROUGHNESS=.88;
 EMISSION=ALBEDO*.13;
}
