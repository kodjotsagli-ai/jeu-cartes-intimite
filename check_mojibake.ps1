$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Check for suspicious mojibake patterns: Ã, â, ðŸ, etc.
$lines = $content -split "`r?`n"
$found = @()
for ($i = 0; $i -lt $lines.Length; $i++) {
    $line = $lines[$i]
    if ($line -match 'Ã|â™|âœ|ðŸ|â ±|â ¸|â °|â–') {
        $found += "Line $($i+1): $line"
    }
}

if ($found.Count -eq 0) {
    Write-Host "CLEAN! 0 mojibake characters found in index.html!"
} else {
    Write-Host "Found $($found.Count) suspicious lines:"
    $found | Select-Object -First 20 | ForEach-Object { Write-Host $_ }
}
