class_name Truck
extends PathFollow2D

const TRUCK_SCENE := preload("res://content/truck/truck.tscn")
const NULL_GRID := Vector2i(-1, -1)

static var grid_usage: Dictionary[Vector2i, bool] = {}

signal at_target(target_grid: Vector2i)

var using_grid: Vector2i = NULL_GRID

@export
var speed: float = 200.0

var speed_max := speed

@export
var acc_up: float = 80.0;
@export
var acc_down: float = 400.0;

var _running: bool = false
var target_grid: Vector2i


static func create_scene() -> Truck:
    return TRUCK_SCENE.instantiate()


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
    update_using_grid()
    if _running:
        speed = move_toward(speed, speed_max, acc_up * delta)
    else:
        speed = move_toward(speed, 0.0, acc_down * delta)
    progress += speed * delta
    if Settings.get_grid_pos(position) == target_grid:
        at_target.emit(target_grid)
        grid_usage.erase(using_grid)
        _running = false
        queue_free()


func set_target(target: Vector2i) -> void:
    progress = 0
    v_offset = 12.0
    target_grid = target
    _running = true
    speed= 0.0


func update_using_grid() -> void:
    var now := Settings.get_quarter_grid_pos(position)
    if now == using_grid:
        return
    if grid_usage.has(now):
        _running = false
    else:
        if using_grid != NULL_GRID:
            grid_usage.erase(using_grid)
        grid_usage[now] = true
        using_grid = now
        _running = true
