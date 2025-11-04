@tool
extends Node

class_name SnakeBody

const Direction = preload("res://core/utils/direction.gd").Direction
@export var snake_head: SnakeHead

@export var segment_scene: PackedScene
@export var segments: Array[Vector2i] = []:
	set(new_value):
		segments = new_value
		sync_segment_nodes()
		sync_snake_head()

var segment_nodes: Array[SnakeSegment] = []


func sync_snake_head():
	var head_coordinate = segments.back()
	if head_coordinate:
		snake_head.position = GridManager.get_coordinate_position(head_coordinate)


func sync_segment_nodes() -> void:
	sync_nodes_count()
	sync_nodes_positions()
	sync_nodes_snake_segments()
	sync_nodes_debug_arrows()


func sync_nodes_count() -> void:
	while segment_nodes.size() < segments.size():
		var new_node = segment_scene.instantiate() as SnakeSegment
		add_child(new_node)
		segment_nodes.append(new_node)

	while segment_nodes.size() > segments.size():
		var node_to_remove = segment_nodes.pop_back()
		if is_instance_valid(node_to_remove):
			node_to_remove.queue_free()


func sync_nodes_positions():
	assert(segments.size() == segment_nodes.size())

	for index in range(segment_nodes.size()):
		var coordinate = segments[index]
		segment_nodes[index].position = GridManager.get_coordinate_position(coordinate)


func sync_nodes_snake_segments():
	for index in range(segment_nodes.size()):
		var snake_segment_node = segment_nodes[index]

		var prev_seg = get_segment(index - 1)
		var current_seg = get_segment(index)
		var next_seg = get_segment(index + 1)

		var prev_direction = Direction.NULL
		if prev_seg != null and current_seg != null:
			prev_direction = calculate_direction(current_seg, prev_seg)

		var next_direction = Direction.NULL
		if next_seg != null and current_seg != null:
			next_direction = calculate_direction(current_seg, next_seg)

		snake_segment_node.set_directions(prev_direction, next_direction)


func get_segment(index: int):
	if index < 0:
		return null
	if index >= segments.size():
		return null
	return segments[index]


func calculate_direction(from: Vector2i, to: Vector2i):
	if from.x < to.x and from.y == to.y:
		return Direction.RIGHT
	if from.x > to.x and from.y == to.y:
		return Direction.LEFT
	if from.y < to.y and from.x == to.x:
		return Direction.DOWN
	if from.y > to.y and from.x == to.x:
		return Direction.UP
	return Direction.NULL


func sync_nodes_debug_arrows():
	for index in range(segment_nodes.size()):
		var snake_segment = segment_nodes[index]
		snake_segment.show_debug_arrow = show_debug_arrow
		snake_segment.debug_arrow_size = debug_arrow_size
		snake_segment.debug_next_color = debug_next_color
		snake_segment.debug_previous_color = debug_previous_color


# -------------------------------------------
# DEBUG
# -------------------------------------------

@export_group("Debug")
@export var show_debug_arrow: bool = false:
	set(value):
		show_debug_arrow = value
		sync_nodes_debug_arrows()
@export var debug_arrow_size: float = 20.0:
	set(value):
		debug_arrow_size = value
		sync_nodes_debug_arrows()
@export var debug_next_color: Color = Color.GREEN:
	set(value):
		debug_next_color = value
		sync_nodes_debug_arrows()
@export var debug_previous_color: Color = Color.RED:
	set(value):
		debug_previous_color = value
		sync_nodes_debug_arrows()
