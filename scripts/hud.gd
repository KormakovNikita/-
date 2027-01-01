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

func show_state(in_cockpit: bool, aircraft: GreyboxAircraft, prompt: String) -> void:
	if in_cockpit:
		var engine := "работает" if aircraft.engine_on else "выключен"
		var battery := "вкл" if aircraft.battery_on else "выкл"
		label.text = "КАБИНА\nСкорость: %d км/ч\nВысота: %d м\nТяга: %d%%\nСеть: %s\nДвигатель: %s\n%s" % [
			int(aircraft.airspeed_kmh()),
			int(aircraft.altitude_m()),
			int(aircraft.throttle * 100.0),
			battery,
			engine,
			prompt if prompt != "" else "Shift/Ctrl — тяга, S — взять штурвал на себя"
		]
	else:
		label.text = "АНГАР\nДойти до самолёта и сесть в кабину\n%s" % (prompt if prompt != "" else "WASD — ходьба, мышь — обзор")
