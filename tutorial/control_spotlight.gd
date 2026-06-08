class_name ControlSpotlight
extends MarginContainer


@onready var _panel: Panel = $Control/Panel
@onready var _color_rect: ColorRect = $ColorRect

var _last_spotlight: Control


func spotlight_on(spotlight: Control) -> void:
	if not spotlight or not _panel or not _color_rect:
		visible = false
		return

	if not spotlight.is_inside_tree():
		push_error("Node is not inside tree")
		visible = false
		return

	_panel.size = spotlight.size
	_panel.global_position = spotlight.global_position

	var param: Vector4 = Vector4(_panel.position.x, _panel.position.y, _panel.size.x, _panel.size.y)
	var shader_material: ShaderMaterial = _color_rect.material as ShaderMaterial
	shader_material.set_shader_parameter("control_rect", param)
	shader_material.set_shader_parameter("rect_size", _color_rect.size)

	if _last_spotlight:
		_last_spotlight.mouse_exited.disconnect(_on_control_mouse_exited)

	spotlight.mouse_exited.connect(_on_control_mouse_exited)

	_last_spotlight = spotlight


func _on_panel_mouse_entered() -> void:
	_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _on_control_mouse_exited() -> void:
	_color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
