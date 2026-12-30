class_name Playfield
extends Node2D
## レーン・ノーツ・判定をまとめた部品（チュートリアルとプレイ画面で使い回す）
##
## 使い方:
##   playfield.start([
##       {"time": 1.0, "lane": 0},   # time = 秒、lane = 0〜3
##       {"time": 1.5, "lane": 2},
##   ])
##   playfield.judged.connect(...)          # 1つ判定するたびに呼ばれる
##   playfield.chart_finished.connect(...)  # 全部のノーツが終わったら呼ばれる

## 1つのノーツを判定したとき（judgement は "PERFECT" "GREAT" "GOOD" "MISS"）
signal judged(lane: int, judgement: String, diff_ms: float)
## 譜面のノーツがすべて判定し終わったとき
signal chart_finished

# --- レイアウト（frame.png に合わせた値） -------------------------
const LANE_COUNT := 4
const LANE_PITCH := 50       # レーンの間隔（レーン48px＋区切り線2px）
const LANE_LEFT := 2         # 一番左のレーンの左端（左の枠が2px）
const NOTE_SIZE := Vector2(44, 12)
const NOTE_MARGIN := 2       # レーンの左右とノーツのすき間
const JUDGE_Y := 302.0       # 判定ラインの中心
const KEY_Y := 312.0         # キー受けの上端
const SPAWN_MARGIN := 16.0   # 画面の上からどれくらい上で出現させるか

# --- 判定の幅（秒） ---------------------------------------------
const WINDOW_PERFECT := 0.050
const WINDOW_GREAT := 0.100
const WINDOW_GOOD := 0.150

# --- 見た目 -----------------------------------------------------
## ノーツの流れる速さ（1秒に何ピクセル進むか）
@export var scroll_speed := 240.0
## 始まってから最初の時刻(0秒)になるまでの待ち時間
@export var lead_in := 2.0
@export var note_white: Texture2D = preload("res://sprites/playfield/note_white.png")
@export var note_gray: Texture2D = preload("res://sprites/playfield/note_gray.png")
@export var hit_effect: Texture2D = preload("res://sprites/playfield/hit_effect.png")
@export var hit_effect_frames := 6

@onready var _notes_root: Node2D = $Notes
@onready var _key_lights: Array[Sprite2D] = [
	$KeyLights/Lane0, $KeyLights/Lane1, $KeyLights/Lane2, $KeyLights/Lane3,
]

var _chart: Array = []        # まだ出現していないノーツ（時刻順）
var _next_index := 0
var _lanes: Array = []        # レーンごとの画面上のノーツ [{time, sprite}, ...]（時刻順）
var _start_usec := 0
var _running := false


func _ready() -> void:
	for light in _key_lights:
		light.visible = false
	for i in LANE_COUNT:
		_lanes.append([])

	# このシーンだけを F6 で実行したときは、テスト用の譜面を流す
	if get_tree().current_scene == self:
		position = Vector2(219, 0)
		judged.connect(func(lane, j, diff): print("lane %d: %s (%+.0f ms)" % [lane, j, diff]))
		chart_finished.connect(func(): print("終了"))
		start(_make_test_chart())


## 譜面を流し始める
func start(chart: Array) -> void:
	clear()
	_chart = chart.duplicate()
	_chart.sort_custom(func(a, b): return a.time < b.time)
	_next_index = 0
	_start_usec = Time.get_ticks_usec()
	_running = true


## 画面上のノーツを全部消して止める
func clear() -> void:
	_running = false
	for lane in _lanes:
		for note in lane:
			note.sprite.queue_free()
		lane.clear()


## 今の時刻（秒）。始まった直後は -lead_in から始まる
## ※プレイ画面で曲に合わせるときは、ここを曲の再生位置から計算する形に変える
func current_time() -> float:
	return (Time.get_ticks_usec() - _start_usec) / 1_000_000.0 - lead_in


## 判定に使う時刻（判定調整のオフセットを反映）
## offset_ms がプラス＝プレイヤーは遅れて叩きがち、なのでそのぶん時刻を戻す
func _judge_time() -> float:
	return current_time() - Save.offset_ms / 1000.0


func _process(_delta: float) -> void:
	if not _running:
		return
	var now := current_time()
	_spawn_notes(now)
	_move_notes(now)
	_check_misses()
	_check_finished()


# --- ノーツの出現と移動 -----------------------------------------

func _spawn_notes(now: float) -> void:
	# 判定ラインまで落ちてくるのにかかる時間ぶん、前もって出現させる
	var travel_time := (JUDGE_Y + SPAWN_MARGIN) / scroll_speed
	while _next_index < _chart.size() and _chart[_next_index].time - now <= travel_time:
		var data: Dictionary = _chart[_next_index]
		_next_index += 1
		var lane: int = data.lane
		var sprite := Sprite2D.new()
		sprite.texture = note_white if lane == 0 or lane == LANE_COUNT - 1 else note_gray
		sprite.centered = false
		sprite.position.x = LANE_LEFT + LANE_PITCH * lane + NOTE_MARGIN
		_notes_root.add_child(sprite)
		_lanes[lane].append({"time": data.time, "sprite": sprite})


func _move_notes(now: float) -> void:
	for lane in _lanes:
		for note in lane:
			# ノーツの中心が、ちょうどその時刻に判定ラインに来るように
			var y: float = JUDGE_Y - (note.time - now) * scroll_speed - NOTE_SIZE.y / 2.0
			note.sprite.position.y = roundf(y)  # ドット絵なので整数の位置にそろえる


# --- 判定 -------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	for i in LANE_COUNT:
		var action := "lane_%d" % i
		if event.is_action_pressed(action):
			_key_lights[i].visible = true
			if _running:
				_hit_lane(i)
		elif event.is_action_released(action):
			_key_lights[i].visible = false


func _hit_lane(lane: int) -> void:
	var notes: Array = _lanes[lane]
	if notes.is_empty():
		return
	var note: Dictionary = notes[0]  # そのレーンで一番早いノーツ
	var diff: float = _judge_time() - note.time   # マイナス＝早い、プラス＝遅い
	if diff < -WINDOW_GOOD:
		return  # 早すぎるときは空振り扱い（判定しない）

	var judgement := "GOOD"
	if absf(diff) <= WINDOW_PERFECT:
		judgement = "PERFECT"
	elif absf(diff) <= WINDOW_GREAT:
		judgement = "GREAT"

	notes.pop_front()
	note.sprite.queue_free()
	_play_hit_effect(lane)
	judged.emit(lane, judgement, diff * 1000.0)


func _check_misses() -> void:
	var t := _judge_time()
	for lane in LANE_COUNT:
		var notes: Array = _lanes[lane]
		while not notes.is_empty() and t - notes[0].time > WINDOW_GOOD:
			var note: Dictionary = notes.pop_front()
			note.sprite.queue_free()
			judged.emit(lane, "MISS", (t - note.time) * 1000.0)


func _check_finished() -> void:
	if _next_index < _chart.size():
		return
	for lane in _lanes:
		if not lane.is_empty():
			return
	_running = false
	chart_finished.emit()


# --- 演出 -------------------------------------------------------

func _play_hit_effect(lane: int) -> void:
	if hit_effect == null:
		return
	var fx := Sprite2D.new()
	fx.texture = hit_effect
	fx.hframes = hit_effect_frames
	fx.position = Vector2(LANE_LEFT + LANE_PITCH * lane + 24, JUDGE_Y)
	add_child(fx)
	var tween := create_tween()
	tween.tween_method(func(f: float): fx.frame = mini(int(f), hit_effect_frames - 1),
		0.0, float(hit_effect_frames), 0.24)
	tween.tween_callback(fx.queue_free)


# --- テスト用 ---------------------------------------------------

func _make_test_chart() -> Array:
	var chart := []
	# 0.5秒ごとに 0→1→2→3 のレーンを順番に、16個
	for i in 16:
		chart.append({"time": i * 0.5, "lane": i % LANE_COUNT})
	return chart
