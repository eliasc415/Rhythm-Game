extends Control

@onready var judgment_rect: TextureRect = $TextureRect

const SICK_TEX: Texture2D = preload("res://art/Sick!!.png")
const GOOD_TEX: Texture2D = preload("res://art/Good!.png")
const OK_TEX: Texture2D = preload("res://art/Ok..png")
const BAD_TEX: Texture2D = preload("res://art/BAD.png")
const MISS_TEX: Texture2D = preload("res://art/miss.png")


func _ready() -> void:
	judgment_rect.visible = false
	judgment_rect.modulate.a = 1.0

	# Connect your signal here if your tutorial uses one, for example:
	# if Signals.has_signal("IncrementScore"):
	#     Signals.IncrementScore.connect(_on_score_incremented)


func _on_score_incremented(amount: float) -> void:
	if amount >= 250.0:
		show_judgment(SICK_TEX)
	elif amount >= 100.0:
		show_judgment(GOOD_TEX)
	elif amount >= 50.0:
		show_judgment(OK_TEX)
	elif amount > 0.0:
		show_judgment(BAD_TEX)


func show_miss() -> void:
	show_judgment(MISS_TEX)


func show_judgment(tex: Texture2D) -> void:
	if judgment_rect == null or tex == null:
		return

	judgment_rect.texture = tex
	judgment_rect.modulate.a = 1.0
	judgment_rect.visible = true

	if has_node("AnimationPlayer"):
		var anim := $AnimationPlayer
		if anim.has_animation("popup"):
			anim.stop()
			anim.play("popup")
			return

	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(judgment_rect) and judgment_rect.texture == tex:
		judgment_rect.visible = false
