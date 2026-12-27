extends Control

const ZH := preload("res://assets/brand/title_zh.svg")
const EN := preload("res://assets/brand/title_en.svg")

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY or (what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready()):
		$Wordmark.texture = EN if TranslationServer.get_locale().begins_with("en") else ZH
