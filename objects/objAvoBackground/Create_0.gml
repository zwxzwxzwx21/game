//Use avo_background to create this object
style = "";
alpha = 0;
alpha_goal = 1;
clock = 0;
angle = 0; //For "carousel"
halves = [0, 4]; //Which colors its halves have, see avo_background_color
light = #4070FF; //Color of the lights on the circle, the rest of the room gets a bit of it
light_now = light;
pulse = 0; //It's brighter right after they change
hue = random(256); //For the rest of them
corners = 4; //Of the shapes in "tunnel"
hue_middle = 185; //Colors of "tunnel" are around this one
spots = []; //Random places of the lights in the back, every value is from 0 to 1

for (var i = 0; i < 70; i++) {
	spots[i] = [random(1), random(1), random(1)];
}


//Shapes of "shapes", half of them falls down and the other half goes up.
//"near" is how close they are: these are bigger, faster and move more when the player moves
fakes = [];
look_x = 0; //Where the player is compared to the middle of the room, follows it smoothly
look_y = 0;

for (var i = 0; i < 38; i++) {
	var near = power(i / 37, 1.8); //The closest ones are drawn last
	var large = (near > 0.35);
	var heart = avo_points_heart((large) ? 24 : 14);

	//Hearts are full inside, the other shapes are only lines
	if (large) {
		heart = array_concat(heart, avo_points_scale(avo_points_heart(14), 0.62), avo_points_scale(avo_points_heart(6), 0.25));
	} else {
		heart = array_concat(heart, avo_points_scale(avo_points_heart(6), 0.45));
	}

	var per_side = (large) ? 4 : 2;
	var kinds = [avo_points_polygon(3, per_side), avo_points_polygon(4, per_side), avo_points_polygon(5, per_side), avo_points_star(5, (large) ? 2 : 1), heart];

	fakes[i] = {
		points: kinds[i % 5],
		x: random(room_width),
		y: random(room_height),
		near: near,
		size: lerp(13, 88, near),
		speed: lerp(0.5, 2.1, near) * choose(-1, 1),
		angle: (i % 5 == 4) ? random_range(-25, 25) : random(360), //Hearts stay more or less straight
		spin: (i % 5 == 4) ? 0 : random_range(-0.8, 0.8),
		color: make_color_hsv(random_range(125, 190), 140, lerp(130, 200, near))
	};
}

evil_color = 0; //For "evil", goes up on every beat
offset = 0; //For "checker"
boxes = 0; //How visible the big squares of cherries of "checker" are
boxes_now = 0;
rainbow = 0; //1 is full of colors, 0 is grey
