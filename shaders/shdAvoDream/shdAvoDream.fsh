varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_amount; //0 is the normal picture, 1 is fully white
uniform float u_time; //In seconds

void main() {
	float power = smoothstep(0.0, 0.5, u_amount);

	//Slow waves like under water
	vec2 pos = v_vTexcoord;
	pos.x += sin(pos.y * 9.0 + u_time * 3.0) * 0.007 * power;
	pos.y += sin(pos.x * 7.0 + u_time * 2.3) * 0.006 * power;

	//Red and blue go apart at the edges
	vec2 split = (pos - 0.5) * 0.018 * power;
	vec3 color;
	color.r = texture2D(gm_BaseTexture, clamp(pos - split, 0.0, 1.0)).r;
	color.g = texture2D(gm_BaseTexture, clamp(pos, 0.0, 1.0)).g;
	color.b = texture2D(gm_BaseTexture, clamp(pos + split, 0.0, 1.0)).b;

	//Soft light around everything bright
	vec3 soft = vec3(0.0);

	for (int i = 0; i < 12; i++) {
		float angle = float(i) * 0.5236;
		float size = (mod(float(i), 2.0) < 0.5) ? 0.012 : 0.026;
		soft += texture2D(gm_BaseTexture, clamp(pos + vec2(cos(angle), sin(angle) * 1.3) * size, 0.0, 1.0)).rgb;
	}

	soft /= 12.0;
	color += soft * soft * 1.6 * power;

	//Pastel colors that slowly flow over the screen
	float flow = 0.5 + 0.5 * sin(v_vTexcoord.x * 3.0 + v_vTexcoord.y * 4.0 - u_time * 2.0);
	vec3 pastel = mix(vec3(1.0, 0.62, 0.86), vec3(0.55, 0.82, 1.0), flow);
	color = 1.0 - (1.0 - clamp(color, 0.0, 1.0)) * (1.0 - pastel * 0.38 * power);
	color = mix(color, vec3(1.0), smoothstep(0.35, 1.0, u_amount));

	gl_FragColor = vec4(color, 1.0) * v_vColour;
}
