@tool
extends EditorPlugin
## Adds the Android library for notifications and farm photos to every Android build.

var _export := LibraryExport.new()


func _enter_tree() -> void:
	add_export_plugin(_export)


func _exit_tree() -> void:
	remove_export_plugin(_export)


class LibraryExport:
	extends EditorExportPlugin

	func _get_name() -> String:
		return "Reminders"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return ["reminders/reminders.aar"]
