extends MarginContainer

var _texts: Array[String] = ["Common", "Uncommon", "Rare", "Legendary", "Unique", "Mythic", "God Gear", "Holy S..t", "Uh sparkly"]
var _colors: Array[Color] = [Color.WHITE, Color.ROYAL_BLUE, Color.GOLD, Color.DARK_ORANGE, Color.BURLYWOOD, Color.PLUM, Color.PLUM, Color.PLUM, Color.PLUM]
const NEW_STYLE_BOX_FLAT = preload("uid://d2nsqjct2pmtv")

var _rarity: int = 0
var _styleboxes: Array[StyleBoxFlat] = []
var _count: int = 0

#@onready var effect_panel: Panel = %EffectPanel
@onready var frame_panel: PanelContainer = %Frame
@onready var label: Label = %Label
@onready var _spark1: PathFollow2D = $Path2D/PathFollow2D
@onready var _spark2: PathFollow2D = $Path2D/PathFollow2D2
@onready var _bg: Panel = %BGPanel


func _ready() -> void:
	for color: Color in _colors:
		var style: StyleBoxFlat = NEW_STYLE_BOX_FLAT.duplicate()
		style.border_color = color
		_styleboxes.append(style)

	_update_ui()


func _on_upgrade_pressed() -> void:
	_rarity = min(_rarity + 1, _texts.size() - 1)
	_update_ui()


func _on_downgrade_pressed() -> void:
	_rarity = max(_rarity - 1, 0)
	_update_ui()


func _update_ui() -> void:
	label.text = _texts[_rarity]
	label.label_settings.font_color = _colors[_rarity]
	frame_panel.get_theme_stylebox("panel").border_color = _colors[_rarity]

	match _rarity:
		6:
			_spark1.visible = false
			_spark2.visible = false
			_bg.visible = true
		7:
			_spark1.visible = true
			_spark2.visible = false
			_bg.visible = true
		8:
			_spark1.visible = true
			_spark2.visible = true
			_bg.visible = true
		_:
			_spark1.visible = false
			_spark2.visible = false
			_bg.visible = false


func _on_tutorial_button_pressed() -> void:
	var spotlight: ControlSpotlight = $ControlSpotlight
	var tutorial_label: Label = %TutorialLabel

	spotlight.spotlight_on(%Label)
	var text: String = "Rarity Level Text\nAnd I don't know why.\nIt's not working here"

	if _count == 1:
		text = "Rarity Level Text\nHuh. The " + str(_count + 1) + ". time it's working\nnow. Why???"
	if _count > 1:
		text = "Rarity Level Text\nHuh. The " + str(_count + 1) + ". time it's still working.\nI give up"
	tutorial_label.text = text
	spotlight.visible = true

	await get_tree().create_timer(3).timeout

	spotlight.spotlight_on($HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/PanelContainer)
	tutorial_label.text = "Item Icon with rarity Frame"

	await get_tree().create_timer(3).timeout

	spotlight.spotlight_on($HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/VBoxContainer/Button)
	tutorial_label.text = "Increases the rarity by one\nPress the button now."
	await $HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/VBoxContainer/Button.pressed

	spotlight.spotlight_on(%Label)
	text = "As you can see the\nrarity is increased"
	if _count > 0:
		text = "As you can see the\nrarity is increased"
	tutorial_label.text = text
	await await get_tree().create_timer(1.5).timeout

	spotlight.spotlight_on($HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/PanelContainer)
	await await get_tree().create_timer(1.5).timeout

	spotlight.spotlight_on($HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/VBoxContainer/Button2)
	tutorial_label.text = "Decreases the rarity by one\nPress the button now to change\nit back to common and complete\n the tutorial."
	await $HBoxContainer/VBoxContainer2/PanelContainer/MarginContainer/VBoxContainer/VBoxContainer/Button2.pressed

	spotlight.visible = false
	_count += 1
