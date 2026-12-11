#!/bin/sh
# Remove the HP LaserJet 1018 driver and its printer queue.
sudo lpadmin -x HP_LaserJet_1018 2>/dev/null
sudo rm -rf /Library/Printers/LJ1018
echo "Removed."
