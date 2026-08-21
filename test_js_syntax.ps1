$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Extract javascript inside <script>...</script>
if ($content -match '(?s)<script>(.*?)</script>') {
    $jsCode = $matches[1]
    
    # Check braces balancing
    $openBraces = ($jsCode.ToCharArray() | Where-Object { $_ -eq '{' }).Count
    $closeBraces = ($jsCode.ToCharArray() | Where-Object { $_ -eq '}' }).Count
    Write-Host "Open braces: $openBraces, Close braces: $closeBraces"
    
    $openParens = ($jsCode.ToCharArray() | Where-Object { $_ -eq '(' }).Count
    $closeParens = ($jsCode.ToCharArray() | Where-Object { $_ -eq ')' }).Count
    Write-Host "Open parens: $openParens, Close parens: $closeParens"
    
    if ($openBraces -eq $closeBraces -and $openParens -eq $closeParens) {
        Write-Host "SUCCESS: JavaScript brackets & parentheses are perfectly balanced!"
    } else {
        Write-Host "ERROR: Bracket mismatch!"
    }
} else {
    Write-Host "ERROR: <script> not found!"
}
