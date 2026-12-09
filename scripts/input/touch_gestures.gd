class_name TouchGestures
extends Node
## Converts raw touch (and mouse, via emulate_touch_from_mouse) into game gestures.
## Knows nothing about formations or rules; the battle controller interprets them.
## Positions are in viewport (screen) coordinates.

signal tapped(screen_pos: Vector2)
signal long_pressed(screen_pos: Vector2)
signal drag_started(screen_pos: Vector2)
signal drag_moved(screen_pos: Vector2, start_pos: Vector2)
signal drag_ended(screen_pos: Vector2, start_pos: Vector2)
signal pinched(factor: float, screen_center: Vector2)
signal two_finger_panned(screen_delta: Vector2)

@export var tap_max_distance: float = 18.0  ## px before a touch becomes a drag.
@export var long_press_seconds: float = 0.5
@export var wheel_zoom_step: float = 1.12

## Optional func(screen_pos: Vector2) -> bool; touches that start over UI are ignored.
var ui_hit_test: Callable

var _ignored: Dictionary = {}  # touch indices that started over UI

var _touches: Dictionary = {}  # index -> current position
var _start_pos: Vector2
var _start_time: float
var _dragging: bool = false
var _gesture_cancelled: bool = false  # becomes true when a second finger lands
var _long_press_fired: bool = false
var _pinch_distance: float = 0.0
var _pinch_center: Vector2


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)
	elif event is InputEventMouseButton and event.pressed:
		# Desktop wheel zoom (touch devices use pinch).
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			pinched.emit(wheel_zoom_step, event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			pinched.emit(1.0 / wheel_zoom_step, event.position)


func _process(_delta: float) -> void:
	if _touches.size() == 1 and not _dragging and not _gesture_cancelled and not _long_press_fired:
		if _now() - _start_time >= long_press_seconds:
			_long_press_fired = true
			long_pressed.emit(_start_pos)


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and ui_hit_test.is_valid() and ui_hit_test.call(event.position):
		_ignored[event.index] = true
		return
	if _ignored.has(event.index):
		if not event.pressed:
			_ignored.erase(event.index)
		return
	if event.pressed:
		_touches[event.index] = event.position
		if _touches.size() == 1:
			_start_pos = event.position
			_start_time = _now()
			_dragging = false
			_gesture_cancelled = false
			_long_press_fired = false
		elif _touches.size() == 2:
			if _dragging:
				drag_ended.emit(_start_pos, _start_pos)  # Cancel: zero-length drag is ignored.
			_dragging = false
			_gesture_cancelled = true
			_reset_pinch()
	else:
		_touches.erase(event.index)
		if _touches.is_empty():
			if _dragging:
				drag_ended.emit(event.position, _start_pos)
			elif not _gesture_cancelled and not _long_press_fired:
				tapped.emit(event.position)
			_dragging = false
		elif _touches.size() == 1:
			_reset_pinch()
	get_viewport().set_input_as_handled()


func _on_drag(event: InputEventScreenDrag) -> void:
	if _ignored.has(event.index) or not _touches.has(event.index):
		return
	_touches[event.index] = event.position
	if _touches.size() >= 2:
		var pts: Array = _touches.values()
		var a: Vector2 = pts[0]
		var b: Vector2 = pts[1]
		var dist := a.distance_to(b)
		var center := (a + b) * 0.5
		if _pinch_distance > 0.0 and dist > 0.0:
			pinched.emit(dist / _pinch_distance, center)
			two_finger_panned.emit(center - _pinch_center)
		_pinch_distance = dist
		_pinch_center = center
	elif not _gesture_cancelled and not _long_press_fired:
		if not _dragging and event.position.distance_to(_start_pos) > tap_max_distance:
			_dragging = true
			drag_started.emit(_start_pos)
		if _dragging:
			drag_moved.emit(event.position, _start_pos)
	get_viewport().set_input_as_handled()


func _reset_pinch() -> void:
	_pinch_distance = 0.0
	if _touches.size() >= 2:
		var pts: Array = _touches.values()
		_pinch_distance = (pts[0] as Vector2).distance_to(pts[1])
		_pinch_center = ((pts[0] as Vector2) + (pts[1] as Vector2)) * 0.5


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
