# 🎲 幸運抽籤工具 (Lucky Draw)

一個輕量、免後端、單檔即可執行的幸運抽籤網頁工具（支援 GitHub Pages 與本機啟動）。

## 功能特色
- **名單抽籤與數字區間**：支援自訂候選名單與數字區間抽籤。
- **逐項管理與批次貼上**：可單筆快速新增、修改名稱、調整權重份數（`+` / `-`）、刪除項目，或切換成批次文字框貼上名單。
- **兩種抽籤動畫**：支援「滾動卡片」（可一次抽多位）與「幸運轉盤」。
- **公平隨機抽樣**：使用瀏覽器 `crypto.getRandomValues()`，支援「不重複抽取（抽後移出池子）」與「自動去重」。
- **紀錄與分享**：內建中獎紀錄、複製結果、匯出 CSV、`localStorage` 自動存檔、自訂範本與網址 `#data=...` 分享。

## 使用方式
1. 直接開啟 `index.html`，或透過 GitHub Pages 線上開啟。
2. Windows 本機啟動本機伺服器（需 PowerShell）：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\server.ps1 -Port 8765
   ```
   接著瀏覽 `http://localhost:8765/`。
