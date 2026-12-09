extends Spatial

# Palm Catch 3D - Godot 3.5
# Controls: Left / Right arrows move the basket, Enter restarts after game over.
# Textures are in assets/graphics, sounds in assets/sounds.

const PLAY_HALF_W := 6.0
const BASKET_Y := 0.7
const BASKET_SPEED := 9.0
const COCONUT_R := 0.38
const START_SPEED := 3.0
const MAX_LIVES := 3
const SAND_Y := 0.0
const PARTICLE_LIFE := 0.6

var dither_shader: Shader
var coconut_mat: ShaderMaterial
var wood_mat: ShaderMaterial
var leaf_mat: ShaderMaterial
var basket_mat: ShaderMaterial
var sand_mat: ShaderMaterial
var coconut_mesh: SphereMesh
var splash_mesh: SphereMesh

var sfx_catch: AudioStreamPlayer
var sfx_miss: AudioStreamPlayer
var sfx_over: AudioStreamPlayer

var camera: Camera
var cam_base := Vector3(0, 5.5, 16)
var shake := 0.0

var basket: Spatial
var basket_x := 0.0
var basket_squash := 0.0
var crown: Spatial

var coconuts := []   # each entry: {"node": Spatial, "speed": float}
var particles := []  # each entry: {"node": Spatial, "vel": Vector3, "life": float}
var spawn_timer := 0.0
var fall_speed := START_SPEED
var score := 0
var lives := MAX_LIVES
var game_over := false
var time := 0.0
var pulse := 0.0

var label: Label


func _ready() -> void:
	randomize()
	dither_shader = load("res://dither.shader")
	_build_materials()
	_build_sounds()
	_build_environment()
	_build_camera()
	_build_sand()
	_build_palm()
	_build_basket()
	_build_hud()
	_restart()


func _process(delta: float) -> void:
	time += delta
	if game_over:
		if Input.is_action_just_pressed("ui_accept"):
			_restart()
	else:
		_move_basket(delta)
		_spawn(delta)
		_move_coconuts(delta)

	_update_crown()
	_update_basket_visual(delta)
	_update_particles(delta)
	_update_shake(delta)
	_update_label(delta)


# ---------- building the scene in code ----------

func _make_mat(texture_path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = dither_shader
	m.set_shader_param("tex", load(texture_path))
	return m


func _mesh(m: Mesh, mat: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	mi.mesh = m
	mi.material_override = mat
	return mi


func _build_materials() -> void:
	coconut_mat = _make_mat("res://assets/graphics/coconut.png")
	wood_mat = _make_mat("res://assets/graphics/bark.png")
	leaf_mat = _make_mat("res://assets/graphics/leaf.png")
	basket_mat = _make_mat("res://assets/graphics/basket.png")
	sand_mat = _make_mat("res://assets/graphics/sand.png")

	coconut_mesh = SphereMesh.new()
	coconut_mesh.radius = COCONUT_R
	coconut_mesh.height = COCONUT_R * 2.0

	splash_mesh = SphereMesh.new()
	splash_mesh.radius = 0.08
	splash_mesh.height = 0.16


func _build_sounds() -> void:
	sfx_catch = _make_sfx("res://assets/sounds/catch.wav")
	sfx_miss = _make_sfx("res://assets/sounds/miss.wav")
	sfx_over = _make_sfx("res://assets/sounds/gameover.wav")


func _make_sfx(path: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	add_child(p)
	return p


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8fd3f4")
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _build_camera() -> void:
	camera = Camera.new()
	camera.fov = 55.0
	camera.transform.origin = cam_base
	add_child(camera)
	camera.look_at(Vector3(0, 4.5, 0), Vector3.UP)


func _build_sand() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 14)
	add_child(_mesh(plane, sand_mat))


func _build_palm() -> void:
	var palm := Spatial.new()
	palm.transform.origin = Vector3(-4.8, 0, -1.5)
	add_child(palm)

	# Trunk: four stacked segments that lean slightly
	for i in range(4):
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22 - i * 0.02
		cyl.bottom_radius = 0.26 - i * 0.02
		cyl.height = 1.3
		var seg := _mesh(cyl, wood_mat)
		seg.transform.origin = Vector3(i * 0.12, 0.65 + i * 1.3, 0)
		palm.add_child(seg)

	# Crown sways in _update_crown()
	crown = Spatial.new()
	crown.transform.origin = Vector3(0.36, 5.2, 0)
	palm.add_child(crown)

	# Seven drooping fronds
	var frond_sphere := SphereMesh.new()
	frond_sphere.radius = 1.0
	frond_sphere.height = 2.0
	for i in range(7):
		var pivot := Spatial.new()
		pivot.rotation_degrees = Vector3(0, i * 360.0 / 7.0, 0)
		crown.add_child(pivot)
		var frond := _mesh(frond_sphere, leaf_mat)
		frond.scale = Vector3(1.6, 0.08, 0.45)
		frond.transform.origin = Vector3(1.2, 0.2, 0)
		frond.rotation_degrees = Vector3(0, 0, -25)
		pivot.add_child(frond)

	# Coconuts hanging from the crown
	for k in range(3):
		var nut := _mesh(coconut_mesh, coconut_mat)
		nut.transform.origin = Vector3(0.1 + k * 0.25, -0.5 - k * 0.08, 0.15 * (k - 1))
		crown.add_child(nut)


func _build_basket() -> void:
	basket = Spatial.new()
	add_child(basket)

	var bottom := CubeMesh.new()
	bottom.size = Vector3(2.2, 0.3, 1.0)
	basket.add_child(_mesh(bottom, basket_mat))

	var wall := CubeMesh.new()
	wall.size = Vector3(0.2, 0.7, 1.0)
	var left := _mesh(wall, basket_mat)
	left.transform.origin = Vector3(-1.1, 0.35, 0)
	basket.add_child(left)
	var right := _mesh(wall, basket_mat)
	right.transform.origin = Vector3(1.1, 0.35, 0)
	basket.add_child(right)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	label = Label.new()
	label.rect_position = Vector2(14, 12)
	hud.add_child(label)


# ---------- gameplay ----------

func _move_basket(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("ui_left"):
		dir -= 1.0
	if Input.is_action_pressed("ui_right"):
		dir += 1.0
	basket_x = clamp(basket_x + dir * BASKET_SPEED * delta, -PLAY_HALF_W, PLAY_HALF_W)


func _spawn(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = rand_range(0.45, 1.0)
		var node := _mesh(coconut_mesh, coconut_mat)
		node.transform.origin = Vector3(rand_range(-PLAY_HALF_W, PLAY_HALF_W), 9.0, 0)
		add_child(node)
		coconuts.append({"node": node, "speed": fall_speed * rand_range(0.9, 1.15)})


func _move_coconuts(delta: float) -> void:
	var i := coconuts.size() - 1
	while i >= 0:
		var c: Dictionary = coconuts[i]
		var node: Spatial = c["node"]
		node.transform.origin.y -= c["speed"] * delta
		node.rotate_y(deg2rad(240.0 * delta))
		node.rotate_x(deg2rad(120.0 * delta))

		var pos := node.transform.origin
		var in_basket_band := pos.y <= BASKET_Y + 0.5 and pos.y >= BASKET_Y - 0.1
		if in_basket_band and abs(pos.x - basket_x) <= 1.1:
			_burst(pos)
			sfx_catch.play()
			node.queue_free()
			coconuts.remove(i)
			score += 1
			basket_squash = 1.0
			pulse = 1.0
			fall_speed = START_SPEED + (score / 5) * 0.6
		elif pos.y <= SAND_Y + COCONUT_R:
			_shake(0.5)
			sfx_miss.play()
			node.queue_free()
			coconuts.remove(i)
			lives -= 1
			if lives <= 0:
				lives = 0
				game_over = true
				sfx_over.play()
				break
		i -= 1


func _restart() -> void:
	for c in coconuts:
		c["node"].queue_free()
	coconuts.clear()
	fall_speed = START_SPEED
	spawn_timer = 0.0
	score = 0
	lives = MAX_LIVES
	basket_x = 0.0
	game_over = false
	shake = 0.0


# ---------- animation and effects ----------

func _update_crown() -> void:
	crown.rotation_degrees = Vector3(cos(time * 0.9) * 2.5, 0, sin(time * 1.3) * 4.0)


func _update_basket_visual(delta: float) -> void:
	basket_squash = max(0.0, basket_squash - delta * 4.0)
	var bob := sin(time * 4.0) * 0.03
	basket.transform.origin = Vector3(basket_x, BASKET_Y + bob, 0)
	basket.scale = Vector3(1.0 + basket_squash * 0.25, 1.0 - basket_squash * 0.3, 1.0)


func _burst(pos: Vector3) -> void:
	for k in range(8):
		var p := _mesh(splash_mesh, coconut_mat)
		p.transform.origin = pos
		add_child(p)
		var v := Vector3(rand_range(-2.0, 2.0), rand_range(2.0, 5.0), rand_range(-1.0, 1.0))
		particles.append({"node": p, "vel": v, "life": PARTICLE_LIFE})


func _update_particles(delta: float) -> void:
	var i := particles.size() - 1
	while i >= 0:
		var p: Dictionary = particles[i]
		var node: Spatial = p["node"]
		var v: Vector3 = p["vel"]
		v.y -= 9.8 * delta
		p["vel"] = v
		node.transform.origin += v * delta
		p["life"] = p["life"] - delta
		if p["life"] <= 0.0:
			node.queue_free()
			particles.remove(i)
		else:
			node.scale = Vector3.ONE * clamp(p["life"] / PARTICLE_LIFE, 0.0, 1.0)
		i -= 1


func _shake(amount: float) -> void:
	shake = max(shake, amount)


func _update_shake(delta: float) -> void:
	shake = max(0.0, shake - delta)
	var offset := Vector3(rand_range(-1.0, 1.0), rand_range(-1.0, 1.0), 0.0) * shake * 0.4
	camera.transform.origin = cam_base + offset


func _update_label(delta: float) -> void:
	pulse = max(0.0, pulse - delta * 3.0)
	label.modulate = Color(1, 1 - pulse * 0.5, 1 - pulse * 0.5)
	label.text = "Puntos: %d    Vidas: %d" % [score, lives]
	if game_over:
		label.text += "\n\nJUEGO TERMINADO - pulsa Enter para reiniciar"
