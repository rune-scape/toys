@tool
class_name TrackBase extends RigidBody2D

var _line: Line2D = Line2D.new()
var _collider: CollisionPolygon2D = CollisionPolygon2D.new()
@export var path: Path2D:
	set(v):
		if Engine.is_editor_hint() and path != null:
			if path.curve.changed.is_connected(_on_path_changed):
				path.curve.changed.disconnect(_on_path_changed)
		path = v
		if Engine.is_editor_hint() and path != null:
			path.curve.changed.connect(_on_path_changed)
		_on_path_changed()
var aabb: Rect2

func _ready() -> void:
	add_child(_line)
	add_child(_collider)
	_on_path_changed()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if path == null:
			var paths = find_children("*", "Path2D", false)
			if paths.size() == 1:
				path = paths[0]
		_on_path_changed()

func _on_path_changed():
	if path != null:
		var baked_points := path.curve.get_baked_points()
		aabb = Rect2(Vector2(-10, -10), Vector2(20, 20))
		for point in baked_points:
			aabb = aabb.expand(point + path.position)
		if _line != null:
			_line.position = path.position
			_line.points = baked_points
			_line.visible = false
		if _collider != null:
			var _collider_points: PackedVector2Array
			_collider.polygon = Geometry2D.offset_polyline(baked_points, 10)
