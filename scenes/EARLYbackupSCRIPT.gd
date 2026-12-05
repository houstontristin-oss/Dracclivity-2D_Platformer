extends CharacterBody2D


const GRAVITY := 1200.0
const MOVE_SPEED := 220.0
const SPRINT_SPEED := 320.0
const JUMP_VELOCITY := -420.0
const COYOTE_TIME := 0.14
const JUMP_BUFFER_TIME := 0.12
const JUMP_CUT_MULTIPLIER := 0.45
const GROUND_ACCEL := 750.0
const GROUND_DECEL := 900.0
const AIR_ACCEL := 570.0
const AIR_DECEL := 450.0
const GROUND_TURN_DECEL := 1800.0

var coyote_timer := 0.0
var jump_buffer_timer := 0.0

func _physics_process(delta):
		# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta

		# Jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta
		
		# Variable jump height
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= JUMP_CUT_MULTIPLIER

	# Jump
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0
		coyote_timer = 0

		# Horizontal shmovement
	var direction := Input.get_axis("move_left", "move_right")

	var current_speed := MOVE_SPEED

	if Input.is_action_pressed("sprint"):
		current_speed = SPRINT_SPEED
	
	if is_on_floor():
		if direction != 0:
			velocity.x = move_toward(velocity.x, direction * current_speed, GROUND_ACCEL * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, GROUND_DECEL * delta)
	else:
		if direction != 0:
			velocity.x = move_toward(velocity.x, direction * current_speed, AIR_ACCEL * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, AIR_DECEL * delta)

	move_and_slide()
