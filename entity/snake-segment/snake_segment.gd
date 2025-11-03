@tool
extends Node2D
class_name SnakeSegment

const Direction = preload("res://core/utils/direction.gd").Direction
const DebugArrowScene = preload("res://debug/debug-arrow/debug-arrow.tscn")

@export var previous: Direction = Direction.NULL:
	set(value):
		previous = value
		update_current_state()

@export var next: Direction = Direction.NULL:
	set(value):
		next = value
		update_current_state()

@export var animated_sprite: AnimatedSprite2D


func set_directions(_previous: Direction, _next: Direction):
	previous = _previous
	next = _next


func _ready() -> void:
	assert(animated_sprite)
	if not Engine.is_editor_hint():
		update_current_state()


enum SegmentType {
	ERROR,
	HEAD,
	BODY,
	BODY_CORNER,
	TAIL,
}

@export var segment_animation_dict: Dictionary[SegmentType, String] = {
	SegmentType.ERROR: "_error",
	SegmentType.HEAD: "head",
	SegmentType.BODY: "body",
	SegmentType.BODY_CORNER: "body_corner",
	SegmentType.TAIL: "tail",
}


class SegmentState:
	var segment_type: SegmentType
	var rotation: float
	var flip_h: bool

	func _init(_segment_type: SegmentType, _rotation: float, _flip_h: bool = false):
		segment_type = _segment_type
		rotation = _rotation
		flip_h = _flip_h

	func _to_string() -> String:
		var state_name = SegmentType.keys()[segment_type]
		return (
			"SegmentState { segment_type: %s, rotation: %.1f, flip_h: %s }"
			% [state_name, rotation, flip_h]
		)


var current_state: SegmentState


func update_current_state():
	current_state = get_segment_state()

	if animated_sprite:
		animated_sprite.flip_h = current_state.flip_h
		animated_sprite.animation = segment_animation_dict[current_state.segment_type]
		animated_sprite.rotation = current_state.rotation

	update_debug_arrows()


func get_segment_state() -> SegmentState:
	match [previous, next]:
		# --------
		# HEAD
		# --------
		[Direction.DOWN, Direction.NULL]:
			return SegmentState.new(SegmentType.HEAD, 0)
		[Direction.LEFT, Direction.NULL]:
			return SegmentState.new(SegmentType.HEAD, PI / 2)
		[Direction.UP, Direction.NULL]:
			return SegmentState.new(SegmentType.HEAD, PI)
		[Direction.RIGHT, Direction.NULL]:
			return SegmentState.new(SegmentType.HEAD, 3 * PI / 2)

		# --------
		# TAIL
		# --------
		[Direction.NULL, Direction.UP]:
			return SegmentState.new(SegmentType.TAIL, 0)
		[Direction.NULL, Direction.RIGHT]:
			return SegmentState.new(SegmentType.TAIL, PI / 2)
		[Direction.NULL, Direction.DOWN]:
			return SegmentState.new(SegmentType.TAIL, PI)
		[Direction.NULL, Direction.LEFT]:
			return SegmentState.new(SegmentType.TAIL, 3 * PI / 2)

		# --------
		# BODY
		# --------
		[Direction.UP, Direction.DOWN]:
			return SegmentState.new(SegmentType.BODY, 0)
		[Direction.DOWN, Direction.UP]:
			return SegmentState.new(SegmentType.BODY, PI)
		[Direction.LEFT, Direction.RIGHT]:
			return SegmentState.new(SegmentType.BODY, PI / 2)
		[Direction.RIGHT, Direction.LEFT]:
			return SegmentState.new(SegmentType.BODY, 3 * PI / 2)

		# --------
		# BODY CORNER
		# --------
		[Direction.RIGHT, Direction.UP]:
			return SegmentState.new(SegmentType.BODY_CORNER, 0)
		[Direction.DOWN, Direction.RIGHT]:
			return SegmentState.new(SegmentType.BODY_CORNER, PI / 2)
		[Direction.LEFT, Direction.DOWN]:
			return SegmentState.new(SegmentType.BODY_CORNER, PI)
		[Direction.UP, Direction.LEFT]:
			return SegmentState.new(SegmentType.BODY_CORNER, 3 * PI / 2)

		[Direction.LEFT, Direction.UP]:
			return SegmentState.new(SegmentType.BODY_CORNER, 0, true)
		[Direction.UP, Direction.RIGHT]:
			return SegmentState.new(SegmentType.BODY_CORNER, PI / 2, true)
		[Direction.RIGHT, Direction.DOWN]:
			return SegmentState.new(SegmentType.BODY_CORNER, PI, true)
		[Direction.DOWN, Direction.LEFT]:
			return SegmentState.new(SegmentType.BODY_CORNER, 3 * PI / 2, true)

		_:
			return SegmentState.new(SegmentType.ERROR, 0)


# -------------------------------------------
# DEBUG
# -------------------------------------------

@export_group("Debug")
@export var show_debug_arrow: bool = false:
	set(value):
		show_debug_arrow = value
		update_debug_arrows()
@export var debug_arrow_size: float = 20.0:
	set(value):
		debug_arrow_size = value
		update_debug_arrows()
@export var debug_next_color: Color = Color.GREEN:
	set(value):
		debug_next_color = value
		update_debug_arrows()
@export var debug_previous_color: Color = Color.RED:
	set(value):
		debug_previous_color = value
		update_debug_arrows()

var next_arrow_node: DebugArrow
var previous_arrow_node: DebugArrow


func get_arrow_vector(direction: Direction) -> Vector2:
	match direction:
		Direction.UP:
			return Vector2.UP * debug_arrow_size
		Direction.DOWN:
			return Vector2.DOWN * debug_arrow_size
		Direction.LEFT:
			return Vector2.LEFT * debug_arrow_size
		Direction.RIGHT:
			return Vector2.RIGHT * debug_arrow_size
		Direction.NULL:
			return Vector2.ZERO
		_:
			return Vector2.ZERO


func create_next_arrow_node():
	next_arrow_node = DebugArrowScene.instantiate() as DebugArrow
	add_child(next_arrow_node)


func create_previous_arrow_node():
	previous_arrow_node = DebugArrowScene.instantiate() as DebugArrow
	add_child(previous_arrow_node)


func update_debug_arrows():
	if not next_arrow_node:
		create_next_arrow_node()
	if not previous_arrow_node:
		create_previous_arrow_node()

	next_arrow_node.vector = get_arrow_vector(next)
	next_arrow_node.color = debug_next_color
	next_arrow_node.visible = show_debug_arrow

	previous_arrow_node.vector = get_arrow_vector(previous)
	previous_arrow_node.color = debug_previous_color
	previous_arrow_node.visible = show_debug_arrow
