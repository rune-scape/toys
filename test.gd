extends Node2D

var _hovered_track: TrackBase
var _dragging: bool = false
var _drag_begin_mouse_pos: Vector2
var _drag_begin_track_pos: Vector2

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and _hovered_track != null:
			_dragging = true
			_drag_begin_mouse_pos = event.global_position
			_drag_begin_track_pos = _hovered_track.global_position
		else:
			_dragging = false
			_hovered_track = null
	if event is InputEventMouseMotion:
		if not _dragging:
			var is_on_track := false
			for track: TrackBase in find_children("*", "TrackBase"):
				if track.aabb.has_point(event.global_position - track.global_position):
					for point in track.path.curve.get_baked_points():
						if abs((event.global_position - (point + track.global_position)).length_squared()) < 225:
							is_on_track = true
							_hovered_track = track
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if is_on_track else Input.CURSOR_ARROW)

func _physics_process(_delta: float) -> void:
	if _dragging:
		var target_relative_pos := get_global_mouse_position() - _drag_begin_mouse_pos
		var actual_reative_pos := _hovered_track.global_position - _drag_begin_track_pos
		var diff := target_relative_pos - actual_reative_pos
		var diff_angle := diff.angle()
		var diff_len := diff.length()
		diff = Vector2.from_angle(diff_angle) * pow(diff_len / 2.0, 1.5)
		_hovered_track.apply_force(diff, _drag_begin_track_pos - _drag_begin_mouse_pos)
