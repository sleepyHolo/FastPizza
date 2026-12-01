class_name DispatchingSystem
extends System

var _query_only_path_finder: PathSystem.PathFinder

var _nodes: Dictionary[Vector2i, PathNode] = {}
var _trucks: Dictionary[Vector2i, Truck] = {}

var no_path_idxs: Array[Vector2i]
# {(idx, color): path}
var cached_paths: Dictionary[Vector2i, TruckPath]

# no_path_idxs' counter
var counter1: int = COUNTER_1
const COUNTER_1 := 10


func _exit_tree() -> void:
    super()
    get_tree().node_added.disconnect(_on_scene_tree_node_added)


func _on_path_system_init(
    _grid_data: PackedByteArray,
    _path_finder: PathSystem.PathFinder
) -> void:
    _query_only_path_finder = _path_finder


func _physics_process(delta: float) -> void:
    # no_path_idxs
    counter1 -= 1
    if counter1 < 0:
        counter1 = COUNTER_1
        retry_call_trucks()
    return


func _on_map_def_ready() -> void:
    # build links
    get_tree().node_added.connect(_on_scene_tree_node_added)
    var nodes := get_tree().get_nodes_in_group(&"sources")
    nodes.append_array(get_tree().get_nodes_in_group(&"sinks"))
    for node : Node in nodes:
        _on_scene_tree_node_added(node)


func _on_scene_tree_node_added(node: Node) -> void:
    if node is not PathNode:
        return
    _nodes[(node as PathNode).grid_pos] = (node as PathNode)
    if node is Sink:
        (node as Sink).demand.connect(_on_sink_demand)
        return
    return


func _on_sink_demand(
    idx: int,
    color: int = 0,
) -> void:
    if not _query_only_path_finder.visitable(idx, color):
        no_path_idxs.append(Vector2i(idx, color))
        return
    call_truck(idx, color)


func _on_truck_at_grid(
    target_grid: Vector2i,
) -> void:
    if not _nodes.has(target_grid):
        return
    assert(_trucks.has(target_grid))
    (_trucks.get(target_grid) as Truck).queue_free()
    (_nodes.get(target_grid) as PathNode).receive_truck()


func _connect_signals(system: System) -> void:
    if system is PathSystem:
        system.init.connect(_on_path_system_init)
        return


func retry_call_trucks() -> void:
    # (idx: int, color: int)
    for i in range(no_path_idxs.size() - 1, -1, -1):
        var idx := (no_path_idxs.get(i) as Vector2i).x
        var color := (no_path_idxs.get(i) as Vector2i).y
        if not _query_only_path_finder.visitable(idx, color):
            continue
        call_truck(idx, color)
        no_path_idxs.remove_at(i)


func call_truck(idx: int, color: int = 0) -> void:
    var truck := Truck.new()
    truck.set_target(Settings.idx2grid(idx))
    _trucks[Settings.idx2grid(idx)] = truck
    truck.at_target.connect(_on_truck_at_grid)
    get_truck_path(idx, color).add_child(truck)


func get_truck_path(idx: int, color: int = 0) -> TruckPath:
    if cached_paths.has(Vector2i(idx, color)):
        return cached_paths.get(Vector2i(idx, color))
    var path := TruckPath.new()
    path.path = _query_only_path_finder.query_vector(idx, color)
    path.rebuild_curve()
    add_child(path)
    return path


class TruckPath extends Path2D:
    
    var path: Array[Vector2i] = []
    
    func rebuild_curve(
    ) -> void:
        if curve == null:
            curve = Curve2D.new()
        curve.clear_points()
        for grid : Vector2i in path:
            curve.add_point(Settings.get_global_pos(grid))
        return
