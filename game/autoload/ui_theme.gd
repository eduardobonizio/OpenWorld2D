extends Node
## Tema base da UI (medieval rustico, ver ART_BIBLE). Fonte provisoria: fonte padrao do Godot
## sem antialias. Sera trocada por fonte pixel (OFL) apos o micro-teste de legibilidade.

## Fontes candidatas (todas OFL, ver assets/fonts/OFL*.txt). "" = fonte padrao do Godot.
const FONTS := {
	"default": "",
	"pixelify": "res://assets/fonts/PixelifySans.ttf",  # reprovada em texto denso (digitos ambiguos <= 12px)
	"jersey": "res://assets/fonts/Jersey10.ttf",
	"tiny5": "res://assets/fonts/Tiny5.ttf",
}
const BODY_SIZE := 16
var font_key := "jersey"  # decisao pos-teste M0: Jersey 10 @16 em tudo (Tiny5 @10 ficou ilegivel, "%" virava "x"). Teste: -- --font=tiny5
const OUTLINE :=Color("#141013")
const BRONZE := Color("#8C5E35")
const LEATHER := Color("#4D311E")
const PANEL_BG := Color(0.08, 0.06, 0.075, 0.88)

var theme := Theme.new()

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--font="):
			font_key = arg.get_slice("=", 1)
	var font: Font = _make_font(400)
	theme.default_font = font
	theme.set_font("bold_font", "RichTextLabel", _make_font(700))
	set_font_size(BODY_SIZE)
	_setup_title_variations()
	theme.set_stylebox("panel", "PanelContainer", panel_style())
	theme.set_stylebox("panel", "Panel", panel_style())
	theme.set_stylebox("normal", "Button", button_style(LEATHER))
	theme.set_stylebox("hover", "Button", button_style(BRONZE))
	theme.set_stylebox("focus", "Button", button_style(BRONZE, Color("#FFD23F")))
	theme.set_stylebox("pressed", "Button", button_style(BRONZE))
	theme.set_color("font_color", "Button", Color("#F2E6CF"))
	theme.set_color("font_color", "Label", Color("#F2E6CF"))
	theme.set_color("default_color", "RichTextLabel", Color("#F2E6CF"))
	get_tree().root.theme = theme

## Variacoes de tema para titulos/HUD: Jersey 10 em 16 px (multiplo de 8 da grade da fonte).
## Uso: label.theme_type_variation = UiTheme.TITLE (ou UiTheme.HUD para numeros/rotulos do HUD).
const TITLE := &"TitleLabel"
const HUD := &"HudLabel"
const TITLE_SIZE := 16

func _setup_title_variations() -> void:
	var title_font := _make_font(400, "jersey")
	for variation in [TITLE, HUD]:
		theme.set_type_variation(variation, "Label")
		theme.set_font("font", variation, title_font)
		theme.set_font_size("font_size", variation, TITLE_SIZE)
		theme.set_color("font_outline_color", variation, OUTLINE)
		theme.set_constant("outline_size", variation, 1)
	theme.set_color("font_color", TITLE, Color("#FFD23F"))
	theme.set_color("font_color", HUD, Color("#F2E6CF"))

## Fonte pixel (OFL, assets/fonts/OFL*.txt), sem antialias e sem subpixel; peso variavel (wght).
## key: chave de FONTS (padrao = font_key, a fonte do texto denso).
func _make_font(weight: int, key: String = "") -> Font:
	var ff: FontFile
	var path: String = FONTS.get(key if key != "" else font_key, "")
	if path != "" and FileAccess.file_exists(path):
		ff = FontFile.new()
		ff.data = FileAccess.get_file_as_bytes(path)
	else:
		# Fonte padrao do Godot, sem antialias (melhor legibilidade medida ate agora; ver docs/M0_RESULTS.md)
		ff = (ThemeDB.fallback_font as FontFile).duplicate()
	ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	ff.hinting = TextServer.HINTING_NONE
	ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	ff.generate_mipmaps = false
	var fv := FontVariation.new()
	fv.base_font = ff
	fv.variation_opentype = {"wght": weight}
	return fv

func set_font_size(size: int) -> void:
	# O Godot nao aplica default_font_size a tipos que ja tem tamanho no tema padrao; definimos por tipo.
	theme.default_font_size = size
	for type_name in ["Label", "Button"]:
		theme.set_font_size("font_size", type_name, size)
	for item in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
		theme.set_font_size(item, "RichTextLabel", size)

func panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL_BG
	s.border_color = BRONZE
	s.set_border_width_all(2)
	s.set_content_margin_all(6)
	s.anti_aliasing = false
	return s

func button_style(fill: Color, border: Color = OUTLINE) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(1)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	s.anti_aliasing = false
	return s
