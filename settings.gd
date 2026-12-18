extends Control

@onready var calibration_button: Button = %CalibrationButton
@onready var tutorial_button: Button = %TutorialButton
@onready var credits_button: Button = %CreditsButton
@onready var back_button: Button = %BackButton


func _ready() -> void:
	# 設定画面から入った場合は「初回フロー」ではない
	# （判定調整・チュートリアルが終わったら、この画面に戻ってくる）
	Game.in_onboarding = false

	calibration_button.pressed.connect(_on_calibration_pressed)
	tutorial_button.pressed.connect(_on_tutorial_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	back_button.pressed.connect(_on_back_pressed)

	# キーボード・パッドで操作できるように最初のボタンにフォーカス
	calibration_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc / Bボタンでメインメニューへ戻る
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()


# --- ボタン処理 ---------------------------------------------

func _on_calibration_pressed() -> void:
	Game.goto("calibration")


func _on_tutorial_pressed() -> void:
	Game.goto("tutorial")


func _on_credits_pressed() -> void:
	Game.goto("credits")


func _on_back_pressed() -> void:
	Game.goto("main_menu")
