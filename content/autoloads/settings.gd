extends Node

signal debugging_changed(_debugging: bool)

var map_size_max: Vector2i = Vector2i(40, 25)
var map_grid_size: Vector2i = Vector2i(120, 120)

var DIRTY_DATA_INDEX = map_size_max.x * map_size_max.y

var _map_grid_size_inv := Vector2(
    1.0 / map_grid_size.x, 
    1.0 / map_grid_size.y
    )

var _map_grid_size_inv2 := Vector2(
    2.0 / map_grid_size.x, 
    2.0 / map_grid_size.y
    )

var debugging: bool = false:
    set(value):
        if debugging == value:
            return
        debugging = value
        debugging_changed.emit(debugging)

# debug settings
var debug_z_index: int = 99
var debug_color := Color(0.8, 0.16, 0.16, 1.0)

var source_radius: float = 20.0
var sink_radius:   float = 18.0
var sink_width:    float = 4.0
var truck_radius:  float = 10.0

# path finder
var ring_buffer_size: int = 1024


func _init() -> void:
    debugging = OS.is_debug_build()


func check_grid_pos(grid_pos: Vector2i) -> bool:
    return grid_pos.x >= 0 and grid_pos.x < map_size_max.x \
        and grid_pos.y >= 0 and grid_pos.y < map_size_max.y


func get_map_size() -> int:
    return DIRTY_DATA_INDEX + 1


func get_grid_index(grid_pos: Vector2i) -> int:
    if not check_grid_pos(grid_pos):
        return DIRTY_DATA_INDEX
    return grid_pos.x + grid_pos.y * map_size_max.x


func get_grid_pos(global_pos: Vector2) -> Vector2i:
    return Vector2i((global_pos * _map_grid_size_inv).floor())


func get_quarter_grid_pos(global_pos: Vector2) -> Vector2i:
    return Vector2i((global_pos * _map_grid_size_inv2).floor())


func get_global_pos(grid_pos: Vector2i) -> Vector2:
    return (Vector2(grid_pos) + 0.5 * Vector2.ONE) * Vector2(map_grid_size)


func get_global_rect(grid_pos: Vector2i) -> Rect2:
    return Rect2(
        Vector2(grid_pos * map_grid_size),
        Vector2(map_grid_size),
    )


func idx2grid(idx: int) -> Vector2i:
    return Vector2i(
        idx % map_size_max.x,
        floori(float(idx) / map_size_max.x),
    )
