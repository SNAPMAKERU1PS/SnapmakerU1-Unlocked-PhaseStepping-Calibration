# Snapmaker U1 — Unlocked Phase Stepping Calibration (Firmware V2.2.0+ Stock & paxx12)

*[Lire en français ci-dessous / Read in French below](#version-française)*

---

## English Version

> **⚠️ Compatibility:** Compatible with **Snapmaker U1 Official Stock Firmware V2.2.0+** as well as **`paxx12` Extended Firmware builds based on V2.2.0+** (with Root Access / SSH enabled). If you are still running an older `paxx12` build (`<= 2.1.2`), use [SnapmakerU1-PhaseStepping-Mod](https://github.com) instead.

### What this mod does (1-Click Install)
- **Unlocks Phase Stepping Calibration:** Expands motor calibration range from `205 mm/s` / `395 Hz` to **`300 mm/s` / `750 Hz`**, doubles travel distance (**`200 mm`**), unlocks **100% correction amplitude (`31.75`)**, and runs **4-harmonic / 4-pass (`PER_DIRECTION`)** calibration directly from the touchscreen button.
- **1-Password Install & SSH Auto-Fix:** Streamed `tar | ssh` transfer (you only enter your `root` password **once**) with automatic `ssh-keygen -R` host-key cleanup to prevent SSH connection blocks.
- **Safe & Reversible:** Automatically creates a timestamped backup of your `printer.cfg` (`printer.cfg.bak_YYYYMMDD_HHMMSS`) before applying any changes.

### Installation (Windows / macOS / Linux)
1. Enable **Advanced Mode** and **Root Access (SSH)** on your Snapmaker U1 touchscreen (if not already enabled):
   - Go to **Maintenance → Advanced Mode** and enable it.
   - Go to **Maintenance → Root Access (SSH)** and enable it.
2. Download **`SnapmakerU1-Unlocked-PhaseStepping-Calibration-v1.0.0.zip`** from **[Releases](../../releases)**, extract it, and open the extracted folder.
3. Run the installer for your system:
   - **Windows:** Double-click **`Installer_Unlocked_PhaseStepping_V2.2.bat`**.
   - **macOS / Linux:** Double-click **`Installer_Unlocked_PhaseStepping_V2.2.command`** (or run `chmod +x Installer_Unlocked_PhaseStepping_V2.2.command && ./Installer_Unlocked_PhaseStepping_V2.2.command` in Terminal).
4. Enter your printer's IP address and the `root` password (`snapmaker`) **once** *(nothing appears on screen while typing the password, this is normal)*.
5. Once Klipper restarts, go to your Snapmaker U1 touchscreen and launch **Calibration → Motor Vibration Compensation** (*Phase Stepping*) to execute the unlocked calibration.

### Optional Bonus: Add the `RESULTAT_PHASE_STEPPING` Button in Fluidd (Windows & macOS)
> **💡 Works even on 100% Stock Firmware V2.2.0+:** You can install this standalone diagnostic button **before or after** installing the unlocked calibration mod above to compare your active calibration points and applied correction percentages (`stepper_x` and `stepper_y`) before vs. after.

1. Download the add-on for your system from the **[Releases](../../releases)** page:
   - **Windows:** **`Installer_Bouton_Resultat_PhaseStepping.bat`**
   - **macOS:** **`Installer_Bouton_Resultat_PhaseStepping_Mac.zip`** *(extract it and double-click **`Installer_Bouton_Resultat_PhaseStepping.command`**)*
2. Enter your printer's IP address and `root` password (`snapmaker`).
3. Refresh **Fluidd (`F5` / `Cmd+R`)** and click the **`RESULTAT_PHASE_STEPPING`** button to check your active X and Y calibration results in 1 click.

### Disclaimer
- Use this mod at your own risk. This software is provided "as is", without warranty of any kind.
- The author cannot be held responsible for any hardware, software, or warranty-related damage resulting from its installation or use.
- Always supervise your printer during initial calibration moves.

---

## Version Française

> **⚠️ Compatibilité :** Compatible avec le **firmware officiel Snapmaker U1 V2.2.0+** ainsi qu'avec les **versions du firmware étendu `paxx12` basées sur la V2.2.0+** (avec Accès Root / SSH activé). Si vous utilisez encore une ancienne version `paxx12` (`<= 2.1.2`), utilisez [SnapmakerU1-PhaseStepping-Mod](https://github.com).

### Ce que fait ce mod (Installation en 1 clic)
- **Débride la calibration Phase Stepping :** Étend la mesure de `205 mm/s` / `395 Hz` à **`300 mm/s` / `750 Hz`**, double la course (**`200 mm`**), libère **100 % de l'amplitude de correction (`31.75`)** et exécute la calibration sur **4 harmoniques / 4 passes (`PER_DIRECTION`)** directement depuis le bouton de l'écran tactile.
- **Installation en 1 seul mot de passe & anti-blocage SSH :** Envoi direct `tar | ssh` (mot de passe `root` demandé **une seule fois**) avec nettoyage automatique de la clé SSH (`ssh-keygen -R`) pour éviter tout blocage de connexion.
- **100 % Sûr & Réversible :** Crée automatiquement une sauvegarde horodatée de votre `printer.cfg` (`printer.cfg.bak_YYYYMMDD_HHMMSS`) avant toute modification.

### Installation (Windows / macOS / Linux)
1. Activez le **Mode Avancé** et l'**Accès Root (SSH)** sur l'écran tactile de votre Snapmaker U1 (si ce n'est pas déjà fait) :
   - Allez dans **Maintenance → Mode avancé** et activez-le.
   - Allez dans **Maintenance → Accès root (SSH)** et activez-le.
2. Téléchargez **`SnapmakerU1-Unlocked-PhaseStepping-Calibration-v1.0.0.zip`** dans **[Releases](../../releases)**, décompressez-le et ouvrez le dossier extrait.
3. Lancez l'installateur correspondant à votre système :
   - **Windows :** Double-cliquez sur **`Installer_Unlocked_PhaseStepping_V2.2.bat`**.
   - **macOS / Linux :** Double-cliquez sur **`Installer_Unlocked_PhaseStepping_V2.2.command`** (ou lancez `chmod +x Installer_Unlocked_PhaseStepping_V2.2.command && ./Installer_Unlocked_PhaseStepping_V2.2.command` dans le Terminal).
4. Saisissez l'adresse IP de votre imprimante et le mot de passe `root` (`snapmaker`) **une seule fois** *(il est normal que rien ne s'affiche à l'écran pendant la frappe du mot de passe)*.
5. Une fois Klipper redémarré, rendez-vous sur l'écran tactile de la Snapmaker U1 et allez dans **Calibration → Compensation des vibrations du moteur** (*Phase Stepping*) pour exécuter la calibration débridée.

### Bonus (Optionnel) : Ajouter le bouton `RESULTAT_PHASE_STEPPING` dans Fluidd (Windows & macOS)
> **💡 Fonctionne même sur le firmware V2.2.0+ 100 % d'origine :** Vous pouvez installer ce bouton autonome **avant ou après** le mod de débridage ci-dessus afin de comparer en 1 clic le nombre de points actifs et le pourcentage de correction appliqué sur vos moteurs X et Y avant et après modification.

1. Téléchargez l'add-on correspondant à votre système depuis la page **[Releases](../../releases)** :
   - **Windows :** **`Installer_Bouton_Resultat_PhaseStepping.bat`**
   - **macOS :** **`Installer_Bouton_Resultat_PhaseStepping_Mac.zip`** *(décompressez-le puis double-cliquez sur **`Installer_Bouton_Resultat_PhaseStepping.command`**)*
2. Saisissez l'adresse IP de votre imprimante et votre mot de passe `root` (`snapmaker`).
3. Actualisez **Fluidd (`F5` / `Cmd+R`)** et cliquez sur le bouton **`RESULTAT_PHASE_STEPPING`** pour vérifier vos résultats de calibration X et Y en 1 clic.

### Avertissement
- Utilisez ce mod à vos propres risques. Ce logiciel est fourni « en l'état », sans aucune garantie.
- L'auteur ne pourra en aucun cas être tenu responsable des éventuels dommages matériels, logiciels ou liés à la garantie résultant de son installation ou de son utilisation.
- Surveillez toujours votre imprimante lors des mouvements de calibration.
