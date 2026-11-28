extends Node
## Hub do M0: abre os micro-testes. F1/F2/F3 abrem, Esc volta, F4 alterna idioma.

const TESTS := {
	KEY_F1: "res://scripts/tests/ui_panel_test.gd",
	KEY_F2: "res://scripts/tests/paperdoll_test.gd",
	KEY_F3: "res://scripts/tests/grid_test.gd",
	KEY_F5: "res://scripts/tests/camera_test.gd",
}

var _hub: Control
var _current: Node

func _ready() -> void:
	_build_hub()
	# Atalho para automacao/screenshots: godot --path game -- --test=1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--test="):
			var n := int(arg.get_slice("=", 1))
			match n:
				1: _open(TESTS[KEY_F1])
				2: _open(TESTS[KEY_F2])
				3: _open(TESTS[KEY_F3])
				5: _open(TESTS[KEY_F5])
	_shot_if_requested()

## Automacao: --shot=<arquivo.png> salva o viewport apos 1 s e encerra.
func _shot_if_requested() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			await get_tree().create_timer(1.0).timeout
			var img := get_viewport().get_texture().get_image()
			img.save_png(arg.get_slice("=", 1))
			get_tree().quit()

func _build_hub() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hub = Control.new()
	_hub.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hub.theme = UiTheme.theme
	layer.add_child(_hub)
	var box := VBoxContainer.new()
	box.position = Vector2(16, 16)
	_hub.add_child(box)
	for key in ["HUB_TITLE", "", "HUB_F1", "HUB_F2", "HUB_F3", "HUB_F4", "HUB_F5", "HUB_ESC"]:
		var l := Label.new()
		l.text = key
		box.add_child(l)

func _unhandled_key_input(event: InputEvent) -> void:
	var e := event as InputEventKey
	if e == null or not e.pressed or e.echo:
		return
	if TESTS.has(e.keycode):
		_open(TESTS[e.keycode])
	elif e.keycode == KEY_F4:
		I18n.toggle_language()
		if _current != null:
			var path: String = _current.get_script().resource_path
			_close()
			_open(path)
	elif e.keycode == KEY_ESCAPE:
		_close()

func _open(script_path: String) -> void:
	_close()
	var script: Script = load(script_path)
	var node := Control.new()
	node.set_script(script)
	node.theme = UiTheme.theme  # CanvasLayer interrompe a heranca de tema da Window: cada raiz de UI atribui o tema.
	var layer := CanvasLayer.new()
	layer.name = "TestLayer"
	layer.add_child(node)
	add_child(layer)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_current = node
	_hub.visible = false

func _close() -> void:
	if _current != null:
		_current.get_parent().queue_free()
		_current = null
	_hub.visible = true
