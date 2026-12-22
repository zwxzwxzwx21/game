#region Camera
if (shake_left > 0 || cam_zoom != cam_goal || cam_zoom != 1 || cam_angle != 0 || cam_wobble != 0) {
	var strength = 0;

	if (shake_left > 0) {
		shake_left--;
		strength = shake_strength * shake_left / shake_steps;
	}

	cam_zoom = lerp(cam_zoom, cam_goal, 0.15);

	if (abs(cam_zoom - cam_goal) < 0.005) {
		cam_zoom = cam_goal;
	}

	cam_x = (cam_fixed != undefined) ? cam_fixed[0] : lerp(cam_x, target_x, cam_follow);
	cam_y = (cam_fixed != undefined) ? cam_fixed[1] : lerp(cam_y, target_y, cam_follow);

	//It swings slowly to both sides. The time stands still after a death, so it stays turned then
	if (cam_wobble == 0 && abs(cam_angle) < 0.1) {
		cam_angle = 0;
	} else {
		cam_angle = lerp(cam_angle, cam_wobble * dsin((time - cam_start) / cam_period * 360), 0.3);
	}

	var width = room_width / cam_zoom;
	var height = room_height / cam_zoom;

	//The corners of a turned view would stick out of the room, so it stays a bit further from the edges
	var edge_x = min(height / 2 * abs(dsin(cam_angle)), (room_width - width) / 2);
	var edge_y = min(width / 2 * abs(dsin(cam_angle)), (room_height - height) / 2);
	var left = clamp(cam_x - width / 2, edge_x, room_width - width - edge_x);
	var top = clamp(cam_y - height / 2, edge_y, room_height - height - edge_y);

	camera_set_view_size(view_camera[0], width, height);
	camera_set_view_pos(view_camera[0], left + random_range(-strength, strength), top + random_range(-strength, strength));
	camera_set_view_angle(view_camera[0], cam_angle);
} else {
	cam_x = target_x;
	cam_y = target_y;
}
#endregion
