# AGENTS.md - Codex 專案開發指導原則

本專案為使用 **Godot 4 (GDScript)** 開發的 2D 橫向卷軸動作 RPG（類《楓之谷》風格），目標平台為 **Windows (.exe)** 與 **Web (HTML5 - 支援電腦、平板、手機瀏覽器)**。

在撰寫或修改任何程式碼前，請務必先閱讀 `GDD.md`、`TECH_SPEC.md` 與 `ROADMAP.md`，並嚴格遵守以下規範。

---

## 1. 核心技術與版本規範
* **引擎版本**：Godot 4.3+ (請使用 Godot 4 語法，**嚴禁**使用 Godot 3 舊語法，例如 `move_and_slide()` 不再接受參數，需直接設定 `velocity` 後呼叫)。
* **程式語言**：一律使用 **GDScript**，並強制加上**靜態型別標註 (Static Typing)**（例如 `var speed: float = 200.0`、`func take_damage(amount: int) -> void:`），以提升網頁版執行效能並減少 Bug。
* **渲染器**：專案使用 **Compatibility (相容模式 / OpenGL 3)**，以確保在手機與平板瀏覽器上能順暢執行，請勿使用僅限 Forward+ 的進階 Shader。

---

## 2. 跨平台與行動裝置相容性 (PC + 手機/平板)
由於本遊戲必須在手機與平板的網頁瀏覽器上流暢遊玩，所有功能設計必須遵守：
* **輸入系統 (Input Map)**：
  * 嚴禁在程式中寫死鍵盤按鍵（如 `KEY_SPACE`），一律使用 `Input.is_action_pressed("jump")` 等 Action 名稱。
  * 必須預留並支援 **螢幕虛擬按鍵 (TouchScreenButton)**，包含：左、右、上、下、跳躍、攻擊、撿取與技能快捷鍵。
  * 虛擬搖桿/按鍵的 UI 需放在獨立的 `CanvasLayer` 中，並透過 `DisplayServer.is_touchscreen_available()` 或設定開關自動顯示/隱藏。
* **解析度與縮放**：
  * 基準解析度設為 `1280x720` (16:9)，Stretch Mode 設為 `canvas_items`，Aspect 設為 `expand` 或 `keep`，確保手機與平板畫面不會變形。
  * 所有 UI 節點必須正確設定 Anchor (錨點) 與 Container，適配不同螢幕比例。
* **Web 網頁版限制**：
  * 避免使用多執行緒 (`Thread`)，以相容 Godot 4 的單執行緒網頁匯出 (Single-Threaded Web Export)，確保能直接部署於 GitHub Pages。
  * 存檔請使用 Godot 內建的 `user://` 路徑（在網頁版會自動對應到瀏覽器的 IndexedDB）。

---

## 3. 專案資料夾結構
請嚴格按照以下結構建立與存放檔案：
```text
res://
├── assets/             # 美術圖片、字體、音效、BGM
├── data/               # 遊戲數值設定檔 (monsters.json, skills.json, items.json)
├── scenes/
│   ├── player/         # 玩家場景與腳本
│   ├── enemies/        # 怪物場景與腳本
│   ├── maps/           # 城鎮與野外地圖場景
│   ├── ui/             # HUD、背包、創角骰子、配點視窗、手機虛擬按鍵
│   └── main.tscn       # 遊戲主入口場景
├── scripts/
│   ├── autoload/       # 全域單例 (GameManager.gd, AudioManager.gd, SaveManager.gd)
│   └── components/     # 共用元件 (Hitbox, Hurtbox, StateMachine)
└── docs/               # 企劃文件 (GDD.md, ROADMAP.md 等)
```

---

## 4. 開發與交付流程 (給 Codex 的執行指令)
1. **循序漸進**：請依照 `ROADMAP.md` 的 Phase 順序實作，每次只專注完成 1~2 個勾選項目，完成後請更新 `ROADMAP.md` 的進度。
2. **無素材先行 (Placeholder First)**：若 `assets/` 內尚無圖片，請使用 Godot 內建的 `ColorRect` 或 `Polygon2D` 作為暫時外觀，確保遊戲隨時可以執行測試。
3. **文字與註解**：程式碼變數與函式命名使用英文 (snake_case)，註解與回報說明請使用**繁體中文**。
4. **檔案格式注意**：修改 `.tscn` 或 `.tres` 檔案時請務必保持 Godot 4 的純文字格式正確，避免破壞場景結構。