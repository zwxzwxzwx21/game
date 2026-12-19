varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2 u_center; //Where the player died, from 0 to 1
uniform float u_aspect; //Width of the screen divided by its height
uniform float u_radius; //Size of the wave, 1 is the height of the screen
uniform float u_push; //How much the wave bends the picture
uniform float u_split; //Distance between the red and the blue picture
uniform float u_invert; //Inside of the wave, 1 is fully inverted
uniform float u_grey; //1 is dark and almost without colors

void main() {
	vec2 to = v_vTexcoord - u_center;
	to.x *= u_aspect;
	float dist = length(to);
	vec2 dir = to / max(dist, 0.001);
	dir.x /= u_aspect;

	float wave = (dist - u_radius) / 0.07;
	wave = exp(-wave * wave);
	vec2 pos = v_vTexcoord - dir * wave * u_push;
	vec2 split = dir * u_split * (0.35 + wave);

	vec3 color;
	color.r = texture2D(gm_BaseTexture, clamp(pos - split, 0.0, 1.0)).r;
	color.g = texture2D(gm_BaseTexture, clamp(pos, 0.0, 1.0)).g;
	color.b = texture2D(gm_BaseTexture, clamp(pos + split, 0.0, 1.0)).b;

	float inside = 1.0 - smoothstep(u_radius - 0.02, u_radius, dist);
	color = mix(color, (1.0 - color) * vec3(0.5, 0.58, 0.72), u_invert * inside);
	color += wave * u_push * vec3(3.5, 5.0, 9.0);

	//Cold and dark, only the brightest places are left
	float light = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 dead = mix(vec3(light), color, 0.15) * vec3(0.75, 0.66, 0.95) * (1.15 - dist * 0.55);
	color = mix(color, dead, u_grey);

	gl_FragColor = vec4(color * v_vColour.rgb, v_vColour.a);
}
