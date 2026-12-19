shader_type canvas_item;
render_mode unshaded;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	vec4 tex=texture(TEXTURE,UV,-.45);
	float alpha=smoothstep(.13,.74,tex.a);
	vec2 d=TEXTURE_PIXEL_SIZE*vec2(4.,4.);
	float edge=1.-texture(TEXTURE,UV-vec2(d.x,d.y)).a;
	float rim=1.-texture(TEXTURE,UV+vec2(d.x,-d.y)).a;
	vec3 col=tex.rgb*tint.rgb;
	col+=vec3(.056,.076,.114)*(1.-tex.r);
	col+=vec3(.44,.222,.063)*edge*.85+vec3(.12,.25,.39)*rim*.83;
	COLOR=vec4(col,alpha*tint.a);
}
