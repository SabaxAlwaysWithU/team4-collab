extends Node
## セーブデータ管理（Autoload名: Save）

const PATH := "user://save.cfg"

var player_name := ""
var onboarding_done := false   # 初回フロー（名前入力→判定調整→チュートリアル）を終えたか
var offset_ms := 0             # 判定オフセット（ミリ秒）
var best_scores := {}          # { 曲ID: ハイスコア }


func _ready() -> void:
	load_data()


func load_data() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(PATH)
	if err != OK:
		return  # ファイルがない＝初回起動
	player_name = cfg.get_value("player", "name", "")
	onboarding_done = cfg.get_value("player", "onboarding_done", false)
	offset_ms = cfg.get_value("settings", "offset_ms", 0)
	best_scores = cfg.get_value("records", "best", {})


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "name", player_name)
	cfg.set_value("player", "onboarding_done", onboarding_done)
	cfg.set_value("settings", "offset_ms", offset_ms)
	cfg.set_value("records", "best", best_scores)
	var err := cfg.save(PATH)
	if err != OK:
		push_error("セーブに失敗しました: %s" % error_string(err))


## ハイスコアを更新したら true を返す
func submit_score(song_id: String, score: int) -> bool:
	if score > best_scores.get(song_id, 0):
		best_scores[song_id] = score
		save_data()
		return true
	return false


## デバッグ用：セーブを消して初回状態に戻す
func reset() -> void:
	player_name = ""
	onboarding_done = false
	offset_ms = 0
	best_scores = {}
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
