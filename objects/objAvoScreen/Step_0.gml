clock++;
fade -= fade_speed;
marker = max(marker - 1, 0);

for (var i = 0; i < array_length(pictures); i++) {
	pictures[i].grey = min(pictures[i].grey + pictures[i].grey_speed, 1);
}

if (fade <= 0 && marker == 0) {
	instance_destroy();
}
