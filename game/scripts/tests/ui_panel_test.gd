extends Control
## Micro-teste 1: painel denso de dialogo + tooltip de item em pt-BR no viewport 640x360.
## Objetivo: validar se a legibilidade e confortavel. Teclas [ e ] mudam o tamanho da fonte.

const EPIC := "#B36CFF"
const GOOD := "#65E05A"
const BAD := "#FF5A5A"
const DIM := "#B9A98A"

var _font_size := UiTheme.BODY_SIZE
var _rich: Array[RichTextLabel] = []
var _info: Label
var _dialog_panel: Control
var _tooltip_panel: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fontsize="):
			_font_size = int(arg.get_slice("=", 1))
	_build()

func _unhandled_key_input(event: InputEvent) -> void:
	var e := event as InputEventKey
	if e == null or not e.pressed:
		return
	if e.keycode == KEY_TAB:
		# 16px nao comporta dialogo + tooltip juntos em 640x360: Tab alterna as duas vistas.
		_tooltip_panel.visible = not _tooltip_panel.visible
		_dialog_panel.visible = not _tooltip_panel.visible
	elif e.keycode == KEY_BRACKETRIGHT:
		_apply_font_size(_font_size + 1)
	elif e.keycode == KEY_SLASH or e.keycode == KEY_BRACKETLEFT:
		_apply_font_size(_font_size - 1)

func _apply_font_size(n: int) -> void:
	_font_size = clampi(n, 6, 24)
	UiTheme.set_font_size(_font_size)
	for r in _rich:
		r.add_theme_font_size_override("normal_font_size", _font_size)
		r.add_theme_font_size_override("bold_font_size", _font_size)
		r.add_theme_font_size_override("italics_font_size", _font_size)
	_info.text = tr("UI_FONT_SIZE") % _font_size + "  |  " + tr("UI_VIEW_HINT")

func _rt(bbcode: String, min_w: float) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = min_w
	r.text = bbcode
	r.add_theme_font_size_override("normal_font_size", _font_size)
	r.add_theme_font_size_override("bold_font_size", _font_size)
	r.add_theme_font_size_override("italics_font_size", _font_size)
	_rich.append(r)
	return r

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#2a3a22")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_info = Label.new()
	_info.position = Vector2(8, 4)
	add_child(_info)

	# Tema "title" (Jersey 10 @16) para HUD/titulos + comparacao do "%" nas duas fontes.
	var title := Label.new()
	title.theme_type_variation = UiTheme.TITLE
	title.text = "HUD_DEMO_TITLE"
	title.position = Vector2(8, 20)
	add_child(title)
	var hud := Label.new()
	hud.theme_type_variation = UiTheme.HUD
	hud.text = tr("HUD_DEMO_PCT") % 11
	hud.position = Vector2(8, 40)
	add_child(hud)

	_build_dialog()
	_build_tooltip()
	_tooltip_panel.visible = "--view=tooltip" in OS.get_cmdline_user_args()
	_dialog_panel.visible = not _tooltip_panel.visible
	_apply_font_size(_font_size)

func _build_dialog() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = -150
	panel.offset_bottom = -8
	add_child(panel)
	_dialog_panel = panel

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)

	var portrait := ColorRect.new()
	portrait.color = Color("#6b4a2b")
	portrait.custom_minimum_size = Vector2(48, 48)
	var pc := CenterContainer.new()
	pc.add_child(portrait)
	row.add_child(pc)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	col.add_child(_rt("[b][color=#FFD23F]%s[/color][/b]" % tr("NPC_GUARD_NAME"), 300))
	col.add_child(_rt(tr("NPC_GUARD_LINE"), 300))

	var opts := VBoxContainer.new()
	opts.custom_minimum_size.x = 132
	row.add_child(opts)
	var first: Button = null
	for k in ["OPT_RUMORS", "OPT_BUY", "OPT_SELL", "OPT_LEAVE"]:
		var b := Button.new()
		b.text = k
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		opts.add_child(b)
		if first == null:
			first = b
	first.call_deferred("grab_focus")  # navegavel por controle (D-pad)

func _build_tooltip() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -236
	panel.offset_right = -8
	panel.offset_top = 22
	panel.offset_bottom = 22
	add_child(panel)
	_tooltip_panel = panel

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	panel.add_child(v)

	v.add_child(_rt("[b][color=%s]%s +7[/color][/b]" % [EPIC, tr("ITEM_NAME")], 216))
	v.add_child(_rt("[color=%s]%s[/color]" % [EPIC, tr("ITEM_RARITY_EPIC")], 216))
	v.add_child(_rt("[color=%s]%s[/color]" % [DIM, tr("ITEM_TYPE")], 216))
	v.add_child(HSeparator.new())
	v.add_child(_rt("%s: [color=%s]84 (+12)[/color]" % [tr("ITEM_STAT_ATK"), GOOD], 216))
	v.add_child(_rt("%s: [color=%s]11%% (+3%%)[/color]" % [tr("ITEM_STAT_CRIT"), GOOD], 216))
	v.add_child(_rt("%s: [color=%s]1,05 (-0,10)[/color]" % [tr("ITEM_STAT_ASPD"), BAD], 216))
	v.add_child(_rt("%s: [color=%s]+9 (+9)[/color]" % [tr("ITEM_STAT_VIT"), GOOD], 216))
	v.add_child(_rt("[color=#5CEEFF]%s[/color]" % tr("ITEM_AFFIX"), 216))
	v.add_child(HSeparator.new())
	v.add_child(_rt(tr("ITEM_LEVEL") % 12, 216))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(216, 8)
	bar.show_percentage = false
	bar.value = 62
	v.add_child(bar)
	v.add_child(_rt("[i][color=%s]%s[/color][/i]" % [DIM, tr("ITEM_DESC")], 216))
	v.add_child(_rt("[color=#FFD23F]%s[/color]" % (tr("ITEM_SELL") % 1240), 216))
