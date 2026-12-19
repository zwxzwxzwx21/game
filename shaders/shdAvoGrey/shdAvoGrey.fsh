varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_grey; //0 is normal, 1 is grey and darker

void main() {
	vec3 color = texture2D(gm_BaseTexture, v_vTexcoord).rgb;
	float light = dot(color, vec3(0.299, 0.587, 0.114)) * 0.6;
	gl_FragColor = vec4(mix(color, vec3(light), u_grey), v_vColour.a);
}
