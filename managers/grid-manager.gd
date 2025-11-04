@tool
extends Node

const GRID_SIZE: int = 8


func get_coordinate_position(coordinate: Vector2i):
	return coordinate * GRID_SIZE
