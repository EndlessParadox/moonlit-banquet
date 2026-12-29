shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float flash : hint_range(0,1) = 0.0;
uniform vec3 sheen : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(1.0);
uniform float spell : hint_range(0,1) = 0.0;
uniform float focus : hint_range(0,1) = 0.0;

void fragment(){
    vec3 base = COLOR.rgb;
    if(OUTPUT_IS_SRGB){base=pow(base,vec3(1.0/2.2));}
    float edge=pow(1.0-max(dot(normalize(NORMAL),normalize(VIEW)),0.),3.0);
    ALBEDO = base * shade;
    EMISSION = base * (vec3(.085,.06,.106)+.085*edge) + sheen * (edge * (spell * .6 + focus * .28) + spell * .13) + vec3(1.,.74,.66)*flash;
    ROUGHNESS = 0.74;
}
void light(){
    float n = dot(NORMAL,LIGHT);
    float l = (.46 * smoothstep(-.12,.3,n)+.54 * max(0.,n));
    vec3 diffuse = vec3(.098,.078,.124) + vec3(.90,.86,.9)*l;
    float spec = pow(max(0.,dot(normalize(VIEW+LIGHT),NORMAL)),36.);
    DIFFUSE_LIGHT += diffuse * LIGHT_COLOR * ATTENUATION * ALBEDO / PI;
    SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * (.009*spec + .014*smoothstep(.67,.9,spec)) / PI;
}
