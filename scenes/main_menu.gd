extends Control

@onready var play_button: Button = %PlayButton
@onready var records_button: Button = %RecordsButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton

## 終了確認ダイアログ（_ready() で作る）
var quit_dialog: ConfirmationDialog

## 終了ダイアログを閉じたあと、フォーカスを戻すボタン
var _last_focused: Control


func _ready() -> void:
	# 終了確認ダイアログをコードで作る
	quit_dialog = ConfirmationDialog.new()
	add_child(quit_dialog)

	# ボタンのシグナル
	play_button.pressed.connect(_on_play_pressed)
	records_button.pressed.connect(_on_records_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	# 終了確認ダイアログの設定
	quit_dialog.title = "終了確認"
	quit_dialog.dialog_text = "ゲームを終了しますか？"
	quit_dialog.ok_button_text = "はい"
	quit_dialog.cancel_button_text = "いいえ"
	quit_dialog.confirmed.connect(_on_quit_confirmed)
	quit_dialog.canceled.connect(_on_quit_canceled)

	# キーボード・パッドで操作できるように最初のボタンにフォーカス
	play_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc / Bボタンで終了確認を出す
	if event.is_action_pressed("ui_cancel") and not quit_dialog.visible:
		_on_quit_pressed()
		get_viewport().set_input_as_handled()


# --- ボタン処理 ---------------------------------------------

func _on_play_pressed() -> void:
	Game.goto("song_announce")


func _on_records_pressed() -> void:
	Game.goto("records")


func _on_settings_pressed() -> void:
	Game.goto("settings")


func _on_quit_pressed() -> void:
	_last_focused = get_viewport().gui_get_focus_owner()
	quit_dialog.popup_centered()
	quit_dialog.get_cancel_button().grab_focus()  # 誤操作防止で「いいえ」を選択状態に


func _on_quit_confirmed() -> void:
	get_tree().quit()


func _on_quit_canceled() -> void:
	# 「いいえ」or ×ボタンでメニューに戻る
	if is_instance_valid(_last_focused):
		_last_focused.grab_focus()
	else:
		play_button.grab_focus()
