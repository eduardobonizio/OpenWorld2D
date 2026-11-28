extends SceneTree
## Checagem de i18n: zero texto fixo no codigo; so chaves.
## Uso (na raiz do repo):
##   godot_console --headless --path game -s ../tools/check_i18n.gd
## Opcoes (apos --): --strict  => ausencia de traducao "en" tambem vira erro (usar ao fechar cada marco).
## Saida: lista de problemas; exit code 1 se houver erro.
##
## Regras:
##  E1  texto fixo: atribuicao a `.text`/`.tooltip_text`/`.title`/`.placeholder_text` com literal que
##      nao seja uma chave (MAIUSCULAS_COM_UNDERSCORE) e nao venha de tr()
##  E2  tr("CHAVE") / chave literal usada no codigo que nao existe no CSV
##  E3  linha do CSV sem pt_BR, ou chave duplicada
##  E4  placeholders (%d %s ...) diferentes entre pt_BR e en
##  W1  chave sem traducao em en (erro com --strict)
##  W2  chave do CSV nunca referenciada no codigo (aviso)
## Escape de excecao numa linha: comentario `# i18n-ok` (ex.: nomes de debug, formatos tecnicos).

const SCAN_DIRS := ["res://scripts", "res://autoload", "res://scenes"]
const CSV_DIR := "res://locale"
const KEY_RE := "^[A-Z][A-Z0-9_]*$"

var errors: Array[String] = []
var warnings: Array[String] = []
var strict := false

func _init() -> void:
	strict = "--strict" in OS.get_cmdline_user_args()
	var csv_keys := _load_csv_keys()
	var used := {}
	for dir in SCAN_DIRS:
		_scan_dir(dir, csv_keys, used)
	for k in csv_keys:
		if not used.has(k):
			warnings.append("W2 chave nao referenciada no codigo: %s" % k)
	for w in warnings:
		print("[aviso] ", w)
	for e in errors:
		print("[ERRO]  ", e)
	print("i18n: %d chaves, %d erros, %d avisos" % [csv_keys.size(), errors.size(), warnings.size()])
	quit(1 if errors.size() > 0 else 0)

func _load_csv_keys() -> Dictionary:
	var keys := {}
	var dir := DirAccess.open(CSV_DIR)
	if dir == null:
		errors.append("pasta %s nao encontrada" % CSV_DIR)
		return keys
	var ph_re := RegEx.create_from_string("%[-+ 0#]*\\d*(?:\\.\\d+)?[sdfxXcbov%]")
	for f in dir.get_files():
		if not f.ends_with(".csv"):
			continue
		var path := "%s/%s" % [CSV_DIR, f]
		var file := FileAccess.open(path, FileAccess.READ)
		var header := file.get_csv_line()
		var en_col := header.find("en")
		var line_no := 1
		while not file.eof_reached():
			var row := file.get_csv_line()
			line_no += 1
			if row.size() < 2 or row[0].strip_edges() == "":
				continue
			var key := row[0].strip_edges()
			var where := "%s:%d (%s)" % [f, line_no, key]
			if keys.has(key):
				errors.append("E3 chave duplicada: %s" % where)
			keys[key] = true
			if row[1].strip_edges() == "":
				errors.append("E3 sem pt_BR: %s" % where)
			if en_col >= 0:
				var en := row[en_col] if row.size() > en_col else ""
				if en.strip_edges() == "":
					(errors if strict else warnings).append("W1 sem en: %s" % where)
				else:
					var a := _placeholders(ph_re, row[1])
					var b := _placeholders(ph_re, en)
					if a != b:
						errors.append("E4 placeholders diferentes pt_BR=%s en=%s: %s" % [a, b, where])
	return keys

func _placeholders(re: RegEx, s: String) -> Array:
	var out := []
	for m in re.search_all(s):
		var t := m.get_string()
		if t != "%%":
			out.append(t)
	out.sort()
	return out

func _scan_dir(path: String, csv_keys: Dictionary, used: Dictionary) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for d in dir.get_directories():
		_scan_dir("%s/%s" % [path, d], csv_keys, used)
	for f in dir.get_files():
		if f.ends_with(".gd") or f.ends_with(".tscn"):
			_scan_file("%s/%s" % [path, f], csv_keys, used)

func _scan_file(path: String, csv_keys: Dictionary, used: Dictionary) -> void:
	var is_scene := path.ends_with(".tscn")
	var text_re := RegEx.create_from_string("(?:\\.|^\\s*)(?:text|tooltip_text|title|placeholder_text)\\s*=\\s*(.*)$")
	var lit_re := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var tr_re := RegEx.create_from_string("\\btr\\(\\s*\"([^\"]+)\"")
	var key_re := RegEx.create_from_string("\"([A-Z][A-Z0-9_]*)\"")
	var file := FileAccess.open(path, FileAccess.READ)
	var line_no := 0
	while not file.eof_reached():
		var line := file.get_line()
		line_no += 1
		var code := line.get_slice("#", 0) if not is_scene else line
		var where := "%s:%d" % [path.trim_prefix("res://"), line_no]
		# chaves citadas (tr("X") e literais de chave) contam como uso; as que nao existem no CSV sao erro
		for m in tr_re.search_all(line):
			used[m.get_string(1)] = true
			if not csv_keys.has(m.get_string(1)) and not line.contains("# i18n-ok"):
				errors.append("E2 chave inexistente tr(\"%s\"): %s" % [m.get_string(1), where])
		if line.contains("# i18n-ok"):
			continue
		for m in key_re.search_all(code):
			var k := m.get_string(1)
			if csv_keys.has(k):
				used[k] = true
		# E1: texto fixo
		var m2 := text_re.search(code)
		if m2 == null:
			continue
		var rhs := m2.get_string(1)
		if rhs.begins_with("tr(") or rhs.begins_with("tr (") or not rhs.contains("\""):
			continue
		for lm in lit_re.search_all(rhs):
			var lit := lm.get_string(1)
			if lit == "" or RegEx.create_from_string(KEY_RE).search(lit) != null:
				if lit != "" and not csv_keys.has(lit):
					errors.append("E2 chave inexistente \"%s\": %s" % [lit, where])
				continue
			# literal sem letras (ex.: "%d", ": ", "/") e formato puro nao e texto de usuario
			if RegEx.create_from_string("[A-Za-zÀ-ÿ]{2,}").search(lit.replace("[b]", "").replace("[/b]", "")) == null:
				continue
			errors.append("E1 texto fixo \"%s\": %s" % [lit.left(40), where])
