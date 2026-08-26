$filePath = "C:\Users\LENOVO\.gemini\antigravity\scratch\jeu-cartes-intimite\index.html"
$content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)

# Clean up any messed up tail in IntimacyGameApp up to ParticleBackground
$pattern = '(?s)toggleTimerPause\(\) \{.*?class ParticleBackground'

$replacement = @'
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

    // ==========================================================================
    // AMBIENT CANDLELIGHT PARTICLES ENGINE
    // ==========================================================================
    class ParticleBackground
'@

$content = [System.Text.RegularExpressions.Regex]::Replace($content, $pattern, $replacement)

[System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::UTF8)
Write-Host "Tail of IntimacyGameApp cleaned successfully!"
