shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 tint : source_color = vec3(.55,.94,1.);
uniform float focus=0.;
uniform float presence=1.;
uniform float intensity=.82;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	float shadow=(1.0-smoothstep(.19,.79,r))*.68;
	float rim=1.-smoothstep(.013,.045,abs(r-.784));
	float halo=1.-smoothstep(.01,.184,abs(r-.784));
	float angle=atan(p.y,p.x);
	float band=(1.-smoothstep(.005,.033,abs(r-.9)))*smoothstep(.48,.62,cos(angle*6.0+TIME*2.0));
	float rings=clamp(.84*rim+.19*halo+.86*focus*band,.0,1.0);
	ALBEDO=mix(vec3(.007,.004,.024),tint*(1.+.45*focus),rings+.25*halo);
	ALPHA=clamp(shadow+(.82+.33*focus)*rings*intensity,.0,1.)*presence;
}
