image_index = irandom(image_number - 1);

direction = irandom(35) * 10;
speed = random_range(1, 7);
gravity_direction = (abs(global.grav) == 1) ? 270 : 0;
gravity = (0.1 + random(0.2)) * sign(global.grav);

//Little stars of random colors, they spin until they land
image_angle = random(360);
image_xscale = random_range(0.6, 1);
image_yscale = image_xscale;
spin = random_range(-12, 12);
