# 楓徑世界

從安全區風鈴村出發，在傳送門前按 ↑，或點畫面右上角出現的「前往」按鈕。每個傳送門都有回程入口。切換區域時保留角色、等級、能力值、HP／MP 與 EXP。

小地圖的金點是玩家，青色方點是傳送門，較亮的矩形是鏡頭範圍。按 M 或「大地圖」可查看 16 個區域和連線，點區域名稱可看建議等級與相鄰地圖。點「飛往」會在選定區域的起點落地，並保留當前角色狀態。查看大地圖時會暫停遊戲。按地圖快捷鍵、Esc 或「關閉」回到遊戲。

| 區域 | 環境 | 遭遇 |
| --- | --- | --- |
| 風鈴村 | 日光聚落 | 安全區 |
| 樹液小徑 | 溪流森林 | 史萊姆、哥布林 |
| 葉語密林 | 古樹與岩拱 | 哥布林、獸人 |
| 水蘆澤 | 水澤與蘆葦 | 史萊姆、蜥蜴人、哥布林 |
| 苔瀑谷 | 瀑布峽谷 | 蜥蜴人、獸人、哈比 |
| 隼鳴山脊 | 高山與遠眺寺院 | 獸人、哈比、骷髏兵 |
| 月望遺跡 | 月下古城 | 骷髏兵、暗黑術士、暗黑騎士 |
| 黑棘堡 | 極光下的荒廢要塞 | 骷髏兵、暗黑騎士、暗黑術士、地獄犬 |
| 赤燼裂谷 | 日落火山 | 地獄犬、獸人、暗黑術士、暗黑騎士 |
| 玄火王冠 | 黑曜石火山頂峰 | 奇美拉、地獄犬、暗黑騎士、暗黑術士、哈比 |
| 爐鐵村 | 山城工坊 | 劍士轉職教官與補給商人 |
| 星燈村 | 水晶觀星城 | 法師轉職教官與補給商人 |
| 杉影村 | 杉木樹屋 | 弓箭手轉職教官與補給商人 |
| 月紋村 | 月下紅楓村 | 標賊轉職教官與補給商人 |
| 紅鐵林 | 鐵木峽谷 | 獸人、暗黑騎士、骷髏兵、地獄犬 |
| 霧石祕窟 | 地下晶霧洞穴 | 蜥蜴人、術士、哈比、騎士、地獄犬、奇美拉 |

## 美術

遊戲中的十張背景與十種怪物素材在 [assets/world](../assets/world/)。使用內建 ImageGen，以使用者附上的怪物圖為造型參考，另繪橫向卷軸用的像素精靈。場景採原創地貌，以遠景、近景和地形的不同捲動速度呈現景深。

v0.5.0 由高解析原圖重新裁切角色與怪物，並使用手繪材質的草地與岩面。新增素材位於 `assets/world/floor_*.png` 與 `assets/world/ledge_*.png`。

<details>
<summary>ImageGen 生成提示</summary>

> Transparent pixel sprite sheet for a 2D side-scrolling fantasy RPG. Use attached local 敵方角色 reference for silhouettes only. Draw FIVE original game-ready right-facing three-quarter poses, standing on a common baseline, arranged as a SINGLE wide horizontal row with large empty gutters and equal fifths. Exact order: leaf-green gelatin slime, olive goblin scout with pointed ears and a chipped bronze dagger, stocky moss-green orc with auburn topknot and a heavy club, little ivory skeleton soldier with an iron buckler and a sword, bulky charcoal knight in a garnet cloak with a broad sword. Fairytale 1990s pixel clusters, dark chunky outlines, small chibi limbs, disciplined color ramps. All five entirely separate and centered in their own cells. REAL fully transparent PNG backdrop, no shadows, no backdrop, no text or borders. Wide aspect ratio.

> Transparent pixel sprite sheet for a 2D side-scrolling fantasy RPG. Use attached local 敵方角色 reference for silhouettes only. Draw FIVE original game-ready right-facing three-quarter poses in ONE wide horizontal row with large empty gutters, equal fifths. Exact order: teal lizard spearman with bronze belly plates, a tawny harpy with broad feathered wings and a small humanoid body, russet hellhound with charcoal mane, a purple hooded dark sorcerer with amber trim and a knotted staff, gold lion-like chimera with eagle wings and a green serpent tail. Fairytale 1990s pixel clusters, dark chunky outlines, small chibi proportions, disciplined color ramps. All five entirely separate and centered in their own cells. REAL fully transparent PNG backdrop, no shadows, no backdrop, no text or borders. Wide aspect ratio.

> Six perfectly aligned edge-to-edge environmental backdrops for an original hand-dithered 2D side-scrolling fantasy platform RPG, as ONE contact sheet, STRICT EXACT TWO COLUMNS × THREE ROWS, no gutters or borders, all six rectangles same size. Each individual tile is a very wide scenic panoramic background with foreground-free middle and bottom, designed behind game platforms. Top left: bright honey and sage woodland village with slate roofs, stone windmill, birch woods and cloud layers. Top right: lush emerald sunlit broadleaf forest with winding brook and rolling hills. Center left: jade and teal reed wetlands with distant waterfalls and ruined bridges. Center right: high violet-blue rocky peaks with a far mountain temple and misty valley. Bottom left: midnight blue Gothic ruins with muted lilac clouds and a soft moon. Bottom right: sunset vermilion volcanic ridges with warm ash haze and dark basalt spires. Rich atmospheric perspective with separate depth bands, intricate graduated PIXEL clusters at a consistent scale, nostalgic fairy-tale warmth. No UI, no labels, no characters, no walkable platforms, no visual references to any specific existing game map. Each image full bleed to exact straight midpoint divisions.

> Four perfectly aligned full-bleed side-scroll fantasy RPG landscape backdrops, ONE exact 2x2 contact sheet, no gutters, every tile equal size, clear straight midpoint edges. A textured hand-dithered pixel-art folktale world, atmospheric depth and detail, environmental background, no characters, terrain UI, text, borders or logos. Top left: hidden ancient moss forest, massive tangled trunks, scattered golden light shafts, amber mushrooms and emerald ferns. Top right: deep canyon with multiple waterfalls under hanging roots, turquoise pools, pale mist, subtle sunbeam. Bottom left: fortified moonlit ruins, crumbling charcoal keep and slate drawbridge, black pines, lilac northern lights. Bottom right: dramatic obsidian royal crater at night, black volcanic crown architecture and jagged blue-black ridges, molten gold and vermilion glow far below. Distinct palettes by tile, atmospheric middle ground for overlaying playable platforms. Landscape aspect ratio.

> Original high-resolution hand-painted fantasy side-scroller environment sprite atlas on TRUE transparent background. Four isolated contiguous wide thin horizontal terrain ribbons, strict two-column and two-row 2x2 grid with ample clear gutters, each ribbon wide 3.4:1. Top left: continuous walkable grassy earth block, emerald moss and sunshine-yellow little grass over deep layered soil and subtly painted round stones. Top right: shallow floating mossy ledge with tapered rocky underside and a few drooping roots. Bottom left: continuous warm slate rock floor section with sage lichen trim and ochre/brown face, matching lush or volcanic canyon color grading. Bottom right: shallow suspended weathered rock platform with tapered side edges, pale blue-gray top and craggy underside. All four flat along their top walking surface, different textures across width but no dramatic steps or holes. Rich finely brush-stroked fantasy game painterly finish, crisp silhouettes and soft organic edges, NO visible pixel stair-step, NO outline grid, no characters, no side perspective visible, no text. Transparent PNG.

> Extract all four existing painted terrain ribbons from the input and remove absolutely all background and all diffuse glows, matte or shadows outside their natural edges. Deliver original terrain art with perfectly transparent zero-alpha backdrop and empty gutters. Keep the existing 2x2 layout, order, shape, proportions, exact position, organic roots and all visible grass blades. Background alone must be removed. No solid white backdrop, no checkerboard. Transparent PNG.

</details>
