$ErrorActionPreference = 'Stop'
$project = 'D:\Farmer_Assistant_App'
$imageDir = Join-Path $project 'assets\images'

if (-not (Test-Path $project)) {
    throw "Project folder not found: $project"
}
New-Item -ItemType Directory -Force -Path $imageDir | Out-Null

# Fresh images for the redesigned Weather, Fertilizer, Reminders, Expenses and Farm screens.
# Each file has its own image; existing Market images are not touched.
$images = @(
    @{ Name = 'weather_farm_landscape.jpg'; Url = 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=1400&auto=format&fit=crop&q=85' },
    @{ Name = 'fertilizer_field.jpg'; Url = 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=1200&auto=format&fit=crop&q=85' },
    @{ Name = 'reminder_irrigation.jpg'; Url = 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=1000&auto=format&fit=crop&q=85' },
    @{ Name = 'reminder_spraying.jpg'; Url = 'https://images.unsplash.com/photo-1592982537447-7440770cbfc9?w=1000&auto=format&fit=crop&q=85' },
    @{ Name = 'reminder_sowing.jpg'; Url = 'https://images.unsplash.com/photo-1499529112087-3cb3b73cec95?w=1000&auto=format&fit=crop&q=85' },
    @{ Name = 'reminder_harvest.jpg'; Url = 'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=1000&auto=format&fit=crop&q=85' },
    @{ Name = 'expenses_farm_banner.jpg'; Url = 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=1400&auto=format&fit=crop&q=85' },
    @{ Name = 'expense_seeds.jpg'; Url = 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=900&auto=format&fit=crop&q=85' },
    @{ Name = 'expense_fertilizer.jpg'; Url = 'https://images.unsplash.com/photo-1495107334309-fcf20504a5ab?w=900&auto=format&fit=crop&q=85' },
    @{ Name = 'expense_machinery.jpg'; Url = 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=900&auto=format&fit=crop&q=85&sat=-15' },
    @{ Name = 'my_farm_banner.jpg'; Url = 'https://images.unsplash.com/photo-1523348837708-15d4a09cfac2?w=1400&auto=format&fit=crop&q=85' },
    @{ Name = 'my_farm_crops.jpg'; Url = 'https://images.unsplash.com/photo-1499529112087-3cb3b73cec95?w=1100&auto=format&fit=crop&q=85&sat=8' }
)

Write-Host "Downloading $($images.Count) fresh farming images..." -ForegroundColor Cyan
$failed = @()
foreach ($item in $images) {
    $destination = Join-Path $imageDir $item.Name
    try {
        Invoke-WebRequest -Uri $item.Url -OutFile $destination -Headers @{ 'User-Agent' = 'Mozilla/5.0' } -TimeoutSec 45
        $file = Get-Item $destination
        if ($file.Length -lt 10000) {
            Remove-Item $destination -Force -ErrorAction SilentlyContinue
            throw 'Downloaded file is too small to be a valid photo.'
        }
        Write-Host ("OK  {0}  ({1:N0} KB)" -f $item.Name, ($file.Length / 1KB)) -ForegroundColor Green
    }
    catch {
        $failed += $item.Name
        Write-Host "FAILED  $($item.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ''
if ($failed.Count -gt 0) {
    Write-Host "Some downloads failed: $($failed -join ', ')" -ForegroundColor Yellow
    Write-Host 'Run this script again after checking your internet connection.' -ForegroundColor Yellow
    exit 1
}

Write-Host 'All fresh images downloaded successfully.' -ForegroundColor Green
Write-Host "Folder: $imageDir" -ForegroundColor Cyan
