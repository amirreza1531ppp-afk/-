extends CanvasLayer
class_name SafetyDashboard

signal door_request(open: bool)
signal scenario_requested(index: int)

var safety: Node
var status_label: Label
var reason_label: Label
var distance_value: Label
var speed_value: Label
var ttc_value: Label
var door_value: Label
var door_button: Button
var current_language := "EN"
var title_label: Label
var subtitle_label: Label
var section_label: Label
var distance_caption: Label
var speed_caption: Label
var ttc_caption: Label
var door_caption: Label
var target_label: Label
var demo_doors_open := false

const COPY := {
	"EN": {"title":"SMART DOOR GUARD","subtitle":"FOUR-DOOR EXIT SAFETY SIMULATION","status":"OVERALL SAFETY STATUS","distance":"NEAREST THREAT DISTANCE","speed":"CLOSING SPEED","ttc":"ESTIMATED ARRIVAL","door":"DOOR MONITORING","open":"DEMO: OPEN / CLOSE ALL DOORS","safe":"SAFE","warning":"WARNING","danger":"DANGER","fault":"SENSOR FAULT"},
	"FA": {"title":"SMART DOOR GUARD","subtitle":"شبیه‌سازی ایمنی چهار در خودرو","status":"وضعیت کلی ایمنی","distance":"فاصله نزدیک‌ترین خطر","speed":"سرعت نزدیک‌شدن","ttc":"زمان تخمینی رسیدن","door":"پایش درها","open":"نمایش باز / بسته شدن همه درها","safe":"ایمن","warning":"هشدار","danger":"خطر","fault":"خرابی حسگر"}
}

func setup(controller: Node) -> void:
	safety = controller
	_build_ui()
	refresh(safety.state_name(), safety.state_reason())

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.custom_minimum_size = Vector2(0, 0)
	_fit_mobile_panel(root, panel)
	root.resized.connect(_fit_mobile_panel.bind(root, panel))

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.018, 0.027, 0.041, 0.97)
	style.border_color = Color(0.18, 0.25, 0.34)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	scroll.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)

	title_label = _label(brand, COPY.EN.title, 17, Color(0.93, 0.96, 1))
	subtitle_label = _label(brand, COPY.EN.subtitle, 10, Color(0.52, 0.64, 0.77))
	var language_button := Button.new()
	language_button.text = "EN / FA"
	language_button.pressed.connect(_toggle_language)
	header.add_child(language_button)

	_add_separator(column)
	section_label = _label(column, COPY.EN.status, 9, Color(0.48, 0.6, 0.72))
	status_label = _label(column, "SAFE", 25, Color(0.22, 0.88, 0.56))
	reason_label = _label(column, "No relevant approaching target.", 10, Color(0.66, 0.73, 0.82))
	reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_label.custom_minimum_size.y = 34

	_add_separator(column)
	var metrics := GridContainer.new()
	metrics.columns = 2
	metrics.add_theme_constant_override("h_separation", 8)
	metrics.add_theme_constant_override("v_separation", 7)
	column.add_child(metrics)

	var card := _add_metric(metrics, COPY.EN.distance, "-- m")
	distance_caption = card.get_node("Stack/Caption")
	distance_value = card.get_node("Stack/Value")
	card = _add_metric(metrics, COPY.EN.speed, "-- km/h")
	speed_caption = card.get_node("Stack/Caption")
	speed_value = card.get_node("Stack/Value")
	card = _add_metric(metrics, COPY.EN.ttc, "-- s")
	ttc_caption = card.get_node("Stack/Caption")
	ttc_value = card.get_node("Stack/Value")
	card = _add_metric(metrics, COPY.EN.door, "4 DOORS")
	door_caption = card.get_node("Stack/Caption")
	door_value = card.get_node("Stack/Value")

	target_label = _label(column, "CAR 1   MOTORCYCLE 1   BICYCLE 1", 9, Color(0.55, 0.72, 0.85))
	target_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add_separator(column)

	door_button = Button.new()
	door_button.text = COPY.EN.open
	door_button.custom_minimum_size.y = 34
	door_button.pressed.connect(_toggle_demo_doors)
	column.add_child(door_button)

	var scenarios := GridContainer.new()
	scenarios.columns = 2
	scenarios.add_theme_constant_override("h_separation", 6)
	scenarios.add_theme_constant_override("v_separation", 6)
	column.add_child(scenarios)
	var labels := ["NORMAL", "TRAFFIC", "HIGH SPEED", "SENSOR FAULT"]
	for i in range(1, 5):
		var button := Button.new()
		button.text = labels[i - 1]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 42)
		button.add_theme_font_size_override("font_size", 9)
		button.pressed.connect(func(index := i): scenario_requested.emit(index))
		scenarios.add_child(button)

func _fit_mobile_panel(root: Control, panel: PanelContainer) -> void:
	var viewport_size := root.size
	var panel_width := minf(560.0, maxf(280.0, viewport_size.x - 24.0))
	var panel_height := minf(520.0, maxf(260.0, viewport_size.y - 24.0))
	panel.position = Vector2(12.0, 12.0)
	panel.size = Vector2(panel_width, panel_height)
	panel.custom_minimum_size = Vector2(0.0, 0.0)

func _toggle_demo_doors() -> void:
	demo_doors_open = not demo_doors_open
	door_button.text = "DEMO: CLOSE ALL DOORS" if demo_doors_open else COPY[current_language].open
	door_request.emit(demo_doors_open)

func _label(parent: Node, value: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _add_metric(parent: GridContainer, caption: String, value: String) -> PanelContainer:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", style)
	card.custom_minimum_size = Vector2(185, 55)
	parent.add_child(card)
	var stack := VBoxContainer.new()
	stack.name = "Stack"
	stack.add_theme_constant_override("separation", 2)
	card.add_child(stack)
	var caption_label := _label(stack, caption, 9, Color(0.53, 0.64, 0.75))
	caption_label.name = "Caption"
	var number := _label(stack, value, 15, Color(0.93, 0.96, 1))
	number.name = "Value"
	return card

func _add_separator(parent: VBoxContainer) -> void:
	var line := HSeparator.new()
	line.add_theme_color_override("separator", Color(0.16, 0.22, 0.29))
	parent.add_child(line)

func refresh(state: String, reason: String) -> void:
	if not is_instance_valid(status_label):
		return
	var colors := {"SAFE":Color(0.22,0.88,0.56),"WARNING":Color(1.0,0.72,0.24),"DANGER":Color(1.0,0.29,0.32),"SENSOR FAULT":Color(1.0,0.29,0.32)}
	status_label.text = _state_text(state)
	status_label.add_theme_color_override("font_color", colors.get(state, Color.WHITE))
	reason_label.text = reason

func set_live_values(distance: float, speed: float, ttc: float = -1.0) -> void:
	distance_value.text = "--" if distance < 0.0 else "%.1f m" % distance
	speed_value.text = "%.1f km/h" % speed
	ttc_value.text = "--" if ttc < 0.0 else "%.1f s" % ttc

func set_door_status(value: String) -> void:
	door_value.text = value

func set_target_summary(value: String) -> void:
	target_label.text = value

func _state_text(state: String) -> String:
	var words: Dictionary = COPY[current_language]
	match state:
		"SAFE": return words.safe
		"WARNING": return words.warning
		"DANGER": return words.danger
		_: return words.fault

func _toggle_language() -> void:
	current_language = "FA" if current_language == "EN" else "EN"
	var words: Dictionary = COPY[current_language]
	title_label.text = words.title
	subtitle_label.text = words.subtitle
	section_label.text = words.status
	distance_caption.text = words.distance
	speed_caption.text = words.speed
	ttc_caption.text = words.ttc
	door_caption.text = words.door
	door_button.text = "DEMO: CLOSE ALL DOORS" if demo_doors_open else words.open
	refresh(safety.state_name(), safety.state_reason())
