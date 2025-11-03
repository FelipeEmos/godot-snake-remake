@tool
extends Node

@export var segment_scene: PackedScene
@export var segments: Array[Vector2i] = []:
	set(new_value):
		segments = new_value
		_update_segments()

var segment_nodes: Array[Node2D] = []


func clear_segment_nodes():
	for node in segment_nodes:
		if is_instance_valid(node):
			node.queue_free()
	segment_nodes.clear()


func spawn_new_segment_nodes():
	for coordinate in segments:
		var new_node = segment_scene.instantiate() as Node2D
		add_child(new_node)
		new_node.position = coordinate * GridConfigs.GRID_SIZE
		segment_nodes.append(new_node)


func _update_segments():
	clear_segment_nodes()
	spawn_new_segment_nodes()

# # Called when the node enters the scene tree for the first time.
# func _ready() -> void:
# 	pass # Replace with function body.

# # Called every frame. 'delta' is the elapsed time since the previous frame.
# func _process(delta: float) -> void:
# 	pass
