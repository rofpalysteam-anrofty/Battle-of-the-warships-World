extends Control

var contacts: Array[Vector2] = []
var scan_radius := 250.0

func set_contacts(next_contacts: Array[Vector2]) -> void:
	contacts = next_contacts
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.44
	var grid_color := Color(0.1, 0.9, 0.65, 0.75)
	draw_circle(center, radius, Color(0.015, 0.08, 0.07, 0.82))
	for fraction in [0.33, 0.66, 1.0]:
		draw_arc(center, radius * fraction, 0.0, TAU, 48, grid_color, 1.2)
	draw_line(Vector2(center.x - radius, center.y), Vector2(center.x + radius, center.y), grid_color, 1.0)
	draw_line(Vector2(center.x, center.y - radius), Vector2(center.x, center.y + radius), grid_color, 1.0)
	draw_line(center, center + Vector2(0, -radius), Color(0.25, 1.0, 0.7, 0.45), 1.5)
	for contact in contacts:
		var point := center + Vector2(contact.x, contact.y) * radius
		draw_circle(point, 4.0, Color(1.0, 0.25, 0.18, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(8, 16), "TACTICAL RADAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.5, 1.0, 0.8))
