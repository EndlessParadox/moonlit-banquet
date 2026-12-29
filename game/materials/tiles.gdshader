shader_type spatial;
render_mode specular_disabled;

uniform vec3 stone : source_color = vec3(0.26,0.28,0.48);
uniform vec3 tone : source_color = vec3(0.53,0.81,1.0);
uniform float moon=0.0;
uniform float focus=0.0;
uniform float legal=0.0;
uniform float hover=0.0;
uniform float target=0.0;
uniform float prep=1.0;
uniform float clock_time=0.0;
varying vec2 world;

float stroke(float d,float w) {
	return 1.0-smoothstep(w,w+.014,abs(d));
}
float twinkle(vec2 p) {
	p=abs(p);
	return 1.0-smoothstep(.97,1.08,length(sqrt(p))/.345);
}
float hash(vec2 p) {
	return fract(sin(dot(p,vec2(74.197,131.24)))*5246.23);
}
float marble(vec2 p){
	vec2 cell=floor(p);
	vec2 t=fract(p);
	t=t*t*(3.0-2.0*t);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),t.x),mix(hash(cell+vec2(0,1)),hash(cell+vec2(1,1)),t.x),t.y);
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 p=(UV-.5)*2.;
	vec2 q=abs(p);
	float radius=length(world);
	float a=atan(world.x,world.y+.0001);
	float edge=min(1.0-max(q.x,q.y),1.872-q.x-q.y);
	if(edge<0.) discard;
	float wave=sin(clock_time*2.1);
	vec2 uv=p*vec2(1.12,1.);
	float r=length(uv);
	float marb=.48*marble(world*3.)+.32*marble(world*7.)+.2*marble(world*21.);
	vec3 base=stone*(.84+.16*edge+.22*marb);
	base+=vec3(.014,.009,.017)*pow(max(0.,sin(marb*10.+world.x*.7+world.y*.4)),9.);
	base*=1.-.32*smoothstep(5.,10.,radius);
	base+=vec3(.018,.021,.034)*smoothstep(5.,.3,radius);
	// Inlaid brass astrolabe spans the whole field.
	float dial=stroke(radius-4.82,.009)+stroke(radius-4.74,.009)+stroke(radius-3.91,.012)+stroke(radius-2.43,.011);
	float dial_ticks=stroke(sin(a*60.)*.28,.004)*step(4.56,radius)*step(radius,4.75);
	float orbit=stroke(radius-3.91-.4*cos(12.*a),.008);
	float star=stroke(radius*(.63+abs(sin(a*4.)))-2.45,.012);
	base+=vec3(.13,.087,.056)*min(1.,(dial+orbit+star+dial_ticks)*.45);
	float bevel=1.-smoothstep(.0,.066,edge);
	base*=1.-bevel*.47;
	base+=bevel*step(.0,p.x+p.y)*vec3(.064,.043,.076);
	base+=vec3(.055,.048,.077)*stroke(edge-.056,.003);
	float corners=abs(q.x+q.y-1.7);
	float filigree=stroke(corners,.009)*step(.71,min(q.x,q.y));
	base+=vec3(.147,.106,.067)*filigree;
	float pulse=.83+.17*wave;
	float outer=stroke(edge-.069,.026);
	float disk=stroke(r-.788,.01)+stroke(r-.73,.004);
	float moonlight=step(length(uv+vec2(.07,.025)),.453)*smoothstep(.396,.432,length(uv-vec2(.093,-.147)));
	moonlight+=twinkle((uv-vec2(.236,-.127))*.66)+twinkle((uv-vec2(.054,.13))*1.62);
	vec3 light=vec3(.0);
	light+=tone*(.055*legal+.084*hover+.105*focus+.04*target);
	light+=tone*outer*(.18*legal+.55*hover+.9*focus+.22*target);
	light+=vec3(.24,.46,.96)*(disk*pulse*.7+moonlight*1.21+max(.0,.22-.22*r))*moon*(.36+.64*prep);
	light+=vec3(.57,.80,1.)*moon*outer*.39*prep;
	light+=vec3(.42,.19,.08)*pow(max(.0,1.-distance(abs(world),vec2(7.61,5.8))*.47),3.);
	ALBEDO=base;
	ROUGHNESS=.82;
	EMISSION=light+base*.17;
}
