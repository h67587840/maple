# Project Maple 開發 Prompt 手冊

這份手冊整理從 Phase 1 到 v0.5.0 的實際開發順序。前半部將對話中的需求重寫為可逐段使用的繁體中文提示，並補上驗證條件。後半部收錄專案文件已保存的英文 ImageGen 提示原文。

## 開始前的共同提示

```text
你是 Project Maple 的 Godot 開發搭檔。先閱讀 gdd.md、codex_ai.md、code_artifact.md、ROADMAP.md 和 README.md，確認現況、既有輸入動作與專案結構。這是一款原創 2D 橫向卷軸動作 RPG，使用 Godot 4.3+、靜態型別 GDScript 與 Compatibility 渲染。支援 Windows、桌面 Web 與手機觸控。

每次以當前階段為範圍，保留前一階段已驗證的行為。功能接到正常遊戲流程後再測試，並把實際完成的項目記入 ROADMAP.md。可參考其他作品的類型、輪廓、景深和操作概念，角色、美術、地圖與招式採本作設計。上傳前確認目標儲存庫與已授權的發佈範圍。
```

專案依據見 [遊戲設計](../gdd.md)、[開發規範](../codex_ai.md) 與 [路線圖](../ROADMAP.md)。

## 1. Phase 1 建立可玩原型

```text
依設計文件建立 Godot 專案、主場景、玩家、測試地圖與手機操控介面。用 CharacterBody2D 完成移動、重力、跳躍、單向平台下跳與梯子。鍵盤支援方向鍵、A／D、Space／Alt。觸控以獨立 CanvasLayer 的 TouchScreenButton 共用 Input Map，並保留普攻、撿取、技能輸入。

設為 1280 × 720、canvas_items、keep 與 Compatibility。用原創佔位圖形做出可按 F5 啟動的測試地圖。驗證鍵盤與雙指觸控可邊移動邊跳。
```

## 2. 建立 Windows 與 Web 匯出流程

```text
確認 Godot 版本與匯出範本一致。建立 Windows Desktop x64 預設並啟用 Embed PCK，產出單檔 EXE。建立 Web 預設並關閉 Thread Support，輸出至 docs/index.html，保留同批輸出的 PCK、WASM、JS 與其他資源。

在本機啟動 Windows 檔案，以 HTTP 在瀏覽器測試 Web 版。取得發佈授權後推送原始碼及 docs 至 h67587840/maple 的 main 分支，將 GitHub Pages 來源設為 main／docs。Windows 用 GitHub Release 提供下載。確認公開版本使用同一個已測試的遊戲包。
```

## 3. Phase 2 創角、HUD 與戰鬥（v0.2.0）

```text
加上創角畫面。玩家輸入角色名稱並可不限次重骰 STR、DEX、INT、LUK，四項合計 25 點，每項至少 4 點。確認後以 Lv. 1 初心者入場。

在下方顯示等級、HP、MP、EXP。能力值視窗可用 V 或 HUD 按鈕打開，並可分配 AP。普攻對應 Ctrl 與觸控攻擊鈕。加入會巡邏、受擊後退、死亡並重生的史萊姆。擊殺直接得 EXP，升級給 5 AP、3 SP，並依職業成長補滿 HP／MP。

以使用者提供的我方人物圖片參考比例、輪廓和職業辨識。設計初心者、劍士、法師、弓箭手與標賊的原創造型，把初心者的待機、奔跑、跳躍及揮砍動作接入創角與遊戲。驗證骰點、擊殺、升級、配點和鍵盤／觸控攻擊。
```

## 4. 多地圖與敵方角色（v0.3.0）

```text
以奇幻橫向平台 RPG 的多層景深與場景構圖為參考，建立十張有獨立背景的原創地圖，包含安全村與九張狩獵區。加入平滑跟隨、平台、梯子及雙向傳送門。切圖延續目前角色資料。

右上小地圖標出玩家、通道和鏡頭範圍。大地圖顯示區域連線、目前區域與建議等級，選區可以查看資訊。以使用者提供的敵方角色圖片做造型參考，製作史萊姆、哥布林、獸人、骷髏兵、暗黑騎士、蜥蜴人、哈比、地獄犬、暗黑術士及奇美拉。驗證地圖可往返、地圖標記同步、十種敵人能生成及交戰。
```

## 5. 轉職、交易與技能（v0.4.0）

```text
放大玩家約 35%、怪物約 30%。把世界從十張擴充到十六張，新增四座有教官及商人的轉職村、兩張狩獵區。依 GDD 的等級及能力值門檻實作一轉，套用職業成長、入門武器與職業外觀。

怪物可掉材料，偶爾掉藥水或裝備。玩家可用 Z 或觸控撿取，在村莊賣出換金幣。商人販售 HP／MP 藥水、武器、護甲與飛鏢。背包支援喝藥、裝備與卸下，數值要實際影響戰鬥。初心者及四種一轉職業各做兩種原創技能，支援 SP 配點、MP 消耗、職業武器要求和標賊飛鏢消耗。

驗證由打怪到掉落、撿取、出售、購買、喝藥與換裝的流程。驗證轉職門檻、技能解鎖及新區域傳送。
```

## 6. 畫質、自訂鍵盤與快速飛行（v0.5.0）

```text
從高解析原圖重新裁切玩家、NPC 與怪物，再以較平滑的方式縮放到既有遊戲尺寸。保留碰撞和走路高度。用手繪草皮、岩層和樹根替換格子狀地形，加入動態傳送門光效。實際開啟桌面與模擬手機畫面比較前後。

在背包加入鍵位設定，可改移動、互動、攻擊、撿取、兩個技能、兩種藥水和介面快捷鍵。提供佔用提示、Esc 取消、恢復預設，將設定保存到目前裝置或瀏覽器。預設 1／2 喝 HP／MP 藥水，手機可點快捷鈕。

大地圖選擇任一其他區域後，可直接飛到指定起點。飛行要關閉大地圖、更新小地圖與鏡頭，並保留背包、能力、經驗與職業。測試瀏覽器重新載入後鍵位保留，也驗證桌面與模擬手機可從公開網站完成飛行。
```

截至 v0.5.0，保存的是鍵位設定。單次遊戲中的角色進度可跨地圖保留，重啟後仍須創角。

## ImageGen 提示原文

下列提示依生成順序排列。編輯類提示需附上前一步的圖，角色與怪物參考提示可附上相關參考圖片。原設計與成果分別見 [角色設計](character-design.md)、[世界設計](world-design.md) 與 [轉職設計](advancement.md)。


### 1. 我方五職陣容

> Use case: stylized-concept. Asset type: one original transparent RPG character lineup for Project Maple. Use the two user images as aesthetic references for the chunky 1990s fantasy pixel-art silhouettes, strong dark pixel outlines, stepped clustered shading and readable big head / short limbs. Create FIVE completely original full-body characters across one wide regularly spaced lineup, all facing screen-right in side-scroll three-quarter idle pose and all feet on the same baseline. Left to right: (1) playable wayfarer Beginner, copper asymmetrical short hair, ochre scarf trailing left, pale sage light cloth over espresso leather, cloth-wrapped short ash training blade held LOW behind the body, green leaf clasp. (2) forge Sword Fighter with auburn braids, cream-gray squat plate armor and oxblood cape, broad square-tipped short saber and brass rivets. (3) observatory Mage with midnight-violet bob, teal hood with three points and an angular lantern staff with pale mint light, midnight layered robes. (4) cedar Archer with dark brown skin, rust hood with a pointed rear, moss quiver, beige scarf and laminated crescent bow. (5) moonlight Throwing Rogue with silver hair, oxblood neck wrap, midnight cropped mantle, cross-body pouch of metal throwing charms, one dark glove. Each character centered in its own equally spaced horizontal fifth, entirely disconnected with ample empty gutters and identical zoom. Compact fantasy adventurer proportions, disciplined 20-26 color palette per figure, highly readable silhouette, no gradients, visually square pixel edges. No typography, no border, no numbers, no scenery, no ground shadow or grid. Truly transparent PNG background.

### 2. 初心者五姿勢

> Use case: precise-object-edit. Asset type: transparent five-pose sprite strip for a side-scrolling pixel RPG. From the reference lineup, take only the FAR LEFT brown-copper-haired wayfarer with ochre flowing scarf, green leaf clasp, pale sage tunic and small ash sword. Preserve that specific original game character's haircut, palette, boots, face, outlines and body proportions. Create exactly FIVE evenly spaced full-body sprites in a single wide horizontal row, each completely separated by transparent space, same head size and zoom, with a common ground baseline for standing poses. All face RIGHT, ideally 3/4 side view as in source. In order: 1 idle sword lowered, 2 running with RIGHT leg forward and left back, scarf streaming, 3 running with LEFT leg forward and right back, scarf streaming, 4 airborne knees tucked and one hand forward, 5 grounded forward horizontal sword swing to the right with one leg braced. Show sword itself and no glowing effects. Each sprite centered in its own equal fifth except the extending sword, with ample empty margin and clean hard square pixel clusters, no shadows, no scenery, no frame labels, no grid, no text. Real transparent PNG alpha.

### 3. 初心者動作圖透明去背

> Use case: background-extraction. Return the attached five character sprites cut out, with precise original opaque colors and black outline edges preserved. Remove the complete white/light gray backdrop and every diffuse shadow or halo outside the black contours. Set the backdrop to real fully transparent alpha, including each gap between the five shapes. Keep the exact character positions, identities, poses, sizes and framing of the reference. No extra art, no new shadows, no white matte. Transparent PNG.

### 4. 敵方第 1 批

> Transparent pixel sprite sheet for a 2D side-scrolling fantasy RPG. Use attached local 敵方角色 reference for silhouettes only. Draw FIVE original game-ready right-facing three-quarter poses, standing on a common baseline, arranged as a SINGLE wide horizontal row with large empty gutters and equal fifths. Exact order: leaf-green gelatin slime, olive goblin scout with pointed ears and a chipped bronze dagger, stocky moss-green orc with auburn topknot and a heavy club, little ivory skeleton soldier with an iron buckler and a sword, bulky charcoal knight in a garnet cloak with a broad sword. Fairytale 1990s pixel clusters, dark chunky outlines, small chibi limbs, disciplined color ramps. All five entirely separate and centered in their own cells. REAL fully transparent PNG backdrop, no shadows, no backdrop, no text or borders. Wide aspect ratio.

### 5. 敵方第 2 批

> Transparent pixel sprite sheet for a 2D side-scrolling fantasy RPG. Use attached local 敵方角色 reference for silhouettes only. Draw FIVE original game-ready right-facing three-quarter poses in ONE wide horizontal row with large empty gutters, equal fifths. Exact order: teal lizard spearman with bronze belly plates, a tawny harpy with broad feathered wings and a small humanoid body, russet hellhound with charcoal mane, a purple hooded dark sorcerer with amber trim and a knotted staff, gold lion-like chimera with eagle wings and a green serpent tail. Fairytale 1990s pixel clusters, dark chunky outlines, small chibi proportions, disciplined color ramps. All five entirely separate and centered in their own cells. REAL fully transparent PNG backdrop, no shadows, no backdrop, no text or borders. Wide aspect ratio.

### 6. 首批六張背景

> Six perfectly aligned edge-to-edge environmental backdrops for an original hand-dithered 2D side-scrolling fantasy platform RPG, as ONE contact sheet, STRICT EXACT TWO COLUMNS × THREE ROWS, no gutters or borders, all six rectangles same size. Each individual tile is a very wide scenic panoramic background with foreground-free middle and bottom, designed behind game platforms. Top left: bright honey and sage woodland village with slate roofs, stone windmill, birch woods and cloud layers. Top right: lush emerald sunlit broadleaf forest with winding brook and rolling hills. Center left: jade and teal reed wetlands with distant waterfalls and ruined bridges. Center right: high violet-blue rocky peaks with a far mountain temple and misty valley. Bottom left: midnight blue Gothic ruins with muted lilac clouds and a soft moon. Bottom right: sunset vermilion volcanic ridges with warm ash haze and dark basalt spires. Rich atmospheric perspective with separate depth bands, intricate graduated PIXEL clusters at a consistent scale, nostalgic fairy-tale warmth. No UI, no labels, no characters, no walkable platforms, no visual references to any specific existing game map. Each image full bleed to exact straight midpoint divisions.

### 7. 追加四張背景

> Four perfectly aligned full-bleed side-scroll fantasy RPG landscape backdrops, ONE exact 2x2 contact sheet, no gutters, every tile equal size, clear straight midpoint edges. A textured hand-dithered pixel-art folktale world, atmospheric depth and detail, environmental background, no characters, terrain UI, text, borders or logos. Top left: hidden ancient moss forest, massive tangled trunks, scattered golden light shafts, amber mushrooms and emerald ferns. Top right: deep canyon with multiple waterfalls under hanging roots, turquoise pools, pale mist, subtle sunbeam. Bottom left: fortified moonlit ruins, crumbling charcoal keep and slate drawbridge, black pines, lilac northern lights. Bottom right: dramatic obsidian royal crater at night, black volcanic crown architecture and jagged blue-black ridges, molten gold and vermilion glow far below. Distinct palettes by tile, atmospheric middle ground for overlaying playable platforms. Landscape aspect ratio.

### 8. 四座轉職村背景

> A single landscape contact sheet with an exact seamless 2 by 2 grid of four equal rectangular illustrations, 2D pixel-art environment backdrops for an original side-scrolling RPG, atmospheric and detailed with comfortable foreground for walkable platform overlay. Top left: a warm mountain village of copper roofs, blacksmith forges glowing orange, chimneys and oak beams against pale rocky cliffs. Top right: a fantastical blue and purple magic village of lantern observatories and crystal towers under a starry violet sky. Bottom left: an archers' cedar woodland village, wooden treehouses, bridges, fern and golden mist. Bottom right: a quiet moonlit grey-tile rogues' village among red maple trees, a river, cool indigo shadows and hanging paper lanterns. Consistent finely grained, hand-dithered 1990s-like pixel art, no depicted people, no typography, no labels or grid lines, strictly equal quadrants with straight center divisions.

### 9. 兩張狩獵區背景

> One landscape image divided evenly into two WIDE horizontal rows, exactly 2 panoramas stacked edge-to-edge, no gutters, clean straight midpoint. Original retro 2D pixel art side scrolling RPG backdrops. Top panorama: an ancient rust red ironwood forest in a rocky canyon at copper dawn, pale strata in distant cliffs, trunks colored rusty crimson with ochre brown leaves, distant turquoise river, whimsical mountainous depth. Bottom panorama: subterranean blue-green mist vault, speleothems and translucent mineral crystals softly luminous, distant natural stone arch spans river of reflected emerald light, faint drifting fog. High detail handcrafted dithered pixel clusters, no characters, no text, no HUD or platform tiles.

### 10. 手繪地面與平台

> Original high-resolution hand-painted fantasy side-scroller environment sprite atlas on TRUE transparent background. Four isolated contiguous wide thin horizontal terrain ribbons, strict two-column and two-row 2x2 grid with ample clear gutters, each ribbon wide 3.4:1. Top left: continuous walkable grassy earth block, emerald moss and sunshine-yellow little grass over deep layered soil and subtly painted round stones. Top right: shallow floating mossy ledge with tapered rocky underside and a few drooping roots. Bottom left: continuous warm slate rock floor section with sage lichen trim and ochre/brown face, matching lush or volcanic canyon color grading. Bottom right: shallow suspended weathered rock platform with tapered side edges, pale blue-gray top and craggy underside. All four flat along their top walking surface, different textures across width but no dramatic steps or holes. Rich finely brush-stroked fantasy game painterly finish, crisp silhouettes and soft organic edges, NO visible pixel stair-step, NO outline grid, no characters, no side perspective visible, no text. Transparent PNG.

### 11. 地面圖透明去背

> Extract all four existing painted terrain ribbons from the input and remove absolutely all background and all diffuse glows, matte or shadows outside their natural edges. Deliver original terrain art with perfectly transparent zero-alpha backdrop and empty gutters. Keep the existing 2x2 layout, order, shape, proportions, exact position, organic roots and all visible grass blades. Background alone must be removed. No solid white backdrop, no checkerboard. Transparent PNG.
