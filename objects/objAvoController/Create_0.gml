song_inst = -1;
time = global.avo_start_time - lead_in; //Seconds of the song, below 0 is before it starts

target_x = room_width / 2;
target_y = room_height / 2;

shake_strength = 0;
shake_steps = 1;
shake_left = 0;

timeline = new AvoTimeline(id);
avo_build_timeline(timeline);
timeline.seek(time);
