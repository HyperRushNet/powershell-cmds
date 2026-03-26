# ----------------------------
# PowerShell Safe Cleanup Script
# Run as Administrator
# ----------------------------

Write-Host "🔹 Start cleanup..." -ForegroundColor Cyan

# Functie om folder cleanup te doen en vrijgekomen ruimte te berekenen
function Clean-Folder($Path) {
    if (Test-Path $Path) {
        $sizeBefore = (Get-ChildItem $Path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Remove-Item "$Path\*" -Recurse -Force -ErrorAction SilentlyContinue
        $sizeAfter = (Get-ChildItem $Path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        $freed = ($sizeBefore - $sizeAfter)/1MB
        return [math]::Round($freed,2)
    }
    return 0
}

$totalFreed = 0

# -----------------------------
# 1️⃣ Temp folders
# -----------------------------
Write-Host "🌀 Cleaning TEMP folders..." -ForegroundColor Yellow
$totalFreed += Clean-Folder "$env:LOCALAPPDATA\Temp"
$totalFreed += Clean-Folder "C:\Windows\Temp"

# -----------------------------
# 2️⃣ Browser caches
# -----------------------------
Write-Host "🌐 Cleaning browser caches..." -ForegroundColor Yellow
$chromeCache = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache"
$totalFreed += Clean-Folder $chromeCache

$edgeCache = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache"
$totalFreed += Clean-Folder $edgeCache

# -----------------------------
# 3️⃣ Package manager caches
# -----------------------------
Write-Host "📦 Cleaning package caches..." -ForegroundColor Yellow
# npm
try {
    $npmFreedBefore = (Get-ChildItem "$env:APPDATA\npm-cache" -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    npm cache clean --force | Out-Null
    $npmFreedAfter = (Get-ChildItem "$env:APPDATA\npm-cache" -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    $totalFreed += [math]::Round(($npmFreedBefore-$npmFreedAfter)/1MB,2)
} catch {}

# pip
try {
    $pipCache = "$env:LOCALAPPDATA\pip\Cache"
    $totalFreed += Clean-Folder $pipCache
} catch {}

# -----------------------------
# 4️⃣ Windows update cache
# -----------------------------
Write-Host "⚙️ Cleaning Windows update cache..." -ForegroundColor Yellow
$wuCache = "C:\Windows\SoftwareDistribution\Download"
$totalFreed += Clean-Folder $wuCache

# -----------------------------
# 5️⃣ Done, tonen hoeveel vrijgekomen
# -----------------------------
Write-Host "✅ Cleanup finished!" -ForegroundColor Green
Write-Host "💾 Total space freed: $totalFreed MB" -ForegroundColor Cyan

Read-Host "Press Enter to exit..."
