extends Node3D

const PlayerScript := preload("res://scripts/PlayerController.gd")
const HudScript := preload("res://scripts/TouchHUD.gd")

var _player: CharacterBody3D = null
var _camera: Camera3D = null
var _cam_offset: Vector3 = Vector3(0.0, 4.8, 7.8)

func _ready() -> void:
	_setup_environment()
	_setup_ground_and_blocks()
	_setup_player()
	_setup_camera()
	_setup_hud()

func _setup_environment() -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, 35.0, 0.0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	add_child(sun)

	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.28, 0.56, 0.86)
	sky_mat.sky_horizon_color = Color(0.88, 0.78, 0.64)
	sky_mat.ground_bottom_color = Color(0.45, 0.36, 0.26)
	sky_mat.ground_horizon_color = Color(0.82, 0.70, 0.54)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY

	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func _setup_ground_and_blocks() -> void:
	_create_box_body(Vector3(0.0, -0.5, 0.0), Vector3(64.0, 1.0, 64.0), Color(0.80, 0.68, 0.50))
	_create_box_body(Vector3(-8.0, 2.0, -10.0), Vector3(4.5, 4.0, 4.5), Color(0.72, 0.56, 0.40))
	_create_box_body(Vector3(8.5, 2.5, -12.0), Vector3(5.0, 5.0, 4.0), Color(0.64, 0.48, 0.34))
	_create_box_body(Vector3(-11.0, 1.5, 6.0), Vector3(4.0, 3.0, 6.0), Color(0.76, 0.62, 0.46))
	_create_box_body(Vector3(10.0, 3.0, 7.0), Vector3(5.5, 6.0, 5.5), Color(0.58, 0.44, 0.32))
	_create_box_body(Vector3(0.0, 0.5, -6.0), Vector3(2.5, 1.0, 2.5), Color(0.50, 0.38, 0.26))

func _create_box_body(pos: Vector3, box_size: Vector3, color: Color) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos
	add_child(body)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box_size
	col.shape = shape
	body.add_child(col)

	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = box_size
	mi.mesh = mesh

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	body.add_child(mi)

func _setup_player() -> void:
	_player = PlayerScript.new()
	_player.position = Vector3(0.0, 1.5, 0.0)
	add_child(_player)

func _setup_camera() -> void:
	_camera = Camera3D.new()
	_camera.current = true
	_camera.position = _player.position + _cam_offset
	add_child(_camera)

func _setup_hud() -> void:
	var hud: CanvasLayer = HudScript.new()
	hud.setup(_player)
	hud.move_changed.connect(func(v: Vector2) -> void:
		if _player != null:
			_player.set_touch_move(v)
	)
	hud.jump_pressed.connect(func() -> void:
		if _player != null:
			_player.request_jump()
	)
	hud.reset_pressed.connect(func() -> void:
		if _player != null:
			_player.reset_to_spawn()
	)
	add_child(hud)

func _process(delta: float) -> void:
	if _player == null or _camera == null:
		return
	var target_pos: Vector3 = _player.global_position + _cam_offset
	_camera.global_position = _camera.global_position.lerp(target_pos, clampf(delta * 6.0, 0.0, 1.0))
	_camera.look_at(_player.global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)
