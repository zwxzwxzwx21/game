clock++;
light_now = merge_color(light_now, light, 0.12); //Smoothly, only the lights change at once
boxes_now = approach(boxes_now, boxes, 0.06);
pulse = max(pulse - 0.06, 0);
alpha = approach(alpha, alpha_goal, 0.08);

if (alpha == 0 && alpha_goal == 0) {
	instance_destroy();
}

look_x = lerp(look_x, objAvoController.target_x - room_width / 2, 0.08);
look_y = lerp(look_y, objAvoController.target_y - room_height / 2, 0.08);

if (style == "shapes") {
	for (var i = 0; i < array_length(fakes); i++) {
		with (fakes[i]) {
			y += speed;
			angle += spin;

			//Comes back on the other side, somewhere else
			if (abs(y - room_height / 2) > room_height / 2 + size + 60) {
				y = (speed > 0) ? -size - 50 : room_height + size + 50;
				x = random(room_width);
			}
		}
	}
}
