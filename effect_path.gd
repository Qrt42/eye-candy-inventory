class_name PanelFramePath2D
extends Path2D


@export var panel_node: NodePath


func _ready() -> void:
	call_deferred("_refresh_path")


func _refresh_path() -> void:
	if not panel_node:
		push_error("No panel path")
		return

	var node: Node = get_node_or_null(panel_node)
	if not node:
		push_error("No panel node")
		return

	var stylebox: StyleBoxFlat
	var panel_size: Vector2
	var panel_position: Vector2

	if node is PanelContainer:
		var panel: PanelContainer = node as PanelContainer
		stylebox = panel.get_theme_stylebox("panel")
		panel_size = panel.size
		panel_position = panel.global_position
	elif node is Panel:
		var panel: Panel = node as Panel
		stylebox = panel.get_theme_stylebox("panel")
		panel_size = panel.size
		panel_position = panel.global_position

	print(panel_position)

	if not stylebox:
		push_error("No panel stylebox")
		return

	var rect: Rect2 = Rect2(Vector2.ZERO, panel_size)
	var infill_rect: Rect2 = rect.grow_individual(stylebox.expand_margin_left, stylebox.expand_margin_top, stylebox.expand_margin_right, stylebox.expand_margin_right)
	rect = rect.grow_individual(stylebox.border_width_left, stylebox.border_width_top, stylebox.border_width_right, stylebox.border_width_bottom)

	var corner_radius: Array[float] = [stylebox.corner_radius_top_left, stylebox.corner_radius_top_right, stylebox.corner_radius_bottom_right, stylebox.corner_radius_bottom_left]

	var verts: Array[Vector2] = draw_rounded_rectangle(rect, corner_radius, rect, infill_rect, stylebox.corner_detail, stylebox.skew)

	for point: Vector2 in verts:
		curve.add_point(point)

	curve.add_point(curve.get_point_position(0))

	global_position = panel_position


func _set_inner_corner_radius(style_rect: Rect2, inner_rect: Rect2, corner_radius: Array) -> Array[float]:
	var border_left = inner_rect.position.x - style_rect.position.x
	var border_top = inner_rect.position.y - style_rect.position.y
	var border_right = style_rect.size.x - inner_rect.size.x - border_left
	var border_bottom = style_rect.size.y - inner_rect.size.y - border_top

	var inner_corner_radius: Array[float] = []
	inner_corner_radius.append(max(corner_radius[0] - min(border_top, border_left), 0))
	inner_corner_radius.append(max(corner_radius[1] - min(border_top, border_right), 0))
	inner_corner_radius.append(max(corner_radius[2] - min(border_bottom, border_right), 0))
	inner_corner_radius.append(max(corner_radius[3] - min(border_bottom, border_left), 0))
	return inner_corner_radius

func draw_rounded_rectangle(style_rect: Rect2, corner_radius: Array, ring_rect: Rect2,
		inner_rect: Rect2, corner_detail: int, p_skew: Vector2) -> Array[Vector2]:
	var verts: Array[Vector2]
	var adapted_corner_detail = corner_detail if (corner_radius[0] > 0 or corner_radius[1] > 0 or corner_radius[2] > 0 or corner_radius[3] > 0) else 1

	var ring_corner_radius: Array[float] = _set_inner_corner_radius(style_rect, ring_rect, corner_radius)

	var outer_points = [
		ring_rect.position + Vector2(ring_corner_radius[0], ring_corner_radius[0]),
		Vector2(ring_rect.position.x + ring_rect.size.x - ring_corner_radius[1], ring_rect.position.y + ring_corner_radius[1]),
		ring_rect.position + ring_rect.size - Vector2(ring_corner_radius[2], ring_corner_radius[2]),
		Vector2(ring_rect.position.x + ring_corner_radius[3], ring_rect.position.y + ring_rect.size.y - ring_corner_radius[3])
	]

	var inner_corner_radius = _set_inner_corner_radius(style_rect, inner_rect, corner_radius)

	var inner_points = [
		inner_rect.position + Vector2(inner_corner_radius[0], inner_corner_radius[0]),
		Vector2(inner_rect.position.x + inner_rect.size.x - inner_corner_radius[1], inner_rect.position.y + inner_corner_radius[1]),
		inner_rect.position + inner_rect.size - Vector2(inner_corner_radius[2], inner_corner_radius[2]),
		Vector2(inner_rect.position.x + inner_corner_radius[3], inner_rect.position.y + inner_rect.size.y - inner_corner_radius[3])
	]

	var quarter_arc_rad = PI * 0.5
	var style_rect_center = style_rect.position + style_rect.size * 0.5

	# Build vertices & colors (append in same winding order as C++ implementation)
	for corner_idx in range(4):
		for detail in range(adapted_corner_detail + 1):
			var pt_angle = (corner_idx + float(detail) / float(adapted_corner_detail)) * quarter_arc_rad + PI
			var angle_cosine = cos(pt_angle)
			var angle_sine = sin(pt_angle)

			# inner vertex
			var x = inner_corner_radius[corner_idx] * angle_cosine + inner_points[corner_idx].x
			var y = inner_corner_radius[corner_idx] * angle_sine + inner_points[corner_idx].y
			var x_skew = -p_skew.x * (y - style_rect_center.y)
			var y_skew = -p_skew.y * (x - style_rect_center.x)
			var vertex: Vector2 = Vector2(x + x_skew, y + y_skew)

			if ring_rect != inner_rect:
				# outer vertex
				var ox = ring_corner_radius[corner_idx] * angle_cosine + outer_points[corner_idx].x
				var oy = ring_corner_radius[corner_idx] * angle_sine + outer_points[corner_idx].y
				var ox_skew = -p_skew.x * (oy - style_rect_center.y)
				var oy_skew = -p_skew.y * (ox - style_rect_center.x)
				vertex = vertex - (Vector2(ox + ox_skew, oy + oy_skew) - vertex) / 2.0

			verts.append(vertex)
	return verts
