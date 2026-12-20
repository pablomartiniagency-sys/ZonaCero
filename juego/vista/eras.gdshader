shader_type canvas_item;
render_mode unshaded;
uniform sampler2D aldeas : source_color, filter_nearest, repeat_disable;
uniform float reloj=0.;
float ruido(vec2 x){return fract(sin(dot(x,vec2(4.21,75.61)))*4825.1);}
void fragment(){
	vec2 p=floor(UV*vec2(1600.,900.)*.5)*2.;
	float suelo=smoothstep(555.,576.,p.y+ruido(p)*8.);
	vec2 uv=vec2(1.-UV.x,(346.+clamp((p.y-84.)*.633,0.,307.))/1024.);
	vec3 paisaje=texture(aldeas,uv).rgb;
	vec3 sol=vec3(1.,.51,.19);
	vec3 luz=sol*exp(-length((UV-vec2(.879,.232))*vec2(6.,4.)))*.47;
	paisaje=pow(paisaje,vec3(1.12))*vec3(.88,.77,.81)+luz;
	paisaje*=1.-.44*smoothstep(320.,590.,p.y);
	paisaje+=vec3(.008,.025,.048);
	float grava=.31*ruido(p)+.37*ruido(floor(p/vec2(14.,6.)))+.32*ruido(floor(p/vec2(44.,9.)));
	vec3 tierra=mix(vec3(.09,.083,.12),vec3(.39,.245,.15),grava*grava);
	tierra+=vec3(.18,.083,.024)*grava*exp(-abs(p.y-572.)*.022);
	vec3 col=mix(paisaje,tierra,suelo);
	col*=.7+.3*sin(3.14159*UV.x);
	col*=1.-.77*smoothstep(636.,742.,p.y);
	COLOR=vec4(col,1.);
}
