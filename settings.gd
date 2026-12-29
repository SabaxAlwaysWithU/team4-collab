extends Control

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var se_slider: HSlider = %SESlider
@onready var master_value: Label = %MasterValue
@onready var music_value: Label = %MusicValue
@onready var se_value: Label = %SEValue

@onready var fullscreen_button: Button = %FullScreenButton
@onready var fullscreen_value: Label = %FullScreenState

@onready var calibration_button: Button = %CalibrationButton
@onready var tutorial_button: Button = %TutorialButton
@onready var credits_button: Button = %CreditsButton
@onready var back_button: Button = %BackButton


func _ready() -> void:
	# 設定画面から入った場合は「初回フロー」ではない
	# （判定調整・チュートリアルが終わったら、この画面に戻ってくる）
	Game.in_onboarding = false

	# 保存されている音量をスライダーに反映（シグナルをつなぐ前にやる）
	master_slider.value = Save.master_volume
	music_slider.value = Save.music_volume
	se_slider.value = Save.se_volume
	_update_volume_labels()

	# スライダーのシグナル
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	se_slider.value_changed.connect(_on_se_changed)

	# チェックボタンのシグナル
	fullscreen_button.toggled.connect(_on_fullscreen_toggled)
	_update_toggle_labels()

	# ボタンのシグナル
	calibration_button.pressed.connect(_on_calibration_pressed)
	tutorial_button.pressed.connect(_on_tutorial_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	back_button.pressed.connect(_on_back_pressed)

	# キーボード・パッドで操作できるように最初の項目にフォーカス
	# （スライダーは左右キーで値を変えられる）
	master_slider.grab_focus()


func _exit_tree() -> void:
	# どの画面に移るときも、設定を保存しておく
	Save.save_data()


func _unhandled_input(event: InputEvent) -> void:
	# Esc / Bボタンでメインメニューへ戻る
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


# --- 音量 ---------------------------------------------------

func _on_master_changed(value: float) -> void:
	Save.master_volume = int(value)
	Save.apply_volumes()
	_update_volume_labels()


func _on_music_changed(value: float) -> void:
	Save.music_volume = int(value)
	Save.apply_volumes()
	_update_volume_labels()


func _on_se_changed(value: float) -> void:
	Save.se_volume = int(value)
	Save.apply_volumes()
	_update_volume_labels()


func _update_volume_labels() -> void:
	master_value.text = str(Save.master_volume)
	music_value.text = str(Save.music_volume)
	se_value.text = str(Save.se_volume)


# --- チェックボタン処理 --------------------------------------

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if toggled_on:
		Save.fullscreen_state = true
	else :
		Save.fullscreen_state = false

	_update_toggle_labels()
	Save.set_game_screen_mode()

func _update_toggle_labels() -> void:
	if Save.fullscreen_state:
		fullscreen_value.text = "オン"
		fullscreen_button.set_pressed_no_signal(true)

	else :
		fullscreen_value.text = "オフ"
		fullscreen_button.set_pressed_no_signal(false)


# --- ボタン処理 ---------------------------------------------

func _on_calibration_pressed() -> void:
	Game.goto("calibration")


func _on_tutorial_pressed() -> void:
	Game.goto("tutorial")


func _on_credits_pressed() -> void:
	Game.goto("credits")


func _on_back_pressed() -> void:
	Game.goto("main_menu")
