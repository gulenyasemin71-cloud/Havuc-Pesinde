extends CanvasLayer

@onready var video: VideoStreamPlayer = $Frame/Video

func play_video():
	get_tree().paused = true
	video.play()
	await video.finished
	get_tree().paused = false
	queue_free()
