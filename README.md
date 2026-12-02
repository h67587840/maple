# Project Maple

橫向卷軸動作 RPG。創建 Lv. 1 初心者，在楓徑試煉場練習跑跳、攀梯、近身戰鬥和升級。

- [在瀏覽器遊玩](https://h67587840.github.io/maple/)
- [下載 Windows 版](https://github.com/h67587840/maple/releases/tag/v0.2.0)
- [角色設定與造型](docs/character-design.md)
- [開發進度](ROADMAP.md)

## 操作

| 動作 | 鍵盤 | 觸控 |
| --- | --- | --- |
| 移動 | A／D 或 ←／→ | ←／→ |
| 跳躍 | Space 或 Alt | 跳躍 |
| 單向平台下跳 | ↓ ＋跳躍 | ↓ ＋跳躍 |
| 攀梯 | ↑／↓ | ↑／↓ |
| 普通攻擊 | Ctrl | 攻擊 |
| 開關能力值 | V 或 HUD 按鈕 | HUD 的「能力值」按鈕 |

創角時輸入名稱，可重骰四維。綠水靈每隻提供 25 EXP，第一級需 100 EXP。每次升級發放 5 AP、3 SP，並補滿 HP 與 MP。可在能力值視窗分配 AP。

## 在 Godot 開啟

用 Godot 4.3 或更新版本匯入 `project.godot`，等待素材匯入後按 F5。Web 與 Windows 匯出預設已存於專案。Windows 預設輸出 `builds/windows/ProjectMaple.exe`，Web 預設輸出 `docs/index.html`。

繁體中文字型為 Noto Sans TC，採 SIL Open Font License 1.1。見 [字型授權](assets/fonts/OFL-NotoSansTC.txt)。
