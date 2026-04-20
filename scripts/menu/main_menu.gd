extends Control

var fullscreen = false;
var sound = true;


func _on_new_game_button_pressed() -> void:
	DataManager.reset_all_data()
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")


func _on_settings_button_pressed() -> void:
	$settings_popup.show();


func _on_about_button_pressed() -> void:
	$about_popup.show()


func _on_exit_buttton_pressed() -> void:
	get_tree().quit()


func _on_about_back_button_pressed() -> void:
	$about_popup.hide();


func _on_settings_back_button_pressed() -> void:
	$settings_popup.hide()


func _on_setting_fullscreen_button_pressed() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen = false
		$settings_popup/settings_items/sound_setting2/setting_fullscreen_button.text = "ENABLE"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		fullscreen = true
		$settings_popup/settings_items/sound_setting2/setting_fullscreen_button.text = "DISABLE"


func _on_setting_sound_button_pressed() -> void:
	sound = !sound
	
	DataManager.set_sound_setting(sound)
	
	if sound:
		$settings_popup/settings_items/sound_setting/setting_sound_button.text = "OFF"
	else:
		$settings_popup/settings_items/sound_setting/setting_sound_button.text = "ON"
