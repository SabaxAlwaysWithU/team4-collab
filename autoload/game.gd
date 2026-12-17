extends Node
## 画面をまたぐ状態とシーン遷移（Autoload名: Game）

const SCENE_DIR := "res://scenes/%s.tscn"

var in_onboarding := false        # いま初回フローの途中か
var current_song: Dictionary = {} # 曲の発表で決めた曲 → プレイ・リザルトで使う
var last_score := 0               # プレイ → リザルトへの受け渡し


## Game.goto("main_menu") のように名前だけで遷移
func goto(scene_name: String) -> void:
	var path := SCENE_DIR % scene_name
	if not ResourceLoader.exists(path):
		push_warning("シーンがまだありません: " + path)
		return
	get_tree().change_scene_to_file(path)
