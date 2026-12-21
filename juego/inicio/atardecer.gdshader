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
	float altura = 576.;
	float t = y * 900. / altura;
	// Reservar cielo equilibrado y situar cabaña, camioneta y aserradero en plano medio.
	float fila = 248. * t + 145. * max(0., t-.42);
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
	float cielo = 1.-smoothstep(0.,.54,y);
	float distancia = length(vec2((x-.125)*1.78,y-.225));
	float luz = exp(-distancia*6.);
	vec3 color = base * vec3(.99,.89,.87) + vec3(.014,.026,.052);
	color = mix(color,color*vec3(.31,.44,.7)+vec3(.017,.041,.09),cielo*.82);
	color += sol*luz*.56 + luz*luz*vec3(.53,.44,.18);
	float contraste = (1.-vista)*exp(-length((UV-vec2(.5,.30))*vec2(4.,6.)));
	color *= 1.-.77*contraste;
	// Suelo amplio en perspectiva 2.5D con textura orgánica pixel art (sin cuadrícula), arcén y rodadas.
	float py = y * 900.;
	float suelo = smoothstep(altura-14.,altura+14.,py+grano(floor(px/4.))*8.);
	float prof = clamp((py - altura) / 210., 0., 1.);
	float escala_y = mix(2.0, 4.0, prof);
	vec2 cell = floor(vec2(x*560., py / escala_y));
	float jit = floor(grano(vec2(cell.y, 17.3)) * 13.);
	vec2 c_med = floor(vec2((cell.x + jit) / 5., cell.y / 2.));
	float jit2 = floor(grano(vec2(c_med.y, 41.7)) * 9.);
	vec2 c_gr = floor(vec2((c_med.x + jit2) / 3., c_med.y));
	float tierra = grano(cell)*.28 + grano(c_med)*.44 + grano(c_gr)*.28;
	vec3 tierra_lejos = vec3(.14,.112,.108) + vec3(.22,.145,.082)*tierra;
	vec3 tierra_cerca = vec3(.078,.070,.088) + vec3(.20,.130,.070)*tierra;
	vec3 camino = mix(tierra_lejos, tierra_cerca, prof);
	// Arcén herboso/arenoso en el borde superior del camino
	float arcen = exp(-abs(py - (altura + 6.)) * .085);
	camino = mix(camino, vec3(.20,.19,.10) + vec3(.14,.11,.04)*tierra, arcen * .48);
	// Sutiles rodadas y carriles de paso convergiendo hacia el acceso derecho
	float conv = smoothstep(.18, .92, x);
	float y_car0 = mix(632., 590., conv);
	float y_car1 = mix(694., 606., conv);
	float y_car2 = mix(760., 624., conv);
	float rodada = exp(-pow((py - y_car0) / 14., 2.)) * .12
		+ exp(-pow((py - y_car1) / 17., 2.)) * .11
		+ exp(-pow((py - y_car2) / 20., 2.)) * .12;
	camino *= 1. - rodada;
	camino += sol * exp(-abs(x-.18)*4.2) * tierra * (.36 - prof * .12);
	camino += vec3(.06,.035,.015) * (1. - prof) * .52;
	color = mix(color,camino,suelo);
	color *= 1.-.34*pow(abs(UV.x-.5)*2.,3.);
	color = mix(color,vec3(.026,.05,.083),(.86-vista*.54)*smoothstep(.68,.98,UV.y));
	color *= .78+.22*smoothstep(0.,.14,UV.y);
	float faro = exp(-length(vec2((x-.341)*1.77,y-.415))*85.);
	color += sol*faro*(.64+.07*sin(reloj*3.));
	color *= mix(vec3(1.),vec3(.39,.32,.49),amenaza);
	color += vec3(.38,.057,.015)*amenaza*exp(-length((UV-vec2(.79,.65))*vec2(4.,3.)));
	color += regreso * (vec3(.11,.076,.027)*cielo + vec3(.07,.058,.018)*luz);
	COLOR = vec4(color,1.);
}
