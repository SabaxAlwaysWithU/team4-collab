extends Control

@onready var scroll = $ScrollContainer
@onready var text = $ScrollContainer/RichTextLabel

var scroll_speed = 50.0
var scroll_position = 0.0
var scroll_speed_accel = 1


func _ready() -> void:
	var file_paths = [
		"res://credits/member.txt",
		"res://credits/tools_used.txt",
		"res://credits/Thank.txt",
	]

	var all_text = ""

	for path in file_paths:
		var file = FileAccess.open(path, FileAccess.READ)

		if file:
			all_text += file.get_as_text()
			all_text += "\n\n"
			file.close()
		else:
			print("読み込み失敗：", path)

	text.text = all_text

	await get_tree().process_frame

	# ScrollContainerと同じ横幅を確保
	text.custom_minimum_size.x = scroll.size.x

	await get_tree().process_frame

	print("Text size: ", text.size)
	print("Content height: ", text.get_content_height())
	print("Scroll max: ", scroll.get_v_scroll_bar().max_value)


func _process(delta):
	scroll_position += scroll_speed * delta * scroll_speed_accel
	scroll.scroll_vertical = int(scroll_position)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		scroll_speed_accel = 10
	else:
		scroll_speed_accel = 1