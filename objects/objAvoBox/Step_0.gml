//Doesn't inherit the event of objPlayerKiller
x += drift;

if (wait > 0) {
	wait--;
	image_alpha = 0.3;
} else if (life > 0) {
	life--;
	image_alpha = (side == objAvoController.mono_side) ? AVO_HARMLESS_ALPHA : 1;
} else {
	image_alpha = min(image_alpha, 0.9) - 0.3;

	if (image_alpha <= 0) {
		instance_destroy();
	}
}
