@echo off
chcp 65001 >nul
title Snapmaker U1 (V2.2.0+) - Bouton RESULTAT_PHASE_STEPPING

echo ============================================================================
echo   SNAPMAKER U1 (V2.2.0+) - AJOUT DU BOUTON "RESULTAT_PHASE_STEPPING"
echo ============================================================================
echo.
echo   Compatible firmware officiel Snapmaker V2.2.0+ et paxx12 V2.2.0+.
echo   Ajoute uniquement le bouton de diagnostic dans Fluidd, sans modifier
echo   vos reglages de calibration d'origine (ideal pour comparer Avant/Apres).
echo.
set /p PRINTER_IP="Entrez l'adresse IP de votre Snapmaker U1 (ex: 192.168.1.144) : "

if "%PRINTER_IP%"=="" (
    echo [ERREUR] Adresse IP vide. Annulation.
    pause
    exit /b 1
)

set "TMP_SH=%TEMP%\install_bouton_ps_v22.sh"

(
echo #!/bin/sh
echo set -e
echo CFG="/home/lava/printer_data/config/printer.cfg"
echo MACROS="/home/lava/printer_data/config/macros_u1.cfg"
echo MOD_DIR="/oem/phase_stepping_mod"
echo mkdir -p "$MOD_DIR/extras_merged"
echo touch /oem/.debug
echo if [ -z "$(ls -A "$MOD_DIR/extras_merged" 2>/dev/null)" ]; then
echo     cp -a /home/lava/klipper/klippy/extras/* "$MOD_DIR/extras_merged/"
echo fi
echo cat ^<^< 'EOF' ^> "$MOD_DIR/gcode_shell_command.py"
echo import subprocess
echo class ShellCommand:
echo     def __init__(self, config^):
echo         self.name = config.get_name(^).split(^)[-1]
echo         self.printer = config.get_printer(^)
echo         self.gcode = self.printer.lookup_object('gcode'^)
echo         self.command = config.get('command'^).split(^)
echo         self.timeout = config.getfloat('timeout', 5., above=0.^)
echo         self.verbose = config.getboolean('verbose', True^)
echo         self.gcode.register_mux_command("RUN_SHELL_COMMAND", "CMD", self.name, self.cmd_RUN_SHELL_COMMAND^)
echo     def cmd_RUN_SHELL_COMMAND(self, gcmd^):
echo         out, _ = subprocess.Popen(self.command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT^).communicate(timeout=self.timeout^)
echo         if self.verbose and out: gcmd.respond_info(out.decode('utf-8', errors='replace'^).strip(^)^)
echo def load_config_prefix(config^):
echo     return ShellCommand(config^)
echo EOF
echo cp -f "$MOD_DIR/gcode_shell_command.py" "$MOD_DIR/extras_merged/gcode_shell_command.py"
echo cat ^<^< 'EOF' ^> "$MOD_DIR/parse_ps_results.py"
echo #!/usr/bin/env python3
echo import json, os
echo files = {
echo     "Moteur X": "/oem/printer_data/config/snapmaker/phase_compensation_step_stepper_x.json",
echo     "Moteur Y": "/oem/printer_data/config/snapmaker/phase_compensation_step_stepper_y.json"
echo }
echo for label, path in files.items(^):
echo     if not os.path.exists(path^):
echo         print(f"{label} : Non calibre (lancez d'abord la calibration sur l'ecran tactile)"^)
echo         continue
echo     with open(path, 'r'^) as f:
echo         data = json.load(f^)
echo     vals = []
echo     def collect(obj^):
echo         if isinstance(obj, list^):
echo             for x in obj:
echo                 if isinstance(x, (int, float^)^): vals.append(abs(float(x^)^)^)
echo                 else: collect(x^)
echo         elif isinstance(obj, dict^):
echo             for v in obj.values(^): collect(v^)
echo     collect(data^)
echo     if vals:
echo         peak = max(vals^)
echo         pct = min(100.0, (peak / 32.0^) * 100.0^)
echo         print(f"{label} : Calibre et actif ({len(vals)} points) -> Correction appliquee jusqu'a {pct:.0f} %%"^)
echo EOF
echo chmod +x "$MOD_DIR/parse_ps_results.py"
echo cat ^<^< 'EOF' ^> "$MOD_DIR/apply.sh"
echo #!/bin/sh
echo mount --bind /oem/phase_stepping_mod/extras_merged /home/lava/klipper/klippy/extras 2^>/dev/null ^|^| true
echo EOF
echo chmod +x "$MOD_DIR/apply.sh"
echo "$MOD_DIR/apply.sh"
echo grep -q "/oem/phase_stepping_mod/apply.sh" /etc/init.d/S60klipper ^|^| sed -i '/Starting klipper\.\.\./a [ -x /oem/phase_stepping_mod/apply.sh ] ^&^& /oem/phase_stepping_mod/apply.sh' /etc/init.d/S60klipper
echo touch "$MACROS"
echo grep -q "\[include macros_u1.cfg\]" "$CFG" ^|^| sed -i '1i [include macros_u1.cfg]' "$CFG"
echo if ! grep -q "RESULTAT_PHASE_STEPPING" "$MACROS"; then
echo cat ^<^< 'EOF' ^>^> "$MACROS"
echo.
echo [gcode_shell_command parse_ps_results]
echo command: python3 /oem/phase_stepping_mod/parse_ps_results.py
echo timeout: 10.0
echo verbose: True
echo.
echo [gcode_macro RESULTAT_PHASE_STEPPING]
echo description: Affiche le resultat de calibration Phase Stepping (Moteur X et Moteur Y)
echo gcode:
echo     RUN_SHELL_COMMAND CMD=parse_ps_results
echo EOF
echo fi
echo sync
echo /etc/init.d/S60klipper restart
) > "%TMP_SH%"

ssh -o StrictHostKeyChecking=no root@%PRINTER_IP% "tr -d '\r' > /tmp/install_ps_v22.sh && sh /tmp/install_ps_v22.sh && rm -f /tmp/install_ps_v22.sh" < "%TMP_SH%"
del "%TMP_SH%" 2>nul

echo.
echo Termine ! Actualisez Fluidd (F5) et cliquez sur RESULTAT_PHASE_STEPPING.
pause
