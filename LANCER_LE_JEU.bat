@echo off
title Intimite et Defi - Serveur Local
cd /d "%~dp0"
echo ====================================================
echo  DEMARRAGE DU JEU INTIMITE & DEFI (SERVEUR LOCAL)
echo ====================================================
echo  Ouverture automatique du navigateur sur http://localhost:5000/
echo  Gardez cette petite fenetre ouverte pendant que vous jouez.
echo ====================================================
powershell -ExecutionPolicy Bypass -File "server.ps1"
pause
