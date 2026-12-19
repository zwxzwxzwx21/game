#region Camera
if (shake_left > 0 || cam_zoom != cam_goal || cam_zoom != 1) {
	var strength = 0;

	if (shake_left > 0) {
		shake_left--;
		strength = shake_strength * shake_left / shake_steps;
	}

	cam_zoom = lerp(cam_zoom, cam_goal, 0.15);

	if (abs(cam_zoom - cam_goal) < 0.005) {
		cam_zoom = cam_goal;
	}

	cam_x = lerp(cam_x, target_x, 0.1);
	cam_y = lerp(cam_y, target_y, 0.1);

	var width = room_width / cam_zoom;
	var height = room_height / cam_zoom;
	var left = clamp(cam_x - width / 2, 0, room_width - width);
	var top = clamp(cam_y - height / 2, 0, room_height - height);

	camera_set_view_size(view_camera[0], width, height);
	camera_set_view_pos(view_camera[0], left + random_range(-strength, strength), top + random_range(-strength, strength));
} else {
	cam_x = target_x;
	cam_y = target_y;
}
#endregion
