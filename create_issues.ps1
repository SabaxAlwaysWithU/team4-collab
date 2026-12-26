# team4-collab に Issue を10個まとめて立てるスクリプト
# 使い方: GitHub CLI (gh) にログインした状態で、PowerShell で実行する
#   powershell -ExecutionPolicy Bypass -File .\create_issues.ps1

$repo = "SabaxAlwaysWithU/team4-collab"

gh auth status
if ($LASTEXITCODE -ne 0) { Write-Host "先に gh auth login を実行してください"; exit 1 }

Write-Host "作成中: 判定調整画面"
$body = @'
## やること
- [ ] calibration.tscn を作る
- [ ] 一定間隔で音を鳴らし、タイミングに合わせてキーを押してもらう
- [ ] ズレの平均を Save.offset_ms に保存する
- [ ] Game.in_onboarding が true ならチュートリアルへ、false なら設定画面へ戻る

## 完成の目安
- 設定画面の「判定調整」から入って、戻ってこられる
- 測ったオフセットが、ゲームを再起動しても残っている
'@
gh issue create --repo $repo --title "判定調整画面" --body $body --label enhancement

Write-Host "作成中: タイトル画面"
$body = @'
## やること
- [ ] title.tscn を作り、起動シーンに設定する
- [ ] 決定キーで次の画面へ進む
- [ ] Save.onboarding_done が true ならメインメニューへ
- [ ] false なら Game.in_onboarding = true にして名前入力画面へ

## 完成の目安
- 初回起動では名前入力へ、2回目以降はメインメニューへ進む
'@
gh issue create --repo $repo --title "タイトル画面" --body $body --label enhancement

Write-Host "作成中: 名前入力画面"
$body = @'
## やること
- [ ] name_entry.tscn を作る
- [ ] LineEdit でプレイヤー名を入力する（空欄では進めない）
- [ ] Save.player_name に入れて保存する
- [ ] 判定調整画面へ進む

## 完成の目安
- 入力した名前が、ゲームを再起動しても残っている
'@
gh issue create --repo $repo --title "名前入力画面" --body $body --label enhancement

Write-Host "作成中: チュートリアル"
$body = @'
## やること
- [ ] tutorial.tscn を作る
- [ ] 基本操作（ノーツの叩き方）を体験できるようにする
- [ ] 初回フローなら Save.onboarding_done = true にして保存し、メインメニューへ
- [ ] 設定から来た場合は設定画面へ戻る

## 完成の目安
- 初回フローの最後にメインメニューに着く
- 設定画面から何度でも遊び直せる
'@
gh issue create --repo $repo --title "チュートリアル" --body $body --label enhancement

Write-Host "作成中: 曲の発表画面"
$body = @'
## やること
- [ ] song_announce.tscn を作る
- [ ] 遊ぶ曲を決める（ランダム・日替わりなど、ルールを決める）
- [ ] Game.current_song に曲の情報を入れる
- [ ] 曲名・ジャケットを表示し、数秒後にプレイ画面へ

## 完成の目安
- メインメニューの「楽曲を遊ぶ」から発表画面を経てプレイ画面へ進む
'@
gh issue create --repo $repo --title "曲の発表画面" --body $body --label enhancement

Write-Host "作成中: プレイ画面"
$body = @'
## やること
- [ ] play.tscn を作る
- [ ] Game.current_song の曲を再生する（Bus: Music）
- [ ] ノーツを曲の再生時間から計算した位置に流す
- [ ] キー入力で判定（Save.offset_ms を反映）
- [ ] スコア・コンボを表示する
- [ ] 曲が終わったら Game.last_score に入れてリザルトへ

## 完成の目安
- 1曲を最後まで遊んでリザルト画面に進める
- 判定が描画やフレームレートに左右されない
'@
gh issue create --repo $repo --title "プレイ画面" --body $body --label enhancement

Write-Host "作成中: リザルト画面"
$body = @'
## やること
- [ ] result.tscn を作る
- [ ] Game.last_score と判定の内訳を表示する
- [ ] Save.submit_score() でハイスコアを更新・保存する
- [ ] ハイスコア更新時は表示で知らせる
- [ ] ボタンでメインメニューへ戻る

## 完成の目安
- ハイスコアがゲームを再起動しても残っている
'@
gh issue create --repo $repo --title "リザルト画面" --body $body --label enhancement

Write-Host "作成中: レコード画面"
$body = @'
## やること
- [ ] records.tscn を作る
- [ ] プレイヤー名などのプロフィールを表示する
- [ ] Save.best_scores の曲ごとのハイスコアを一覧表示する
- [ ] 戻るボタン・Esc でメインメニューへ

## 完成の目安
- メインメニューの「記録」から開いて戻れる
'@
gh issue create --repo $repo --title "レコード画面" --body $body --label enhancement

Write-Host "作成中: クレジット画面"
$body = @'
## やること
- [ ] credits.tscn を作る
- [ ] 制作メンバー・使用素材（曲・フォントなど）のクレジットを表示する
- [ ] 戻るボタン・Esc で設定画面へ

## 完成の目安
- 設定画面の「クレジット」から開いて戻れる
- 使用素材のライセンス表記がそろっている
'@
gh issue create --repo $repo --title "クレジット画面" --body $body --label enhancement

Write-Host "作成中: フルスクリーン切り替え"
$body = @'
## やること
- [ ] 設定画面にフルスクリーンの切り替え（CheckButton など）を追加する
- [ ] DisplayServer.window_set_mode() で切り替える
- [ ] 設定を Save に保存し、起動時に反映する

## 完成の目安
- 切り替えた状態が、ゲームを再起動しても残っている
'@
gh issue create --repo $repo --title "フルスクリーン切り替え" --body $body --label enhancement

Write-Host "完了しました"
