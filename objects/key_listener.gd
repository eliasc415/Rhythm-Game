
extends Sprite2D

@onready var falling_key = preload("res://objects/falling_key.tscn")
@onready var score_text = preload("res://objects/ScorePressText.tscn")
@export var key_name: String = ""

var falling_key_queue: Array = []

# Hit thresholds
var perfect_press_threshold: float = 30.0
var great_press_threshold: float = 50.0
var ok_press_threshold: float = 60.0
var bad_press_threshold: float = 80.0

# Scores
var perfect_press_score: float = 250.0
var great_press_score: float = 100.0
var ok_press_score: float = 50.0
var bad_press_score: float = 10.0

func _ready(): 
	$GlowOverlay.frame = frame + 4
	Signals.CreateFallingKey.connect(CreateFallingKey)

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
# 1. Only say "Miss" when a key goes past without being hit
	while falling_key_queue.size() > 0 and falling_key_queue.front().has_passed:
		var missed_key = falling_key_queue.pop_front()
		missed_key.queue_free()
		
	if Input.is_action_just_pressed(key_name) and falling_key_queue.size() > 0:
		Signals.keyListenerPress.emit(key_name, frame)

		var miss_inst = score_text.instantiate()
		get_tree().get_root().call_deferred("add_child", miss_inst)
		miss_inst.global_position = global_position + Vector2(0, 10)
		miss_inst.SetTextInfo("Miss")
		Signals.ResetCombo.emit()

# 2. Check player input (no "Miss" on key press)
	if Input.is_action_just_pressed(key_name) and falling_key_queue.size() > 0:
		var target_key = falling_key_queue.front()

		var hit_line_y: float = target_key.pass_threshold
		var distance_from_pass: float = abs(hit_line_y - target_key.global_position.y)
			
		var press_score_text: String = ""
			
		$AnimationPlayer.stop( )
		$AnimationPlayer.play("key_hit")
			
		if distance_from_pass < perfect_press_threshold:
			Signals.IncrementScore.emit(perfect_press_score)
			press_score_text = "Sick!!"
			Signals.IncrementCombo.emit()
		elif distance_from_pass < great_press_threshold:
			Signals.IncrementScore.emit(great_press_score)
			press_score_text = "Great!"
			Signals.IncrementCombo.emit()
		elif distance_from_pass < ok_press_threshold:
			Signals.IncrementScore.emit(ok_press_score)
			press_score_text = "Ok.."
			Signals.IncrementCombo.emit()
		elif distance_from_pass < bad_press_threshold:
			Signals.IncrementScore.emit(bad_press_score)
			press_score_text = "BAD"
			Signals.IncrementCombo.emit()

# Only spawn popup and remove note if within a hit threshold
		if press_score_text != "":
			falling_key_queue.erase(target_key)
			target_key.queue_free()

		var hit_inst = score_text.instantiate()
		get_tree().get_root().call_deferred("add_child", hit_inst)
		hit_inst.global_position = global_position + Vector2(0, 10)
		hit_inst.SetTextInfo(press_score_text)


func CreateFallingKey(button_name: String ) -> void:
	if button_name == key_name: 
		var fk_inst = falling_key.instantiate()
		get_tree().get_root().call_deferred("add_child", fk_inst)
		fk_inst.Setup(position.x, frame + 4)
		falling_key_queue.push_back(fk_inst)


func _on_random_spawn_timer_timeout() -> void:
	#CreateFallingKey()
	$RandomSpawnTimer.wait_time = randf_range(0.4, 3.0)
	$RandomSpawnTimer.start()
