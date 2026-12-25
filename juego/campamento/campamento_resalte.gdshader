shader_type canvas_item;

uniform sampler2D prev_tex : filter_nearest;
uniform float fade_t : hint_range(0.0, 1.0) = 1.0;
uniform float sweep_t : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D mask_tex : filter_nearest;
uniform int hover_id = 0;
uniform float hover_alpha : hint_range(0.0, 1.0) = 0.0;
uniform vec4 hover_color : source_color = vec4(1.0, 0.75, 0.33, 1.0);
uniform float pulse = 0.5;
uniform int hint_id = 0;
uniform int flash_id = 0;
uniform float flash_t : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.85, 0.42, 1.0);
uniform vec2 fire_uv = vec2(0.499375, 0.706667);
uniform float fire_flicker : hint_range(0.0, 1.0) = 0.5;
uniform float dawn_mix : hint_range(0.0, 1.0) = 0.0;

int mask_id(vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0;
	}
	float r = texture(mask_tex, uv).r;
	return int(floor(r * 4.0 + 0.5));
}

float ring_coverage(vec2 uv, vec2 px, int target, float dist) {
	vec2 o = px * dist;
	float s = 0.0;
	s += (mask_id(uv + vec2(o.x, 0.0)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(-o.x, 0.0)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(0.0, o.y)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(0.0, -o.y)) == target) ? 1.0 : 0.0;
	vec2 d = o * 0.7071;
	s += (mask_id(uv + vec2(d.x, d.y)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(-d.x, d.y)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(d.x, -d.y)) == target) ? 1.0 : 0.0;
	s += (mask_id(uv + vec2(-d.x, -d.y)) == target) ? 1.0 : 0.0;
	return s * 0.125;
}

bool is_inner_edge(vec2 uv, vec2 px, int target, float dist) {
	vec2 o = px * dist;
	if (mask_id(uv + vec2(o.x, 0.0)) != target) return true;
	if (mask_id(uv + vec2(-o.x, 0.0)) != target) return true;
	if (mask_id(uv + vec2(0.0, o.y)) != target) return true;
	if (mask_id(uv + vec2(0.0, -o.y)) != target) return true;
	return false;
}

void fragment() {
	vec4 cur = texture(TEXTURE, UV);
	vec4 col = cur;

	// 0. Transición entre Eras con barrido dorado diagonal suave
	if (fade_t < 0.999 || sweep_t < 0.999) {
		vec4 prv = texture(prev_tex, UV);
		float diag = (UV.x * 0.62 + (1.0 - UV.y) * 0.38);
		float frente = sweep_t * 1.28 - 0.14;
		float m_sw = smoothstep(frente + 0.08, frente - 0.08, diag);
		float m = (sweep_t < 0.999) ? clamp(max(m_sw, fade_t * 0.55), 0.0, 1.0) : fade_t;
		col = mix(prv, cur, m);
		if (sweep_t < 0.999) {
			float band = exp(-pow((diag - frente) * 18.0, 2.0));
			float wave_env = sin(clamp(sweep_t, 0.0, 1.0) * 3.14159265);
			col.rgb += vec3(1.0, 0.84, 0.42) * band * wave_env * 0.38;
		}
	}

	// 1. Luz ambiental cálida sutil del fuego sobre el patio cercano
	vec2 d_fire = (UV - fire_uv) * vec2(1.777, 1.0);
	float dist_f = length(d_fire);
	float warm = exp(-dist_f * dist_f * 13.0) * (0.045 + 0.032 * fire_flicker) * (1.0 - dawn_mix * 0.45);
	col.rgb += vec3(1.0, 0.56, 0.18) * warm;

	vec2 px = TEXTURE_PIXEL_SIZE;
	int id = mask_id(UV);

	// 2. Guía sutil cuando no hay hover (ej. Vehículo en la primera visita)
	if (hover_id == 0 && hint_id > 0) {
		if (id == hint_id) {
			col.rgb = mix(col.rgb * (1.06 + 0.04 * pulse), hover_color.rgb, 0.05 + 0.03 * pulse);
		} else {
			float c_h = ring_coverage(UV, px, hint_id, 2.0);
			if (c_h > 0.01) {
				col.rgb = mix(col.rgb, mix(hover_color.rgb, vec3(1.0), 0.25), c_h * (0.34 + 0.14 * pulse));
			}
		}
	}

	// 3. Resalte diegético fino + aura exterior difuminada (sin borde grueso de pegatina)
	float ha = clamp(hover_alpha, 0.0, 1.0);
	if (hover_id > 0 && ha > 0.004) {
		if (id == hover_id) {
			vec3 lit = mix(col.rgb * (1.12 + 0.04 * pulse), hover_color.rgb, 0.09 + 0.03 * pulse);
			if (is_inner_edge(UV, px, hover_id, 1.5)) {
				lit = mix(lit, mix(hover_color.rgb, vec3(1.0), 0.45), 0.36 + 0.12 * pulse);
			}
			col.rgb = mix(col.rgb, lit, ha);
		} else {
			float c_near = max(ring_coverage(UV, px, hover_id, 1.5), ring_coverage(UV, px, hover_id, 2.2));
			float c_mid = ring_coverage(UV, px, hover_id, 3.8);
			float c_far = ring_coverage(UV, px, hover_id, 6.0);
			float rim_a = smoothstep(0.05, 0.55, c_near) * (0.72 + 0.14 * pulse) * ha;
			float glow_a = (c_mid * 0.26 + c_far * 0.14) * (0.85 + 0.15 * pulse) * ha;
			vec3 rim_col = mix(hover_color.rgb, vec3(1.0), 0.38);
			col.rgb += hover_color.rgb * glow_a;
			col.rgb = mix(col.rgb, rim_col, rim_a);
		}
	}

	// 4. Destello de evolución/obra construida sobre la silueta completa del edificio
	if (flash_t > 0.001 && flash_id > 0) {
		if (id == flash_id) {
			col.rgb = mix(col.rgb, mix(flash_color.rgb, vec3(1.0), 0.28), flash_t * 0.48);
		} else {
			float cf_n = ring_coverage(UV, px, flash_id, 2.5);
			float cf_f = ring_coverage(UV, px, flash_id, 6.0);
			col.rgb += flash_color.rgb * cf_f * flash_t * 0.35;
			col.rgb = mix(col.rgb, vec3(1.0, 0.96, 0.82), smoothstep(0.05, 0.5, cf_n) * flash_t * 0.72);
		}
	}

	// 5. Viñeta cinematográfica suave en los bordes para dar profundidad de diorama
	vec2 vc = UV - vec2(0.5, 0.48);
	float vig = smoothstep(0.45, 0.90, length(vc * vec2(1.05, 1.15)));
	col.rgb *= mix(1.0, 0.80 + 0.08 * dawn_mix, vig);

	COLOR = col;
}
