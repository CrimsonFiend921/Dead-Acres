@tool
extends EditorPlugin
## Adds Google's Play Games library and the code in src/ to every Android build.
## Nothing in here is made for one game: see README.md for how to copy it into another.

const ID_SETTING := "play_games/project_id"
const LIBRARY := "com.google.android.gms:play-services-games-v2:22.1.0"
const SOURCE := "res://addons/play_games/src/java/com/crimsonfiend/playgames"
const BUILD := "res://android/build"

var _export := LibraryExport.new()


func _enter_tree() -> void:
	add_export_plugin(_export)


func _exit_tree() -> void:
	remove_export_plugin(_export)


class LibraryExport:
	extends EditorExportPlugin

	func _get_name() -> String:
		return "PlayGames"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return [LIBRARY]

	## Gradle compiles the Java code together with the game. The project ID has to be a
	## text resource, because Android would read a plain number in the manifest wrongly.
	func _export_begin(features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
		if not features.has("android"):
			return
		var code := BUILD + "/src/main/java/com/crimsonfiend/playgames"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(code))
		for file in DirAccess.get_files_at(SOURCE):
			_write(code.path_join(file), FileAccess.get_file_as_string(SOURCE.path_join(file)))
		_write(BUILD + "/res/values/play_games.xml", '<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="play_games_project_id" translatable="false">%s</string>
</resources>
' % String(ProjectSettings.get_setting(ID_SETTING, "0")))

	func _write(path: String, text: String) -> void:
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			push_error("Play Games: can't write %s" % path)
			return
		file.store_string(text)

	## The starter runs before the game does, as Google asks. Players without a Play Games
	## profile aren't asked to make one until the game calls sign_in().
	func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		return """
        <meta-data android:name="com.google.android.gms.games.APP_ID" android:value="@string/play_games_project_id" />
        <meta-data android:name="com.google.android.gms.games.SUPPRESS_GAME_PROFILE_CREATION" android:value="true" />
        <provider android:name="com.crimsonfiend.playgames.Starter" android:authorities="${applicationId}.playgames" android:exported="false" />
"""
