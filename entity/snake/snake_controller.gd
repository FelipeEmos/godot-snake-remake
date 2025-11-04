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
func _process_physics(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	snake_body.move(Direction.DOWN)
	timer.start()
	pass  # Replace with function body.
