$content = Get-Content "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html" -Raw
$matches = [regex]::Matches($content, 'id:\s*(\d+)')
Write-Host "Total ID count in CARDS_DATA: $($matches.Count)"

for ($i = 1; $i -le 5; $i++) {
    $catMatches = [regex]::Matches($content, "category:\s*$i,")
    Write-Host "Catégorie $i : $($catMatches.Count) cartes"
}
