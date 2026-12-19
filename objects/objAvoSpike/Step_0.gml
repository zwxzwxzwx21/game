out = approach(out, out_target, out_speed);
y = ystart - out;

if (out == 0 && out_target == 0) {
	instance_destroy();
}
