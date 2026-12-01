class_name Truck
extends PathFollow2D

signal at_target(target_grid: Vector2i)

@export
var speed: float = 200.0

var _running: bool = false
var target_grid: Vector2i


func _draw() -> void:
    if OS.is_debug_build():
        # debug
        draw_circle(
            Vector2.ZERO,
            0.7 * Settings.source_radius,
            Settings.debug_color,
            true,
        )
        return


func _physics_process(delta: float) -> void:
    if _running:
        progress += speed * delta
    if Settings.get_grid_pos(position) == target_grid:
        at_target.emit(target_grid)
        _running = false
        queue_free()


func set_target(target: Vector2i):
    progress = 0
    target_grid = target
    _running = true
