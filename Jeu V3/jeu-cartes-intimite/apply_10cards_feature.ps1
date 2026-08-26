$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# 1. Ajout des styles CSS pour la barre de progression 10 cartes et l'écran de fin de partie
$cssToAdd = @"
    /* Game Progress Bar (10 steps) */
    .game-progress-bar-wrap {
      width: 100%;
      margin: 0.2rem 0 0.85rem 0;
      display: flex;
      flex-direction: column;
      gap: 0.35rem;
    }

    .game-progress-track {
      width: 100%;
      height: 6px;
      background: rgba(255, 255, 255, 0.1);
      border-radius: 100px;
      overflow: hidden;
      position: relative;
    }

    .game-progress-fill {
      height: 100%;
      width: 10%;
      background: linear-gradient(90deg, #f43f5e 0%, #f59e0b 50%, #a855f7 100%);
      border-radius: 100px;
      box-shadow: 0 0 10px rgba(244, 63, 94, 0.7);
      transition: width 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    }

    .game-step-badge {
      display: inline-flex;
      align-items: center;
      gap: 0.25rem;
      font-size: 0.82rem;
      font-weight: 700;
      color: var(--color-gold);
    }

    /* Screen 4 : Game Over / Apothéose */
    .game-over-container {
      width: 100%;
      max-width: 440px;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      padding: 1.5rem 1.25rem 2.5rem;
      animation: fadeIn 0.5s ease-out;
    }

    .game-over-emblem {
      width: 76px;
      height: 76px;
      border-radius: 50%;
      background: radial-gradient(circle, rgba(245, 158, 11, 0.35) 0%, rgba(225, 29, 72, 0.2) 70%, transparent 100%);
      border: 2px solid var(--color-gold);
      display: flex;
      align-items: center;
      justify-content: center;
      color: var(--color-gold);
      margin-bottom: 1rem;
      box-shadow: 0 0 35px rgba(245, 158, 11, 0.45);
      animation: pulseGlow 2.5s infinite ease-in-out;
    }

    .game-over-badge {
      font-size: 0.78rem;
      font-weight: 800;
      letter-spacing: 0.08em;
      text-transform: uppercase;
      color: var(--color-gold);
      padding: 0.35rem 0.9rem;
      background: rgba(234, 179, 8, 0.12);
      border: 1px solid var(--border-gold);
      border-radius: 100px;
      margin-bottom: 0.75rem;
    }

    .game-over-title {
      font-family: var(--font-display);
      font-size: 2.1rem;
      font-weight: 800;
      color: #fff;
      margin-bottom: 0.4rem;
      text-shadow: 0 2px 15px rgba(0, 0, 0, 0.6);
    }

    .game-over-subtitle {
      font-size: 0.92rem;
      color: var(--text-muted);
      line-height: 1.5;
      margin-bottom: 1.5rem;
    }

    .game-over-card {
      width: 100%;
      background: rgba(24, 13, 29, 0.82);
      backdrop-filter: blur(16px);
      border: 1px solid var(--border-subtle);
      border-radius: var(--radius-lg);
      padding: 1.4rem;
      margin-bottom: 1.75rem;
      box-shadow: 0 15px 40px rgba(0, 0, 0, 0.6);
      text-align: center;
    }

    .game-over-recap-header {
      font-size: 0.88rem;
      font-weight: 700;
      color: var(--color-gold-light);
      margin-bottom: 1.1rem;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 0.5rem;
    }

    .game-over-stats-grid {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 0.6rem;
      margin-bottom: 1.1rem;
    }

    .game-over-stat-box {
      background: rgba(0, 0, 0, 0.45);
      border: 1px solid rgba(255, 255, 255, 0.08);
      border-radius: var(--radius-md);
      padding: 0.75rem 0.4rem;
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 0.2rem;
    }

    .game-over-stat-box .stat-num {
      font-size: 1.25rem;
      font-weight: 800;
      color: #fff;
    }

    .game-over-stat-box .stat-label {
      font-size: 0.65rem;
      color: var(--text-muted);
      font-weight: 600;
    }

    .game-over-closing-text {
      font-size: 0.82rem;
      color: rgba(255, 255, 255, 0.85);
      line-height: 1.5;
      font-style: italic;
    }

    .game-over-actions {
      width: 100%;
      display: flex;
      flex-direction: column;
      gap: 0.85rem;
    }

    .glow-btn {
      box-shadow: 0 8px 30px rgba(245, 158, 11, 0.45);
      animation: floatBtn 3s infinite ease-in-out;
    }

    @keyframes floatBtn {
      0%, 100% { transform: translateY(0); }
      50% { transform: translateY(-3px); }
    }

    .btn-secondary-outline {
      background: rgba(24, 13, 29, 0.6);
      border: 1px solid rgba(255, 255, 255, 0.2);
      color: var(--text-muted);
      padding: 0.85rem 1.5rem;
      border-radius: 100px;
      font-size: 0.92rem;
      font-weight: 700;
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 0.5rem;
      transition: all 0.2s ease;
    }

    .btn-secondary-outline:hover {
      border-color: var(--color-gold);
      color: #fff;
      background: rgba(234, 179, 8, 0.1);
    }
"@

# Insertion du CSS avant </style>
$content = $content -replace '(\s*)(</style>)', "`r`n$cssToAdd`r`n`$1`$2"

# 2. Mise à jour de la top bar dans #gameScreen avec la barre de progression 10 étapes
$oldTopBar = '<div class="top-deck-count">\s*<span>Cartes : <strong id="remainingCounter" style="color:#fff;">150</strong>/<span id="totalDeckCounter">150</span></span>\s*</div>'
$newTopBar = @'
<div class="top-deck-count">
          <span class="game-step-badge">Carte <strong id="currentStepCounter" style="color:#fff;">1</strong> / <span id="totalDeckCounter">10</span></span>
        </div>
      </div>

      <!-- Progression graduelle (10 étapes lumineuses) -->
      <div class="game-progress-bar-wrap">
        <div class="game-progress-track">
          <div class="game-progress-fill" id="gameProgressFill" style="width: 10%;"></div>
        </div>
'@
$content = [System.Text.RegularExpressions.Regex]::Replace($content, $oldTopBar, $newTopBar)

# 3. Ajout de SCREEN 4 : #gameOverScreen après #gameScreen
$gameOverHtml = @'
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

$content = $content -replace '(\s*)(</div>\s*</div>\s*<!-- Floating Action Timer Widget -->)', "`$1</div>`$1</div>`r`n`r`n$gameOverHtml`r`n`r`n`$1<!-- Floating Action Timer Widget -->"

# 4. Remplacement de la classe IntimacyGameApp pour gérer la logique des 10 cartes graduelles
$oldClassPattern = "(?s)class IntimacyGameApp \{.*?\n    \}"
$newClassCode = @'
class IntimacyGameApp {
      constructor() {
        // Screens
        this.welcomeScreen = document.getElementById('welcomeScreen');
        this.categorySelectScreen = document.getElementById('categorySelectScreen');
        this.gameScreen = document.getElementById('gameScreen');
        this.gameOverScreen = document.getElementById('gameOverScreen');
        this.whoStartsModal = document.getElementById('whoStartsModal');
        this.rouletteName = document.getElementById('rouletteName');
        this.rouletteStatus = document.getElementById('rouletteStatus');
        this.confirmStartBtn = document.getElementById('confirmStartBtn');

        // Form Elements
        this.player1Input = document.getElementById('player1Input');
        this.player2Input = document.getElementById('player2Input');
        this.goToCategoriesBtn = document.getElementById('goToCategoriesBtn');
        this.backToNamesBtn = document.getElementById('backToNamesBtn');
        this.launchGameFromCategoriesBtn = document.getElementById('launchGameFromCategoriesBtn');
        this.toggleAllCategoriesBtn = document.getElementById('toggleAllCategoriesBtn');
        this.selectedCardsTotal = document.getElementById('selectedCardsTotal');
        this.launchBtnLabel = document.getElementById('launchBtnLabel');
        this.coupleNamesBanner = document.getElementById('coupleNamesBanner');

        // Game Over Elements
        this.endCoupleNames = document.getElementById('endCoupleNames');
        this.endRestartGameBtn = document.getElementById('endRestartGameBtn');
        this.endChangeCategoriesBtn = document.getElementById('endChangeCategoriesBtn');

        // Progress Elements
        this.gameProgressFill = document.getElementById('gameProgressFill');
        this.currentStepCounter = document.getElementById('currentStepCounter');
        this.totalDeckCounter = document.getElementById('totalDeckCounter');

        // Selected Categories Set (1, 2, 3, 4, 5)
        this.selectedCategories = new Set([1, 2, 3, 4, 5]);

        // Players State
        this.player1 = "Jean";
        this.player2 = "Jeanne";
        this.activePlayer = "Jean";
        this.activePlayerName = document.getElementById('activePlayerName');
        this.turnIndicatorBadge = document.getElementById('turnIndicatorBadge');

        // Game Deck & Session State (10 cards)
        this.sessionDeck = [];
        this.currentCardIndex = 0;
        this.totalSessionCards = 10;
        this.isSessionFinished = false;
        this.favoriteCards = JSON.parse(localStorage.getItem('intimacy_favorites') || '[]');
        this.currentCard = null;
        this.isFlipped = false;
        
        // Timer
        this.timerInterval = null;
        this.timerSecondsLeft = 0;
        this.timerTotalSeconds = 0;
        this.timerIsRunning = false;

        this.initDOM();
        this.initEvents();
        this.checkSavedSession();
        this.updateCategoryCardsUI();
      }

      initDOM() {
        this.cardFlipper = document.getElementById('cardFlipper');
        this.cardContainer = document.getElementById('cardContainer');
        this.cardCategoryName = document.getElementById('cardCategoryName');
        this.catBulletDot = document.getElementById('catBulletDot');
        this.cardNumberTag = document.getElementById('cardNumberTag');
        this.cardFavBtn = document.getElementById('cardFavBtn');
        this.cardActionText = document.getElementById('cardActionText');
        this.cardStartActionBtn = document.getElementById('cardStartActionBtn');
        this.cardActionBtnLabel = document.getElementById('cardActionBtnLabel');
        this.cardIntensityHearts = document.getElementById('cardIntensityHearts');
        this.cardDurationBadge = document.getElementById('cardDurationBadge');
        this.cardDurationText = document.getElementById('cardDurationText');

        this.bottomBackBtn = document.getElementById('bottomBackBtn');
        this.bottomDrawCardBtn = document.getElementById('bottomDrawCardBtn');
        this.bottomDrawBtnText = document.getElementById('bottomDrawBtnText');
        this.bottomTimerBtn = document.getElementById('bottomTimerBtn');

        this.timerWidget = document.getElementById('timerWidget');
        this.timerTimeText = document.getElementById('timerTimeText');
        this.timerProgressRing = document.getElementById('timerProgressRing');
        this.timerPlayPauseBtn = document.getElementById('timerPlayPauseBtn');
        this.timerPlayIcon = document.getElementById('timerPlayIcon');
        this.timerPauseIcon = document.getElementById('timerPauseIcon');
        this.timerCloseBtn = document.getElementById('timerCloseBtn');

        this.toast = document.getElementById('toast');
      }

      checkSavedSession() {
        const savedP1 = localStorage.getItem('intimacy_player1');
        const savedP2 = localStorage.getItem('intimacy_player2');

        if (savedP1) this.player1Input.value = savedP1;
        if (savedP2) this.player2Input.value = savedP2;
      }

      initEvents() {
        // Welcome -> Categories
        this.goToCategoriesBtn.addEventListener('click', () => {
          this.player1 = this.player1Input.value.trim() || "Partenaire 1";
          this.player2 = this.player2Input.value.trim() || "Partenaire 2";
          localStorage.setItem('intimacy_player1', this.player1);
          localStorage.setItem('intimacy_player2', this.player2);
          this.coupleNamesBanner.textContent = `${this.player1} & ${this.player2}`;
          this.showCategorySelectScreen();
        });

        this.backToNamesBtn.addEventListener('click', () => this.showWelcomeScreen());

        document.querySelectorAll('.vertical-cat-card').forEach(card => {
          card.addEventListener('click', (e) => {
            if (e.target.closest('.btn-only-this')) return;
            const catId = parseInt(card.dataset.catId, 10);
            this.toggleCategory(catId);
          });
        });

        document.querySelectorAll('.btn-only-this').forEach(btn => {
          btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const catId = parseInt(btn.dataset.onlyCat, 10);
            this.selectOnlyCategory(catId);
          });
        });

        this.toggleAllCategoriesBtn.addEventListener('click', () => {
          if (this.selectedCategories.size === 5) {
            this.selectedCategories.clear();
            this.selectedCategories.add(1);
          } else {
            this.selectedCategories = new Set([1, 2, 3, 4, 5]);
          }
          this.updateCategoryCardsUI();
        });

        this.launchGameFromCategoriesBtn.addEventListener('click', () => {
          if (this.selectedCategories.size === 0) {
            this.showToast("Veuillez sélectionner au moins une catégorie !");
            return;
          }
          this.startRoulette();
        });

        this.confirmStartBtn.addEventListener('click', () => {
          this.whoStartsModal.classList.remove('show');
          this.showGameScreen();
        });

        this.bottomBackBtn.addEventListener('click', () => {
          this.closeTimer();
          this.showCategorySelectScreen();
        });

        this.bottomDrawCardBtn.addEventListener('click', () => this.drawCard());

        this.bottomTimerBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          const duration = (this.currentCard && this.currentCard.duration) ? this.currentCard.duration : 45;
          this.startTimer(duration);
        });

        // Clic sur la carte : Ne retourne vers le dos que si on est sur le dos pour tirer une carte
        this.cardContainer.addEventListener('click', (e) => {
          if (e.target.closest('#cardFavBtn') || e.target.closest('#cardStartActionBtn')) {
            return;
          }
          if (!this.isFlipped) {
            this.drawCard();
          }
        });

        this.cardStartActionBtn.addEventListener('click', (e) => {
          e.preventDefault();
          e.stopPropagation();
          e.stopImmediatePropagation();

          if (this.timerIsRunning) {
            this.toggleTimerPause();
            return;
          }

          const duration = (this.currentCard && this.currentCard.duration) ? this.currentCard.duration : 45;
          this.startTimer(duration);
        });

        this.cardFavBtn.addEventListener('click', (e) => {
          e.preventDefault();
          e.stopPropagation();
          e.stopImmediatePropagation();
          this.toggleFavoriteCurrentCard();
        });

        this.turnIndicatorBadge.addEventListener('click', () => this.switchPlayerTurn());

        this.timerPlayPauseBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          this.toggleTimerPause();
        });
        this.timerCloseBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          this.closeTimer();
        });

        // Game Over Buttons
        if (this.endRestartGameBtn) {
          this.endRestartGameBtn.addEventListener('click', () => this.restartNewGame());
        }
        if (this.endChangeCategoriesBtn) {
          this.endChangeCategoriesBtn.addEventListener('click', () => this.goToCategoriesFromEnd());
        }

        window.addEventListener('keydown', (e) => {
          if (e.target.tagName === 'INPUT' || e.target.tagName === 'SELECT') return;
          if (this.gameScreen.classList.contains('active')) {
            if (e.code === 'Space') {
              e.preventDefault();
              this.drawCard();
            } else if (e.key === 'f' || e.key === 'F') {
              this.toggleFlip();
            }
          }
          if (e.key === 'Escape') {
            this.closeTimer();
          }
        });
      }

      toggleCategory(catId) {
        if (this.selectedCategories.has(catId)) {
          if (this.selectedCategories.size === 1) {
            this.showToast("Gardez au moins une catégorie sélectionnée !");
            return;
          }
          this.selectedCategories.delete(catId);
        } else {
          this.selectedCategories.add(catId);
        }
        this.updateCategoryCardsUI();
      }

      selectOnlyCategory(catId) {
        this.selectedCategories = new Set([catId]);
        this.updateCategoryCardsUI();
        this.showToast("Catégorie unique sélectionnée !");
      }

      updateCategoryCardsUI() {
        document.querySelectorAll('.vertical-cat-card').forEach(card => {
          const catId = parseInt(card.dataset.catId, 10);
          const isSelected = this.selectedCategories.has(catId);
          card.classList.toggle('unchecked', !isSelected);
        });

        const selectedCount = this.selectedCategories.size;
        let desc = selectedCount === 1 ? "10 cartes graduées dans cette catégorie" : `${selectedCount} catégories (${selectedCount * 2} à 10 cartes graduelles)`;
        if (selectedCount === 5) desc = "10 cartes graduelles (2 par catégorie)";

        this.selectedCardsTotal.textContent = desc;
        this.launchBtnLabel.textContent = "Lancer la partie (10 cartes graduelles)";
        this.toggleAllCategoriesBtn.textContent = this.selectedCategories.size === 5 ? "Tout désélectionner" : "Tout sélectionner";
      }

      /**
       * Génère un deck de 10 cartes strictement graduelles
       */
      generateGradualSessionDeck(selectedCatSet) {
        const sortedCats = Array.from(selectedCatSet).sort((a, b) => a - b);
        let session = [];

        // Helper pour piocher N cartes aléatoires sans doublon
        const pickRandom = (arr, n) => {
          const copy = [...arr];
          for (let i = copy.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [copy[i], copy[j]] = [copy[j], copy[i]];
          }
          return copy.slice(0, n);
        };

        if (sortedCats.length === 5) {
          // Cas 1 : Les 5 catégories (2 cartes par catégorie du niveau 1 au niveau 5)
          for (const catId of sortedCats) {
            const pool = CARDS_DATA.filter(c => c.category === catId);
            const picked = pickRandom(pool, 2).sort((a, b) => a.duration - b.duration);
            session.push(...picked);
          }
        } else if (sortedCats.length === 1) {
          // Cas 2 : Une seule catégorie (10 cartes de cette catégorie ordonnées graduellement)
          const catId = sortedCats[0];
          const pool = CARDS_DATA.filter(c => c.category === catId);
          const picked = pickRandom(pool, 10);
          // Tri graduel selon la durée et l'intensité
          picked.sort((a, b) => a.duration - b.duration || a.id - b.id);
          session = picked;
        } else {
          // Cas 3 : Sélection personnalisée (2, 3 ou 4 catégories)
          const totalNeeded = 10;
          const baseCount = Math.floor(totalNeeded / sortedCats.length);
          let remainder = totalNeeded % sortedCats.length;

          for (let i = 0; i < sortedCats.length; i++) {
            const catId = sortedCats[i];
            const countForCat = baseCount + (remainder > 0 ? 1 : 0);
            if (remainder > 0) remainder--;

            const pool = CARDS_DATA.filter(c => c.category === catId);
            const picked = pickRandom(pool, countForCat).sort((a, b) => a.duration - b.duration);
            session.push(...picked);
          }
        }

        return session;
      }

      startRoulette() {
        this.categorySelectScreen.classList.remove('active');
        this.whoStartsModal.classList.add('show');
        this.confirmStartBtn.style.display = 'none';
        this.rouletteStatus.textContent = "Le destin choisit qui commence...";
        sound.playDrumRoll();

        let count = 0;
        const names = [this.player1, this.player2];
        const interval = setInterval(() => {
          this.rouletteName.textContent = names[count % 2];
          count++;
        }, 110);

        setTimeout(() => {
          clearInterval(interval);
          const chosen = Math.random() < 0.5 ? this.player1 : this.player2;
          this.activePlayer = chosen;
          this.activePlayerName.textContent = chosen;
          this.rouletteName.textContent = `✨ ${chosen} ✨`;
          this.rouletteStatus.textContent = `C'est ${chosen} qui a l'honneur de commencer la partie !`;
          sound.playChime();
          this.confirmStartBtn.style.display = 'inline-flex';

          setTimeout(() => {
            if (this.whoStartsModal.classList.contains('show')) {
              this.whoStartsModal.classList.remove('show');
              this.showGameScreen();
            }
          }, 2000);
        }, 2200);
      }

      showWelcomeScreen() {
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.gameScreen.classList.remove('active');
        this.categorySelectScreen.classList.remove('active');
        this.welcomeScreen.classList.add('active');
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }

      showCategorySelectScreen() {
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.welcomeScreen.classList.remove('active');
        this.gameScreen.classList.remove('active');
        this.categorySelectScreen.classList.add('active');
        this.updateCategoryCardsUI();
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }

      showGameScreen() {
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.welcomeScreen.classList.remove('active');
        this.categorySelectScreen.classList.remove('active');
        this.gameScreen.classList.add('active');
        
        this.activePlayerName.textContent = this.activePlayer;
        this.startNewSessionDeck();

        window.scrollTo({ top: 0, behavior: 'smooth' });
        this.showToast(`À toi de jouer, ${this.activePlayer} ! Prêt pour 10 cartes de complicité ? 💖`);
      }

      startNewSessionDeck() {
        this.sessionDeck = this.generateGradualSessionDeck(this.selectedCategories);
        this.currentCardIndex = 0;
        this.isSessionFinished = false;
        this.totalSessionCards = this.sessionDeck.length;

        if (this.totalDeckCounter) this.totalDeckCounter.textContent = this.totalSessionCards;
        if (this.currentStepCounter) this.currentStepCounter.textContent = "1";
        if (this.gameProgressFill) this.gameProgressFill.style.width = "10%";

        if (this.isFlipped) {
          this.toggleFlip(false);
        }

        if (this.bottomDrawBtnText) {
          this.bottomDrawBtnText.textContent = `🃏 ${this.activePlayer}, tire la 1ère carte`;
        }
      }

      switchPlayerTurn(isAuto = false, silent = false) {
        this.activePlayer = (this.activePlayer === this.player1) ? this.player2 : this.player1;
        this.activePlayerName.textContent = this.activePlayer;

        // Effet visuel lumineux sur le badge du joueur
        this.turnIndicatorBadge.classList.remove('pulse-glow');
        void this.turnIndicatorBadge.offsetWidth;
        this.turnIndicatorBadge.classList.add('pulse-glow');

        const step = Math.min(this.currentCardIndex + 1, this.totalSessionCards);

        if (!silent) {
          if (isAuto) {
            this.showToast(`✨ Au tour de ${this.activePlayer} de tirer la carte ${step}/${this.totalSessionCards} ! 💖`);
          } else {
            this.showToast(`👤 Tour passé à : ${this.activePlayer} !`);
          }
        }

        if (this.bottomDrawBtnText && !this.isFlipped) {
          this.bottomDrawBtnText.textContent = `🃏 ${this.activePlayer}, tire la carte ${step}/${this.totalSessionCards}`;
        }
      }

      drawCard() {
        if (this.isSessionFinished || this.currentCardIndex >= this.sessionDeck.length) {
          this.showGameOverScreen();
          return;
        }

        this.closeTimer();
        sound.playSwoosh();

        this.cardFlipper.classList.remove('dealing');
        void this.cardFlipper.offsetWidth;
        this.cardFlipper.classList.add('dealing');

        const card = this.sessionDeck[this.currentCardIndex];
        this.currentCard = card;

        this.renderCardFront(card);

        const currentStep = this.currentCardIndex + 1;
        if (this.currentStepCounter) this.currentStepCounter.textContent = currentStep;
        if (this.gameProgressFill) {
          this.gameProgressFill.style.width = `${(currentStep / this.totalSessionCards) * 100}%`;
        }

        setTimeout(() => {
          this.toggleFlip(true);
          sound.playChime();
        }, 150);
      }

      toggleFlip(forceState = null) {
        if (forceState !== null) {
          this.isFlipped = forceState;
        } else {
          this.isFlipped = !this.isFlipped;
        }

        this.cardFlipper.classList.toggle('flipped', this.isFlipped);
        const step = Math.min(this.currentCardIndex + 1, this.totalSessionCards);

        if (this.isFlipped) {
          this.bottomDrawBtnText.textContent = (this.currentCardIndex >= this.totalSessionCards - 1)
            ? "✨ Dernière carte (10/10)"
            : `Action en cours (Carte ${step}/${this.totalSessionCards})`;
        } else {
          this.bottomDrawBtnText.textContent = `🃏 ${this.activePlayer}, tire la carte ${step}/${this.totalSessionCards}`;
        }
      }

      renderCardFront(card) {
        if (!card) return;

        this.cardNumberTag.textContent = `#${card.id}`;
        this.cardCategoryName.textContent = card.categoryName;
        this.cardActionText.textContent = card.action;

        const dotColors = { 1: '#f43f5e', 2: '#e11d48', 3: '#f59e0b', 4: '#a855f7', 5: '#6366f1' };
        this.catBulletDot.style.background = dotColors[card.category] || '#f43f5e';
        this.catBulletDot.style.boxShadow = `0 0 8px ${dotColors[card.category] || '#f43f5e'}`;

        let heartsHtml = '';
        for (let i = 1; i <= 5; i++) {
          const isFilled = i <= card.level;
          heartsHtml += `<span class="heart-icon-slot ${isFilled ? 'filled' : ''}">♥</span>`;
        }
        this.cardIntensityHearts.innerHTML = heartsHtml;

        const secs = card.duration || 45;
        const mins = Math.floor(secs / 60);
        const remSecs = secs % 60;
        const durationStr = mins > 0 ? `${mins} min${remSecs > 0 ? ` ${remSecs}s` : ''}` : `${secs} sec`;
        this.cardDurationText.textContent = durationStr;

        const isFav = this.favoriteCards.some(c => c.id === card.id);
        this.cardFavBtn.classList.toggle('favorited', isFav);

        if (this.cardActionBtnLabel) {
          this.cardActionBtnLabel.textContent = "Démarrer l'action";
        }
      }

      toggleFavoriteCurrentCard() {
        if (!this.currentCard) return;
        const cardId = this.currentCard.id;
        const index = this.favoriteCards.findIndex(c => c.id === cardId);

        if (index > -1) {
          this.favoriteCards.splice(index, 1);
          this.showToast("Retiré des favoris");
        } else {
          this.favoriteCards.push(this.currentCard);
          this.showToast("Ajouté aux favoris ! 💖");
        }

        localStorage.setItem('intimacy_favorites', JSON.stringify(this.favoriteCards));
        if (this.currentCard) {
          const isFav = this.favoriteCards.some(c => c.id === this.currentCard.id);
          this.cardFavBtn.classList.toggle('favorited', isFav);
        }
      }

      startTimer(seconds) {
        clearInterval(this.timerInterval);
        this.timerTotalSeconds = seconds;
        this.timerSecondsLeft = seconds;
        this.timerIsRunning = true;
        this.timerWidget.classList.remove('paused');
        this.timerWidget.classList.add('active');

        this.timerPlayIcon.style.display = 'none';
        this.timerPauseIcon.style.display = 'block';

        if (this.cardActionBtnLabel) {
          this.cardActionBtnLabel.textContent = `⏸ Pause (${this.timerSecondsLeft}s)`;
        }

        this.updateTimerDisplay();
        sound.startGuitarLoop();

        this.timerInterval = setInterval(() => this.timerTick(), 1000);
        this.showToast(`⏱ Minuteur lancé avec guitare acoustique (${seconds}s) 🎸`);
      }

      timerTick() {
        if (!this.timerIsRunning) return;
        this.timerSecondsLeft--;
        this.updateTimerDisplay();

        if (this.cardActionBtnLabel) {
          this.cardActionBtnLabel.textContent = `⏸ Pause (${this.timerSecondsLeft}s)`;
        }

        if (this.timerSecondsLeft <= 0) {
          clearInterval(this.timerInterval);
          this.timerIsRunning = false;
          sound.stopGuitarLoop();
          sound.playTimerFinish();
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = "✨ Action terminée !";
          }
          const finishedPlayer = this.activePlayer;
          const currentStep = this.currentCardIndex + 1;
          this.showToast(`⏰ Défi ${currentStep}/10 réussi pour ${finishedPlayer} !`);
          
          // Si c'est la 10ème carte (dernière de la session)
          if (this.currentCardIndex >= this.totalSessionCards - 1) {
            this.isSessionFinished = true;
            setTimeout(() => {
              this.closeTimer();
              this.toggleFlip(false);
              sound.playSwoosh();
              this.showGameOverScreen();
            }, 2200);
          } else {
            // Cartes 1 à 9 : passage à la carte suivante et alternance
            setTimeout(() => {
              this.closeTimer();
              this.toggleFlip(false);
              sound.playSwoosh();
              this.currentCardIndex++;
              this.switchPlayerTurn(true);
            }, 2000);
          }
        }
      }

      showGameOverScreen() {
        this.closeTimer();
        this.welcomeScreen.classList.remove('active');
        this.categorySelectScreen.classList.remove('active');
        this.gameScreen.classList.remove('active');
        this.gameOverScreen.classList.add('active');

        if (this.endCoupleNames) {
          this.endCoupleNames.textContent = `${this.player1} & ${this.player2}`;
        }

        sound.playTimerFinish();
        setTimeout(() => sound.playChime(), 400);

        window.scrollTo({ top: 0, behavior: 'smooth' });
      }

      restartNewGame() {
        this.gameOverScreen.classList.remove('active');
        this.showGameScreen();
        this.showToast("Nouvelle partie de 10 cartes lancée ! 💖");
      }

      goToCategoriesFromEnd() {
        this.gameOverScreen.classList.remove('active');
        this.showCategorySelectScreen();
      }

      updateTimerDisplay() {
        const mins = Math.floor(this.timerSecondsLeft / 60);
        const secs = this.timerSecondsLeft % 60;
        this.timerTimeText.textContent = mins > 0 ? `${mins}:${secs < 10 ? '0' : ''}${secs}` : `${secs}s`;

        const radius = 19;
        const circumference = 2 * Math.PI * radius;
        const progress = this.timerTotalSeconds > 0 ? (this.timerSecondsLeft / this.timerTotalSeconds) : 0;
        const offset = circumference * (1 - progress);
        this.timerProgressRing.style.strokeDashoffset = offset;
      }

      toggleTimerPause() {
        this.timerIsRunning = !this.timerIsRunning;
        this.timerWidget.classList.toggle('paused', !this.timerIsRunning);
        this.timerPlayIcon.style.display = this.timerIsRunning ? 'none' : 'block';
        this.timerPauseIcon.style.display = this.timerIsRunning ? 'block' : 'none';

        if (this.timerIsRunning) {
          sound.resumeGuitarLoop();
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = `⏸ Pause (${this.timerSecondsLeft}s)`;
          }
        } else {
          sound.pauseGuitarLoop();
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = `▶ Reprendre (${this.timerSecondsLeft}s)`;
          }
        }
      }

      closeTimer() {
        clearInterval(this.timerInterval);
        this.timerIsRunning = false;
        sound.stopGuitarLoop();
        this.timerWidget.classList.remove('active');
        if (this.cardActionBtnLabel) {
          this.cardActionBtnLabel.textContent = "Démarrer l'action";
        }
      }

      showToast(msg) {
        this.toast.textContent = msg;
        this.toast.classList.add('show');
        clearTimeout(this.toastTimeout);
        this.toastTimeout = setTimeout(() => {
          this.toast.classList.remove('show');
        }, 2600);
      }
    }
'@

$content = [System.Text.RegularExpressions.Regex]::Replace($content, $oldClassPattern, $newClassCode)

[System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::UTF8)
Write-Host "10 cards gradual session & Game Over screen implemented successfully!"
