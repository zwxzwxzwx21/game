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

	cam_x = lerp(cam_x, target_x, 0.1);
	cam_y = lerp(cam_y, target_y, 0.1);

	//It swings slowly to both sides, straight again when the player dies
	cam_angle = (cam_wobble == 0 || !instance_exists(objPlayer)) ? 0 : cam_wobble * dsin(time * 130);

	var width = room_width / cam_zoom;
	var height = room_height / cam_zoom;
	var left = clamp(cam_x - width / 2, 0, room_width - width);
	var top = clamp(cam_y - height / 2, 0, room_height - height);

	camera_set_view_size(view_camera[0], width, height);
	camera_set_view_pos(view_camera[0], left + random_range(-strength, strength), top + random_range(-strength, strength));
	camera_set_view_angle(view_camera[0], cam_angle);
} else {
	cam_x = target_x;
	cam_y = target_y;
}
#endregion
