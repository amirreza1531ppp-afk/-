extends CanvasLayer
class_name SafetyDashboard

signal door_request(open: bool)
signal scenario_requested(index: int)

var safety: Node
var status_label: Label
var reason_label: Label
var distance_value: Label
var speed_value: Label
var door_value: Label
var door_button: Button
var current_language := "EN"

const COPY := {
	"EN": {"title":"SMART DOOR GUARD","subtitle":"VEHICLE EXIT SAFETY","status":"SYSTEM STATUS","distance":"APPROACH DISTANCE","speed":"CLOSING SPEED","door":"DOOR INTERLOCK","open":"REQUEST DOOR OPEN","safe":"SAFE","warning":"WARNING","danger":"DANGER","fault":"SENSOR FAULT"},
	"FA": {"title":"محافظ هوشمند در","subtitle":"ایمنی خروج از خودرو","status":"وضعیت سیستم","distance":"فاصله خودروی نزدیک‌شونده","speed":"سرعت نزدیک‌شدن","door":"قفل ایمنی در","open":"درخواست بازکردن در","safe":"ایمن","warning":"هشدار","danger":"خطر","fault":"خرابی حسگر"}
}

func setup(controller: Node) -> void:
	safety = controller
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 24)
	panel.size = Vector2(330, 470)
	root.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.05, 0.94)
	style.border_color = Color(0.17, 0.23, 0.3)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	var title := Label.new()
	title.text = COPY.EN.title
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.91, 0.95, 1))
	brand.add_child(title)
	var subtitle := Label.new()
	subtitle.text = COPY.EN.subtitle
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.add_theme_color_override("font_color", Color(0.48, 0.59, 0.7))
	brand.add_child(subtitle)
	var language := Button.new()
	language.text = "EN / FA"
	language.custom_minimum_size = Vector2(66, 30)
	language.pressed.connect(_toggle_language)
	header.add_child(language)

	_add_separator(column)
	_add_caption(column, COPY.EN.status)
	status_label = Label.new()
	status_label.text = "SAFE"
	status_label.add_theme_font_size_override("font_size", 25)
	status_label.add_theme_color_override("font_color", Color(0.25, 0.88, 0.57))
	column.add_child(status_label)
	reason_label = Label.new()
	reason_label.text = "No approaching traffic in the monitored zone."
	reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_label.custom_minimum_size.y = 34
	reason_label.add_theme_font_size_override("font_size", 11)
	reason_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.8))
	column.add_child(reason_label)

	_add_separator(column)
	var metrics := GridContainer.new()
	metrics.columns = 2
	metrics.add_theme_constant_override("h_separation", 8)
	metrics.add_theme_constant_override("v_separation", 8)
	column.add_child(metrics)
	_add_metric(metrics, COPY.EN.distance, "28.0 m")
	distance_value = metrics.get_child(0).get_node("Stack/Value")
	_add_metric(metrics, COPY.EN.speed, "24 km/h")
	speed_value = metrics.get_child(1).get_node("Stack/Value")
	_add_metric(metrics, COPY.EN.door, "READY")
	door_value = metrics.get_child(2).get_node("Stack/Value")

	_add_separator(column)
	door_button = Button.new()
	door_button.text = COPY.EN.open
	door_button.custom_minimum_size.y = 38
	door_button.pressed.connect(func(): door_request.emit(true))
	column.add_child(door_button)

	var scenarios := HBoxContainer.new()
	column.add_child(scenarios)
	for i in range(1, 5):
		var b := Button.new()
		b.text = str(i)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 30
		b.tooltip_text = ["Safe", "Warning", "Danger", "Sensor fault"][i - 1]
		b.pressed.connect(func(index := i): scenario_requested.emit(index))
		scenarios.add_child(b)

func _add_metric(parent: GridContainer, caption: String, value: String) -> void:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	card.add_theme_stylebox_override("panel", style)
	card.custom_minimum_size = Vector2(136, 58)
	parent.add_child(card)
	var stack := VBoxContainer.new()
	stack.name = "Stack"
	card.add_child(stack)
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color(0.5, 0.62, 0.73))
	stack.add_child(label)
	var number := Label.new()
	number.name = "Value"
	number.text = value
	number.add_theme_font_size_override("font_size", 16)
	number.add_theme_color_override("font_color", Color(0.91, 0.95, 1))
	stack.add_child(number)

func _add_caption(parent: VBoxContainer, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(0.48, 0.59, 0.7))
	parent.add_child(label)

func _add_separator(parent: VBoxContainer) -> void:
	var line := HSeparator.new()
	line.add_theme_color_override("separator", Color(0.16, 0.22, 0.29))
	parent.add_child(line)

func refresh(state: String, reason: String) -> void:
	if not is_instance_valid(status_label):
		return
	var colors := {"SAFE":Color(0.25,0.88,0.57),"WARNING":Color(1.0,0.72,0.24),"DANGER":Color(1.0,0.29,0.32),"SENSOR FAULT":Color(1.0,0.29,0.32)}
	status_label.text = _state_text(state)
	status_label.add_theme_color_override("font_color", colors.get(state, Color.WHITE))
	reason_label.text = reason
	door_value.text = "LOCKED" if safety.door_interlocked else "READY"

func set_live_values(distance: float, speed: float) -> void:
	distance_value.text = "%.1f m" % distance
	speed_value.text = "%.0f km/h" % speed

func set_door_status(value: String) -> void:
	door_value.text = value

func _state_text(state: String) -> String:
	if current_language == "FA":
		match state:
			"SAFE": return COPY.FA.safe
			"WARNING": return COPY.FA.warning
			"DANGER": return COPY.FA.danger
			_: return COPY.FA.fault
	return state

func _toggle_language() -> void:
	current_language = "FA" if current_language == "EN" else "EN"
	var words: Dictionary = COPY[current_language]
	var brand := get_node("Control/PanelContainer/VBoxContainer/HBoxContainer/VBoxContainer")
	brand.get_child(0).text = words.title
	brand.get_child(1).text = words.subtitle
	get_node("Control/PanelContainer/VBoxContainer/Label").text = words.status
	var metrics: GridContainer = get_node("Control/PanelContainer/VBoxContainer/GridContainer")
	metrics.get_child(0).get_node("Stack/Label").text = words.distance
	metrics.get_child(1).get_node("Stack/Label").text = words.speed
	metrics.get_child(2).get_node("Stack/Label").text = words.door
	door_button.text = words.open
	refresh(safety.state_name(), safety.state_reason())
