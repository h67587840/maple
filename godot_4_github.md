# Godot 4 匯出與 GitHub Pages 部署指南

這份指南將協助你把 Godot 4 專案同時打包成 **Windows `.exe`**，以及上傳到 **GitHub Pages** 成為手機、平板、電腦都能打開即玩的網頁遊戲。

---

## 第一步：建立 GitHub 專案與 `.gitignore`
1. 在你的電腦建立專案資料夾，並將 `GDD.md`、`TECH_SPEC.md`、`ROADMAP.md`、`AGENTS.md` 放進去。
2. 在根目錄建立一個 `.gitignore` 檔案，貼上以下內容（避免把 Godot 的暫存檔上傳到 GitHub）：
```gitignore
# Godot 4+ 忽略清單
.godot/
*.translation
export_presets.cfg
builds/
```
3. 將專案推送到你的 GitHub 倉庫 (Repository)，接著就可以把倉庫連結給 **Codex** 開始協作開發！

---

## 第二步：Godot 4 專案關鍵設定 (支援手機與網頁)
打開 Godot 4 的 `Project -> Project Settings`：
1. **渲染器**：右上角確認為 **Compatibility**（對手機與網頁相容性最好）。
2. **視窗縮放**：`Display -> Window -> Stretch`
   * Mode: `canvas_items`
   * Aspect: `keep` (或 `expand`)
3. **下載匯出範本**：上方選單 `Editor -> Manage Export Templates` -> 點擊 **Download and Install**（下載一次即可同時匯出 EXE 與 Web）。

---

## 第三步：匯出 Windows (.exe)
1. 點擊 `Project -> Export -> Add... -> Windows Desktop`。
2. 建議勾選 **Embed PCK**（這樣會把所有資源打包成「單一一個 `.exe` 檔」，方便直接傳給朋友玩）。
3. 點擊 **Export Project** 即可產出 `.exe`。

---

## 第四步：匯出網頁版並上架 GitHub Pages (手機/平板/電腦皆可玩)

> **重要提示**：Godot 4.3 以上版本支援「單執行緒網頁匯出」，這能完美避開 GitHub Pages 的安全性標頭 (`SharedArrayBuffer`) 限制！

### 1. Godot 網頁匯出設定
1. 點擊 `Project -> Export -> Add... -> Web`。
2. 在右側設定中，**取消勾選** `Thread Support`（關閉多執行緒支援，確保能在 GitHub Pages 直接運行）。
3. 匯出路徑請選擇專案內的 `docs/index.html`（或獨立分支），檔名**必須是 `index.html`**。

### 2. 開啟 GitHub Pages
1. 將匯出好的網頁檔案（包含 `index.html`, `.wasm`, `.pck`, `.js` 等）推上 GitHub。
2. 進入你的 GitHub 倉庫網頁 -> 點擊 **Settings** -> 左側選擇 **Pages**。
3. 在 **Build and deployment** 下方的 Branch 選擇 `main`，資料夾選擇 `/docs`（如果你匯出在 docs 資料夾），點擊 **Save**。
4. 等待約 1~2 分鐘，頁面會出現一個網址（例如 `https://你的帳號.github.io/專案名稱/`）。
5. 用手機、平板或電腦的瀏覽器打開這個網址，就能直接玩你的遊戲了！