shader_type canvas_item;

uniform sampler2D prev_tex : filter_nearest;
uniform float fade_t : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D mask_tex : filter_nearest;
uniform int hover_id = 0;
uniform vec4 hover_color : source_color = vec4(1.0, 0.75, 0.33, 1.0);
uniform float pulse = 0.5;
uniform int hint_id = 0;
uniform int flash_id = 0;
uniform float flash_t : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.85, 0.42, 1.0);

int mask_id(vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0;
	}
	float r = texture(mask_tex, uv).r;
	return int(floor(r * 4.0 + 0.5));
}

bool has_neighbor_id(vec2 uv, vec2 px, int target, float dist) {
	vec2 o = px * dist;
	if (mask_id(uv + vec2(o.x, 0.0)) == target) return true;
	if (mask_id(uv + vec2(-o.x, 0.0)) == target) return true;
	if (mask_id(uv + vec2(0.0, o.y)) == target) return true;
	if (mask_id(uv + vec2(0.0, -o.y)) == target) return true;
	if (mask_id(uv + vec2(o.x, o.y)) == target) return true;
	if (mask_id(uv + vec2(-o.x, o.y)) == target) return true;
	if (mask_id(uv + vec2(o.x, -o.y)) == target) return true;
	if (mask_id(uv + vec2(-o.x, -o.y)) == target) return true;
	return false;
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
	if (fade_t < 0.999) {
		vec4 prv = texture(prev_tex, UV);
		col = mix(prv, cur, fade_t);
	}

	vec2 px = TEXTURE_PIXEL_SIZE;
	int id = mask_id(UV);

	// 1. Guía sutil cuando no hay hover (ej. Vehículo en la primera visita)
	if (hover_id == 0 && hint_id > 0) {
		if (id == hint_id) {
			col.rgb = mix(col.rgb * (1.06 + 0.05 * pulse), hover_color.rgb, 0.06 + 0.04 * pulse);
		} else if (has_neighbor_id(UV, px, hint_id, 2.0)) {
			col.rgb = mix(col.rgb, mix(hover_color.rgb, vec3(1.0), 0.25), 0.28 + 0.14 * pulse);
		}
	}

	// 2. Iluminación real de la silueta del objeto bajo el ratón
	if (hover_id > 0) {
		if (id == hover_id) {
			col.rgb = mix(col.rgb * (1.13 + 0.05 * pulse), hover_color.rgb, 0.12 + 0.04 * pulse);
			if (is_inner_edge(UV, px, hover_id, 2.0)) {
				col.rgb = mix(col.rgb, mix(hover_color.rgb, vec3(1.0), 0.45), 0.55 + 0.15 * pulse);
			}
		} else if (has_neighbor_id(UV, px, hover_id, 2.0) || has_neighbor_id(UV, px, hover_id, 3.0)) {
			col.rgb = mix(col.rgb, mix(hover_color.rgb, vec3(1.0), 0.35), 0.85 + 0.15 * pulse);
		} else if (has_neighbor_id(UV, px, hover_id, 5.0)) {
			col.rgb = mix(col.rgb, hover_color.rgb, 0.22 + 0.08 * pulse);
		}
	}

	// 3. Destello de evolución/obra construida sobre la silueta completa del edificio
	if (flash_t > 0.001 && flash_id > 0) {
		if (id == flash_id) {
			col.rgb = mix(col.rgb, mix(flash_color.rgb, vec3(1.0), 0.28), flash_t * 0.52);
		} else if (has_neighbor_id(UV, px, flash_id, 3.0)) {
			col.rgb = mix(col.rgb, vec3(1.0, 0.96, 0.82), flash_t * 0.78);
		} else if (has_neighbor_id(UV, px, flash_id, 6.0)) {
			col.rgb = mix(col.rgb, flash_color.rgb, flash_t * 0.28);
		}
	}

	COLOR = col;
}
