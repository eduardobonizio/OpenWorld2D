extends Control
## Micro-teste 2: paper-doll composto em CanvasGroup + shader de contorno 1px (Compatibility/GLES3).
## Camadas procedurais (placeholder) sobrepostas: asas, capa, corpo, cabeca, arma.
## Variantes: A margem correta | B margem 0 (corte esperado) | C girando + arma balancando | D espelhado + subpixel.

const SHADER := preload("res://shaders/outline_1px_group.gdshader")

var _swing_weapon: Sprite2D
var _moving: Node2D
var _t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#2a3a22")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var y := 150.0
	_add_doll(Vector2(100, y), 4, 0.0, false, "PD_A")
	_add_doll(Vector2(260, y), 0, 0.0, false, "PD_B")
	var c := _add_doll(Vector2(420, y), 4, 20.0, false, "PD_C")
	_swing_weapon = c.get_node("weapon")
	var d := _add_doll(Vector2(570, y), 4, 0.0, true, "PD_D")
	_moving = d

func _process(delta: float) -> void:
	_t += delta
	if _swing_weapon:
		_swing_weapon.rotation = sin(_t * 4.0) * 0.6
	if _moving:
		_moving.position.x = 570.0 + sin(_t * 1.3) * 24.0 + 0.37  # posicoes fracionarias

func _add_doll(pos: Vector2, margin: int, rot_deg: float, flip: bool, label_key: String) -> CanvasGroup:
	var g := CanvasGroup.new()
	g.position = pos
	g.fit_margin = margin
	g.clear_margin = margin
	g.rotation_degrees = rot_deg
	if flip:
		g.scale.x = -1.0
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	g.material = mat
	_layer(g, "wings", _tex_wings())
	_layer(g, "cape", _tex_cape())
	_layer(g, "body", _tex_body())
	_layer(g, "head", _tex_head())
	var w := _layer(g, "weapon", _tex_weapon())
	w.position = Vector2(14, 6)
	add_child(g)

	var l := Label.new()
	l.text = label_key
	l.position = Vector2(pos.x - 70, 250)
	l.custom_minimum_size = Vector2(140, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return g

func _layer(parent: Node, node_name: String, tex: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = node_name
	s.texture = tex
	s.centered = true
	parent.add_child(s)
	return s

# ---------- texturas procedurais 64x64 ----------

func _new_img() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for i in range(x, x + w):
		for j in range(y, y + h):
			if i >= 0 and i < 64 and j >= 0 and j < 64:
				img.set_pixel(i, j, c)

func _tex_wings() -> Texture2D:
	var img := _new_img()
	var c := Color("#5CEEFF")
	_rect(img, 6, 14, 10, 22, c)
	_rect(img, 48, 14, 10, 22, c)
	_rect(img, 10, 10, 6, 6, Color.WHITE)
	_rect(img, 48, 10, 6, 6, Color.WHITE)
	return ImageTexture.create_from_image(img)

func _tex_cape() -> Texture2D:
	var img := _new_img()
	_rect(img, 20, 26, 24, 26, Color("#1488FF"))
	return ImageTexture.create_from_image(img)

func _tex_body() -> Texture2D:
	var img := _new_img()
	_rect(img, 24, 28, 16, 14, Color("#8B9196"))   # torso
	_rect(img, 26, 42, 5, 12, Color("#5A6066"))    # pernas
	_rect(img, 33, 42, 5, 12, Color("#5A6066"))
	_rect(img, 18, 30, 6, 4, Color("#B97D3B"))     # bracos
	_rect(img, 40, 30, 6, 4, Color("#B97D3B"))
	return ImageTexture.create_from_image(img)

func _tex_head() -> Texture2D:
	var img := _new_img()
	_rect(img, 24, 12, 16, 16, Color("#D8A158"))   # rosto
	_rect(img, 22, 8, 20, 8, Color("#8B9196"))     # elmo
	_rect(img, 20, 6, 4, 6, Color("#FFD23F"))      # chifres
	_rect(img, 40, 6, 4, 6, Color("#FFD23F"))
	return ImageTexture.create_from_image(img)

func _tex_weapon() -> Texture2D:
	var img := _new_img()
	for i in 22:
		_rect(img, 40 + i / 2, 36 - i, 3, 2, Color("#E8EEF2"))
	_rect(img, 38, 34, 8, 3, Color("#FFD23F"))
	return ImageTexture.create_from_image(img)
