class_name Settings
extends RefCounted
## Configurações globais: idioma, velocidade do texto, tempo do automático.
## Só funções estáticas (não é autoload). Salva em user://settings.cfg.

const PATH := "user://settings.cfg"
const LANGUAGES := ["pt", "en"]

## Idioma atual ("pt" ou "en").
static var language: String = "pt"
## Multiplica a velocidade da digitação (0.5 lenta, 1 normal, 2 rápida).
static var text_speed: float = 1.0
## Segundos de espera no modo automático depois que a fala termina.
static var auto_delay: float = 1.2
static var _loaded: bool = false


static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		language = cfg.get_value("settings", "language", language)
		text_speed = cfg.get_value("settings", "text_speed", text_speed)
		auto_delay = cfg.get_value("settings", "auto_delay", auto_delay)
	apply()


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "language", language)
	cfg.set_value("settings", "text_speed", text_speed)
	cfg.set_value("settings", "auto_delay", auto_delay)
	cfg.save(PATH)


## Troca o idioma da interface (traduções) e das falas.
static func set_language(lang: String) -> void:
	language = lang
	apply()
	save()


static func apply() -> void:
	TranslationServer.set_locale(language)


## Texto no idioma atual. Aceita String ou {"pt": "...", "en": "..."}.
static func pick(value: Variant) -> String:
	if value is Dictionary:
		var d: Dictionary = value
		if d.has(language):
			return str(d[language])
		if d.has("pt"):
			return str(d["pt"])
		return str(d.values()[0]) if not d.is_empty() else ""
	return str(value) if value != null else ""
