$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Check DOM elements
$requiredElements = @(
    "id=`"gameOverScreen`"",
    "id=`"endCoupleNames`"",
    "id=`"endRestartGameBtn`"",
    "id=`"endChangeCategoriesBtn`"",
    "id=`"gameProgressFill`"",
    "id=`"currentStepCounter`"",
    "id=`"totalDeckCounter`"",
    "generateGradualSessionDeck",
    "showGameOverScreen",
    "restartNewGame",
    "goToCategoriesFromEnd"
)

$missing = @()
foreach ($el in $requiredElements) {
    if (-not ($content -match [regex]::Escape($el))) {
        $missing += $el
    }
}

if ($missing.Count -eq 0) {
    Write-Host "All required elements and methods found in index.html! (0 missing)"
} else {
    Write-Error "Missing elements: $($missing -join ', ')"
}
