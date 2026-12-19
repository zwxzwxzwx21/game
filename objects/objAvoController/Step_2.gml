if (shake_left > 0) {
	shake_left--;
	var strength = shake_strength * shake_left / shake_steps;
	camera_set_view_pos(view_camera[0], random_range(-strength, strength), random_range(-strength, strength));
}
