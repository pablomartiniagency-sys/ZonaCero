shader_type canvas_item;
render_mode unshaded;
uniform sampler2D aldeas : source_color, filter_nearest, repeat_disable;
uniform int zona = 0;
uniform float vista = 0.0;
uniform float reloj = 0.0;
uniform float amplitud = 0.;
uniform float enfoque = 0.;
uniform float regreso = 0.;
uniform float amenaza = 0.;
uniform float centro = 0.5;
float grano(vec2 p) {
	return fract(52.982 * fract(dot(p, vec2(.06711, .005837))));
}
void fragment() {
	vec2 px = floor(UV * vec2(1600.,900.));
	float avance = vista * .32;
	float x = .04 + .92 * (UV.x * (1.-avance) + avance * centro) + (UV.x-.5)*amplitud*.075;
	x += enfoque * (.995-x)*.29;
	float y = UV.y * (1.-avance) + avance * .525;
	y -= enfoque*.075;
	float altura = 660.;
	float t = y * 900. / altura;
	// Reservar más cielo para el título y mantener las proporciones de la aldea.
	float fila = 245. * t + 160. * max(0., t-.4);
	vec2 sample_px = vec2(x * 1536., fila);
	if (zona == 1) {
		sample_px.x = (1.-x)*1536.;
		float trigo = smoothstep(188.,245.,fila);
		sample_px.x += floor(3.0*trigo*sin(reloj*3.+x*22.+fila*.08));
		sample_px.y = 347.+clamp(fila*.92,0.,315.);
	} else if (zona == 2) {
		float agua = smoothstep(267.,310.,fila);
		sample_px.x += floor(agua*4.*sin(fila*2.+reloj*5.));
		sample_px.y = 675.+clamp(fila,1.,344.);
	} else { sample_px.y=clamp(sample_px.y,1.,340.); }
	vec3 base = texture(aldeas,sample_px/vec2(1536.,1024.)).rgb;
	if (zona==2) { base *= vec3(.72,1.04,1.15); }
	vec3 sol = vec3(1.,.51,.19);
	float cielo = 1.-smoothstep(0.,.61,y);
	float distancia = length(vec2((x-.125)*1.78,y-.255));
	float luz = exp(-distancia*6.);
	vec3 color = base * vec3(.99,.88,.86) + vec3(.015,.028,.055);
	color = mix(color,color*vec3(.31,.44,.7)+vec3(.017,.041,.09),cielo*.84);
	color += sol*luz*.58 + luz*luz*vec3(.53,.44,.18);
	float contraste = (1.-vista)*exp(-length((UV-vec2(.5,.30))*vec2(4.,6.)));
	color *= 1.-.77*contraste;
	float suelo = smoothstep(altura-22.,altura+10.,y*900.+grano(floor(px/5.))*9.);
	vec2 cell = floor(vec2(x*800.,y*450.));
	float tierra = grano(cell)*.21+grano(floor(cell/vec2(7.,2.)))*.5+grano(floor(cell/vec2(29.,5.)))*.34;
	vec3 camino = vec3(.055,.078,.115)+vec3(.19,.132,.066)*tierra;
	camino += sol*exp(-abs(x-.17)*5.)*tierra*.42;
	color = mix(color,camino,suelo);
	color *= 1.-.39*pow(abs(UV.x-.5)*2.,3.);
	color = mix(color,vec3(.026,.05,.083),(.92-vista*.44)*smoothstep(.59,.97,UV.y));
	color *= .74+.26*smoothstep(0.,.15,UV.y);
	float faro = exp(-length(vec2((x-.341)*1.77,y-.477))*85.);
	color += sol*faro*(.64+.07*sin(reloj*3.));
	color *= mix(vec3(1.),vec3(.39,.32,.49),amenaza);
	color += vec3(.38,.057,.015)*amenaza*exp(-length((UV-vec2(.79,.65))*vec2(4.,3.)));
	color += regreso * (vec3(.11,.076,.027)*cielo + vec3(.07,.058,.018)*luz);
	COLOR = vec4(color,1.);
}
