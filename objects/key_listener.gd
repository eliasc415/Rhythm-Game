extends Sprite2D

@onready var falling_key = preload("res://objects/falling_key.tscn")
@onready var score_text = preload("res://objects/ScorePressText.tscn")
@export var key_name: String = ""

var falling_key_queue: Array = []

# If distance_from_pass is less than threshold, give that score
var perfect_press_threshold: float = 30.0
var great_press_threshold: float = 50.0
var ok_press_threshold: float = 60.0
var bad_press_threshold: float = 80.0
# Otherwise, miss

var perfect_press_score: float = 250.0
var great_press_score: float = 100.0
var ok_press_score: float = 50.0
var bad_press_score: float = 10.0


@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	# 1. Remove notes that have already passed the hit zone
	while falling_key_queue.size() > 0 and falling_key_queue.front().has_passed:
		var missed_key = falling_key_queue.pop_front()
		# Optional: emit a miss signal here if you track misses/combo resets
		missed_key.queue_free()

	# 2. Check player input independently for the front-most active note
	if Input.is_action_just_pressed(key_name) and falling_key_queue.size() > 0:
		var target_key = falling_key_queue.front()

		# Ensure pass_threshold and global_position.y are both in global coordinates
		var hit_line_y: float = target_key.pass_threshold
		var distance_from_pass: float = abs(hit_line_y - target_key.global_position.y)

		if distance_from_pass < perfect_press_threshold:
			Signals.IncrementScore.emit(perfect_press_score)
			_consume_key(target_key)
		elif distance_from_pass < great_press_threshold:
			Signals.IncrementScore.emit(great_press_score)
			_consume_key(target_key)
		elif distance_from_pass < ok_press_threshold:
			Signals.IncrementScore.emit(ok_press_score)
			_consume_key(target_key)
		elif distance_from_pass < bad_press_threshold:
			Signals.IncrementScore.emit(bad_press_score)
			_consume_key(target_key)
		else:
			# Pressed too early: leave the note in the queue so the player can still hit it in time
			pass
			
			
			var st_inst = score_text.instantiate()
			get_tree().get_root().call_deferred("add_child", st_inst)
			st_inst.global_position = global_position + Vector2(0, 10)
			


func _consume_key(key_node) -> void:
	falling_key_queue.erase(key_node)
	key_node.queue_free()


func CreateFallingKey() -> void:
	var fk_inst = falling_key.instantiate()
	get_tree().get_root().call_deferred("add_child", fk_inst)
	fk_inst.Setup(position.x, frame + 4)
	falling_key_queue.push_back(fk_inst)


func _on_random_spawn_timer_timeout() -> void:
	CreateFallingKey()
	$RandomSpawnTimer.wait_time = randf_range(0.4, 3.0)
	$RandomSpawnTimer.start()
