$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# 1. Update CSS to include .btn-quit-outline
$oldCssPattern = '(?s)\.btn-secondary-outline:hover \{.*?\}'
$newCssBlock = @'
.btn-secondary-outline:hover {
      background: rgba(255, 255, 255, 0.1);
      color: #fff;
      border-color: rgba(255, 255, 255, 0.4);
    }

    .btn-quit-outline {
      background: rgba(24, 13, 29, 0.5);
      border: 1px solid rgba(244, 63, 94, 0.35);
      color: rgba(255, 255, 255, 0.75);
      padding: 0.8rem 1.5rem;
      border-radius: 100px;
      font-size: 0.9rem;
      font-weight: 700;
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 0.5rem;
      transition: all 0.2s ease;
      touch-action: manipulation;
      user-select: none;
      -webkit-user-select: none;
    }

    .btn-quit-outline:hover {
      background: rgba(244, 63, 94, 0.18);
      border-color: #f43f5e;
      color: #fff;
    }
'@
$content = [System.Text.RegularExpressions.Regex]::Replace($content, $oldCssPattern, $newCssBlock)

# 2. Update GameOver HTML markup to include the 3 buttons
$oldGameOverActions = '(?s)<div class="game-over-actions">.*?</div>\s*</div>\s*</div>'
$newGameOverActions = @'
<div class="game-over-actions">
        <button id="endRestartGameBtn" class="main-draw-card-btn glow-btn" style="width:100%;">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
            <polyline points="1 4 1 10 7 10"></polyline>
            <polyline points="23 20 23 14 17 14"></polyline>
            <path d="M20.49 9A9 9 0 0 0 5.64 5.64L1 10m22 4l-4.64 4.36A9 9 0 0 1 3.51 15"></path>
          </svg>
          <span>Refaire une autre partie (10 nouvelles cartes)</span>
        </button>

        <button id="endChangeCategoriesBtn" class="btn-secondary-outline">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="3"></circle>
            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
          </svg>
          <span>Changer les catégories</span>
        </button>

        <button id="endQuitGameBtn" class="btn-quit-outline">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
            <polyline points="16 17 21 12 16 7"></polyline>
            <line x1="21" y1="12" x2="9" y2="12"></line>
          </svg>
          <span>Quitter le jeu</span>
        </button>
      </div>
    </div>
  </div>
'@
$content = [System.Text.RegularExpressions.Regex]::Replace($content, $oldGameOverActions, $newGameOverActions)

# 3. Update IntimacyGameApp with complete 10-card progression, nextCard flow, anti-repetition randomization, and gameOver triggers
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
        this.endQuitGameBtn = document.getElementById('endQuitGameBtn');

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
        this.playedCardIds = new Set(); // Suivi des cartes déjà jouées pour garantir des cartes fraîches à chaque partie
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
        // Welcome -> Categories (Démarrer)
        const onStartClick = (e) => {
          if (e) {
            try { e.preventDefault(); } catch (err) {}
          }
          this.player1 = (this.player1Input && this.player1Input.value.trim()) ? this.player1Input.value.trim() : "Partenaire 1";
          this.player2 = (this.player2Input && this.player2Input.value.trim()) ? this.player2Input.value.trim() : "Partenaire 2";
          try {
            localStorage.setItem('intimacy_player1', this.player1);
            localStorage.setItem('intimacy_player2', this.player2);
          } catch (err) {}
          if (this.coupleNamesBanner) {
            this.coupleNamesBanner.textContent = `${this.player1} & ${this.player2}`;
          }
          this.showCategorySelectScreen();
        };

        if (this.goToCategoriesBtn) {
          this.goToCategoriesBtn.addEventListener('click', onStartClick);
          this.goToCategoriesBtn.addEventListener('touchend', onStartClick, { passive: true });
        }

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

        // Bouton principal du bas :
        // - Si face cachée (dos) : tire la carte
        // - Si face ouverte et 10ème carte : termine la partie et ouvre l'apothéose
        // - Si face ouverte (cartes 1 à 9) : passe à la carte suivante
        this.bottomDrawCardBtn.addEventListener('click', () => {
          if (!this.isFlipped) {
            this.drawCard();
          } else {
            if (this.currentCardIndex >= this.totalSessionCards - 1) {
              this.showGameOverScreen();
            } else {
              this.nextCard();
            }
          }
        });

        this.bottomTimerBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          this.handleActionClick(e);
        });

        // Gestionnaire unifié et robuste pour démarrer l'action
        const onStartAction = (e) => {
          this.handleActionClick(e);
        };

        if (this.cardStartActionBtn) {
          this.cardStartActionBtn.addEventListener('click', onStartAction);
          this.cardStartActionBtn.addEventListener('touchend', onStartAction, { passive: true });
        }

        // Clic sur le cadre de la carte :
        // - Si face cachée (dos) : tire la carte
        // - Si face visible (front) et clic sur le corps : déclenche l'action
        this.cardContainer.addEventListener('click', (e) => {
          if (e.target.closest('#cardFavBtn')) {
            return;
          }
          if (!this.isFlipped) {
            this.drawCard();
            return;
          }
          if (e.target.closest('#cardStartActionBtn') || e.target.closest('.card-mockup-body')) {
            this.handleActionClick(e);
          }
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
        if (this.endQuitGameBtn) {
          this.endQuitGameBtn.addEventListener('click', () => this.quitGame());
        }

        window.addEventListener('keydown', (e) => {
          if (e.target.tagName === 'INPUT' || e.target.tagName === 'SELECT') return;
          if (this.gameScreen && this.gameScreen.classList.contains('active')) {
            if (e.code === 'Space') {
              e.preventDefault();
              if (!this.isFlipped) {
                this.drawCard();
              } else {
                if (this.currentCardIndex >= this.totalSessionCards - 1) {
                  this.showGameOverScreen();
                } else {
                  this.nextCard();
                }
              }
            } else if (e.key === 'f' || e.key === 'F') {
              this.toggleFlip();
            }
          }
          if (e.key === 'Escape') {
            this.closeTimer();
          }
        });
      }

      /**
       * Déclenchement infaillible de l'action / minuteur de la carte courante
       */
      handleActionClick(e) {
        if (e) {
          try {
            e.preventDefault();
            e.stopPropagation();
          } catch (err) {}
        }

        if (!this.isFlipped) {
          this.drawCard();
          return;
        }

        if (this.timerIsRunning) {
          this.toggleTimerPause();
          return;
        }

        // Récupération sécurisée de la durée de la carte
        let duration = 45;
        if (this.currentCard && this.currentCard.duration) {
          duration = parseInt(this.currentCard.duration, 10);
        } else if (this.sessionDeck && this.sessionDeck[this.currentCardIndex] && this.sessionDeck[this.currentCardIndex].duration) {
          this.currentCard = this.sessionDeck[this.currentCardIndex];
          duration = parseInt(this.currentCard.duration, 10);
        }

        if (isNaN(duration) || duration <= 0) {
          duration = 45;
        }

        this.startTimer(duration);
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
       * Génère un deck de 10 cartes strictement graduelles avec cartes aléatoires et fraîches
       */
      generateGradualSessionDeck(selectedCatSet) {
        const sortedCats = Array.from(selectedCatSet).sort((a, b) => a - b);
        let session = [];

        // Pioche aléatoire avec priorité aux cartes non encore jouées
        const pickRandomFresh = (pool, n) => {
          let available = pool.filter(c => !this.playedCardIds.has(c.id));
          if (available.length < n) {
            pool.forEach(c => this.playedCardIds.delete(c.id));
            available = [...pool];
          }

          const copy = [...available];
          for (let i = copy.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [copy[i], copy[j]] = [copy[j], copy[i]];
          }
          const picked = copy.slice(0, n);
          picked.forEach(c => this.playedCardIds.add(c.id));
          return picked;
        };

        if (sortedCats.length === 5) {
          for (const catId of sortedCats) {
            const pool = CARDS_DATA.filter(c => c.category === catId);
            const picked = pickRandomFresh(pool, 2).sort((a, b) => a.duration - b.duration);
            session.push(...picked);
          }
        } else if (sortedCats.length === 1) {
          const catId = sortedCats[0];
          const pool = CARDS_DATA.filter(c => c.category === catId);
          const picked = pickRandomFresh(pool, 10);
          picked.sort((a, b) => a.duration - b.duration || a.id - b.id);
          session = picked;
        } else {
          const totalNeeded = 10;
          const baseCount = Math.floor(totalNeeded / sortedCats.length);
          let remainder = totalNeeded % sortedCats.length;

          for (let i = 0; i < sortedCats.length; i++) {
            const catId = sortedCats[i];
            const countForCat = baseCount + (remainder > 0 ? 1 : 0);
            if (remainder > 0) remainder--;

            const pool = CARDS_DATA.filter(c => c.category === catId);
            const picked = pickRandomFresh(pool, countForCat).sort((a, b) => a.duration - b.duration);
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

      nextCard() {
        this.closeTimer();
        this.toggleFlip(false);
        sound.playSwoosh();
        this.currentCardIndex++;
        this.switchPlayerTurn(true);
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
          if (this.currentCardIndex >= this.totalSessionCards - 1) {
            this.bottomDrawBtnText.textContent = "🏆 Terminer la partie & Découvrir l'apothéose";
          } else {
            this.bottomDrawBtnText.textContent = `✨ Passer à la carte suivante (${step + 1}/${this.totalSessionCards}) →`;
          }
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
          heartsHtml += `<span class="heart-icon-slot ${isFilled ? 'filled' : ''}">&hearts;</span>`;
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
        const dur = Math.max(10, parseInt(seconds, 10) || 45);
        this.timerTotalSeconds = dur;
        this.timerSecondsLeft = dur;
        this.timerIsRunning = true;
        this.timerWidget.classList.remove('paused');
        this.timerWidget.classList.add('active');

        this.timerPlayIcon.style.display = 'none';
        this.timerPauseIcon.style.display = 'block';

        if (this.cardActionBtnLabel) {
          this.cardActionBtnLabel.textContent = `⏸ Pause (${this.timerSecondsLeft}s)`;
        }

        this.updateTimerDisplay();
        try {
          sound.startGuitarLoop();
        } catch (e) {
          console.warn("Audio note:", e);
        }

        this.timerInterval = setInterval(() => this.timerTick(), 1000);
        this.showToast(`⏱ Minuteur lancé avec guitare acoustique (${dur}s) 🎸`);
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
          try {
            sound.stopGuitarLoop();
            sound.playTimerFinish();
          } catch (e) {}
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = "✨ Action terminée !";
          }
          const finishedPlayer = this.activePlayer;
          const currentStep = this.currentCardIndex + 1;
          
          if (this.currentCardIndex >= this.totalSessionCards - 1) {
            this.isSessionFinished = true;
            this.showToast(`🎉 Apothéose ! Vous avez complété les 10 défis intimes ! 🔥`);
            setTimeout(() => {
              this.closeTimer();
              this.toggleFlip(false);
              sound.playSwoosh();
              this.showGameOverScreen();
            }, 2000);
          } else {
            this.showToast(`⏰ Défi ${currentStep}/10 réussi pour ${finishedPlayer} !`);
            setTimeout(() => {
              this.nextCard();
            }, 1800);
          }
        }
      }

      showGameOverScreen() {
        this.closeTimer();
        this.isSessionFinished = true;
        if (this.welcomeScreen) this.welcomeScreen.classList.remove('active');
        if (this.categorySelectScreen) this.categorySelectScreen.classList.remove('active');
        if (this.gameScreen) this.gameScreen.classList.remove('active');
        if (this.gameOverScreen) this.gameOverScreen.classList.add('active');

        if (this.endCoupleNames) {
          this.endCoupleNames.textContent = `${this.player1} & ${this.player2}`;
        }

        try {
          sound.playTimerFinish();
          setTimeout(() => sound.playChime(), 400);
        } catch (e) {}

        window.scrollTo({ top: 0, behavior: 'smooth' });
      }

      restartNewGame() {
        this.closeTimer();
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.switchPlayerTurn(false, true); // Alterne qui commence la nouvelle partie
        this.showGameScreen();
        this.showToast("✨ Nouvelle partie lancée avec 10 nouvelles cartes ! 💖");
      }

      goToCategoriesFromEnd() {
        this.closeTimer();
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.showCategorySelectScreen();
      }

      quitGame() {
        this.closeTimer();
        if (this.gameOverScreen) this.gameOverScreen.classList.remove('active');
        this.showWelcomeScreen();
        this.showToast("À bientôt pour une nouvelle soirée intime ! 💖");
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
          try { sound.resumeGuitarLoop(); } catch (e) {}
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = `⏸ Pause (${this.timerSecondsLeft}s)`;
          }
        } else {
          try { sound.pauseGuitarLoop(); } catch (e) {}
          if (this.cardActionBtnLabel) {
            this.cardActionBtnLabel.textContent = `▶ Reprendre (${this.timerSecondsLeft}s)`;
          }
        }
      }

      closeTimer() {
        clearInterval(this.timerInterval);
        this.timerIsRunning = false;
        try { sound.stopGuitarLoop(); } catch (e) {}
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
Write-Host "Updated game over flow, card transition, anti-repetition randomization, and quit button perfectly!"
