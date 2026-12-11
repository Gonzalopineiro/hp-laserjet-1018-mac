#!/bin/sh
# Install the HP LaserJet 1018 driver on macOS (Apple Silicon or Intel).
# Usage: sh install.sh /path/to/hp-windows-driver.exe [--letter]
set -e
cd "$(dirname "$0")"
D=/Library/Printers/LJ1018
QUEUE=HP_LaserJet_1018
PAPER=A4
EXE=""
for a in "$@"; do
  case "$a" in
    --letter) PAPER=Letter ;;
    *) EXE="$a" ;;
  esac
done

say() { printf '\n==> %s\n' "$1"; }
die() { printf '\nERROR: %s\n' "$1" >&2; exit 1; }

[ "$(uname)" = Darwin ] || die "This installer is for macOS."
xcode-select -p >/dev/null 2>&1 || die "Missing Command Line Tools. Run: xcode-select --install  (then run this again)"

# The firmware is HP's, so it is not in this repo: take it from HP's own Windows driver.
if [ -z "$EXE" ]; then
  EXE=$(ls ~/Downloads/*1018*.exe 2>/dev/null | head -1 || true)
fi
[ -n "$EXE" ] && [ -f "$EXE" ] || die "Pass the HP LaserJet 1018 Windows driver (.exe) from HP's site, e.g.: sh install.sh ~/Downloads/lj1018-HB-pnp-win64-es.exe"

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

say "Building foo2zjs and helpers"
cc -O2 -w -o "$T/foo2zjs" foo2zjs/foo2zjs.c foo2zjs/jbig.c foo2zjs/jbig_ar.c
cc -O2 -w -o "$T/arm2hpdl" foo2zjs/arm2hpdl.c
cc -O2 -w -o "$T/raster2pbm" driver/raster2pbm.c -lcups

say "Extracting firmware from $(basename "$EXE")"
IMG=$(bsdtar -tf "$EXE" 2>/dev/null | grep -i '^hp1018\.img$' | head -1)
[ -n "$IMG" ] || die "No hp1018.img inside $EXE. Is it the HP LaserJet 1018 Windows driver?"
bsdtar -xOf "$EXE" "$IMG" > "$T/hp1018.img"
"$T/arm2hpdl" "$T/hp1018.img" > "$T/sihp1018.dl"
head -c 40 "$T/sihp1018.dl" | grep -q "ENTER LANGUAGE=ACL" || die "Firmware conversion failed."

say "Looking for the printer on USB"
URI=$(lpinfo -v 2>/dev/null | awk '/usb:\/\/.*LaserJet%201018/ {print $2; exit}')
[ -n "$URI" ] || die "HP LaserJet 1018 not found. Plug it in by USB, turn it on and run this again."
echo "$URI"

say "Installing (asks for your Mac password)"
sudo mkdir -p $D
sudo install -m 755 driver/rastertolj1018 "$T/foo2zjs" "$T/raster2pbm" $D/
sudo install -m 644 "$T/sihp1018.dl" driver/LJ1018.ppd $D/
sudo chown -R root:wheel $D
sudo lpadmin -x $QUEUE 2>/dev/null || true
sudo lpadmin -p $QUEUE -E -v "$URI" -P $D/LJ1018.ppd -D "HP LaserJet 1018" -o PageSize=$PAPER

say "Done. Print a test page with:"
echo "  echo 'Hello from macOS' | lp -d $QUEUE"
