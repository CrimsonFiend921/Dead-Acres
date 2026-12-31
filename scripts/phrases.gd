class_name Phrases
extends Translation
## Another language for the game. The scripts write everything in English, and
## every label and button asks for its translation by itself. So this gets
## finished texts like "Sold for 20 gold!" and finds the phrase they were made
## from, "Sold for %d gold!", in assets/languages/.

const FILE := "res://assets/languages/%s.json"
## The languages to choose from, after English.
const LANGUAGES: Dictionary[String, String] = {"es": "Spanish"}

## Texts without a translation so far, for the tests.
static var missing: Dictionary[String, bool] = {}
static var _added: Array[String] = []

## By the English text in lower case.
var _exact: Dictionary[String, String] = {}
## Phrases with a gap in them, as [RegEx, translation], the longest first.
var _patterns: Array[Array] = []
var _known: Dictionary[String, String] = {}
var _word := RegEx.create_from_string("[A-Za-z]{3}")
var _spaces := RegEx.create_from_string(" {2,}")


func _init(language: String) -> void:
	locale = language
	var phrases: Dictionary = (load(FILE % language) as JSON).data
	var gapped: Array[String] = []
	for english: String in phrases:
		if "%s" in english or "%d" in english:
			gapped.append(english)
		else:
			_exact[english.to_lower()] = phrases[english]
	gapped.sort_custom(func(one: String, other: String) -> bool:
		return _fixed_part(one) > _fixed_part(other))
	for english in gapped:
		_patterns.append([RegEx.create_from_string(_to_pattern(english)), phrases[english], english])


## A script can't answer anymore once the game is shutting down.
static func remove_all() -> void:
	TranslationServer.set_locale("en")
	for language in _added:
		for added in TranslationServer.find_translations(language, true):
			TranslationServer.remove_translation(added)
	_added.clear()


## Switches the whole game to the language from Settings.
static func use(language: String) -> void:
	if LANGUAGES.has(language) and language not in _added:
		_added.append(language)
		TranslationServer.add_translation(Phrases.new(language))
	TranslationServer.set_locale(language)


func _get_message(source: StringName, _context: StringName) -> StringName:
	return StringName(translate(String(source)))


func translate(text: String) -> String:
	if _known.has(text):
		return _known[text]
	var found := _find(text)
	# Clocks and counters would fill this up otherwise.
	if _known.size() > 2000:
		_known.clear()
	_known[text] = found
	return found


func _find(text: String) -> String:
	var plain := text.strip_edges()
	if plain.is_empty() or plain.to_lower() == plain.to_upper():
		return text
	plain = _spaces.sub(plain, " ", true)
	if _exact.has(plain.to_lower()):
		return _in_case_of(plain, _exact[plain.to_lower()]) + _end_of(text)
	if "\n" in plain:
		return "\n".join(Array(text.split("\n")).map(translate))
	# A row of sentences that are all known goes before a phrase like "%s and %s".
	var sentences := _split(plain)
	if sentences.size() > 1 and sentences.all(func(sentence: String) -> bool: return _exact.has(sentence.to_lower())):
		return " ".join(sentences.map(translate)) + _end_of(text)
	for pattern in _patterns:
		var gaps: RegExMatch = pattern[0].search(plain)
		# "%s!" only fits a name, not a row of sentences.
		if gaps and (_fixed_part(pattern[2]) > 2 or _exact.has(gaps.get_string(1).to_lower())):
			return _fill(pattern[1], gaps) + _end_of(text)
	# Several sentences in a row.
	var stop := plain.find(". ")
	for mark: String in ["! ", "? "]:
		var other := plain.find(mark)
		stop = other if stop < 0 or other >= 0 and other < stop else stop
	if stop >= 0:
		return translate(plain.left(stop + 1)) + " " + translate(plain.substr(stop + 2))
	if plain.ends_with(".") and not plain.ends_with(".."):
		return translate(plain.left(-1)) + "." + _end_of(text)
	if _word.search(plain):
		missing[plain] = true
	return text


func _split(text: String) -> Array:
	return Array(text.replace(". ", ".\n").replace("! ", "!\n").replace("? ", "?\n").split("\n"))


func _fill(translation: String, gaps: RegExMatch) -> String:
	var result := ""
	var index := 1
	var at := 0
	while at < translation.length():
		if translation.substr(at, 2) in ["%s", "%d"]:
			result += translate(gaps.get_string(index))
			index += 1
			at += 2
		else:
			result += translation[at]
			at += 1
	return result


## Names inside a sentence are written small.
static func _in_case_of(english: String, translation: String) -> String:
	# A text that starts with a number keeps the translation as it is.
	if english[0] == english[0].to_lower() and english[0] != english[0].to_upper():
		return translation[0].to_lower() + translation.substr(1)
	return translation


static func _end_of(text: String) -> String:
	return " " if text.ends_with(" ") else ""


static func _fixed_part(phrase: String) -> int:
	return phrase.replace("%s", "").replace("%d", "").length()


static func _to_pattern(phrase: String) -> String:
	var pattern := ""
	for letter in phrase:
		pattern += ("\\" + letter) if letter in "\\^$.|?*+()[]{}" else letter
	return "(?i)^" + pattern.replace("%s", "(.+?)").replace("%d", "(\\d+)") + "$"
