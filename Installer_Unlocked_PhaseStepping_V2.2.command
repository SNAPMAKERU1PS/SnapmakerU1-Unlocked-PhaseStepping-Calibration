#!/bin/bash
cd "$(dirname "$0")" || exit 1
pause() { echo; read -r -p "Press Enter to close..." _; }

echo "===================================================================="
echo "  SNAPMAKER U1 V2.2.0+ UNLOCKED PHASE STEPPING CALIBRATION (macOS)"
echo "===================================================================="
echo

if [ ! -f "install_v220.sh" ]; then
  echo "[ERROR] install_v220.sh is missing!"
  pause
  exit 1
fi

read -r -p "Enter your Snapmaker U1 IP address (e.g. 192.168.1.144): " IP_U1
IP_U1="$(echo "$IP_U1" | tr -d '[:space:]')"
[ -z "$IP_U1" ] && exit 1

ssh-keygen -R "$IP_U1" >/dev/null 2>&1

echo
echo "Connecting (type root password ONCE, default: snapmaker)..."
tar -cf - install_v220.sh | ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "root@$IP_U1" "tar -xf - -C /tmp && sh /tmp/install_v220.sh && rm -f /tmp/install_v220.sh"

echo
echo "DONE! Run Motor Vibration Calibration (Phase Stepping) from the touchscreen."
pause
