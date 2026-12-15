# 鋤DEE魔法守城　0.7.0-pc7a 凜冬天幕

[下載及說明](https://github.com/akito315/newmagicdee/releases/tag/v0.7.0-pc7a) · [七項改動及實測](https://github.com/akito315/newmagicdee/blob/v0.7.0-pc7a/design/0.7.0-pc7.md)

水系同花順更名，保留內部 frost 識別和已儲存進度。圖鑑、選牌、出手及持續法術倒數同步。普通同花和其他屬性名稱不變。

| 水系牌型 | 名稱 | MP | 秒數 | 基礎傷害 | 地面減速 |
| --- | --- | ---: | ---: | --- | ---: |
| 同花 | 暴風雪 | 3 | 5 | 每秒 3，合計 15 | 50% |
| 同花順 | 凜冬天幕 | 5 | 10 | 每秒 6，合計 60 | 50% |

兩者均免增幅。凜冬天幕持續時再用暴風雪，清彈及追加普通首擊一次，保留凜冬天幕的強度和原到期時間。

與 PC7 比較，遊戲邏輯檔僅修改顯示字串。已重建中文字體，複驗匯出包的圖鑑、預覽、戰場狀態、逐擊傷害、清彈、舊局及金庫。七項改動的效能量度和抽牌樣本來自 PC7。尚未在 Windows 實機量度幀率、試聽音訊或測試實體手柄。

PC6 或 PC7 可直接覆蓋更新。新安裝毋須再套用更新包。備份合集另附兩條既有教學片。解壓合集後，將 CastleMagic-Windows.zip 解壓至同一位置，合併 CastleMagic 資料夾，再執行 CastleMagic.exe。

| 檔案 | 位元組 | SHA-256 |
| --- | ---: | --- |
| CastleMagic-Windows.zip | 101504104 | `aaa27e0ca0e371aac4b5df1aa1a780ed094b0003ef8e5a0f37daecf8bc1a87bd` |
| update.zip | 1117355 | `2a2064dadd7c4f223b13eb5e940148e86837a79e287eddf0bfd0dc077bea8a6d` |
