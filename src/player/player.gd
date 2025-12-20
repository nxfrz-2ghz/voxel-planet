extends CharacterBody3D

@onready var head := $Head
@onready var raycast := $Head/RayCast3D
@onready var arm := $Head/RightArm

const scl := 2

const SPEED = 5.0
const JUMP_VELOCITY = 10

# Этот параметр меняется в узле Environment, задает узел Main, тк при настройке пикселизцаии может меняться сенса, которая компенсируется этим параметром
var mouse_sensor_scale: int = 1


func _enter_tree():
	set_multiplayer_authority(str(name).to_int())
	scale *= 2


func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority(): return
	
	if event is InputEventMouseMotion:
		
		rotation.y += (-event.relative.x * 0.005 * mouse_sensor_scale)
		head.rotation.x += (-event.relative.y * 0.005 * mouse_sensor_scale)
		
		arm.position = Vector3(0.472, -0.38, -0.902) - Vector3(event.relative.x, -event.relative.y, 0) * 0.001 * mouse_sensor_scale
		
		head._apply_camera_limits()


func moving(delta: float):
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * scl
	
	if Input.is_action_pressed("space") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
		# Bunny Hop
		if (Input.is_action_pressed("up") or Input.is_action_pressed("down")) and (Input.is_action_pressed("left") or Input.is_action_pressed("right")):
			velocity = Vector3(velocity.x * 2, velocity.y * 1.5, velocity.z * 2)
	
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if is_on_floor():
		if direction:
			velocity.x += direction.x * SPEED
			velocity.z += direction.z * SPEED
		
		if velocity:
			velocity.x /= 1.5
			velocity.z /= 1.5
	
	else:
		if direction:
			velocity.x += direction.x * SPEED / 50
			velocity.z += direction.z * SPEED / 50
		
		if velocity:
			velocity.x /= 1.01
			velocity.z /= 1.01
	
	if abs(velocity.x) < 0.01:
		velocity.x = 0
	if abs(velocity.z) < 0.01:
		velocity.z = 0


func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority(): return
	
	moving(delta)
	
	if position.y < -200:
		position.y = 100
	
	if Input.is_action_pressed("X"):
		position.y += 1
	
	move_and_slide()
