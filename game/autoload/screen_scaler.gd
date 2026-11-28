extends Node
## Escala do viewport 640x360. Desktop: SEMPRE escala inteira (pixels quadrados), barras pretas no resto;
## a largura logica cresce de 640 ate 800 (20:9) conforme a janela, a altura e fixa em 360.
## Mobile: escala fracionaria + aspect expand (telas variam; sem barras).
## Motivo: no Godot 4.7 `stretch/scale_mode=integer` com `aspect=expand` e ignorado (escala 3,80 em 2560x1369),
## entao calculamos o tamanho logico e deixamos `integer` + `keep` fazer a escala exata.

const BASE := Vector2i(640, 360)
const MAX_W := 800  # 20:9

func _ready() -> void:
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	if OS.has_feature("mobile"):
		w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		w.content_scale_size = BASE
		return
	w.min_size = BASE
	w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	w.size_changed.connect(_update)
	_update()

func _update() -> void:
	var w := get_window()
	var win := Vector2(w.size)
	var s := maxi(1, int(floor(minf(win.x / BASE.x, win.y / BASE.y))))
	var cw := clampi(int(floor(win.x / s)), BASE.x, MAX_W)
	w.content_scale_size = Vector2i(cw, BASE.y)

## Escala inteira atual (desktop) ou fracionaria (mobile).
func current_scale() -> float:
	var w := get_window()
	return minf(w.size.x / float(w.content_scale_size.x), w.size.y / float(w.content_scale_size.y)) if OS.has_feature("mobile") \
		else float(maxi(1, int(floor(minf(w.size.x / float(w.content_scale_size.x), w.size.y / float(w.content_scale_size.y))))))
