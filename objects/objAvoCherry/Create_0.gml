//Use avo_cherry to create this object, every variable is explained there
grow = 0;
spin = 0;
curve = 0;
accel = 0;
speed_min = -infinity;
speed_max = infinity;
bounces = 0;
travel = 0;
fade = 0;
life = -1;
harmless = false;
vanish = 0;
full_speed = 0;

//Last positions, the trail is drawn along them
trail_x = array_create(AVO_TRAIL_STEPS, x);
trail_y = array_create(AVO_TRAIL_STEPS, y);
trail_pos = 0;

//It can't kill closer to this point than the radius
safe_x = 0;
safe_y = 0;
safe_radius = 0;

//[left, top, right, bottom], it bounces off or disappears there instead of the edges of the room
area = undefined;

wrap = false; //Comes back on the other side of the area instead of disappearing
glow = 0;
tint = undefined; //Color of the glow and the trail when the sprite already has its own colors

orbiting = false; //The rest of it is set by avo_orbit

hold = 0;
held_speed = 0;
held_gravity = 0;
