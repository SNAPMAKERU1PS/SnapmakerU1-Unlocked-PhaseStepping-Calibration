#!/bin/bash
clear
echo "============================================================================"
echo "  SNAPMAKER U1 (V2.2.0+) - AJOUT DU BOUTON \"RESULTAT_PHASE_STEPPING\""
echo "============================================================================"
echo ""
echo "  Compatible firmware officiel Snapmaker V2.2.0+ et paxx12 V2.2.0+."
echo "  Ajoute uniquement le bouton de diagnostic dans Fluidd, sans modifier"
echo "  vos reglages de calibration d'origine."
echo ""
read -p "Entrez l'adresse IP de votre Snapmaker U1 (ex: 192.168.1.144) : " PRINTER_IP

if [ -z "$PRINTER_IP" ]; then
    echo "[ERREUR] Adresse IP vide. Annulation."
    exit 1
fi

ssh-keygen -R "$PRINTER_IP" >/dev/null 2>&1 || true

echo ""
echo "Connexion a l'imprimante ($PRINTER_IP)..."
echo "Entrez le mot de passe root lorsque demande (par defaut : snapmaker)"
echo ""

ssh -o StrictHostKeyChecking=no root@"$PRINTER_IP" 'sh -s' << 'REMOTE_SCRIPT'
set -e
CFG="/home/lava/printer_data/config/printer.cfg"
MACROS="/home/lava/printer_data/config/macros_u1.cfg"
MOD_DIR="/oem/phase_stepping_mod"

mkdir -p "$MOD_DIR/extras_merged"
touch /oem/.debug

if [ -z "$(ls -A "$MOD_DIR/extras_merged" 2>/dev/null)" ]; then
    cp -a /home/lava/klipper/klippy/extras/* "$MOD_DIR/extras_merged/"
fi

cat << 'EOF' > "$MOD_DIR/gcode_shell_command.py"
import subprocess
class ShellCommand:
    def __init__(self, config):
        self.name = config.get_name().split()[-1]
        self.printer = config.get_printer()
        self.gcode = self.printer.lookup_object('gcode')
        self.command = config.get('command').split()
        self.timeout = config.getfloat('timeout', 5., above=0.)
        self.verbose = config.getboolean('verbose', True)
        self.gcode.register_mux_command("RUN_SHELL_COMMAND", "CMD", self.name, self.cmd_RUN_SHELL_COMMAND)
    def cmd_RUN_SHELL_COMMAND(self, gcmd):
        out, _ = subprocess.Popen(self.command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT).communicate(timeout=self.timeout)
        if self.verbose and out: gcmd.respond_info(out.decode('utf-8', errors='replace').strip())
def load_config_prefix(config):
    return ShellCommand(config)
EOF
cp -f "$MOD_DIR/gcode_shell_command.py" "$MOD_DIR/extras_merged/gcode_shell_command.py"

cat << 'EOF' > "$MOD_DIR/parse_ps_results.py"
#!/usr/bin/env python3
import json, os
files = {
    "Moteur X": "/oem/printer_data/config/snapmaker/phase_compensation_step_stepper_x.json",
    "Moteur Y": "/oem/printer_data/config/snapmaker/phase_compensation_step_stepper_y.json"
}
for label, path in files.items():
    if not os.path.exists(path):
        print(f"{label} : Non calibre (lancez d'abord la calibration sur l'ecran tactile)")
        continue
    with open(path, 'r') as f:
        data = json.load(f)
    vals = []
    def collect(obj):
        if isinstance(obj, list):
            for x in obj:
                if isinstance(x, (int, float)): vals.append(abs(float(x)))
                else: collect(x)
        elif isinstance(obj, dict):
            for v in obj.values(): collect(v)
    collect(data)
    if vals:
        peak = max(vals)
        pct = min(100.0, (peak / 32.0) * 100.0)
        print(f"{label} : Calibre et actif ({len(vals)} points) -> Correction appliquee jusqu'a {pct:.0f} %")
EOF
chmod +x "$MOD_DIR/parse_ps_results.py"

cat << 'EOF' > "$MOD_DIR/apply.sh"
#!/bin/sh
mount --bind /oem/phase_stepping_mod/extras_merged /home/lava/klipper/klippy/extras 2>/dev/null || true
EOF
chmod +x "$MOD_DIR/apply.sh"
"$MOD_DIR/apply.sh"

grep -q "/oem/phase_stepping_mod/apply.sh" /etc/init.d/S60klipper || \
sed -i '/Starting klipper\.\.\./a [ -x /oem/phase_stepping_mod/apply.sh ] && /oem/phase_stepping_mod/apply.sh' /etc/init.d/S60klipper

touch "$MACROS"
grep -q "\[include macros_u1.cfg\]" "$CFG" || sed -i '1i [include macros_u1.cfg]' "$CFG"

if ! grep -q "RESULTAT_PHASE_STEPPING" "$MACROS"; then
cat << 'EOF' >> "$MACROS"

[gcode_shell_command parse_ps_results]
command: python3 /oem/phase_stepping_mod/parse_ps_results.py
timeout: 10.0
verbose: True

[gcode_macro RESULTAT_PHASE_STEPPING]
description: Affiche le resultat de calibration Phase Stepping (Moteur X et Moteur Y)
gcode:
    RUN_SHELL_COMMAND CMD=parse_ps_results
EOF
fi

sync
/etc/init.d/S60klipper restart
REMOTE_SCRIPT

echo ""
echo "============================================================================"
echo "  TERMINE ! Actualisez Fluidd (Cmd+R) et cliquez sur RESULTAT_PHASE_STEPPING."
echo "============================================================================"
