class_name AimInput
extends RefCounted
## Contrato unico de mira. Mouse, analogico direito e (depois) touch preenchem este objeto;
## magias e armas so consomem ele, nunca leem dispositivos de entrada diretamente.

var origin: Vector2 = Vector2.ZERO          ## de onde sai o ataque (posicao do conjurador)
var direction: Vector2 = Vector2.RIGHT      ## direcao normalizada
var target_point: Vector2 = Vector2.ZERO    ## ponto de mira no mundo
var locked_entity: Node2D = null            ## alvo travado (auto-alvo), ou null

static func from_direction(p_origin: Vector2, p_dir: Vector2, p_range: float = 128.0) -> AimInput:
	var a := AimInput.new()
	a.origin = p_origin
	a.direction = p_dir.normalized() if p_dir.length() > 0.001 else Vector2.RIGHT
	a.target_point = p_origin + a.direction * p_range
	return a

static func from_point(p_origin: Vector2, p_point: Vector2) -> AimInput:
	var a := AimInput.new()
	a.origin = p_origin
	a.target_point = p_point
	var d := p_point - p_origin
	a.direction = d.normalized() if d.length() > 0.001 else Vector2.RIGHT
	return a
