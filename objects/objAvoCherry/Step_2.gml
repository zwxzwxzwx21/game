//Counted here because it's right after the movement, so it always travels the exact number of steps
if (travel > 0 && hold == 0 && --travel == 0) {
	speed = 0;
	gravity = 0;
	curve = 0;
	accel = 0;
}

trail_pos = (trail_pos + 1) % AVO_TRAIL_STEPS;
trail_x[trail_pos] = x;
trail_y[trail_pos] = y;
