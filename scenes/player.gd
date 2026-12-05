extends CharacterBody2D


const GRAVITY := 1200.0

const MOVE_SPEED := 220.0
const SPRINT_SPEED := 320.0

const GROUND_ACCEL := 750.0
const GROUND_DECEL := 900.0
const GROUND_TURN_DECEL := 1800.0

const AIR_ACCEL := 800.0
const AIR_DECEL := 500.0

const JUMP_VELOCITY := -420.0
const COYOTE_TIME := 0.14
const JUMP_BUFFER_TIME := 0.12
const JUMP_CUT_MULTIPLIER := 0.45

const WALL_SLIDE_SPEED := 70.0
const WALL_LATCH_TIME := 0.25
const WALL_LATCH_SPEED := 35.0

const WALL_JUMP_X := 260.0
const WALL_JUMP_Y := -500.0

const GLIDE_GRAVITY_MULTIPLIER := 0.35
const GLIDE_MAX_FALL_SPEED := 115.0

var coyote_timer := 0.0
var jump_buffer_timer := 0.0

var wall_latched := false
var wall_grab_used := false
var wall_latch_timer := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing_direction: int = -1
var is_pivoting: bool = false
var pivot_target: int = -1


func _physics_process(delta):
	# Gravity and gliding
	var is_gliding := (
		not is_on_floor()
		and velocity.y > 0.0
		and Input.is_action_pressed("jump")
		and not wall_latched
		and not is_on_wall()
	)

	if not is_on_floor():
		var gravity_scale: float = (
			GLIDE_GRAVITY_MULTIPLIER if is_gliding else 1.0
		)
		velocity.y += GRAVITY * gravity_scale * delta

	if is_gliding:
		velocity.y = min(velocity.y, GLIDE_MAX_FALL_SPEED)


	# Coyote time
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		wall_grab_used = false
		wall_latched = false
	else:
		coyote_timer -= delta


	# Jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta


	# Jump
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0
		coyote_timer = 0


	# Variable jump height
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= JUMP_CUT_MULTIPLIER


	# Determine movement speed
	var direction := Input.get_axis("move_left", "move_right")

	var current_speed := MOVE_SPEED

	if Input.is_action_pressed("sprint"):
		current_speed = SPRINT_SPEED


	# Horizontal movement
	if is_on_floor():
		if direction != 0:
			var acceleration := GROUND_ACCEL

			# Stronger braking when changing direction
			if velocity.x != 0 and sign(velocity.x) != sign(direction):
				acceleration = GROUND_TURN_DECEL

			velocity.x = move_toward(
				velocity.x,
				direction * current_speed,
				acceleration * delta
			)
		else:
			velocity.x = move_toward(
				velocity.x,
				0,
				GROUND_DECEL * delta
			)

	else:
		if direction != 0:
			velocity.x = move_toward(
				velocity.x,
				direction * current_speed,
				AIR_ACCEL * delta
			)
		else:
			velocity.x = move_toward(
				velocity.x,
				0,
				AIR_DECEL * delta
			)


	move_and_slide()
	update_animation()
	
	# Wall mechanics
	var pressing_into_wall := false

	if not is_on_floor() and is_on_wall():
		var wall_normal := get_wall_normal()
		pressing_into_wall = direction * wall_normal.x < 0

		# Start wall latch
		if (
			not wall_grab_used
			and not wall_latched
			and velocity.y > 0
			and pressing_into_wall
		):
			wall_latched = true
			wall_grab_used = true
			wall_latch_timer = WALL_LATCH_TIME

		# Active wall latch
		if wall_latched:
			wall_latch_timer -= delta
			velocity.x = 0
			velocity.y = WALL_LATCH_SPEED

			# Wall jump
			if Input.is_action_just_pressed("jump"):
				velocity.x = wall_normal.x * WALL_JUMP_X
				velocity.y = WALL_JUMP_Y
				wall_latched = false

			elif not pressing_into_wall or wall_latch_timer <= 0:
				wall_latched = false

		# Normal wall slide
		elif velocity.y > WALL_SLIDE_SPEED:
			velocity.y = WALL_SLIDE_SPEED
	else:
		wall_latched = false
		
		
func update_animation() -> void:
	var direction = Input.get_axis("move_left", "move_right")
	var speed = abs(velocity.x)

	if is_pivoting:
		if sprite.is_playing():
			return

		is_pivoting = false
		facing_direction = pivot_target

	# Detect directional changes
	if direction != 0:
		var new_direction = int(sign(direction))

		if new_direction != facing_direction:
			if is_on_floor():
				is_pivoting = true
				pivot_target = new_direction

				sprite.speed_scale = 1.0
				sprite.play("pivot")
				return
			else:
				facing_direction = new_direction

	# Sprite naturally faces left
	sprite.flip_h = facing_direction == 1

	# Idle animation
	if speed < 1.0:
		sprite.play("idle")
		sprite.speed_scale = 1.0

	# Running animation
	elif speed > MOVE_SPEED + 3.0:
		sprite.play("run")
		sprite.speed_scale = clamp(
			speed / SPRINT_SPEED, 0.7, 1.5
		)

	# Walking / trotting animation
	else:
		sprite.play("walk")
		sprite.speed_scale = clamp(
			speed / MOVE_SPEED, 0.2, 1.5
		)
