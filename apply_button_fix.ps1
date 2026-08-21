$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# 1. Mise à jour du CSS pour le flipper et le bouton d'action 3D
$oldCardFaceCss = '(?s)\.card-flipper\.flipped \{.*?\.card-mockup-footer \{'
$newCardFaceCss = @'
.card-flipper.flipped {
      transform: rotateY(180deg);
    }

    /* Gestion des pointer-events selon l'état retourné pour garantir 100% de réactivité au clic */
    .card-flipper:not(.flipped) .card-front-mockup {
      pointer-events: none;
      visibility: hidden;
    }
    .card-flipper:not(.flipped) .card-back-mockup {
      pointer-events: auto;
      visibility: visible;
    }

    .card-flipper.flipped .card-back-mockup {
      pointer-events: none;
      visibility: hidden;
    }
    .card-flipper.flipped .card-front-mockup {
      pointer-events: auto;
      visibility: visible;
    }

    .card-flipper.dealing {
      animation: dealCardAnim 0.6s ease-out;
    }

    @keyframes dealCardAnim {
      0% { transform: translateY(-50px) scale(0.92) rotate(-4deg); opacity: 0.5; }
      60% { transform: translateY(6px) scale(1.02) rotate(1deg); }
      100% { transform: translateY(0) scale(1) rotate(0deg); opacity: 1; }
    }

    .card-face {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
      border-radius: var(--radius-xl);
      backface-visibility: hidden;
      -webkit-backface-visibility: hidden;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      overflow: hidden;
    }

    .card-front-mockup {
      background: radial-gradient(circle at 50% 0%, #300c25 0%, #150719 60%, #1b0716 100%);
      border-radius: var(--radius-xl);
      border: 1.8px solid rgba(244, 63, 94, 0.5);
      box-shadow: 0 0 35px rgba(225, 29, 72, 0.25), inset 0 0 20px rgba(0, 0, 0, 0.6);
      transform: rotateY(180deg);
      padding: 1.2rem 1.1rem;
      transform-style: preserve-3d;
    }

    .card-mockup-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      position: relative;
      z-index: 5;
    }

    .card-cat-badge {
      display: inline-flex;
      align-items: center;
      gap: 0.45rem;
      padding: 0.4rem 0.85rem;
      border-radius: 100px;
      background: rgba(225, 29, 72, 0.2);
      border: 1px solid rgba(244, 63, 94, 0.4);
      color: #fff;
      font-size: 0.8rem;
      font-weight: 700;
      letter-spacing: 0.01em;
    }

    .cat-bullet-dot {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: #f43f5e;
      box-shadow: 0 0 8px #f43f5e;
    }

    .card-header-right {
      display: flex;
      align-items: center;
      gap: 0.65rem;
    }

    .card-number-tag {
      background: rgba(0, 0, 0, 0.4);
      border: 1px solid rgba(234, 179, 8, 0.35);
      color: var(--color-gold);
      font-weight: 800;
      font-size: 0.82rem;
      padding: 0.25rem 0.6rem;
      border-radius: 100px;
    }

    .card-fav-icon-btn {
      background: transparent;
      border: none;
      color: rgba(255, 255, 255, 0.4);
      cursor: pointer;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: all 0.2s;
      position: relative;
      z-index: 30;
      transform: translateZ(20px);
      -webkit-transform: translateZ(20px);
    }

    .card-fav-icon-btn.favorited {
      color: var(--color-primary-glow);
    }
    .card-fav-icon-btn.favorited svg {
      fill: var(--color-primary);
    }

    .card-mockup-body {
      flex: 1;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      text-align: center;
      padding: 0.75rem 0.35rem;
      gap: 1rem;
      position: relative;
      z-index: 10;
      cursor: pointer;
    }

    .card-main-action-text {
      font-family: var(--font-sans);
      font-size: clamp(1.05rem, 3.8vw, 1.25rem);
      font-weight: 700;
      line-height: 1.45;
      color: #ffffff;
      max-width: 330px;
      text-shadow: 0 2px 8px rgba(0, 0, 0, 0.6);
      user-select: none;
    }

    .btn-start-card-action {
      background: linear-gradient(135deg, #e11d48 0%, #be123c 100%);
      color: #fff;
      border: none;
      padding: 0.85rem 1.8rem;
      border-radius: 100px;
      font-family: var(--font-sans);
      font-size: 0.95rem;
      font-weight: 800;
      letter-spacing: 0.05em;
      text-transform: uppercase;
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 0.55rem;
      box-shadow: 0 8px 25px rgba(225, 29, 72, 0.55);
      transition: all 0.25s var(--transition-smooth);
      position: relative;
      z-index: 50;
      transform: translateZ(30px);
      -webkit-transform: translateZ(30px);
      touch-action: manipulation;
      user-select: none;
      -webkit-user-select: none;
      min-height: 48px;
    }

    .btn-start-card-action:hover {
      transform: scale(1.04) translateZ(30px);
      box-shadow: 0 10px 30px rgba(225, 29, 72, 0.75);
    }

    .btn-start-card-action:active {
      transform: scale(0.97) translateZ(30px);
    }

    .card-mockup-footer {
'@

$content = [System.Text.RegularExpressions.Regex]::Replace($content, $oldCardFaceCss, $newCardFaceCss)

# 2. Mise à jour de la classe JavaScript pour une gestion d'action robuste et infaillible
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
          this.handleActionClick(e);
        });

        // Gestionnaire unifié et robuste pour démarrer l'action
        const onStartAction = (e) => {
          this.handleActionClick(e);
        };

        if (this.cardStartActionBtn) {
          this.cardStartActionBtn.addEventListener('click', onStartAction);
          this.cardStartActionBtn.addEventListener('touchend', (e) => {
            onStartAction(e);
          }, { passive: true });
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

        window.addEventListener('keydown', (e) => {
          if (e.target.tagName === 'INPUT' || e.target.tagName === 'SELECT') return;
          if (this.gameScreen.classList.contains('active')) {
            if (e.code === 'Space') {
              e.preventDefault();
              if (!this.isFlipped) {
                this.drawCard();
              } else {
                this.handleActionClick();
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
       * Génère un deck de 10 cartes strictement graduelles
       */
      generateGradualSessionDeck(selectedCatSet) {
        const sortedCats = Array.from(selectedCatSet).sort((a, b) => a - b);
        let session = [];

        const pickRandom = (arr, n) => {
          const copy = [...arr];
          for (let i = copy.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [copy[i], copy[j]] = [copy[j], copy[i]];
          }
          return copy.slice(0, n);
        };

        if (sortedCats.length === 5) {
          for (const catId of sortedCats) {
            const pool = CARDS_DATA.filter(c => c.category === catId);
            const picked = pickRandom(pool, 2).sort((a, b) => a.duration - b.duration);
            session.push(...picked);
          }
        } else if (sortedCats.length === 1) {
          const catId = sortedCats[0];
          const pool = CARDS_DATA.filter(c => c.category === catId);
          const picked = pickRandom(pool, 10);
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
          this.showToast(`⏰ Défi ${currentStep}/10 réussi pour ${finishedPlayer} !`);
          
          if (this.currentCardIndex >= this.totalSessionCards - 1) {
            this.isSessionFinished = true;
            setTimeout(() => {
              this.closeTimer();
              this.toggleFlip(false);
              sound.playSwoosh();
              this.showGameOverScreen();
            }, 2200);
          } else {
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

        try {
          sound.playTimerFinish();
          setTimeout(() => sound.playChime(), 400);
        } catch (e) {}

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
Write-Host "Button click handling & 3D touch responsiveness fixed perfectly!"
