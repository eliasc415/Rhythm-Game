extends Node2D

const in_edit_mode: bool = true
var current_level_name: String = "RHYTHM_HELL"

var fk_fall_time: float = 2.2
var fk_output_arr = [[], [], [], []]

var level_info: Dictionary = {
	"RHYTHM_HELL": {
		"fk_times": "[[1, 1.5, 2],[2],[3],[4]]",
		"music": load("res://Music/over_the_top.wav")
	}
}



func _ready() -> void:
	
	$MusicPlayer.stream = level_info.get(current_level_name).get("music")
	$MusicPlayer.play()
	
	if in_edit_mode:
		Signals.keyListenerPress.connect(keyListenerPress) 
		return

	var level_data = level_info.get(current_level_name)
	if level_data == null or not (level_data is Dictionary):
		push_warning("Level '%s' not found in level_info." % current_level_name)
		return

	var fk_times_str: String = str(level_data.get("fk_times", "[]"))
	var fk_times_arr = str_to_var(fk_times_str)
	if not (fk_times_arr is Array):
		push_warning("Invalid fk_times array for level '%s'." % current_level_name)
		return

	print("Spawning notes for level: ", current_level_name, " -> ", fk_times_arr)

	var lane_index: int = 0
	for lane_delays in fk_times_arr:
			var button_name: String = ""
			match lane_index:
				0:
						button_name = "button_D"
				1:
						button_name = "button_F"
				2:
						button_name = "button_J"
				3:
						button_name = "button_K"
				_:
						button_name = ""

	
	
			if button_name != "" and lane_delays is Array:
				for delay in lane_delays:
					_spawn_falling_key(button_name, float(delay))

				lane_index += 1

func keyListenerPress(button_name: String, array_num: int):
	print(str(array_num) + " " + str($MusicPlayer.get_playback_position()))
	fk_output_arr[array_num].append($MusicPlayer.get_playback_position() - fk_fall_time)


func _spawn_falling_key(button_name: String, delay: float) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
			return	
	print("Emitting CreateFallingKey for: ", button_name)
	Signals.CreateFallingKey.emit(button_name)


func _on_music_player_finished() -> void:
	print(fk_output_arr)
