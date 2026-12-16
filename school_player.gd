extends CharacterBody3D

@export var walk_speed := 2.0
@export var sprint_speed := 4.5
@export var mouse_sensitivity := 0.002
@export var jump_velocity := 5.0
@onready var head: Node3D = $Head
@onready var animation_player: AnimationPlayer = $Character/AnimationPlayer2

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_play_animation("breathing_idle")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input := Input.get_vector("move_left", "move_right", "move_front", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") and input.y < 0 else walk_speed
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()
	if direction.length() > 0.01:
		_play_animation("sprint" if speed == sprint_speed else "move_front")
	else:
		_play_animation("breathing_idle")

func _play_animation(animation_name: String) -> void:
	if animation_player and animation_player.current_animation != animation_name:
		animation_player.play(animation_name, 0.2)
