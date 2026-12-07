extends Control

#Sick!! #ffffff
#Good! #ffffff
#Ok.. #7d7d7d
#BAD #aac3232
#Miss #a4291c

func SetTextInfo(text: String):
	var color = "#ffffff"

	match text:
		"Sick!!":
			color = "#ffffff"

		"Great!":
			color = "#ffffff"

		"Ok..":
			color = "#7d7d7d"

		"BAD":
			color = "#ac3232"

		"Miss":
			color = "#a4291c"

	$ScoreLevelText.text = "[center][color=" + color + "]" + text + "[/color][/center]"
