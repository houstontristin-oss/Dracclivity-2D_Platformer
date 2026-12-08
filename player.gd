extends CharacterBody2D

@export var corner_correction_distance := 4.0
@export var corner_correction_check_delta := 6.0

@export var walk_speed := 220.0
@export var sprint_speed := 320.0
@export var ground_accel := 1200.0
@export var ground_decel := 1600.0
@export var air_accel := 650.0
@export var air_decel := 450.0

@export var jump_velocity := -420.0
@export var gravity := 1200.0

@export var coyote_time := 0.14
@export var jump_buffer_time := 0.18
@export var jump_cut_multiplier := 0.45

@export var wall_slide_speed := 70.0
@export var wall_jump_x := 190.0
@export var wall_jump_y := -500.0

@export var burst_speed := 520.0
@export var burst_duration := 0.16
@export var corkscrew_speed := 560.0
@export var corkscrew_duration := 0.18

@export var glide_gravity_multiplier := 0.30
@export var glide_max_fall_speed := 120.0

enum AirMoveState {
	NONE,
	BURST,
	CORKSCREW
}

var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var wall_normal := Vector2.ZERO
var facing_direction := 1.0

var wall_latched := false
var wall_grab_used := false

var air_move_state := AirMoveState.NONE
var air_move_timer := 0.0
var air_combo_step := 0
var air_move_direction := 1.0


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()


	if on_floor:
		coyote_timer = coyote_time
		air_combo_step = 0
		air_move_state = AirMoveState.NONE
		air_move_timer = 0.0
		wall_latched = false
		wall_grab_used = false
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)

	jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)

	var direction: float = Input.get_axis("move_left", "move_right")
	var sprinting: bool = Input.is_action_pressed("sprint")
	var target_speed: float = sprint_speed if sprinting else walk_speed

	if direction != 0.0:
		facing_direction = sign(direction)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time

	# Burst / corkscrew chain
	if Input.is_action_just_pressed("burst") and not on_floor:
		if air_combo_step == 0:
			start_burst(direction)
		elif air_combo_step == 1:
			start_corkscrew()

	var special_move_active: bool = air_move_state != AirMoveState.NONE
	var gliding: bool = not on_floor and Input.is_action_pressed("jump") and velocity.y > 0.0

	# Normal movement unless burst/corkscrew is active
	if not special_move_active:
		var accel: float = ground_accel if on_floor else air_accel
		var decel: float = ground_decel if on_floor else air_decel

		if direction != 0.0:
			velocity.x = move_toward(velocity.x, direction * target_speed, accel * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, decel * delta)
	else:
		velocity.x = air_move_direction * (
			burst_speed if air_move_state == AirMoveState.BURST else corkscrew_speed
		)
		velocity.y = 0.0

	var pressing_into_wall: bool = wall_latched and wall_normal != Vector2.ZERO and (
		(direction > 0.0 and wall_normal.x < 0.0) or
		(direction < 0.0 and wall_normal.x > 0.0)
	)

	# Wall slide only when not gliding and not using burst/corkscrew
	if not on_floor and not gliding and not special_move_active and wall_latched and pressing_into_wall:
		if velocity.y > wall_slide_speed:
			velocity.y = wall_slide_speed

	# Ground jump / coyote jump
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	# Wall jump
	elif Input.is_action_just_pressed("jump") and wall_latched and wall_normal != Vector2.ZERO and not on_floor and air_move_state == AirMoveState.NONE:
		velocity.x = wall_normal.x * wall_jump_x
		velocity.y = wall_jump_y
		jump_buffer_timer = 0.0
		wall_latched = false
		wall_grab_used = true
		wall_normal = Vector2.ZERO

	# Variable jump height
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	# Gravity / glide
	if not on_floor:
		if special_move_active:
			velocity.y = 0.0
		elif gliding:
			velocity.y += gravity * glide_gravity_multiplier * delta
			if velocity.y > glide_max_fall_speed:
				velocity.y = glide_max_fall_speed
		else:
			velocity.y += gravity * delta
	else:
		if velocity.y > 0.0:
			velocity.y = 0.0

	apply_corner_correction(delta)
	move_and_slide()

	# Update air move timers
	if air_move_state != AirMoveState.NONE:
		air_move_timer -= delta
		if air_move_timer <= 0.0:
			air_move_state = AirMoveState.NONE
			air_move_timer = 0.0

	# Wall latch: one wall grab per airtime
	if air_move_state == AirMoveState.NONE and not on_floor and is_on_wall():
		if not wall_grab_used:
			wall_latched = true
			wall_grab_used = true
			wall_normal = get_wall_normal()
		elif wall_latched:
			wall_normal = get_wall_normal()
		else:
			wall_normal = Vector2.ZERO
	else:
		wall_latched = false
		wall_normal = Vector2.ZERO

func apply_corner_correction(delta: float) -> void:
	if velocity.y >= 0.0:
		return

	var upward_motion := Vector2(0.0, velocity.y * delta)
	if not test_move(global_transform, upward_motion):
		return

	var offsets := [-corner_correction_distance, corner_correction_distance]
	for offset_x in offsets:
		var shifted_transform := global_transform.translated(Vector2(offset_x, 0.0))
		if not test_move(shifted_transform, upward_motion):
			global_position.x += offset_x
			return


func start_burst(direction: float) -> void:
	var burst_dir: float = direction
	if burst_dir == 0.0:
		if abs(velocity.x) > 1.0:
			burst_dir = sign(velocity.x)
		else:
			burst_dir = facing_direction

	air_move_direction = burst_dir
	air_move_state = AirMoveState.BURST
	air_move_timer = burst_duration
	air_combo_step = 1
	wall_latched = false
	wall_normal = Vector2.ZERO

	velocity.x = air_move_direction * burst_speed
	velocity.y = 0.0


func start_corkscrew() -> void:
	air_move_state = AirMoveState.CORKSCREW
	air_move_timer = corkscrew_duration
	air_combo_step = 2
	wall_latched = false
	wall_normal = Vector2.ZERO

	velocity.x = air_move_direction * corkscrew_speed
	velocity.y = 0.0
