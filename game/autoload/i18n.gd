extends Node
## Carrega traducoes de res://locale/*.csv em runtime (sem depender do import do editor).
## CSV: primeira coluna = chave; demais colunas = codigos de locale (pt_BR, en...).
## Chave ausente em um idioma -> cai para pt_BR; ausente em tudo -> a propria chave.

const LOCALE_DIR := "res://locale"
const FALLBACK_LOCALE := "pt_BR"
const SUPPORTED := ["pt_BR", "en"]

func _ready() -> void:
	_load_all()
	set_language(FALLBACK_LOCALE)

func set_language(code: String) -> void:
	TranslationServer.set_locale(code)

func toggle_language() -> String:
	var cur := TranslationServer.get_locale()
	var nxt: String = "en" if cur.begins_with("pt") else "pt_BR"
	set_language(nxt)
	return nxt

func _load_all() -> void:
	var dir := DirAccess.open(LOCALE_DIR)
	if dir == null:
		push_warning("I18n: pasta %s nao encontrada" % LOCALE_DIR)
		return
	for f in dir.get_files():
		if f.ends_with(".csv"):
			_load_csv("%s/%s" % [LOCALE_DIR, f])

func _load_csv(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var header := file.get_csv_line()
	var translations: Array[Translation] = []
	for i in range(1, header.size()):
		var t := Translation.new()
		t.locale = header[i].strip_edges()
		translations.append(t)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 2 or row[0].strip_edges() == "":
			continue
		for i in range(1, mini(row.size(), header.size())):
			var text := row[i].replace("\\n", "\n")
			if text != "":
				translations[i - 1].add_message(row[0].strip_edges(), text)
	for t in translations:
		TranslationServer.add_translation(t)
