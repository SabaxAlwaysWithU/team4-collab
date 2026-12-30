extends Node2D

@onready var playfield: Playfield = %PlayField
@onready var instruction: Label = %Instruction
@onready var judgement_label: Label = %Judgement


func _ready() -> void:
	instruction.text = "白い線に重なったら\nキーを押そう！"
	judgement_label.text = ""
	playfield.judged.connect(_on_judged)
	playfield.start([
		{"time": 0.0, "lane": 0},
		{"time": 1.0, "lane": 1},
		{"time": 2.0, "lane": 2},
		{"time": 3.0, "lane": 3},
	])


# ノーツを1つ判定するたびに、playfield から呼ばれる
func _on_judged(_lane: int, judgement: String, _diff_ms: float) -> void:
	judgement_label.text = judgement
