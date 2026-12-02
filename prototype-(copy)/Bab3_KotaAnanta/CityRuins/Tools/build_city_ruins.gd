# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends SceneTree
## Builds city_ruins_tileset.tres and Scenes/city_ruins_level.tscn from the
## generated sprite sheets + JSON metadata. Run from the project folder:
##   godot --headless --path . --script res://Bab3_KotaAnanta/CityRuins/Tools/build_city_ruins.gd
## (run `godot --headless --path . --import` once first so the PNGs are imported).

const ROOT := "res://Bab3_KotaAnanta/CityRuins/"
const T := 32

const SRC_TERRAIN := 0
const SRC_BUILD := 1
const SRC_PROPS := 2
const SRC_NATURE := 3

# mask bit -> Godot neighbour
const PEER := {
	1: TileSet.CELL_NEIGHBOR_TOP_SIDE,
	2: TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
	4: TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
	8: TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
	16: TileSet.CELL_NEIGHBOR_BOTTOM_SIDE,
	32: TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
	64: TileSet.CELL_NEIGHBOR_LEFT_SIDE,
	128: TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
}


func _init() -> void:
	var ts := build_tileset()
	var err := ResourceSaver.save(ts, ROOT + "city_ruins_tileset.tres")
	print("tileset saved: ", err)
	ts = load(ROOT + "city_ruins_tileset.tres")
	var level := build_level(ts)
	var packed := PackedScene.new()
	packed.pack(level)
	err = ResourceSaver.save(packed, ROOT + "Scenes/city_ruins_level.tscn")
	print("level saved: ", err)
	# preview scene = level instance + free camera
	var prev := Node2D.new()
	prev.name = "CityRuinsPreview"
	var inst := (load(ROOT + "Scenes/city_ruins_level.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	prev.add_child(inst)
	inst.owner = prev
	var cam := Camera2D.new()
	cam.name = "PreviewCamera"
	cam.set_script(load(ROOT + "Scripts/preview_camera.gd"))
	prev.add_child(cam)
	cam.owner = prev
	var p2 := PackedScene.new()
	p2.pack(prev)
	print("preview saved: ", ResourceSaver.save(p2, ROOT + "Scenes/city_ruins_preview.tscn"))
	prev.free()
	level.free()
	quit()


func read_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


# ------------------------------------------------------------------ TileSet
func build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 1)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "tile_name")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var tmeta: Dictionary = read_json(ROOT + "Data/terrain_city.json")
	var bmeta: Dictionary = read_json(ROOT + "Data/building_city.json")
	var pmeta: Dictionary = read_json(ROOT + "Data/props_urban.json")
	var nmeta: Dictionary = read_json(ROOT + "Data/nature.json")

	# terrain set 0 = ground (collision), terrain set 1 = back walls
	for set_i in 2:
		ts.add_terrain_set()
		ts.set_terrain_set_mode(set_i, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	for t in tmeta.terrains:
		ts.add_terrain(0)
		ts.set_terrain_name(0, int(t.id), t.name)
		ts.set_terrain_color(0, int(t.id), Color.from_hsv(float(t.id) / 7.0, 0.6, 0.9))
	for t in bmeta.terrains:
		ts.add_terrain(1)
		ts.set_terrain_name(1, int(t.id), t.name)
		ts.set_terrain_color(1, int(t.id), Color.from_hsv(0.55 + float(t.id) / 10.0, 0.5, 0.7))

	var s0 := make_source(ts, SRC_TERRAIN, "Tilesets/terrain_city.png")
	var s1 := make_source(ts, SRC_BUILD, "Tilesets/building_city.png")
	var s2 := make_source(ts, SRC_PROPS, "Props/props_urban.png")
	var s3 := make_source(ts, SRC_NATURE, "Props/nature.png")

	# animated pairs (frame 0 tile name -> frame 1 tile name)
	var anim := {"drain_water_f0": "drain_water_f1", "holo_ad_f0": "holo_ad_f1", "neon_sign_f0": "neon_sign_f1"}
	var skip := {}
	for v in anim.values():
		skip[v] = true

	for t in tmeta.tiles:
		if skip.has(t.get("name", "")):
			continue
		add_tile(s0, t, 0)
		if anim.has(t.get("name", "")):
			setup_anim(s0, Vector2i(int(t.x), int(t.y)), 1)
	for t in bmeta.tiles:
		add_tile(s1, t, 1)
	for p in pmeta.props:
		if skip.has(p.name):
			continue
		add_prop(s2, p)
		if anim.has(p.name):
			setup_anim(s2, Vector2i(int(p.x), int(p.y)), int(p.w))
	for p in nmeta.props:
		add_prop(s3, p)
	return ts


func make_source(ts: TileSet, id: int, tex_path: String) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = load(ROOT + tex_path)
	src.texture_region_size = Vector2i(T, T)
	src.resource_name = tex_path.get_file().get_basename()
	ts.add_source(src, id)
	return src


func setup_anim(src: TileSetAtlasSource, c: Vector2i, w: int) -> void:
	src.set_tile_animation_columns(c, 2)
	src.set_tile_animation_separation(c, Vector2i.ZERO)
	src.set_tile_animation_frames_count(c, 2)
	src.set_tile_animation_frame_duration(c, 0, 0.45)
	src.set_tile_animation_frame_duration(c, 1, 0.12)


func origin_for(w: int, h: int) -> Vector2i:
	# multi-cell tiles are anchored at their bottom-left cell
	return Vector2i(-(w - 1) * T / 2, (h - 1) * T / 2)


func add_tile(src: TileSetAtlasSource, t: Dictionary, terrain_set: int) -> void:
	var c := Vector2i(int(t.x), int(t.y))
	var w := int(t.get("w", 1))
	var h := int(t.get("h", 1))
	src.create_tile(c, Vector2i(w, h))
	var td := src.get_tile_data(c, 0)
	if w > 1 or h > 1:
		td.texture_origin = origin_for(w, h)
	td.set_custom_data("tile_name", str(t.get("name", "")))
	var poly := collision_poly(str(t.collision))
	if poly.size() > 0:
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, poly)
		if str(t.collision).begins_with("oneway"):
			td.set_collision_polygon_one_way(0, 0, true)
	if int(t.get("terrain", -1)) >= 0:
		var terr := int(t.terrain)
		td.terrain_set = terrain_set
		td.terrain = terr
		var mask := int(t.mask)
		for bit in PEER:
			if mask & int(bit):
				td.set_terrain_peering_bit(PEER[bit], terr)
		td.probability = float(t.get("prob", 1.0))


func add_prop(src: TileSetAtlasSource, p: Dictionary) -> void:
	var c := Vector2i(int(p.x), int(p.y))
	var w := int(p.w)
	var h := int(p.h)
	src.create_tile(c, Vector2i(w, h))
	var td := src.get_tile_data(c, 0)
	td.texture_origin = origin_for(w, h)
	td.set_custom_data("tile_name", str(p.name))
	if str(p.collision) == "oneway_top":
		# polygon is relative to the tile's texture centre
		# collision points are relative to the anchor cell centre, the texture is shifted by -texture_origin
		var off := -Vector2(origin_for(w, h))
		var top := -h * T / 2.0 + float(p.get("roof_y", 0)) + 1.0
		var hw := w * T / 2.0 - 6.0
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			off + Vector2(-hw, top), off + Vector2(hw, top), off + Vector2(hw, top + 6), off + Vector2(-hw, top + 6)]))
		td.set_collision_polygon_one_way(0, 0, true)


func collision_poly(kind: String) -> PackedVector2Array:
	var h := T / 2.0
	match kind:
		"full":
			return PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
		"oneway":
			return PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, -h + 8), Vector2(-h, -h + 8)])
		"oneway_low":
			return PackedVector2Array([Vector2(-h, 6), Vector2(h, 6), Vector2(h, 12), Vector2(-h, 12)])
		"half":
			return PackedVector2Array([Vector2(-h, 0), Vector2(h, 0), Vector2(h, h), Vector2(-h, h)])
		"slope_R":
			return PackedVector2Array([Vector2(-h, h), Vector2(h, -h), Vector2(h, h)])
		"slope_L":
			return PackedVector2Array([Vector2(-h, -h), Vector2(h, h), Vector2(-h, h)])
	return PackedVector2Array()


# ------------------------------------------------------------------ Level scene
func own(n: Node, root: Node) -> void:
	if n != root:
		n.owner = root
	for c in n.get_children():
		own(c, root)


func build_level(ts: TileSet) -> Node2D:
	var data: Dictionary = read_json(ROOT + "Data/level.json")
	var root := Node2D.new()
	root.name = "CityRuinsLevel"
	root.set_script(load(ROOT + "Scripts/city_ruins_level.gd"))
	var size: Array = data.size
	root.set("level_size_tiles", Vector2i(int(size[0]), int(size[1])))

	root.add_child(build_parallax())

	# layer name, z_index, collision enabled
	var layers := [
		["BuildingBack", -6, false], ["BuildingDetail", -5, false], ["Props", -4, true],
		["Nature", -3, false], ["Ground", 0, true], ["Platforms", 0, true],
		["SecretWalls", 1, false], ["ForegroundDecor", 6, false],
	]
	for L in layers:
		var tm := TileMapLayer.new()
		tm.name = L[0]
		tm.tile_set = ts
		tm.z_index = L[1]
		tm.collision_enabled = L[2]
		if L[0] == "BuildingBack":
			tm.modulate = Color(0.82, 0.86, 0.95)   # push back walls into the background
		if L[0] == "SecretWalls":
			tm.set_script(load(ROOT + "Scripts/secret_wall_layer.gd"))
		for cell in data.layers[L[0]]:
			tm.set_cell(Vector2i(int(cell[0]), int(cell[1])), int(cell[2]), Vector2i(int(cell[3]), int(cell[4])))
		root.add_child(tm)

	# markers
	var markers := Node2D.new()
	markers.name = "Markers"
	root.add_child(markers)
	for k in data.markers:
		var m := Marker2D.new()
		m.name = k
		var v: Array = data.markers[k]
		m.position = Vector2(int(v[0]) * T + T / 2.0, (int(v[1]) + 1) * T)
		markers.add_child(m)
	var areas := Node2D.new()
	areas.name = "Areas"
	root.add_child(areas)
	for a in data.areas:
		var m := Marker2D.new()
		m.name = str(a[0])
		m.position = Vector2(int(a[1]) * T, 0)
		m.set_meta("x_end_px", (int(a[2]) + 1) * T)
		areas.add_child(m)

	# lights
	var lights := Node2D.new()
	lights.name = "Lights"
	root.add_child(lights)
	# ditambah dengan bantuan AI: light_cyan.png (diduga buatan AI) dihapus -> pakai gradien bawaan Godot
	var ltex: Texture2D = load("res://Umum/Cahaya/cahaya_radial.tres")
	var i := 0
	for l in data.lights:
		var pl := PointLight2D.new()
		pl.name = "TechLight%d" % i
		i += 1
		pl.texture = ltex
		pl.color = Color("4fe0dc")
		pl.energy = 0.55
		pl.texture_scale = 1.6
		pl.position = Vector2(int(l[1]) * T + 16, int(l[2]) * T + 16)
		pl.set_script(load(ROOT + "Scripts/flicker_light.gd"))
		lights.add_child(pl)

	# chapter end trigger
	var end := Area2D.new()
	end.name = "ChapterEnd"
	end.set_script(load(ROOT + "Scripts/chapter_end.gd"))
	var cs := CollisionShape2D.new()
	cs.name = "Shape"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(4 * T, 5 * T)
	cs.shape = rect
	end.add_child(cs)
	var ce: Array = data.markers["ChapterEnd"]
	end.position = Vector2(int(ce[0]) * T, (int(ce[1]) - 1) * T)
	root.add_child(end)

	# world-space dust
	var dust := CPUParticles2D.new()
	dust.name = "Dust"
	dust.amount = 220
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.texture = load(ROOT + "Backgrounds/dust_particle.png")
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(int(size[0]) * T / 2.0, 12 * T)
	dust.position = Vector2(int(size[0]) * T / 2.0, 22 * T)
	dust.direction = Vector2(1, 0.2)
	dust.spread = 30.0
	dust.gravity = Vector2(0, 2)
	dust.initial_velocity_min = 3.0
	dust.initial_velocity_max = 10.0
	dust.color = Color(1, 1, 1, 0.55)
	dust.z_index = 4
	root.add_child(dust)

	own(root, root)
	return root


func build_parallax() -> Node2D:
	var holder := Node2D.new()
	holder.name = "Parallax"
	var defs := [
		["Sky", "bg_0_sky.png", 0.0, -100],
		["Skyline", "bg_1_skyline.png", 0.08, -99],
		["Midground", "bg_2_midground.png", 0.25, -98],
		["Atmosphere", "bg_3_atmosphere.png", 0.45, -97],
		["ForegroundParallax", "fg_4_foreground.png", 1.3, 20],
	]
	for d in defs:
		var p := Parallax2D.new()
		p.name = d[0]
		p.scroll_scale = Vector2(d[2], 0.0)
		p.repeat_size = Vector2(1152, 0)
		p.repeat_times = 3
		p.z_index = d[3]
		p.ignore_camera_scroll = false
		var s := Sprite2D.new()
		s.name = "Sprite"
		s.texture = load(ROOT + "Backgrounds/" + d[1])
		s.centered = false
		p.add_child(s)
		if d[0] == "ForegroundParallax":
			p.modulate = Color(1, 1, 1, 0.9)
		holder.add_child(p)
	return holder
