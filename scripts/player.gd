extends CharacterBody3D

## First-person controller for the gallery walkthrough.
## Yaw is applied to the body, pitch to the Head (camera) child, clamped.
## Mouse is captured during play; ui_cancel (Esc) always releases it and
## opens/closes the pause menu so the cursor can never be trapped.

const WALK_SPEED := 3.0
const SPRINT_SPEED := 5.2
const JUMP_VELOCITY := 2.4
const GRAVITY := 14.0
const ACCELERATION := 12.0
const AIR_ACCELERATION := 1.5
const INTERACT_DISTANCE := 3.0
const LOOK_SENSITIVITY_BASE := 0.0023
const PITCH_LIMIT_DEG := 80.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _current_interactable: Area3D = null

func _ready() -> void:
	add_to_group("player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _is_input_locked() -> bool:
	return GalleryState.paused or GalleryState.panel_open

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_handle_cancel()
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and not _is_input_locked():
		var sens := LOOK_SENSITIVITY_BASE * GalleryState.sensitivity_scale
		rotate_y(-event.relative.x * sens)
		head.rotation.x = clampf(
			head.rotation.x - event.relative.y * sens,
			deg_to_rad(-PITCH_LIMIT_DEG),
			deg_to_rad(PITCH_LIMIT_DEG)
		)

func _handle_cancel() -> void:
	if GalleryState.panel_open:
		return
	if GalleryState.paused:
		get_tree().call_group("pause_menu", "toggle_pause")
	else:
		get_tree().call_group("pause_menu", "toggle_pause")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if _is_input_locked():
		velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
		velocity.z = move_toward(velocity.z, 0.0, ACCELERATION * delta)
		move_and_slide()
		return
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var target_speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
	var accel := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, direction.x * target_speed, accel * delta)
	velocity.z = move_toward(velocity.z, direction.z * target_speed, accel * delta)
	move_and_slide()
	_update_interaction()

func _update_interaction() -> void:
	var from := camera.global_position
	var to := from - camera.global_transform.basis.z * INTERACT_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var interactable: Area3D = null
	if hit and hit.collider is Area3D and hit.collider.is_in_group("interactable"):
		interactable = hit.collider
	if interactable != _current_interactable:
		_current_interactable = interactable
		if interactable != null:
			get_tree().call_group("hud", "set_prompt", "Press E to Inspect Artwork")
		else:
			get_tree().call_group("hud", "set_prompt", "")
	if interactable != null and Input.is_action_just_pressed("interact"):
		_open_panel(interactable)

func _open_panel(area: Area3D) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var data := {
		"id": area.get_meta("art_id", ""),
		"type": area.get_meta("art_type", "painting"),
		"texture": area.get_meta("art_texture", null),
	}
	get_tree().call_group("info_panel", "show_panel", data)

func resume_input() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
