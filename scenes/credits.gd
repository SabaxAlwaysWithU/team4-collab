extends Control

@onready var scroll = $ScrollContainer
@onready var text = $ScrollContainer/RichTextLabel

var scroll_speed = 50.0
var scroll_position = 0.0
var scroll_speed_accel = 1

var _is_transitioning: bool = false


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


func _unhandled_input(event: InputEvent) -> void:
	# すでに遷移処理が始まっている場合は何もしない
	if _is_transitioning:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_go_to_main_menu()

func _go_to_main_menu() -> void:
	_is_transitioning = true
	# 入力イベントの処理中にシーンを切り替えるとエラーになることがあるため call_deferred を使う
	get_tree().call_deferred("change_scene_to_file", "res://scenes/settings.tscn")


func _on_button_pressed() -> void:
	_go_to_main_menu()
