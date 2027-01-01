extends CanvasLayer

var label: Label

func _ready() -> void:
	label = Label.new()
	label.position = Vector2(18, 16)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.42))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)

func show_state(in_cockpit: bool, aircraft: GreyboxAircraft, prompt: String, footer: String = "") -> void:
	if in_cockpit:
		var engine := "работает" if aircraft.engine_on else "выключен"
		var battery := "нет" if not aircraft.battery_installed else ("вкл" if aircraft.battery_on else "выкл")
		label.text = "КАБИНА\nСкорость: %d км/ч\nВысота: %d м\nТяга: %d%%\nТопливо: %d л\nСеть: %s\nДвигатель: %s\n%s\n%s" % [
			int(aircraft.airspeed_kmh()),
			int(aircraft.altitude_m()),
			int(aircraft.throttle * 100.0),
			int(aircraft.fuel_liters),
			battery,
			engine,
			aircraft.missing_summary(),
			prompt if prompt != "" else "Shift/Ctrl — тяга, S — взять штурвал на себя"
		]
	else:
		label.text = "СТАРТОВЫЙ СЕКТОР\n%s\n%s\n%s" % [
			footer,
			prompt if prompt != "" else "WASD — ходьба, мышь — обзор, E — действие",
			aircraft.missing_summary()
		]
