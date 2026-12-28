# 鋤DEE魔法守城 · Godot PC 0.7.0-pc16a

[PC16a 增幅置中修正](../design/0.7.0-pc16a.md) · [PC16 守城賞金與增幅](../design/0.7.0-pc16.md) · [PC15 守城手札與合奏](../design/0.7.0-pc15.md) · [PC14 穹頂與龍紋](../design/0.7.0-pc14.md) · [PC13 紫夜牌陣與城門刻印](../design/0.7.0-pc13.md) · [PC12b 裝備鍛造與主畫面](../design/0.7.0-pc12b.md) · [PC12a 星軌牌庫與命運牌坊](../design/0.7.0-pc12.md) · [PC11 裂隙商會與雙王](../design/0.7.0-pc11.md) · [玩家操作及金庫匯入方法](PLAY.txt) · [PC8 風暴攔截與強牌對照](../design/0.7.0-pc8.md) · [PC7a 凜冬天幕](../design/0.7.0-pc7a.md) · [PC7 手牌、地圖炮及實測](../design/0.7.0-pc7.md) · [PC6 規則及實測](../design/0.7.0-pc6.md) · [PC5 變動及實測](../design/0.7.0-pc5.md) · [PC4 動作及操作](../design/0.7.0-pc4.md) · [PC3 畫面及實測](../design/0.7.0-pc3.md) · [PC2 畫面及實測](../design/0.7.0-pc2.md) · [PC1 原版對照](../design/0.7.0-pc.md) · [保留的網頁版](https://akito315.github.io/newmagicdee/)

遊戲入口是 `project.godot` 和 `fortress.tscn`。此目錄為獨立的 Godot 4 專案。外層的 0.6h 網頁遊戲不會進入 PCK。程式使用 GDScript，渲染用 Godot Compatibility、CanvasItem 與一個透明的 3D SubViewport。桌面版不需要 Node、瀏覽器、QuickJS 或其他戰鬥程序。選擇觀看舊示範影片時才會由系統開啟離線 MP4。

## 從原始碼執行

使用 Godot 4.7.2 stable 標準版、Python 3、FFmpeg（含 libtheora）、FontTools、Noto Sans CJK Bold TTC 與 Noto Serif CJK Bold TTC。以下從倉庫根目錄執行。Windows 開發環境可複製素材目錄代替建立連結，字體必須使用含繁體中文的 TTC，字面索引為 3。

```sh
mkdir -p native/dist
touch native/dist/.gdignore
ln -s ../../assets native/dist/assets
cp native/soundtrack.json native/dist/audio.json
python3 native/prepare_media.py
python3 native/font.py /usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc /usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc
godot --path native
```

`dist/.gdignore` 讓 Godot 跳過外置素材匯入。新增介面字時需更新字體子集。開發時由 res://dist 讀取素材，發行版改由執行檔旁的 dist 讀取。圖集格數及素材清單變更時同步修改 package_pc.py。不要將測試用的存檔或素材連結打進 ZIP。

## 驗證

下列為開發工具，僅限作者另行指定測試時使用。PC14 未執行這些測試。

```sh
godot --headless --path native --script res://parity.gd
godot --headless --path native --script res://verify.gd
godot --headless --path native --script "$PWD/tests/pc3-ingress.gd"
godot --path native --fixed-fps 60 --resolution 1920x1080 --script "$PWD/tests/pc3-render.gd" -- --native-test
godot --path native --fixed-fps 60 -- --native-test
godot --path native --fixed-fps 60 -- --native-test --bench
godot --path native --fixed-fps 60 -- --native-test --encounters
godot --path native --resolution 2520x1080 --fixed-fps 60 -- --native-test --layout
godot --path native --resolution 2048x858 --fixed-fps 60 -- --native-test --gallery
```

第一項將瀏覽器 0.6h 實際輸出與 Godot 原生資料及函式對照。基準檔見外層 tests/0.6h-parity.json，不進入成品。第二項使用記憶體測試局及兩個獨立檔案寫入者，另可加 `-- --short` 只測金庫、增幅、裝備、商店、轉章及地形。第三項會自動測試選單及四角色。第四項每個負荷取 120 個顯示更新，以實際經過時間計算。第五項在戰場切換後兩章的敵方施法，第六項檢測 9、13 張手牌與邊界。最後一項在測試局切換兩款主圖、六章與血魔數值，輸出靜態截圖至 user://。另可在 Godot 參數加入 `--main-pack` 和匯出的 PCK 絕對路徑再驗證。請同時檢查日誌中有沒有腳本錯誤。測試模式與作者在設定開啟的試玩模式分開。

`deal.gd` 依餘牌及導流器計數，背景工作只讀取牌組遮罩，不使用戰鬥亂數。用下列指令測試四級上限、重洗、同花順脈衝、擊退、存讀及守門時間。測試用的 pc6.gd 沿用同資料夾的 pc5.gd 輔助函式。

```sh
godot --headless --path native --script "$PWD/tests/pc6.gd" -- --native-test
godot --headless --path native --script "$PWD/tests/pc6-deal.gd" -- --native-test
```

PC5 額外執行以下檢查。發行 PCK 生成後，用同一份遊戲資料再跑遠距同花、沙漏、架塔及群怪間距。

```sh
node tests/vault-upgrade.cjs
godot --headless --path native --script "$PWD/tests/pc5.gd" -- --native-test
godot --headless --path native --main-pack "$PWD/native/dist/CastleMagic.pck" --script "$PWD/tests/pc5.gd" -- --native-test
```

PC7 增加三組可重現的測試。`pc7.gd` 逐一比較牌組索引和正式施法判定，覆核同花順保護、清彈、提前洗牌、建議牌型和舊局土系傷害。`pc7-input.gd` 量度首次操作，可同一腳本配 PC6 和 PC7 的 PCK 比較。`pc7-rate.gd` 固定種子連續抽 12,000 手，能組到強牌即作打出強牌計算，並逐手核對 52 張牌的身份。

```sh
godot --headless --path native --script "$PWD/tests/pc7.gd" -- --native-test
godot --headless --path native --script "$PWD/tests/pc7-input.gd" -- --native-test
godot --headless --path native --script "$PWD/tests/pc7-rate.gd" -- --native-test
```

PC12a 的 tests/pc12a.gd 驗證九類封包略過、連續獎勵、已付費選擇與回魔。PC12 測試可按下方指令分別使用 tests/pc12.gd 和 tests/pc12-controls.gd。前者覆蓋抽牌、商店和首領，後者走實際鍵盤事件、暫停及恢復流程。

PC11 測試涵蓋 54 張實體牌、兩組鍵盤選位、手牌擴充限制、封包抽取及交易存檔、三類攻城彈。入口檢查同時約束六章地形及裂縫下方的落腳點。

```sh
godot --headless --path native --main-pack "$PWD/native/dist/CastleMagic.pck" --script "$PWD/tests/pc11.gd" -- --native-test
```

PC8 沿用 PC7 抽牌樣本，新增風暴連擊、最後一箭、護場、導流、半步恢復與收尾建議測試。可用匯出包重跑。

```sh
godot --headless --path native --main-pack "$PWD/native/dist/CastleMagic.pck" --script "$PWD/tests/pc8.gd" -- --native-test
```

## Windows x86-64 發行

使用 [Godot 4.7.2 官方匯出範本](https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz) 中的 `templates/windows_release_x86_64.exe`。先按上面準備 dist，將範本解壓至專案以外的資料夾，再執行以下命令。最後一個參數須為未使用的檔名。

```sh
godot --headless --path native --export-pack "Windows Desktop" "$PWD/native/dist/CastleMagic.pck"
python3 native/package_pc.py /path/to/templates/windows_release_x86_64.exe native/licenses CastleMagic-Windows.zip
```

範本 SHA-256 為 `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`。封裝工具檢查此值、素材白名單、授權文件、CRC 及檔案類型。Windows 執行檔與 PCK 使用相同檔名前綴。試玩版未簽署。

## 模組

- `defense.gd` 由 0.6h 的規則在開發時經語法樹移轉，再針對 Godot 修正數字、集合、回呼及存檔。保留原函式名並加 v_ 前綴，part_ 為局部回呼。沒有執行期轉譯。移植後要逐項對照兩邊的後續改動。
- `battle_types.gd` 處理集合、目標身分及數值。每次 v_tick 收取輸入，交回當幀狀態。v_pack 和 v_unpack 以索引保存同一物件被多次指向的關係。
- `combat.gd` 管理玩家、試玩兩組本機存檔。先寫入 .next 並讀回核對，輪替上一份為 .old。另行檢查已載入的檔案是否被其他視窗更新。這項檢查無法代替系統級檔案鎖。
- `fortress.gd` 處理輸入、選單流程、資源預讀和顯示設定。`world.gd`、`effects.gd`、`facets.gd`、`front.gd`、`hud.gd` 依序處理地面、法術、碎片、敵彈與瞄準、界面。`painter.gd` 提供共用圖集和角色動作。sanctuary.gd 提供桌面介面素材、字體及佈局元件，court.gd 管理主畫面構圖與派牌。
- `score.gd` 使用既有音訊及 `soundtrack.json` 的時間標記。Godot 和 Noto 授權見 licenses，既有語音來源和製作說明見倉庫 design 及發行包 licenses。

- `flight.gd` 共用飛行圖格、翼部動作及墜落時間軸。`spell_layer.gd` 管理高負載時的法術合成。兩個 PC3 測試留在開發專案以外，後者須有圖形輸出。


## PC4 新增測試

從倉庫根目錄執行。動作測試需圖形輸出，按 1280 × 720 取樣。每格只計算圖像雜湊，另存一張全員靜圖供覆核。

```sh
godot --headless --path native --script "$PWD/tests/pc4-combat.gd" -- --native-test
godot --path native --resolution 1280x720 --fixed-fps 60 --script "$PWD/tests/pc4-motion.gd" -- --native-test
```
