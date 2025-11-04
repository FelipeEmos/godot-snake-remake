extends Node

@export var snake_body: SnakeBody
@export var timer: Timer

const Direction = preload("res://core/utils/direction.gd").Direction


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(timer)
	assert(snake_body)
	timer.timeout.connect(_on_timer_timeout)
	timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	var input_direction = get_input_direction()
	if input_direction != Direction.NULL and can_press_move(input_direction):
		var moved = try_move(input_direction)
		if moved:
			timer.start()


func _on_timer_timeout() -> void:
	var current_head_direction = snake_body.get_current_head_direction()
	try_move(current_head_direction)
	timer.start()


const opposit_directions = [
	[Direction.UP, Direction.DOWN],
	[Direction.DOWN, Direction.UP],
	[Direction.RIGHT, Direction.LEFT],
	[Direction.LEFT, Direction.RIGHT]
]


func get_input_direction():
	if Input.is_action_just_pressed("up"):
		return Direction.UP
	if Input.is_action_just_pressed("left"):
		return Direction.LEFT
	if Input.is_action_just_pressed("right"):
		return Direction.RIGHT
	if Input.is_action_just_pressed("down"):
		return Direction.DOWN
	return Direction.NULL


func can_press_move(direction: Direction) -> bool:
	if !can_move(direction):
		return false

	var current_head_direction = snake_body.get_current_head_direction()
	if opposit_directions.has([direction, current_head_direction]):
		return false

	return true


func can_move(_direction: Direction) -> bool:
	return true


func try_move(direction: Direction) -> bool:
	if !can_move(direction):
		return false

	snake_body.move(direction)
	return true
