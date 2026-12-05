class_name PathRenderer
extends Node2D

var _read_only_grid_data: PackedByteArray

var path_tile_16 : Texture2D
var tile_size : Vector2
var tile_offset : Vector2


func _draw() -> void:
    for grid : Vector2i in render_tiles():
        var link := _read_only_grid_data.get(
            Settings.get_grid_index(grid)
        ) & PathSystem.LINK_DEF
        if not link:
            continue
        draw_path(grid, link)


func init(
    _grid_data: PackedByteArray,
    _path_tile_16 : Texture2D,
    _tile_size : Vector2,
    _tile_offset : Vector2,
) -> void:
    _read_only_grid_data = _grid_data
    path_tile_16 = _path_tile_16
    tile_size = _tile_size
    tile_offset = _tile_offset


func draw_path(grid: Vector2i, link: int) -> void:
    draw_texture_rect_region(
        path_tile_16,
        Settings.get_global_rect(grid),
        Rect2(
            Vector2(link & 0b11, link >> 2) * tile_size + tile_offset,
            tile_size,
        ),
    )


func render_tiles() -> Array[Vector2i]:
    var tmp : Array[Vector2i] = []
    for x in Settings.map_grid_size.x:
        for y in Settings.map_grid_size.y:
            tmp.append(Vector2i(x, y))
    return tmp
