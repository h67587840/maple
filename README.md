# Project Maple

橫向卷軸動作 RPG。創建 Lv. 1 初心者，從風鈴村出發，在 16 個區域探索、打怪、交易與轉職。

- [在瀏覽器遊玩](https://h67587840.github.io/maple/)
- [下載 Windows 版](https://github.com/h67587840/maple/releases/tag/v0.5.0)
- [角色設定與造型](docs/character-design.md)
- [世界地圖、區域與怪物](docs/world-design.md)
- [轉職、交易與技能](docs/advancement.md)
- [開發進度](ROADMAP.md)
- [開發與美術 Prompt 手冊](docs/development-prompts.md)

## 操作

| 動作 | 鍵盤 | 觸控 |
| --- | --- | --- |
| 移動 | A／D 或 ←／→ | ←／→ |
| 跳躍 | Space 或 Alt | 跳躍 |
| 單向平台下跳 | ↓ ＋跳躍 | ↓ ＋跳躍 |
| 攀梯 | ↑／↓ | ↑／↓ |
| 普通攻擊 | Ctrl | 攻擊 |
| 撿取掉落物 | Z | 撿取 |
| 背包與技能配點 | B | 左上角「背包」 |
| 使用技能 | X／C | 技能1／2 |
| 喝 HP／MP 藥水 | 1／2 | 左上角 HP／MP 按鈕 |
| 與附近商人或教官互動 | ↑ | ↑ 或互動提示 |
| 進入附近傳送門 | ↑ | ↑ 或「前往」按鈕 |
| 開關大地圖 | M，Esc 可關閉 | 右上角「大地圖」 |
| 飛往其他地圖 | 在大地圖選區域，點「飛往」 | 同左 |
| 開關能力值 | V 或 HUD 按鈕 | HUD 的「能力值」按鈕 |

創角時輸入名稱，可重骰四維。穿過傳送門即可往返地圖。右上角小地圖會標記玩家、傳送門與鏡頭範圍。史萊姆每隻提供 25 EXP，第一級需 100 EXP。每次升級發放 5 AP、3 SP，並補滿 HP 與 MP。可在能力值視窗分配 AP。

在「背包」的「鍵位設定」可改動移動、攻擊、技能、藥水和視窗快捷鍵。選功能後按新鍵，Esc 取消，也可一鍵恢復預設。設定會留在目前裝置或瀏覽器。從大地圖選定目的地後，可以直接飛往任一區域。

## 在 Godot 開啟

用 Godot 4.3 或更新版本匯入 `project.godot`，等待素材匯入後按 F5。Web 與 Windows 匯出預設已存於專案。Windows 預設輸出 `builds/windows/ProjectMaple.exe`，Web 預設輸出 `docs/index.html`。

繁體中文字型為 Noto Sans TC，採 SIL Open Font License 1.1。見 [字型授權](assets/fonts/OFL-NotoSansTC.txt)。
