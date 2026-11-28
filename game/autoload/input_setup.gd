extends Node
## Input Map unico: teclado+mouse e controle (gamepad) desde o M0. Touch entra no APK.
## Acoes sao criadas por codigo para evitar editar o formato do project.godot a mao.

func _ready() -> void:
	_axis("move_left", JOY_AXIS_LEFT_X, -1.0, [KEY_A, KEY_LEFT])
	_axis("move_right", JOY_AXIS_LEFT_X, 1.0, [KEY_D, KEY_RIGHT])
	_axis("move_up", JOY_AXIS_LEFT_Y, -1.0, [KEY_W, KEY_UP])
	_axis("move_down", JOY_AXIS_LEFT_Y, 1.0, [KEY_S, KEY_DOWN])
	_axis("aim_left", JOY_AXIS_RIGHT_X, -1.0, [])
	_axis("aim_right", JOY_AXIS_RIGHT_X, 1.0, [])
	_axis("aim_up", JOY_AXIS_RIGHT_Y, -1.0, [])
	_axis("aim_down", JOY_AXIS_RIGHT_Y, 1.0, [])
	_button("attack", [KEY_J], JOY_BUTTON_X, MOUSE_BUTTON_LEFT)
	_button("dash", [KEY_SPACE], JOY_BUTTON_A, -1)
	_button("skill_1", [KEY_1, KEY_U], JOY_BUTTON_Y, -1)
	_button("skill_2", [KEY_2, KEY_I], JOY_BUTTON_B, -1)
	_button("skill_3", [KEY_3, KEY_O], JOY_BUTTON_LEFT_SHOULDER, -1)
	_button("skill_4", [KEY_4, KEY_P], JOY_BUTTON_RIGHT_SHOULDER, -1)
	_button("interact", [KEY_E], JOY_BUTTON_A, -1)
	_button("inventory", [KEY_I, KEY_TAB], JOY_BUTTON_BACK, -1)
	_button("menu", [KEY_ESCAPE], JOY_BUTTON_START, -1)

func _add(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.25)

func _axis(action: StringName, axis: JoyAxis, value: float, keys: Array) -> void:
	_add(action)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	InputMap.action_add_event(action, ev)
	for k in keys:
		_key(action, k)

func _button(action: StringName, keys: Array, joy: JoyButton, mouse: int) -> void:
	_add(action)
	for k in keys:
		_key(action, k)
	var jb := InputEventJoypadButton.new()
	jb.button_index = joy
	InputMap.action_add_event(action, jb)
	if mouse > 0:
		var mb := InputEventMouseButton.new()
		mb.button_index = mouse
		InputMap.action_add_event(action, mb)

func _key(action: StringName, keycode: Key) -> void:
	var ke := InputEventKey.new()
	ke.physical_keycode = keycode
	InputMap.action_add_event(action, ke)
