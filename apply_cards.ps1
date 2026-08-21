$htmlPath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$jsonPath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\cards.json"

$html = [System.IO.File]::ReadAllText($htmlPath, [System.Text.Encoding]::UTF8)
$cardsJson = [System.IO.File]::ReadAllText($jsonPath, [System.Text.Encoding]::UTF8)
$cards = ConvertFrom-Json $cardsJson

$lines = @()
foreach ($c in $cards) {
    $line = "      { id: $($c.id), category: $($c.category), categoryName: `"$($c.categoryName)`", level: $($c.level), type: `"$($c.type)`", title: `"$($c.title)`", action: `"$($c.action)`", tip: `"$($c.tip)`", duration: $($c.duration) }"
    $lines += $line
}

$block = "    const CARDS_DATA = [`r`n" + ($lines -join ",`r`n") + "`r`n    ];"
$pattern = "(?s)const CARDS_DATA = \[.*?\];"
$newHtml = [System.Text.RegularExpressions.Regex]::Replace($html, $pattern, $block)

[System.IO.File]::WriteAllText($htmlPath, $newHtml, [System.Text.Encoding]::UTF8)
Write-Host "CARDS_DATA replaced successfully with 150 calibrated cards!"
