//Use avo_cherry to create this object, every variable is explained there
grow = 0;
spin = 0;
curve = 0;
accel = 0;
drag = 1; //The speed is multiplied by it
speed_min = -infinity;
speed_max = infinity;
bounces = 0;
travel = 0;
fade = 0;
life = -1;
harmless = false;
dim = AVO_HARMLESS_ALPHA; //How visible it is while it's harmless
vanish = 0;
full_speed = 0;

//Last positions, the trail is drawn along them
trail_length = 1;
avo_reset_trail();

//It can't kill closer to this point than the radius
safe_x = 0;
safe_y = 0;
safe_radius = 0;

//[left, top, right, bottom], it bounces off or disappears there instead of the edges of the room
area = undefined;

wrap = false; //Comes back on the other side of the area instead of disappearing
glow = 0;
colors_place = undefined; //Its place in the rainbow of attack 10
pastel = undefined; //Its color in attack 11, where the cherries get lighter close to the middle
outline = undefined;
tint = undefined; //Color of the glow and the trail when the sprite already has its own colors

orbiting = false; //The rest of it is set by avo_orbit
orbit_keep = false; //Stays even when it circles outside of the screen

move_steps = 0; //The rest of it is set by avo_fly_to
move_x = 0;
move_y = 0;
move_ghost = false;

side = undefined; //0 is black, 1 is white. It can't kill a player of the same color

hold = 0;
held_speed = 0;
held_gravity = 0;
