@tool
extends Node

class_name SnakeBody

const Direction = preload("res://core/utils/direction.gd").Direction
@export var snake_head: SnakeHead

signal on_self_collide

@export var segment_scene: PackedScene
@export var segments: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(1, 0),
	Vector2i(2, 0),
]:
	set(new_value):
		segments = new_value
		_on_update_segments()

var segment_nodes: Array[SnakeSegment] = []


func _on_update_segments():
	check_self_collision()
	sync_segment_nodes()
	sync_snake_head()


func _enter_tree() -> void:
	_on_update_segments()


func check_self_collision():
	for i in range(segments.size()):
		for j in range(i + 1, segments.size()):
			if segments[i] == segments[j]:
				on_self_collide.emit()


func sync_snake_head():
	var head_coordinate = segments.back()
	if head_coordinate:
		snake_head.position = GridManager.get_coordinate_position(head_coordinate)


func sync_segment_nodes() -> void:
	clear_children_not_segment_nodes()
	sync_nodes_count()
	sync_nodes_snake_segments()
	sync_nodes_positions()
	sync_nodes_debug_arrows()


func clear_children_not_segment_nodes() -> void:
	var children = get_children()
	if children.size() == segment_nodes.size():
		return

	for child: Node2D in children:
		if not segment_nodes.has(child) and is_instance_valid(child):
			child.queue_free()


func sync_nodes_count() -> void:
	var size_diff = segment_nodes.size() - segments.size()
	if size_diff == 0:
		return

	var initial_segment_nodes_size = segment_nodes.size()

	if size_diff > 0:
		for i in range(segments.size(), segment_nodes.size()):
			var node_to_remove = segment_nodes[i]
			if is_instance_valid(node_to_remove):
				node_to_remove.queue_free()

	segment_nodes.resize(segments.size())

	if size_diff < 0:
		for i in range(initial_segment_nodes_size, segments.size()):
			var new_node = segment_scene.instantiate() as SnakeSegment
			add_child(new_node)
			new_node.owner = get_tree().edited_scene_root
			new_node.name = "SnakeSegment " + str(randi())
			segment_nodes[i] = new_node


func sync_nodes_positions():
	assert(segments.size() == segment_nodes.size())

	for index in range(segment_nodes.size()):
		var coordinate = segments[index]
		segment_nodes[index].position = GridManager.get_coordinate_position(coordinate)


func sync_nodes_snake_segments():
	for index in range(segment_nodes.size()):
		var snake_segment_node = segment_nodes[index]
		# snake_segment_node.name = "SnakeSegment " + str(index)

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


func get_current_head_direction():
	var head_coordinate = segments.back()
	var before_head_coordinate = segments[segments.size() - 2]

	return calculate_direction(before_head_coordinate, head_coordinate)


func move(direction: Direction):
	var head_coordinate = segments.back()
	var ajustment = Vector2i.ZERO
	match direction:
		Direction.RIGHT:
			ajustment = Vector2i(1, 0)
		Direction.LEFT:
			ajustment = Vector2i(-1, 0)
		Direction.DOWN:
			ajustment = Vector2i(0, 1)
		Direction.UP:
			ajustment = Vector2i(0, -1)

	var new_head_coordinate = head_coordinate + ajustment
	var new_segments = segments.slice(1)
	new_segments.append(new_head_coordinate)
	segments = new_segments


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


func sync_nodes_debug_arrows():
	for index in range(segment_nodes.size()):
		var snake_segment = segment_nodes[index]
		snake_segment.show_debug_arrow = show_debug_arrow
		snake_segment.debug_arrow_size = debug_arrow_size
		snake_segment.debug_next_color = debug_next_color
		snake_segment.debug_previous_color = debug_previous_color
