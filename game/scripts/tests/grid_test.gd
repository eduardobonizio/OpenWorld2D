extends Control
## Teste de nitidez/grade: moldura do viewport, grade de 32px, caixa 64x64, xadrez 1px e diagonal.

var _info: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_info = Label.new()
	_info.position = Vector2(8, 8)
	add_child(_info)

func _process(_delta: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	var sc := ScreenScaler.current_scale()
	_info.text = tr("GRID_INFO") % [str(vp), str(win), "%.2f x %.2f" % [sc, sc]]
	queue_redraw()

func _draw() -> void:
	var vp := get_viewport().get_visible_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#2a3a22"))
	for x in range(0, int(vp.x) + 1, 32):
		draw_line(Vector2(x, 0), Vector2(x, vp.y), Color(1, 1, 1, 0.12), 1.0)
	for y in range(0, int(vp.y) + 1, 32):
		draw_line(Vector2(0, y), Vector2(vp.x, y), Color(1, 1, 1, 0.12), 1.0)
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#FFD23F"), false, 1.0)
	# caixa 64x64 (tamanho do sprite) no centro
	var c := (vp / 2.0).floor()
	draw_rect(Rect2(c - Vector2(32, 32), Vector2(64, 64)), Color("#5CEEFF"), false, 1.0)
	# xadrez 1px (deve ficar perfeitamente nitido, sem moire)
	var o := Vector2(c.x + 60, c.y - 32)
	for i in 32:
		for j in 32:
			if (i + j) % 2 == 0:
				draw_rect(Rect2(o + Vector2(i, j), Vector2(1, 1)), Color.WHITE)
	# diagonal (degraus uniformes = pixels quadrados)
	for i in 64:
		draw_rect(Rect2(Vector2(8 + i, vp.y - 80 + i), Vector2(1, 1)), Color("#FF2424"))
