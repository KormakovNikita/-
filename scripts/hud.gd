extends CanvasLayer

var panel: PanelContainer
var title: Label
var body: Label
var hint: Label
var reticle: Panel
var flight_bar: PanelContainer
var flight_label: Label
var control_bar: Label
var prompt_label: Label
var callout: Label

func _ready() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(240, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.07, 0.58)
	style.border_color = Color(0.96, 0.97, 0.98, 0.08)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)

	title = Label.new()
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.72, 0.90, 0.96))
	column.add_child(title)

	body = Label.new()
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(body)

	hint = Label.new()
	hint.visible = false
	column.add_child(hint)

	flight_bar = PanelContainer.new()
	flight_bar.visible = false
	var flight_style := StyleBoxFlat.new()
	flight_style.bg_color = Color(0.04, 0.05, 0.07, 0.62)
	flight_style.border_color = Color(0.96, 0.97, 0.98, 0.10)
	flight_style.set_border_width_all(1)
	flight_style.set_corner_radius_all(12)
	flight_style.content_margin_left = 16
	flight_style.content_margin_right = 16
	flight_style.content_margin_top = 4
	flight_style.content_margin_bottom = 4
	flight_bar.add_theme_stylebox_override("panel", flight_style)
	add_child(flight_bar)
	flight_label = Label.new()
	flight_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flight_label.add_theme_font_size_override("font_size", 15)
	flight_label.add_theme_color_override("font_color", Color(0.96, 0.97, 0.98))
	flight_bar.add_child(flight_label)

	control_bar = Label.new()
	control_bar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	control_bar.add_theme_font_size_override("font_size", 14)
	control_bar.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 0.82))
	control_bar.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.85))
	control_bar.add_theme_constant_override("outline_size", 5)
	add_child(control_bar)

	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", Color(0.98, 0.98, 0.96))
	prompt_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03, 0.92))
	prompt_label.add_theme_constant_override("outline_size", 8)
	add_child(prompt_label)

	callout = Label.new()
	callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	callout.add_theme_font_size_override("font_size", 40)
	callout.add_theme_color_override("font_color", Color(0.94, 0.16, 0.18))
	callout.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02, 0.95))
	callout.add_theme_constant_override("outline_size", 10)
	callout.visible = false
	add_child(callout)

	reticle = Panel.new()
	reticle.size = Vector2(22, 22)
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.visible = false
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color(0, 0, 0, 0)
	ring.border_color = Color(0.98, 0.98, 0.96, 0.95)
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(11)
	reticle.add_theme_stylebox_override("panel", ring)
	add_child(reticle)
	var dot := ColorRect.new()
	dot.name = "Dot"
	dot.color = Color(0.98, 0.98, 0.96, 0.95)
	dot.size = Vector2(4, 4)
	dot.position = Vector2(9, 9)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.add_child(dot)

func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	if reticle:
		reticle.position = view * 0.5 - reticle.size * 0.5
	if panel and panel.visible:
		panel.position = Vector2(18.0, 16.0)
		panel.size = Vector2(280.0, 64.0)
	if flight_bar and flight_bar.visible:
		flight_bar.position = Vector2(view.x * 0.5 - 210.0, 14.0)
		flight_bar.size = Vector2(420.0, 28.0)
	if control_bar:
		control_bar.position = Vector2(24.0, view.y - 26.0)
		control_bar.size = Vector2(view.x - 48.0, 20.0)
	if prompt_label:
		prompt_label.position = Vector2(40.0, view.y * 0.54)
		prompt_label.size = Vector2(view.x - 80.0, 30.0)
	if callout:
		callout.position = Vector2(40.0, view.y * 0.62)
		callout.size = Vector2(view.x - 80.0, 48.0)

func show_state(in_cockpit: bool, aircraft: GreyboxAircraft, prompt: String, footer: String = "") -> void:
	if reticle:
		reticle.visible = true
		var ring := reticle.get_theme_stylebox("panel") as StyleBoxFlat
		if ring and aircraft.panel and aircraft.panel.focus != "":
			ring.border_color = Color(1.0, 0.78, 0.28, 1.0)
		elif ring:
			ring.border_color = Color(0.98, 0.98, 0.96, 0.90)
	prompt_label.text = _prompt_text(prompt)
	prompt_label.visible = prompt != ""
	control_bar.visible = true
	if in_cockpit:
		panel.visible = false
		flight_bar.visible = true
		var flight := "%d км/ч    %d м    %+d м/с    тяга %d%%" % [int(aircraft.airspeed_kmh()), int(aircraft.altitude_m()), int(aircraft.vertical_speed), int(aircraft.throttle * 100.0)]
		if not aircraft.engine_on:
			flight += "    ДВИГАТЕЛЬ ВЫКЛ"
		elif not aircraft.gear_ok:
			flight += "    ШАССИ"
		flight_label.text = flight
		control_bar.text = "W / S  тангаж      A / D  крен      Shift / Ctrl  газ      X  встать"
		var shout := ""
		if aircraft.airborne and aircraft.speed < 18.0:
			shout = "Сваливание!"
		elif not aircraft.engine_on and aircraft.airborne:
			shout = "Двигатель заглох!"
		elif not aircraft.gear_ok:
			shout = "Шасси повреждено!"
		callout.text = shout
		callout.visible = shout != ""
	else:
		panel.visible = true
		flight_bar.visible = false
		callout.visible = false
		title.text = "ПЛАТО"
		var carry := footer if footer != "" else "В руках: пусто"
		body.text = "%s\n%s" % [carry, aircraft.missing_summary()]
		control_bar.text = "WASD  ходьба      мышь  обзор      [E]  действие      Shift  газ в кресле"

func _prompt_text(prompt: String) -> String:
	if prompt.begins_with("E — "):
		return "[E]  " + prompt.substr(4)
	if prompt.begins_with("E - "):
		return "[E]  " + prompt.substr(4)
	if prompt.begins_with("E или клик — "):
		return "[E]  " + prompt.substr("E или клик — ".length())
	if prompt.begins_with("Удерживать E или клик — "):
		return "[E]  " + prompt.substr("Удерживать E или клик — ".length())
	return prompt
