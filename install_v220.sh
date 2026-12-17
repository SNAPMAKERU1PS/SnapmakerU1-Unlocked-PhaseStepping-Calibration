#!/bin/sh
CFG="/home/lava/printer_data/config/printer.cfg"
[ ! -f "$CFG" ] && CFG="/oem/printer_data/config/printer.cfg"

if [ ! -f "$CFG" ]; then
    echo "[ERREUR] Fichier printer.cfg introuvable !"
    exit 1
fi

cp "$CFG" "${CFG}.bak_$(date +%Y%m%d_%H%M%S)"

python3 - << PYEOF
import re

p = "$CFG"
txt = open(p, encoding="utf-8").read()

txt = re.sub(r'(\[phase_stepping stepper_[xy]\][^\[]*?max_amplitude_16:\s*)[0-9.]+', r'\g<1>31.75', txt, flags=re.S)
txt = re.sub(r'(\[phase_stepping_calibrate\][^\[]*?scan_max_speed:\s*)[0-9.]+', r'\g<1>300.0', txt, flags=re.S)
txt = re.sub(r'(\[phase_stepping_calibrate\][^\[]*?scan_max_frequency:\s*)[0-9.]+', r'\g<1>750.0', txt, flags=re.S)
txt = re.sub(r'(\[phase_stepping_calibrate\][^\[]*?move_distance:\s*)[0-9.]+', r'\g<1>200.0', txt, flags=re.S)
txt = re.sub(r'(\[phase_stepping_calibrate\][^\[]*?move_accel:\s*)[0-9.]+', r'\g<1>8000.0', txt, flags=re.S)

txt = re.sub(r'\[gcode_macro STEPPER_RESONANCE_FACTORY_CALIBRATE\][^\[]*', '', txt)

macro_block = """
[gcode_macro STEPPER_RESONANCE_FACTORY_CALIBRATE]
rename_existing: _STEPPER_RESONANCE_FACTORY_CALIBRATE_BASE
gcode:
    {% set harmonics = params.HARMONICS|default("1,2,3,4") %}
    {% set repeats = params.REPEATS|default(4)|int %}
    {% set speed_scope = params.SPEED_SCOPE|default("PER_DIRECTION") %}
    RESPOND MSG="Calibration Phase Stepping debridee active : H={harmonics}, Passes={repeats}, 300mm/s, 750Hz"
    _STEPPER_RESONANCE_FACTORY_CALIBRATE_BASE HARMONICS={harmonics} REPEATS={repeats} SPEED_SCOPE={speed_scope}

"""

marker = "#*# <---------------------- SAVE_CONFIG ---------------------->"
if marker in txt:
    txt = txt.replace(marker, macro_block + marker, 1)
else:
    txt = txt.rstrip() + "\n" + macro_block

open(p, "w", encoding="utf-8").write(txt)
print("OK : printer.cfg mis a jour avec succes.")
PYEOF

sync
/etc/init.d/S60klipper restart
