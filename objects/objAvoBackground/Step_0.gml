clock++;
light_now = merge_color(light_now, light, 0.12); //Smoothly, only the lights change at once
pulse = max(pulse - 0.06, 0);
alpha = approach(alpha, alpha_goal, 0.08);

if (alpha == 0 && alpha_goal == 0) {
	instance_destroy();
}

if (style == "shapes") {
	for (var i = 0; i < array_length(fakes); i++) {
		with (fakes[i]) {
			y += speed;
			angle += spin;

			//Comes back on the other side, somewhere else
			if (abs(y - room_height / 2) > room_height / 2 + size + 20) {
				y = (speed > 0) ? -size - 10 : room_height + size + 10;
				x = random(room_width);
			}
		}
	}
}
