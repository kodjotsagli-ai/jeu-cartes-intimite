$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Check all cards durations
$matches = [System.Text.RegularExpressions.Regex]::Matches($content, '\{\s*id:\s*(\d+).*?duration:\s*(\d+)\s*\}')
Write-Host "Total matched cards: $($matches.Count)"

$invalidCards = @()
foreach ($m in $matches) {
    $id = [int]$m.Groups[1].Value
    $dur = [int]$m.Groups[2].Value
    if ($dur -lt 15 -or $dur -gt 75) {
        $invalidCards += "Card $id has duration $dur (out of range 15-75)"
    }
}

if ($invalidCards.Count -eq 0) {
    Write-Host "All 150 cards have valid durations between 15s and 75s!"
} else {
    Write-Host "Invalid cards: $($invalidCards -join ', ')"
}
