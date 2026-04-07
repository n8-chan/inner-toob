class_name RiverSetup
extends RefCounted

# Creates TileSet resources at runtime for the river TileMapLayers
# This is needed because we can't use the Godot editor from CLI

static func create_river_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(16, 16)

	# Add a TileSetAtlasSource with programmatic tiles
	var source := TileSetAtlasSource.new()
	source.texture_region_size = Vector2i(16, 16)

	# We need a texture - create a simple one
	var img := Image.create(32, 16, false, Image.FORMAT_RGBA8)

	# Tile 0,0 = water (blue)
	for x in range(0, 16):
		for y in range(0, 16):
			img.set_pixel(x, y, Color(0.15, 0.35, 0.7, 1.0))

	# Tile 1,0 = bank (brown/green)
	for x in range(16, 32):
		for y in range(0, 16):
			img.set_pixel(x, y, Color(0.4, 0.55, 0.25, 1.0))

	var tex := ImageTexture.create_from_image(img)
	source.texture = tex

	# Create the two tile entries
	source.create_tile(Vector2i(0, 0))  # water
	source.create_tile(Vector2i(1, 0))  # bank

	tileset.add_source(source, 0)

	# Add physics layer for banks
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 2)  # Layer 2 = River Banks

	# Set collision polygon on bank tile (1,0)
	var physics_data := source.get_tile_data(Vector2i(1, 0), 0)
	var polygon := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	])
	physics_data.add_collision_polygon(0)
	physics_data.set_collision_polygon_points(0, 0, polygon)

	return tileset
