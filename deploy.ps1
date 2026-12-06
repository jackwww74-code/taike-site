<#
.SYNOPSIS
  一鍵將 C:\碩士AI 的網站推送到 GitHub 並自動開啟 GitHub Pages。
.EXAMPLE
  .\deploy.ps1
  .\deploy.ps1 -Message "更新公司電話與輪播圖片"
#>
param(
  [string]$Message = ""
)

$ErrorActionPreference = "Stop"

Write-Host "=== 網站一鍵部署到 GitHub Pages ===" -ForegroundColor Cyan

# 1. 檢查 git 與 gh 是否已安裝
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Error "找不到 git，請先安裝 Git for Windows。"
  exit 1
}
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
  Write-Error "找不到 gh (GitHub CLI)，請先安裝並登入。"
  exit 1
}

# 2. 檢查 GitHub CLI 登入狀態
gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "尚未登入 GitHub CLI，請先執行：gh auth login" -ForegroundColor Yellow
  exit 1
}

# 3. 初始化 Git 倉庫（若尚未初始化）
if (-not (Test-Path ".git")) {
  Write-Host "[1/5] 初始化 Git 倉庫..." -ForegroundColor Green
  git init
  git branch -M main
} else {
  $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
  if ($currentBranch -and $currentBranch -ne "main") {
    git branch -M main
  }
}

# 4. 確認 git user.name / user.email 已設定
$gitName = git config user.name
$gitEmail = git config user.email
if (-not $gitName) {
  $inputName = Read-Host "請輸入 Git 提交者名稱 (例如您的名字或公司名)"
  if ([string]::IsNullOrWhiteSpace($inputName)) { $inputName = "Site Owner" }
  git config user.name $inputName
}
if (-not $gitEmail) {
  $inputEmail = Read-Host "請輸入 Git 提交者 Email (建議填 GitHub 帳號 Email)"
  if ([string]::IsNullOrWhiteSpace($inputEmail)) { $inputEmail = "noreply@users.noreply.github.com" }
  git config user.email $inputEmail
}

# 5. 加入檔案並提交
Write-Host "[2/5] 檢查並提交變更..." -ForegroundColor Green
git add .
$status = git status --porcelain
if ($status) {
  if ([string]::IsNullOrWhiteSpace($Message)) {
    $Message = "Update site ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
  }
  git commit -m $Message
} else {
  Write-Host "目前沒有新的檔案變更，略過 commit。" -ForegroundColor Gray
}

# 6. 檢查遠端 origin 是否已連結，若無則用 gh 自動建立倉庫並推送
$hasOrigin = git remote get-url origin 2>$null
if (-not $hasOrigin) {
  Write-Host "[3/5] 尚未設定 GitHub 遠端倉庫，準備建立新倉庫..." -ForegroundColor Green
  $repoName = Read-Host "請輸入要建立的 GitHub 倉庫名稱 (例如 my-company-site，直接按 Enter 使用 company-site)"
  if ([string]::IsNullOrWhiteSpace($repoName)) {
    $repoName = "company-site"
  }
  # 免費版 GitHub Pages 需使用 public 倉庫
  gh repo create $repoName --public --source=. --remote=origin --push
  if ($LASTEXITCODE -ne 0) {
    Write-Error "建立或推送 GitHub 倉庫失敗，請檢查倉庫名稱是否重複或網路連線。"
    exit 1
  }
} else {
  Write-Host "[3/5] 推送程式碼到 GitHub (main)..." -ForegroundColor Green
  git push -u origin main
  if ($LASTEXITCODE -ne 0) {
    Write-Error "git push 失敗，請確認權限或遠端狀態。"
    exit 1
  }
}

# 7. 自動開啟 GitHub Pages (main 分支根目錄)
Write-Host "[4/5] 檢查並啟用 GitHub Pages..." -ForegroundColor Green
$repoFullName = gh repo view --json nameWithOwner -q ".nameWithOwner" 2>$null
if ($repoFullName) {
  $owner, $repo = $repoFullName.Split("/")
  $pagesCheck = gh api "repos/$repoFullName/pages" 2>$null
  if ($LASTEXITCODE -ne 0) {
    $body = '{"source":{"branch":"main","path":"/"}}'
    $body | gh api -X POST "repos/$repoFullName/pages" --input - *> $null
    if ($LASTEXITCODE -eq 0) {
      Write-Host "已成功自動開啟 GitHub Pages！" -ForegroundColor Green
    } else {
      Write-Host "提示：若 GitHub Pages 尚未啟用，請到 GitHub 倉庫 Settings -> Pages 將 Branch 設為 main / (root)。" -ForegroundColor Yellow
    }
  } else {
    Write-Host "GitHub Pages 已啟用。" -ForegroundColor Gray
  }

  Write-Host "[5/5] 部署完成！" -ForegroundColor Cyan
  Write-Host "GitHub 倉庫：https://github.com/$repoFullName" -ForegroundColor White
  Write-Host "網站公開網址：https://$owner.github.io/$repo/  (首次啟用約需等候 1~2 分鐘生效)" -ForegroundColor Yellow
} else {
  Write-Host "[5/5] 推送完成！請至 GitHub 倉庫設定開啟 Pages。" -ForegroundColor Green
}
