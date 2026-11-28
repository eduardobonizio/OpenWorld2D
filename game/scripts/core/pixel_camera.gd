class_name PixelCamera
extends Camera2D
## Camera 2D com snap a pixel: toda a suavizacao acontece em float interno (`_pos`), e o que o
## Godot enxerga (`global_position`) e SEMPRE inteiro. Assim sprites, tiles e HUD ficam na mesma
## grade 640x360 e nao ha "tremida" (jitter) por subpixel quando a camera segue o jogador.
##
## - Sem suavizacao nativa do Camera2D (position_smoothing_enabled = false); usamos a nossa,
##   independente de FPS (decaimento exponencial).
## - `follow_target` + `lookahead` (olhar a frente na direcao do movimento) + `deadzone`.
## - `limit_rect` (em pixels de mundo): a camera nunca mostra fora dele; se o mapa for menor que a tela, centraliza.
## - `shake(strength, duration)`: tremor em passos INTEIROS de pixel (nunca subpixel), decai linearmente.
## - `snap_to(world_pos)`: teleporta (troca de zona, respawn) sem deslizar.
## Todas as entidades devem mover-se em float e ser desenhadas arredondadas (project.godot ja liga
## 2d/snap/snap_2d_transforms_to_pixel), de modo que camera e sprites arredondem na mesma regra.

@export var follow_target: Node2D
@export_range(0.0, 40.0, 0.1) var follow_speed: float = 10.0   ## 0 = trava no alvo (sem atraso)
@export var lookahead: float = 24.0                             ## px a frente do movimento
@export var lookahead_speed: float = 4.0
@export var deadzone: Vector2 = Vector2(16, 10)                 ## alvo pode andar assim sem mover a camera
@export var limit_rect: Rect2 = Rect2()                         ## size zero = sem limite
@export var shake_decay_power: float = 1.0

var _pos := Vector2.ZERO          ## posicao ideal em float
var _look := Vector2.ZERO         ## lookahead suavizado
var _last_target := Vector2.ZERO
var _shake_strength := 0.0
var _shake_time := 0.0
var _shake_total := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	position_smoothing_enabled = false
	ignore_rotation = true
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	_rng.randomize()
	if follow_target:
		snap_to(follow_target.global_position)
	else:
		_pos = global_position
		_apply()

func _physics_process(delta: float) -> void:
	_step(delta)

## Avanca a camera. Separado de _physics_process para poder ser testado/chamado manualmente.
func _step(delta: float) -> void:
	if follow_target:
		var t := follow_target.global_position
		var motion := t - _last_target
		_last_target = t
		var look_goal := Vector2.ZERO
		if delta > 0.0 and motion.length() > 0.01:
			look_goal = motion.normalized() * lookahead
		_look = _look.lerp(look_goal, 1.0 - exp(-lookahead_speed * delta))
		var goal := t + _look
		# deadzone: so move a camera quando o alvo sai da caixa
		var diff := goal - _pos
		var out := Vector2(
			diff.x - clampf(diff.x, -deadzone.x, deadzone.x),
			diff.y - clampf(diff.y, -deadzone.y, deadzone.y))
		if follow_speed <= 0.0:
			_pos += out
		else:
			_pos += out * (1.0 - exp(-follow_speed * delta))
	_tick_shake(delta)
	_apply()

func snap_to(world_pos: Vector2) -> void:
	_pos = world_pos
	_look = Vector2.ZERO
	if follow_target:
		_last_target = follow_target.global_position
	_apply()

func shake(strength: float, duration: float) -> void:
	if strength >= _current_shake():
		_shake_strength = strength
		_shake_total = maxf(duration, 0.001)
		_shake_time = _shake_total

func _current_shake() -> float:
	if _shake_time <= 0.0:
		return 0.0
	return _shake_strength * pow(_shake_time / _shake_total, shake_decay_power)

func _tick_shake(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time = maxf(_shake_time - delta, 0.0)

func _apply() -> void:
	var p := _clamp_to_limit(_pos)
	var s := _current_shake()
	var off := Vector2.ZERO
	if s >= 0.5:
		# passos inteiros: sorteia em [-s, s] e arredonda
		off = Vector2(_rng.randf_range(-s, s), _rng.randf_range(-s, s)).round()
	global_position = (p + off).round()

func _clamp_to_limit(p: Vector2) -> Vector2:
	if limit_rect.size == Vector2.ZERO:
		return p
	var half := get_viewport_rect().size * 0.5 / zoom
	var lo := limit_rect.position + half
	var hi := limit_rect.end - half
	# mapa menor que a tela em um eixo: centraliza naquele eixo
	return Vector2(
		(limit_rect.position.x + limit_rect.end.x) * 0.5 if lo.x > hi.x else clampf(p.x, lo.x, hi.x),
		(limit_rect.position.y + limit_rect.end.y) * 0.5 if lo.y > hi.y else clampf(p.y, lo.y, hi.y))
