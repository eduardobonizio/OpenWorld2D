extends Control
## Micro-teste 4: camera com snap a pixel. WASD/setas movem o quadrado (float, velocidade fracionaria);
## Espaco = tremor; a camera segue com suavizacao + lookahead. Nenhum sprite/tile pode "tremer" de subpixel.
## Mundo = SubViewport do tamanho do viewport (o teste vive sob CanvasLayer, que ignora Camera2D).

const WORLD := Rect2(0, 0, 1280, 720)
const SPEED := 97.3  # proposital: fracionario, para provocar subpixel se o snap falhar

var _player: Node2D
var _cam: PixelCamera
var _info: Label
var _auto := false
var _t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for arg in OS.get_cmdline_user_args():
		if arg == "--auto":
			_auto = true  # anda sozinho em circulo (para capturas)
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(svc)
	var sv := SubViewport.new()
	sv.size = Vector2i(640, 360)
	sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	svc.add_child(sv)

	var ground := WorldDraw.new()
	ground.world = WORLD
	sv.add_child(ground)

	_player = Node2D.new()
	_player.position = WORLD.get_center()
	var body := ColorRect.new()
	body.color = Color("#5CEEFF")
	body.size = Vector2(16, 16)
	body.position = Vector2(-8, -8)
	_player.add_child(body)
	sv.add_child(_player)

	_cam = PixelCamera.new()
	_cam.follow_target = _player
	_cam.limit_rect = WORLD
	sv.add_child(_cam)

	_info = Label.new()
	_info.position = Vector2(8, 4)
	add_child(_info)

func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _auto:
		_t += delta
		dir = Vector2(cos(_t * 0.8), sin(_t * 1.1))
	_player.position = (_player.position + dir * SPEED * delta).clamp(WORLD.position, WORLD.end)
	if Input.is_key_pressed(KEY_SPACE) and _cam:
		_cam.shake(4.0, 0.3)
	_info.text = tr("CAM_INFO") % [str(_player.position.snapped(Vector2(0.01, 0.01))), str(_cam.global_position)]

## Desenha o mundo: grade de 32px + marcadores, para enxergar o movimento da camera.
class WorldDraw extends Node2D:
	var world: Rect2
	func _draw() -> void:
		draw_rect(world, Color("#2a3a22"))
		for x in range(int(world.position.x), int(world.end.x) + 1, 32):
			draw_line(Vector2(x, world.position.y), Vector2(x, world.end.y), Color(1, 1, 1, 0.10), 1.0)
		for y in range(int(world.position.y), int(world.end.y) + 1, 32):
			draw_line(Vector2(world.position.x, y), Vector2(world.end.x, y), Color(1, 1, 1, 0.10), 1.0)
		for i in 40:
			var p := Vector2(64 + (i * 83) % 1150, 48 + (i * 131) % 620).snapped(Vector2(32, 32))
			draw_rect(Rect2(p + Vector2(4, 4), Vector2(24, 24)), Color("#6b4a2b"))
		draw_rect(world, Color("#FFD23F"), false, 2.0)
