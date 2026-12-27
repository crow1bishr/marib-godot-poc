extends CharacterBody3D

const MOVE_SPEED: float = 7.0
const JUMP_VELOCITY: float = 5.5
const TURN_SPEED: float = 10.0

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var _touch_move: Vector2 = Vector2.ZERO
var _jump_queued: bool = false
var _visual_root: Node3D = null

func _ready() -> void:
	_build_player_mesh()

func _build_player_mesh() -> void:
	var col := CollisionShape3D.new()
	var cap_shape := CapsuleShape3D.new()
	cap_shape.radius = 0.4
	cap_shape.height = 1.8
	col.shape = cap_shape
	add_child(col)

	_visual_root = Node3D.new()
	add_child(_visual_root)

	var body_mesh := MeshInstance3D.new()
	var cap_mesh := CapsuleMesh.new()
	cap_mesh.radius = 0.4
	cap_mesh.height = 1.8
	body_mesh.mesh = cap_mesh

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.18, 0.48, 0.65)
	body_mesh.material_override = body_mat
	_visual_root.add_child(body_mesh)

	# Front indicator to show facing direction clearly
	var visor := MeshInstance3D.new()
	var visor_box := BoxMesh.new()
	visor_box.size = Vector3(0.45, 0.18, 0.25)
	visor.mesh = visor_box
	visor.position = Vector3(0.0, 0.45, -0.35)

	var visor_mat := StandardMaterial3D.new()
	visor_mat.albedo_color = Color(0.95, 0.80, 0.30)
	visor.material_override = visor_mat
	_visual_root.add_child(visor)

func set_touch_move(vec: Vector2) -> void:
	_touch_move = vec

func request_jump() -> void:
	_jump_queued = true

func reset_to_spawn() -> void:
	velocity = Vector3.ZERO
	global_position = Vector3(0.0, 1.5, 0.0)

func _get_keyboard_vector() -> Vector2:
	var x := 0.0
	var y := 0.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		x -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		y += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		y -= 1.0
	return Vector2(x, y)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	if (_jump_queued or Input.is_key_pressed(KEY_SPACE)) and is_on_floor():
		velocity.y = JUMP_VELOCITY
	_jump_queued = false

	var move_2d := _touch_move
	if move_2d.length() < 0.05:
		move_2d = _get_keyboard_vector()
	if move_2d.length() > 1.0:
		move_2d = move_2d.normalized()

	var move_dir := Vector3(move_2d.x, 0.0, move_2d.y)
	if move_dir.length() > 0.05:
		velocity.x = move_dir.x * MOVE_SPEED
		velocity.z = move_dir.z * MOVE_SPEED
		if _visual_root != null:
			var target_yaw := atan2(-move_dir.x, -move_dir.z)
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, TURN_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * delta * 8.0)

	move_and_slide()
