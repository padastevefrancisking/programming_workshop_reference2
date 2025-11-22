extends CharacterBody2D

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL
}

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var current_state : State = State.IDLE
var current_direction : int
var last_faced_direction : int

@onready var sprite := $Sprite

func _process(delta: float) -> void:
	match current_state:
		State.IDLE:
			play_idle_animation()
		State.RUN:
			play_run_animation()
		State.JUMP:
			play_jump_animation()
		State.FALL:
			play_fall_animation()

func play_idle_animation():
	sprite.play("idle")
	sprite.flip_h = last_faced_direction < 0

func play_run_animation():
	sprite.play("run")
	sprite.flip_h = last_faced_direction < 0

func play_jump_animation():
	sprite.play("jump")
	sprite.flip_h = last_faced_direction < 0

func play_fall_animation():
	sprite.play("fall")
	sprite.flip_h = last_faced_direction < 0

func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			play_idle_logic()
		State.RUN:
			play_run_logic()
		State.JUMP:
			play_jump_logic(delta)
		State.FALL:
			play_fall_logic(delta)
	
	move_and_slide()

func play_idle_logic():
	# What should be important to run
	
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if current_direction != 0:
		print("IDLE -> RUN")
		current_state = State.RUN
		return
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		print("IDLE -> JUMP")
		current_state = State.JUMP
		return
	
	if not is_on_floor():
		print("IDLE -> FALL")
		current_state = State.FALL
		return
		
	# Logic
	velocity = Vector2.ZERO
	
func play_run_logic():
	# Transitions
	# RUN to IDLE
	current_direction = Input.get_axis("left", "right")
	if current_direction == 0:
		print("RUN -> IDLE")
		current_state = State.IDLE
		return
	
	# RUN to JUMP
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		print("RUN -> JUMP")
		current_state = State.JUMP
		return
	
	# RUN to FALL
	if not is_on_floor():
		print("RUN -> FALL")
		current_state = State.FALL
		return
	
	# Logic
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction

func play_jump_logic(delta: float):
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if is_on_floor():
		# JUMP to RUN
		if current_direction != 0:
			print("JUMP -> RUN")
			current_state = State.RUN
			return
		
		# JUMP to IDLE
		elif  current_direction == 0:
			print("JUMP -> IDLE")
			current_state = State.IDLE
			return
	
	if velocity.y > 0:
		print("JUMP -> FALL")
		current_state = State.FALL
		return
	
	# Logic
	velocity += get_gravity() * delta
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction

func play_fall_logic(delta: float):
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if is_on_floor():
		if current_direction == 0:
			print("FALL -> IDLE")
			current_state = State.IDLE
			return
		elif current_direction != 0:
			print("FALL -> RUN")
			current_state = State.RUN
	
	# Logic
	velocity += get_gravity() * delta
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction
