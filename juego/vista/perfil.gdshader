shader_type canvas_item;
render_mode unshaded;
varying vec4 tinta;

void vertex() {
	tinta = COLOR;
}

void fragment() {
	// Las hojas de poses comparten lienzo con la madera, las sombras y las trazadoras.
	if (TEXTURE_PIXEL_SIZE.x < 0.001) {
		vec2 texel = TEXTURE_PIXEL_SIZE;
		vec2 d = clamp(fwidth(UV), texel, 3.2 * texel);
		vec4 centro = texture(TEXTURE, UV);
		vec4 a = texture(TEXTURE, UV - vec2(d.x, d.y)*0.67);
		vec4 b = texture(TEXTURE, UV + vec2(d.x, -d.y)*0.67);
		vec4 c = texture(TEXTURE, UV + vec2(d.x, d.y)*0.67);
		vec4 e = texture(TEXTURE, UV + vec2(-d.x, d.y)*0.67);
		float mezcla = smoothstep(1.0, 3.0, d.x/texel.x);
		vec4 muestra = mix(centro, (a+b+c+e)*0.25, 0.48*mezcla);
		float alfa = smoothstep(0.18, 0.76, muestra.a);
		float borde = max(max(a.a,b.a),max(c.a,e.a));
		vec3 base = muestra.rgb*tinta.rgb;
		vec3 oro = vec3(0.46,0.27,0.14)*(1.0-a.a);
		vec3 reflejo = vec3(0.13,0.22,0.29)*(1.0-b.a);
		vec3 tono = base + oro + reflejo + vec3(0.022,0.026,0.042);
		COLOR = vec4(mix(vec3(0.024,0.030,0.056),tono,alfa), max(alfa,borde*0.68)*tinta.a);
	}
}
