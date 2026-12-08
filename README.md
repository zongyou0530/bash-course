# Bash Course

計算機與實務應用：Bash 程式碼、課程題目與 AI 筆記。

網站：<https://zongyou0530.github.io/bash-course/>

## 技術架構

- React + Vite
- React Bits：FoldText、Shape Waves、Animated List、Option Wheel
- GSAP、vgpu / WebGPU
- GitHub REST API：讀取本 Repository 的課程資料
- Highlight.js：程式碼語法高亮
- Marked + DOMPurify：Markdown 預覽與清理

## 本機開發

```bash
npm install
npm run dev
```

正式建置：

```bash
npm run build
npm run preview
```

## 課程資料

課程檔案仍直接放在 Repository 的資料夾中，網站會讀取 `main`（必要時嘗試 `master`）分支的 Git tree 與 raw 檔案。網站程式本身（`src/`、`public/`、`.github/`）及建置設定不會出現在課程檔案列表。

## GitHub Pages

GitHub Actions 會執行 Vite production build，並將 `dist/` 發布至 GitHub Pages。請在 Repository Settings → Pages → Build and deployment，將 Source 設為 **GitHub Actions**。
