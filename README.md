# 公司形象網站 (RWD + 輪播 + QR Code + 一鍵部署)

## 1. 填入公司資料與圖片
1. 用記事本或 VS Code 打開 `index.html`，找到最下方的 `SITE_CONFIG` 區塊，修改：
   - 公司名稱、標語、數據亮點、服務項目
   - 電話、Email、地址、營業時間、LINE ID 與 LINE 加好友連結
   - QR Code 設定（預設依 `qrCode.link` 自動生成；若要改放 LINE 官方下載的 QR Code 圖檔，可將圖檔放進 `images/` 並填寫 `customImage`）
2. 將輪播照片放進 `images/` 資料夾，預設檔名為：
   - `images/slide1.jpg`
   - `images/slide2.jpg`
   - `images/slide3.jpg`
   （也可在 `SITE_CONFIG.slides` 自由增減或改檔名）

## 2. 本機預覽
直接雙擊 `index.html` 用瀏覽器開啟即可預覽電腦與手機版畫面。

## 3. 一鍵部署到 GitHub Pages
在 `C:\碩士AI` 資料夾打開 PowerShell，執行：

```powershell
.\deploy.ps1
```

- 第一次執行會自動初始化 Git、引導建立公開 GitHub 倉庫並開啟 GitHub Pages。
- 之後每次修改完 `index.html` 或圖片，只要再執行一次 `.\deploy.ps1` 就會自動更新網站！
- 若系統提示不允許執行腳本，可先執行：
  ```powershell
  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
  ```
