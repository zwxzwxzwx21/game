clock++;

if (clock >= AVO_DEATH_BREAK) {
	wave++;

	for (var i = 0; i < array_length(shards); i++) {
		var shard = shards[i];

		if (shard.wait > 0) {
			shard.wait--;
			continue;
		}

		shard.x += shard.hspd;
		shard.y += shard.vspd;
		shard.vspd += 0.28;
		shard.angle += shard.spin;
		shard.flip += shard.flip_spin;
		shard.scale += shard.grow;

		if (shard.y > 1100) {
			array_delete(shards, i--, 1);
		}
	}
}
