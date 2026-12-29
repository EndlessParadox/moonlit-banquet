shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D makeup : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D eyelids : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D expressions : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 expression = vec2(0.);
uniform float shut : hint_range(0,1) = 0.0;
uniform float flash : hint_range(0,1) = 0.0;
uniform vec3 sheen : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(1.0);
uniform float spell : hint_range(0,1) = 0.0;
uniform float board_piece = 0.0;
uniform float focus : hint_range(0,1) = 0.0;

// Negative U codes mark the finish on untextured, vertex-painted surfaces.
// The face alone carries regular UVs. The GLB has ordinary PBR fallbacks.
varying vec3 finish;
void vertex(){
    finish=vec3(step(.91,-UV.x),step(.01,-UV.x)*clamp(UV.y,0.,1.),step(.45,-UV.x)*(1.-step(.91,-UV.x)));
}
void fragment(){
    vec3 base = COLOR.rgb;
    if(OUTPUT_IS_SRGB){base=pow(base,vec3(1.0/2.2));}
    float edge=pow(1.0-max(dot(normalize(NORMAL),normalize(VIEW)),0.),3.0);
    // The dedicated battle portrait sees only visibility layer 19. Its
    // hit cue stays at the silhouette so a spell can't bleach the irises.
    bool portrait_camera=CAMERA_VISIBLE_LAYERS==262144u;
    float impact=flash*(portrait_camera ? .041+.34*edge : 1.);
    float gloss=finish.y;
    float silk=finish.x;
    float facet=finish.z;
    vec3 ref=reflect(-normalize(VIEW),normalize(NORMAL));
    float streak=smoothstep(.78,.99,cos(5.9*ref.y+2.7*ref.x-1.72));
    float lower=smoothstep(.6,.985,cos(5.4*ref.y-2.9*ref.x+2.06));
    float gleam=smoothstep(.84,.998,dot(ref,normalize(vec3(-.46,.61,.689))));
    vec3 lustre=base*(.81+.24*smoothstep(-.73,.32,ref.y)+.178*streak+.092*lower);
    base=mix(base,lustre,gloss);
    float metal=gloss*(1.-facet);
    base*=1.-metal*(.064+.259*board_piece);
    base+=vec3(.04,.037,.076)*silk*edge;
    base=mix(base,base*vec3(.82,.81,.946),silk*(1.-smoothstep(-.73,.56,NORMAL.y))*.62);
    ALBEDO = base * shade;
    EMISSION = base * (vec3(.085,.06,.106)+.085*edge) + sheen * (edge * (spell * .6 + focus * .28) + spell * .13) + vec3(1.,.74,.66)*impact;
    EMISSION+=mix(base,vec3(1.,.88,.64),.31)*(gloss*(.029+.146*streak+.117*lower)+.356*gloss*gleam)*(1.-board_piece*.62);
    EMISSION+=facet*(.169*base+vec3(.23,.26,.23)*edge+vec3(.46)*gleam);
    EMISSION+=silk*base*(.042+.169*edge+.09*streak);
    if(UV.x>.0001){
        vec3 skin=textureGrad(makeup,UV,dFdx(UV)*.682,dFdy(UV)*.682).rgb;
        if(expression.y>0.){
            vec2 coords=(UV-vec2(.1,.42))/vec2(.8,.54);
            vec2 fade=smoothstep(vec2(0.),vec2(.052,.04),min(coords,vec2(1.)-coords));
            vec2 cell=vec2(mod(expression.x,2.),floor(expression.x*.5));
            vec3 alt=textureGrad(expressions,.5*(cell+clamp(coords,.004,.996)),.425*dFdx(coords),.425*dFdy(coords)).rgb;
            skin=mix(skin,alt,expression.y*fade.x*fade.y);
        }
        if(shut>0.) {
            vec2 p=(UV-vec2(.1,.45))/vec2(.8,.36);
            vec2 fade=smoothstep(vec2(0.), vec2(.1,.038), min(p,vec2(1.)-p));
            skin=mix(skin,textureGrad(eyelids,clamp(p,0.,1.),.818*dFdx(p),.818*dFdy(p)).rgb,shut*fade.x*fade.y);
        }
        skin *= base;
        float soft=.818+.027*smoothstep(-.23,.45,NORMAL.y);
        ALBEDO=skin*(1.-soft)*shade;
        EMISSION=skin*(soft*vec3(1.083,1.022,1.025)+edge*.018)+vec3(1.,.74,.66)*impact+sheen*(spell*(portrait_camera ? .022 : .065)+focus*.08*edge);
    }
    ROUGHNESS = .74 - .431*gloss;
}
void light(){
    float n = dot(NORMAL,LIGHT);
    float l = (.46 * smoothstep(-.12,.3,n)+.54 * max(0.,n));
    vec3 diffuse = vec3(.098,.078,.124) + vec3(.90,.86,.9)*l;
    float spec = pow(max(0.,dot(normalize(VIEW+LIGHT),NORMAL)),36.);
    DIFFUSE_LIGHT += diffuse * LIGHT_COLOR * ATTENUATION * ALBEDO / PI;
    float sharp = smoothstep(.67,.94,spec);
    float specularity=.009*spec+.014*sharp+finish.y*(.169*spec+.358*sharp)*(1.-.58*board_piece)+finish.x*.024*spec+finish.z*.26*sharp;
    SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * specularity / PI;
}
