/**
 * ==========================================================================
 * CONFIGURATION FIREBASE — INTIMITÉ & DÉFI (PROJET JEU-COUPLE-E5BC5)
 * ==========================================================================
 */

window.DEFAULT_FIREBASE_CONFIG = {
  apiKey: "AIzaSyCkEMpJLrhIonMbYwUHSnv8DUwHYjzIeJ4",
  authDomain: "jeu-couple-e5bc5.firebaseapp.com",
  projectId: "jeu-couple-e5bc5",
  storageBucket: "jeu-couple-e5bc5.firebasestorage.app",
  messagingSenderId: "445905880339",
  appId: "1:445905880339:web:ebec7bd8b29816f6b086e6"
};

// Récupération de la configuration
window.getFirebaseConfig = function() {
  try {
    const saved = localStorage.getItem('intimacy_firebase_config');
    if (saved) {
      const parsed = JSON.parse(saved);
      if (parsed && parsed.apiKey && parsed.apiKey.length > 20 && !parsed.apiKey.includes('...')) {
        return parsed;
      }
    }
  } catch (e) {
    console.warn("Erreur lors de la lecture de la config Firebase locale", e);
  }
  return window.DEFAULT_FIREBASE_CONFIG;
};

// Vérifie si la configuration est valide
window.isFirebaseConfigured = function() {
  const cfg = window.getFirebaseConfig();
  return Boolean(
    cfg && 
    cfg.apiKey && 
    cfg.apiKey.length > 20 &&
    !cfg.apiKey.includes('...') &&
    cfg.projectId && 
    cfg.projectId !== "VOTRE_PROJECT_ID"
  );
};
