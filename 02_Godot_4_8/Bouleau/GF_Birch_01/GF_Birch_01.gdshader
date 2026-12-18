// GLOBAL FRONT | GF_Birch_01 | Godot 4.8 Mobile
// UV2.x = souplesse, UV2.y = déphasage. UV = atlas de 2 × 2 rameaux.
// COLOR conserve la variation de couleur et la patine du pied de l'arbre.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

instance uniform float intensite : hint_range(0.0, 2.0, 0.01) = 1.0;
instance uniform vec2 direction = vec2(0.92, 0.38);
instance uniform float vitesse : hint_range(0.0, 3.0, 0.01) = 1.0;
instance uniform float rafales : hint_range(0.0, 2.0, 0.01) = 1.0;
instance uniform float frequence_feuilles : hint_range(0.0, 6.0, 0.01) = 2.2;
instance uniform float phase_locale : hint_range(0.0, 6.2832, 0.01) = 0.0;

uniform bool feuillage = false;
uniform sampler2D couleur : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rugosite_metal : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float seuil_alpha : hint_range(0.1,0.8) = 0.365;
varying float loin;

void vertex() {
    vec3 origine = MODEL_MATRIX[3].xyz;
    float distance_camera = distance(CAMERA_POSITION_WORLD, origine);
    loin = smoothstep(24.0, 82.0, distance_camera);
    vec2 dir = direction / max(length(direction), 0.0001);
    // Le vent est en espace monde, y compris pour les instances pivotées.
    vec3 axe = vec3(dir.x,0.,dir.y);
    vec2 local = vec2(dot(axe,normalize(MODEL_MATRIX[0].xyz)),dot(axe,normalize(MODEL_MATRIX[2].xyz)));
    vec2 travers = vec2(-local.y,local.x);
    float seed = dot(origine.xz,vec2(0.0713,0.1371)) + 0.618034*float(INSTANCE_ID);
    float phase = TAU*fract(seed) + phase_locale;
    float t = TIME * vitesse;
    float h = clamp((VERTEX.y-0.62)/12.25,0.,1.);
    float ancre = smoothstep(0.62,2.85,VERTEX.y);
    float flex = clamp(UV2.x,0.,1.);
    float branche = UV2.y*TAU;
    float oscillation = t*(1.53+0.12*sin(phase))+phase;
    float onde = sin(t*0.92+phase*.57) + .42*sin(t*1.47 + phase + .42);
    float rafale = rafales * smoothstep(.46,1.32,onde);
    float force = intensite * ancre * (.57 + .80*rafale + .09*sin(.81*t+phase));
    float tronc = h*h*(.115+.102*sin(oscillation-.48*h)+.049*sin(2.23*t+phase));
    float balancement = flex*flex*(.102+.101*sin(2.40*t+branche+phase)+.038*sin(3.75*t+branche*2.));
    vec2 ecart = local*(tronc+balancement) + travers*(.044*h*h*sin(oscillation*.87)+.037*flex*flex*sin(t*2.8+branche));
    float vertical = .033*flex*flex*sin(t*2.15+branche+phase)*length(dir);
    if (feuillage) {
        float bout = clamp(1.0-fract(UV.y*2.0),0.,1.);
        float cote = fract(UV.x*2.0)*2.0-1.0;
        float p = phase+branche*2. + dot(VERTEX,vec3(1.3,.54,1.42));
        float rapide = TAU * frequence_feuilles * t * (.90+.16*UV2.y);
        float froissement = sin(rapide+p) + .38*sin(rapide*1.56+p*1.47);
        float battement = sin(3.21*t+p);
        float fin = 1.-.83*loin;
        ecart += bout*(local*(.053+.058*battement+.016*froissement*fin)+travers*(.025*sin(3.82*t+p)+.018*cote*froissement*fin));
        vertical += bout*length(dir)*(.046*battement+fin*(.018+.022*cote)*froissement);
        NORMAL = normalize(NORMAL + vec3(local.x,.6,local.y)*(.095*fin*froissement*bout*force*length(dir)));
    }
    VERTEX += vec3(ecart.x,vertical,ecart.y)*force;
}

void fragment() {
    vec4 c = texture(couleur,UV);
    ALPHA = feuillage ? c.a : 1.;
    ALPHA_SCISSOR_THRESHOLD = feuillage ? seuil_alpha - .08*loin : .5;
    ALBEDO = c.rgb * COLOR.rgb;
    NORMAL_MAP = texture(relief,UV).rgb;
    if (feuillage) {
        ALBEDO = mix(ALBEDO, vec3(dot(ALBEDO,vec3(.23,.68,.09))),.135);
        NORMAL = normalize(NORMAL * (FRONT_FACING ? 1.0 : -1.0) + VIEW_MATRIX[1].xyz*.43);
        NORMAL_MAP_DEPTH = .36;
        SPECULAR = .16;
        ROUGHNESS = .86;
        EMISSION = ALBEDO*.115;
    } else {
        NORMAL_MAP_DEPTH = .75;
        vec3 orm = texture(rugosite_metal,UV).rgb;
        ROUGHNESS = orm.g;
        METALLIC = orm.b;
        SPECULAR = .28;
    }
}
