extends Node
## セーブデータ管理（Autoload名: Save）

const PATH := "user://save.cfg"

var player_name := ""
var onboarding_done := false   # 初回フロー（名前入力→判定調整→チュートリアル）を終えたか
var offset_ms := 0             # 判定オフセット（ミリ秒）
var best_scores := {}          # { 曲ID: ハイスコア }

# 音量（0〜100）
var master_volume := 80
var music_volume := 80
var se_volume := 80

# フルスクリーン状態
var fullscreen_state := false


func _ready() -> void:
	load_data()
	apply_volumes()
	set_game_screen_mode()


func load_data() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(PATH)
	if err != OK:
		return  # ファイルがない＝初回起動
	player_name = cfg.get_value("player", "name", "")
	onboarding_done = cfg.get_value("player", "onboarding_done", false)
	offset_ms = cfg.get_value("settings", "offset_ms", 0)
	master_volume = cfg.get_value("audio", "master", 80)
	music_volume = cfg.get_value("audio", "music", 80)
	se_volume = cfg.get_value("audio", "se", 80)
	best_scores = cfg.get_value("records", "best", {})
	fullscreen_state = cfg.get_value("screen", "size", false)


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "name", player_name)
	cfg.set_value("player", "onboarding_done", onboarding_done)
	cfg.set_value("settings", "offset_ms", offset_ms)
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "se", se_volume)
	cfg.set_value("records", "best", best_scores)
	cfg.set_value("screen", "size", fullscreen_state)
	var err := cfg.save(PATH)
	if err != OK:
		push_error("セーブに失敗しました: %s" % error_string(err))


## 今の音量を実際のオーディオバスに反映する
func apply_volumes() -> void:
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SE", se_volume)


func _set_bus_volume(bus_name: String, volume: int) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("オーディオバスがありません: " + bus_name)
		return
	# 0〜100 をデシベルに変換（人の耳に自然な変化になる）
	AudioServer.set_bus_volume_db(idx, linear_to_db(volume / 100.0))
	AudioServer.set_bus_mute(idx, volume == 0)


## ハイスコアを更新したら true を返す
func submit_score(song_id: String, score: int) -> bool:
	if score > best_scores.get(song_id, 0):
		best_scores[song_id] = score
		save_data()
		return true
	return false


## スクリーン設定切り替え
func set_game_screen_mode() -> void:
	if fullscreen_state:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)



## デバッグ用：セーブを消して初回状態に戻す
func reset() -> void:
	player_name = ""
	onboarding_done = false
	offset_ms = 0
	master_volume = 80
	music_volume = 80
	se_volume = 80
	best_scores = {}
	fullscreen_state = false
	apply_volumes()
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
