$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Remplacement propre du bloc gameOverScreen avec encodage UTF8 pur
$cleanGameOverHtml = @'
    </div>
  </div>

  <!-- ==========================================================================
       SCREEN 4 : GAME OVER / APOTHÉOSE SCREEN
       ========================================================================== -->
  <div id="gameOverScreen" class="screen-view">
    <div class="game-over-container">
      <div class="game-over-emblem">
        <svg width="42" height="42" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"/>
        </svg>
      </div>

      <div class="game-over-badge">✨ Apothéose du Voyage ✨</div>
      
      <h1 class="game-over-title">Félicitations !</h1>
      <p class="game-over-subtitle">
        <strong id="endCoupleNames" style="color: var(--color-gold);">Jean & Jeanne</strong>, vous avez complété vos <strong style="color: #fff;">10 défis intimes</strong> avec succès.
      </p>

      <div class="game-over-card">
        <div class="game-over-recap-header">
          <span>💫 Récapitulatif de votre complicité</span>
        </div>
        <div class="game-over-stats-grid">
          <div class="game-over-stat-box">
            <span class="stat-num">10</span>
            <span class="stat-label">Cartes Jouées</span>
          </div>
          <div class="game-over-stat-box">
            <span class="stat-num">100%</span>
            <span class="stat-label">Graduation Réussie</span>
          </div>
          <div class="game-over-stat-box">
            <span class="stat-num">🔥</span>
            <span class="stat-label">Intimité Maximale</span>
          </div>
        </div>
        <p class="game-over-closing-text">
          De la tendresse des premiers regards jusqu'à l'ardeur de l'apothéose, vous avez intensifié votre lien unique. La suite de votre nuit d'amour vous appartient...
        </p>
      </div>

      <div class="game-over-actions">
        <button id="endRestartGameBtn" class="main-draw-card-btn glow-btn" style="width:100%;">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
            <polyline points="1 4 1 10 7 10"></polyline>
            <polyline points="23 20 23 14 17 14"></polyline>
            <path d="M20.49 9A9 9 0 0 0 5.64 5.64L1 10m22 4l-4.64 4.36A9 9 0 0 1 3.51 15"></path>
          </svg>
          <span>Lancer une nouvelle partie (10 cartes)</span>
        </button>

        <button id="endChangeCategoriesBtn" class="btn-secondary-outline">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="3"></circle>
            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
          </svg>
          <span>Changer de catégories</span>
        </button>
      </div>
    </div>
  </div>
'@

$pattern = '(?s)\s*</div>\s*</div>\s*</div>\s*<!-- ==========================================================================\s*SCREEN 4 : GAME OVER.*?<!-- Floating Action Timer Widget -->'
$replacement = "`r`n`r`n$cleanGameOverHtml`r`n`r`n  <!-- Floating Action Timer Widget -->"

$content = [System.Text.RegularExpressions.Regex]::Replace($content, $pattern, $replacement)

[System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::UTF8)
Write-Host "Cleaned up gameOverScreen with pristine UTF-8 and structure!"
