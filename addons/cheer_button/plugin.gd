@tool
extends EditorPlugin

var button: Button
var confetti: Confetti


func _enter_tree() -> void:
	button = Button.new()
	button.text = "Cheer!"
	button.pressed.connect(_cheer)
	add_control_to_container(CONTAINER_TOOLBAR, button)


func _exit_tree() -> void:
	remove_control_from_container(CONTAINER_TOOLBAR, button)
	button.queue_free()
	if is_instance_valid(confetti):
		confetti.queue_free()


func _cheer() -> void:
	# Pressing again restarts the burst.
	if is_instance_valid(confetti):
		confetti.queue_free()
	confetti = Confetti.new()
	EditorInterface.get_base_control().add_child(confetti)


class Confetti extends Control:
	const COLORS: Array[Color] = [Color("f4a6b8"), Color("9fd8cb"),
			Color("ffd58a"), Color("b8b5f0"), Color("a9cff2")]
	const AMOUNT := 220
	const BURST := 1.0  # Bigger number = bigger explosion.
	const FALL := 1.0   # Smaller number = slower fall.

	var pieces: Array[Dictionary] = []
	var frame := 0
	var leftover := 0.0
	var unit := 1.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 100
		unit = get_parent_area_size().y / 340.0
		var center := get_parent_area_size() * Vector2(0.5, 0.45)
		for i in AMOUNT:
			var speed := randf_range(3.0, 15.0) * unit * BURST
			pieces.append({
				"pos": center,
				"vel": Vector2.from_angle(randf() * TAU) * speed,
				"angle": randf() * TAU,
				"spin": randf_range(-0.15, 0.15),
				"gravity": randf_range(0.05, 0.11),
				"color": COLORS[i % COLORS.size()],
			})

	func _process(delta: float) -> void:
		# Same speed on any screen: move in steps of 1/60 s.
		leftover += minf(delta, 0.1)
		while leftover >= 1.0 / 60.0:
			leftover -= 1.0 / 60.0
			_step()
		queue_redraw()

	func _step() -> void:
		frame += 1
		var falling := minf(1.0, frame / 45.0)
		var visible_pieces := false
		for p in pieces:
			p.vel *= 0.93
			p.vel.y += (0.04 + falling * p.gravity) * unit * FALL
			p.pos += p.vel + Vector2(sin(p.angle) * falling * 0.9 * unit, 0)
			p.angle += p.spin
			if p.pos.y < size.y + 20.0:
				visible_pieces = true
		if not visible_pieces or frame > 600:
			queue_free()

	func _draw() -> void:
		var s := EditorInterface.get_editor_scale()
		for p in pieces:
			var height: float = 2.0 + 6.0 * absf(cos(p.angle * 2.0))
			draw_set_transform(p.pos, p.angle)
			draw_rect(Rect2(-6 * s, -height * s / 2, 12 * s, height * s), p.color)
