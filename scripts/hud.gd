extends CanvasLayer

var panel: PanelContainer
var title: Label
var body: Label
var hint: Label

func _ready() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(24, 22)
	panel.custom_minimum_size = Vector2(360, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.07, 0.72)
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

func show_state(in_cockpit: bool, aircraft: GreyboxAircraft, prompt: String, footer: String = "") -> void:
	if in_cockpit:
		var engine := "работает" if aircraft.engine_on else "выключен"
		var battery := "нет" if not aircraft.battery_installed else ("вкл" if aircraft.battery_on else "выкл")
		title.text = "DEAD ALTITUDE"
		body.text = "%d км/ч    %d м\nтяга %d%%    топливо %d л\nсеть %s    двигатель %s\n%s" % [
			int(aircraft.airspeed_kmh()),
			int(aircraft.altitude_m()),
			int(aircraft.throttle * 100.0),
			int(aircraft.fuel_liters),
			battery,
			engine,
			aircraft.missing_summary()
		]
		hint.text = prompt if prompt != "" else "Shift/Ctrl — тяга, S — взять штурвал на себя"
	else:
		title.text = "СТАРТОВЫЙ СЕКТОР"
		body.text = "%s\n%s" % [footer, aircraft.missing_summary()]
		hint.text = prompt if prompt != "" else "WASD — ходьба, мышь — обзор, E — действие"
