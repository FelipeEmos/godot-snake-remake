@tool
extends Node2D
class_name SnakeSegment

enum Direction { NULL, UP, DOWN, LEFT, RIGHT }

@export var previous: Direction = Direction.NULL:
	set(value):
		previous = value
		update_current_state()

@export var next: Direction = Direction.NULL:
	set(value):
		next = value
		update_current_state()

@export var animated_sprite: AnimatedSprite2D


func _ready() -> void:
	assert(animated_sprite)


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
	print("update_current_state")
	current_state = get_segment_state()

	print("ANIMATED SPRITE: ", %AnimatedSprite2D)

	if animated_sprite:
		animated_sprite.flip_h = current_state.flip_h
		animated_sprite.animation = segment_animation_dict[current_state.segment_type]
		animated_sprite.rotation = current_state.rotation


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
