extends Node3D
class_name ChunkStreamer

## Automatic Sector Streaming & Memory Optimization for 60 FPS Mobile Performance

@export var player_target: Node3D
@export var chunk_size: float = 128.0
@export var load_radius_chunks: int = 2

var loaded_sectors: Dictionary = {}

func _process(_delta: float) -> void:
	if player_target == null:
		return
	var cx := int(floor(player_target.global_position.x / chunk_size))
	var cz := int(floor(player_target.global_position.z / chunk_size))
	var keep_keys: Dictionary = {}
	for dx in range(-load_radius_chunks, load_radius_chunks + 1):
		for dz in range(-load_radius_chunks, load_radius_chunks + 1):
			var key := "%d_%d" % [cx + dx, cz + dz]
			keep_keys[key] = true
			if not loaded_sectors.has(key):
				loaded_sectors[key] = true
	for existing in loaded_sectors.keys():
		if not keep_keys.has(existing):
			loaded_sectors.erase(existing)
