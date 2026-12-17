@echo off
title Snapmaker U1 - Unlocked Phase Stepping Calibration (V2.2.0+)
echo ====================================================================
echo   DEBRIDAGE CALIBRATION PHASE STEPPING - SNAPMAKER U1 (V2.2.0+)
echo ====================================================================
echo.

if not exist "install_v220.sh" (
    echo [ERREUR] Le fichier install_v220.sh est introuvable dans ce dossier !
    pause
    exit /b
)

set /p IP_U1="Entrez l'adresse IP de votre Snapmaker U1 (ex: 192.168.1.144) : "
if "%IP_U1%"=="" exit /b

echo.
echo [1/2] Nettoyage automatique de l'empreinte SSH (anti-blocage)...
ssh-keygen -R %IP_U1% >nul 2>&1

echo.
echo [2/2] Envoi et configuration de printer.cfg en une seule connexion SSH...
echo (Tapez le mot de passe root UNE SEULE FOIS : par defaut "snapmaker" - rien ne s'affiche, c'est normal)
tar -cf - install_v220.sh | ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL root@%IP_U1% "tar -xf - -C /tmp && sh /tmp/install_v220.sh && rm -f /tmp/install_v220.sh"
if %errorlevel% neq 0 (
    echo.
    echo [ERREUR] Echec de la connexion. Verifiez l'adresse IP, le mot de passe et que le SSH est active sur l'ecran.
    pause
    exit /b
)

echo.
echo ====================================================================
echo   CONFIGURATION TERMINEE !
echo   Sur l'ecran tactile de votre Snapmaker U1 :
echo   Lancez simplement la calibration de vibration des moteurs (Phase Stepping)
echo ====================================================================
pause
