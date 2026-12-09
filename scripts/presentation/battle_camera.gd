class_name BattleCamera
extends Camera2D
## Pan/zoom camera clamped to the battlefield. Zoom > 1 = closer.

@export var min_zoom: float = 0.45
@export var max_zoom: float = 3.5
## Screen px covered by bottom UI; the camera may scroll this far past the map's bottom edge
## so formations near the edge are never stuck under the command panel.
var bottom_ui_px: float = 0.0

var map_rect: Rect2 = Rect2(0, 0, 2048, 1280)


func pan_by_screen(screen_delta: Vector2) -> void:
	position -= screen_delta / zoom.x
	_clamp()


func zoom_at(factor: float, screen_point: Vector2) -> void:
	var before := screen_to_world(screen_point)
	var z := clampf(zoom.x * factor, _min_allowed_zoom(), max_zoom)
	zoom = Vector2(z, z)
	var after := screen_to_world(screen_point)
	position += before - after
	_clamp()


func screen_to_world(screen_point: Vector2) -> Vector2:
	# Computed directly (anchor = centre, no rotation) so it is valid right after a zoom change.
	return position + (screen_point - get_viewport_rect().size * 0.5) / zoom.x


func _min_allowed_zoom() -> float:
	# Never zoom out further than the map fills the screen.
	var view := get_viewport_rect().size
	return maxf(min_zoom, maxf(view.x / map_rect.size.x, view.y / map_rect.size.y))


func _clamp() -> void:
	var half := get_viewport_rect().size / zoom.x * 0.5
	var lo := map_rect.position + half
	var hi := map_rect.end - half + Vector2(0.0, bottom_ui_px / zoom.x)
	position.x = clampf(position.x, minf(lo.x, hi.x), maxf(lo.x, hi.x))
	position.y = clampf(position.y, minf(lo.y, hi.y), maxf(lo.y, hi.y))
