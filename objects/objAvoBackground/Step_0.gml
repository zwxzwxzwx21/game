clock++;
alpha = approach(alpha, alpha_goal, 0.08);

if (alpha == 0 && alpha_goal == 0) {
	instance_destroy();
}
