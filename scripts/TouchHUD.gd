extends CanvasLayer

signal move_changed(vec: Vector2)
signal jump_pressed
signal reset_pressed

const JoystickScript := preload("res://scripts/VirtualJoystick.gd")

var _status_label: Label = null
var _player_ref: Node3D = null
var _font_loaded: bool = false

func setup(player: Node3D) -> void:
	_player_ref = player

func _ready() -> void:
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ui_theme: Theme = Theme.new()
	if ResourceLoader.exists("res://assets/fonts/ArabicFont.ttf"):
		var ar_font: Font = load("res://assets/fonts/ArabicFont.ttf") as Font
		if ar_font != null:
			ui_theme.default_font = ar_font
			_font_loaded = true
	ui_theme.default_font_size = 22
	root.theme = ui_theme
	add_child(root)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -620.0
	panel.offset_top = 20.0
	panel.offset_right = -20.0
	panel.offset_bottom = 190.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.08, 0.06, 0.72)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	_status_label = Label.new()
	_status_label.text_direction = Control.TEXT_DIRECTION_RTL
	_status_label.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_status_label.language = "ar"
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.text = "مأرب — اختبار Godot 4 على Android ARM64"
	panel.add_child(_status_label)

	var joystick: Control = JoystickScript.new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.offset_left = 36.0
	joystick.offset_top = -220.0
	joystick.offset_right = 216.0
	joystick.offset_bottom = -40.0
	joystick.input_changed.connect(func(v: Vector2) -> void: move_changed.emit(v))
	root.add_child(joystick)

	var btn_box: HBoxContainer = HBoxContainer.new()
	btn_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_box.offset_left = -330.0
	btn_box.offset_top = -125.0
	btn_box.offset_right = -32.0
	btn_box.offset_bottom = -40.0
	btn_box.add_theme_constant_override("separation", 18)
	root.add_child(btn_box)

	var reset_btn: Button = _create_rtl_button("إعادة", Color(0.35, 0.30, 0.25, 0.85))
	reset_btn.pressed.connect(func() -> void: reset_pressed.emit())
	btn_box.add_child(reset_btn)

	var jump_btn: Button = _create_rtl_button("قفز", Color(0.80, 0.52, 0.18, 0.90))
	jump_btn.pressed.connect(func() -> void: jump_pressed.emit())
	btn_box.add_child(jump_btn)

func _create_rtl_button(label_text: String, bg: Color) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.text_direction = Control.TEXT_DIRECTION_RTL
	btn.language = "ar"
	btn.custom_minimum_size = Vector2(135.0, 80.0)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	btn.add_theme_stylebox_override("normal", sb)
	return btn

func _process(_delta: float) -> void:
	if _status_label == null:
		return
	var fps: int = int(Engine.get_frames_per_second())
	var pos_txt: String = "0.0, 0.0, 0.0"
	if _player_ref != null:
		var p: Vector3 = _player_ref.global_position
		pos_txt = "%.1f, %.1f, %.1f" % [p.x, p.y, p.z]
	var font_state: String = "الخط العربي: مفعّل" if _font_loaded else "الخط العربي: افتراضي"
	_status_label.text = "مشروع مأرب — اختبار التشغيل السحابي (Godot 4)\nمعدل الإطارات: %d FPS | %s\nالموقع الحالي: (%s)" % [fps, font_state, pos_txt]
