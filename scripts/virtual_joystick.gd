extends Control

signal vector_changed(value: Vector2)

@export var base_radius := 76.0
@export var knob_radius := 31.0
var pointer_id := -1
var stick_value := Vector2.ZERO
var active := false

func _ready() -> void:
	custom_minimum_size = Vector2(190, 190)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and pointer_id == -1:
			pointer_id = event.index
			active = true
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == pointer_id:
			pointer_id = -1
			active = false
			stick_value = Vector2.ZERO
			vector_changed.emit(stick_value)
			queue_redraw()
			accept_event()
	elif event is InputEventScreenDrag and event.index == pointer_id:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			active = true
			_update_stick(event.position)
		else:
			active = false
			stick_value = Vector2.ZERO
			vector_changed.emit(stick_value)
			queue_redraw()
		accept_event()
	elif event is InputEventMouseMotion and active:
		_update_stick(event.position)
		accept_event()

func _update_stick(local_position: Vector2) -> void:
	var center := size * 0.5
	var offset := local_position - center
	if offset.length() > base_radius:
		offset = offset.normalized() * base_radius
	stick_value = Vector2(offset.x / base_radius, offset.y / base_radius)
	if stick_value.length() < 0.12:
		stick_value = Vector2.ZERO
	vector_changed.emit(stick_value)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, base_radius + 8.0, Color(0.025, 0.08, 0.13, 0.52))
	draw_arc(center, base_radius, 0.0, TAU, 64, Color(0.48, 0.76, 0.88, 0.8), 3.0, true)
	var knob := center + stick_value * base_radius
	draw_circle(knob, knob_radius + 5.0, Color(0.12, 0.38, 0.52, 0.72))
	draw_circle(knob, knob_radius, Color(0.55, 0.82, 0.9, 0.9))
	draw_arc(knob, knob_radius, 0.0, TAU, 48, Color(0.9, 0.98, 1.0, 0.95), 2.0, true)
