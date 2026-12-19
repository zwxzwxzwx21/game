//Doesn't inherit the event of objPlayerKiller
if (wait > 0) {
	wait--;
	image_alpha = 0.4;
} else if (life > 0) {
	life--;
	image_alpha = (side == objAvoController.mono_side) ? AVO_HARMLESS_ALPHA : 1;
} else {
	instance_destroy();
}
