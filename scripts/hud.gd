extends CanvasLayer

var panel: PanelContainer
var title: Label
var body: Label
var hint: Label
var reticle: Panel

func _ready() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(24, 22)
	panel.custom_minimum_size = Vector2(268, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.07, 0.55)
	style.border_color = Color(0.86, 0.68, 0.38, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)

	title = Label.new()
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(0.93, 0.74, 0.42))
	column.add_child(title)

	body = Label.new()
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color(0.9, 0.91, 0.88))
	column.add_child(body)

	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.72, 0.78, 0.74))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)

	reticle = Panel.new()
	reticle.size = Vector2(14, 14)
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.visible = false
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color(0, 0, 0, 0)
	ring.border_color = Color(0.95, 0.86, 0.62, 0.92)
	ring.set_border_width_all(1)
	ring.set_corner_radius_all(7)
	reticle.add_theme_stylebox_override("panel", ring)
	add_child(reticle)
	var dot := ColorRect.new()
	dot.name = "Dot"
	dot.color = Color(0.95, 0.86, 0.62, 0.95)
	dot.size = Vector2(3, 3)
	dot.position = Vector2(5.5, 5.5)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.add_child(dot)

func _process(_delta: float) -> void:
	if reticle == null:
		return
	var view := get_viewport().get_visible_rect().size
	reticle.position = view * 0.5 - reticle.size * 0.5

func show_state(in_cockpit: bool, aircraft: GreyboxAircraft, prompt: String, footer: String = "") -> void:
	if reticle:
		reticle.visible = in_cockpit
		var ring := reticle.get_theme_stylebox("panel") as StyleBoxFlat
		if ring and aircraft.panel and aircraft.panel.focus != "":
			ring.border_color = Color(0.98, 0.82, 0.38, 1.0)
		elif ring:
			ring.border_color = Color(0.95, 0.86, 0.62, 0.72)
	if in_cockpit:
		panel.custom_minimum_size = Vector2(220, 0)
		panel.position = Vector2(14, 12)
		title.text = "КАБИНА"
		var flight := "%d км/ч   %d м   %+d м/с   тяга %d%%" % [int(aircraft.airspeed_kmh()), int(aircraft.altitude_m()), int(aircraft.vertical_speed), int(aircraft.throttle * 100.0)]
		if not aircraft.engine_on:
			flight += "\nДВИГАТЕЛЬ ВЫКЛ"
		elif not aircraft.gear_ok:
			flight += "\nШАССИ ПОВРЕЖДЕНО"
		if aircraft.airborne and aircraft.speed < 18.0:
			flight += "\nСВАЛИВАНИЕ"
		body.text = flight
		hint.text = prompt if prompt != "" else "S — нос, A/D — крен, Shift — газ"
	else:
		panel.position = Vector2(24, 22)
		panel.custom_minimum_size = Vector2(268, 0)
		title.text = "ПЛАТО"
		body.text = "%s\n%s" % [footer, aircraft.missing_summary()]
		hint.text = prompt if prompt != "" else "WASD — ходьба, мышь — обзор, E — действие"
