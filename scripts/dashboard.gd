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

const COPY := {
    "EN": {"title":"SMART DOOR GUARD","subtitle":"VEHICLE EXIT SAFETY","status":"LIVE SAFETY STATUS","distance":"DISTANCE","speed":"CLOSING SPEED","ttc":"TIME TO COLLISION","door":"DOOR LOCK","open":"REQUEST DOOR OPEN","safe":"SAFE","warning":"WARNING","danger":"DANGER","fault":"SENSOR FAULT"},
    "FA": {"title":"SMART DOOR GUARD","subtitle":"ایمنی خروج از خودرو","status":"وضعیت زنده ایمنی","distance":"فاصله","speed":"سرعت نزدیک‌شدن","ttc":"زمان تا برخورد","door":"قفل در","open":"درخواست بازکردن در","safe":"ایمن","warning":"هشدار","danger":"خطر","fault":"خرابی حسگر"}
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
    panel.position = Vector2(24, 24)
    panel.custom_minimum_size = Vector2(370, 370)
    panel.size = Vector2(370, 370)
    root.add_child(panel)

    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.018, 0.027, 0.041, 0.97)
    panel_style.border_color = Color(0.18, 0.25, 0.34)
    panel_style.set_border_width_all(1)
    panel_style.set_corner_radius_all(10)
    panel_style.content_margin_left = 16
    panel_style.content_margin_right = 16
    panel_style.content_margin_top = 14
    panel_style.content_margin_bottom = 14
    panel.add_theme_stylebox_override("panel", panel_style)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 7)
    panel.add_child(column)

    var header := HBoxContainer.new()
    column.add_child(header)
    var brand := VBoxContainer.new()
    brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(brand)

    title_label = Label.new()
    title_label.text = COPY.EN.title
    title_label.add_theme_font_size_override("font_size", 17)
    title_label.add_theme_color_override("font_color", Color(0.93, 0.96, 1))
    brand.add_child(title_label)

    subtitle_label = Label.new()
    subtitle_label.text = COPY.EN.subtitle
    subtitle_label.add_theme_font_size_override("font_size", 10)
    subtitle_label.add_theme_color_override("font_color", Color(0.52, 0.64, 0.77))
    brand.add_child(subtitle_label)

    var language_button := Button.new()
    language_button.text = "EN / FA"
    language_button.custom_minimum_size = Vector2(68, 30)
    language_button.pressed.connect(_toggle_language)
    header.add_child(language_button)

    _add_separator(column)
    section_label = _add_caption(column, COPY.EN.status)

    var status_row := HBoxContainer.new()
    column.add_child(status_row)
    status_label = Label.new()
    status_label.text = "SAFE"
    status_label.add_theme_font_size_override("font_size", 24)
    status_label.add_theme_color_override("font_color", Color(0.22, 0.88, 0.56))
    status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    status_row.add_child(status_label)
    var live_badge := Label.new()
    live_badge.text = "● LIVE"
    live_badge.add_theme_font_size_override("font_size", 10)
    live_badge.add_theme_color_override("font_color", Color(0.35, 0.78, 0.95))
    status_row.add_child(live_badge)

    reason_label = Label.new()
    reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    reason_label.custom_minimum_size.y = 30
    reason_label.add_theme_font_size_override("font_size", 10)
    reason_label.add_theme_color_override("font_color", Color(0.66, 0.73, 0.82))
    column.add_child(reason_label)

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
    card = _add_metric(metrics, COPY.EN.door, "READY")
    door_caption = card.get_node("Stack/Caption")
    door_value = card.get_node("Stack/Value")

    _add_separator(column)
    door_button = Button.new()
    door_button.text = COPY.EN.open
    door_button.custom_minimum_size.y = 32
    door_button.pressed.connect(func(): door_request.emit(true))
    column.add_child(door_button)

    var scenarios := HBoxContainer.new()
    column.add_child(scenarios)
    for i in range(1, 5):
        var button := Button.new()
        button.text = ["SAFE", "WARN", "DANGER", "FAULT"][i - 1]
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y = 27
        button.add_theme_font_size_override("font_size", 9)
        button.pressed.connect(func(index := i): scenario_requested.emit(index))
        scenarios.add_child(button)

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
    card.custom_minimum_size = Vector2(158, 53)
    parent.add_child(card)

    var stack := VBoxContainer.new()
    stack.name = "Stack"
    stack.add_theme_constant_override("separation", 2)
    card.add_child(stack)

    var label := Label.new()
    label.name = "Caption"
    label.text = caption
    label.add_theme_font_size_override("font_size", 9)
    label.add_theme_color_override("font_color", Color(0.53, 0.64, 0.75))
    stack.add_child(label)

    var number := Label.new()
    number.name = "Value"
    number.text = value
    number.add_theme_font_size_override("font_size", 16)
    number.add_theme_color_override("font_color", Color(0.93, 0.96, 1))
    stack.add_child(number)
    return card

func _add_caption(parent: VBoxContainer, value: String) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 9)
    label.add_theme_color_override("font_color", Color(0.48, 0.6, 0.72))
    parent.add_child(label)
    return label

func _add_separator(parent: VBoxContainer) -> void:
    var line := HSeparator.new()
    line.add_theme_color_override("separator", Color(0.16, 0.22, 0.29))
    parent.add_child(line)

func refresh(state: String, reason: String) -> void:
    if not is_instance_valid(status_label):
        return
    var colors := {"SAFE":Color(0.22,0.88,0.56),"WARNING":Color(1.0,0.72,0.24),"DANGER":Color(1.0,0.29,0.32),"SENSOR FAULT":Color(1.0,0.29,0.32)}
    var words: Dictionary = COPY[current_language]
    status_label.text = _state_text(state)
    status_label.add_theme_color_override("font_color", colors.get(state, Color.WHITE))
    reason_label.text = reason
    door_value.text = "LOCKED" if safety.door_interlocked else "READY"

func set_live_values(distance: float, speed: float) -> void:
    distance_value.text = "%.1f m" % distance
    speed_value.text = "%.1f km/h" % speed
    if speed > 0.1:
        ttc_value.text = "%.1f s" % (distance / (speed / 3.6))
    else:
        ttc_value.text = "—"

func set_door_status(value: String) -> void:
    door_value.text = value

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
    door_button.text = words.open
    refresh(safety.state_name(), safety.state_reason())
