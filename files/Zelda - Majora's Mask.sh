#!/bin/bash
# JimmyOS launcher for 2 Ship 2 Harkinian (Majora's Mask) on the Miyoo Flip.
# Based on the PortMaster Multiverse launcher (2026-11-30). Changes: mm.o2r is
# built by running otrgen directly, so it needs no PortMaster patcher runtime,
# and the messages say where the ROM goes.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# Zlyme starts ports in its light CPU class (648 MHz floor). This is a 3D
# game, so ask for the class Zlyme gives its N64 emulators (1104 MHz floor).
# NextUI goes back to its own class on exit. Other firmwares skip this.
command -v zlyme-governor >/dev/null 2>&1 && zlyme-governor emu n64 >/dev/null 2>&1

GAMEDIR="/$directory/ports/soh2"

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG=$sdl_controllerconfig

cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
$ESUDO chmod +x "$GAMEDIR/2s2h.elf.${DEVICE_ARCH}" "$GAMEDIR/assets/otrgen"

# Start in the game with the settings menu closed.
sed -i 's/"Menu": *1/"Menu": 0/' 2ship2harkinian.json

# A new 2s2h or 2ship.o2r needs mm.o2r built again from the same ROM.
if [ -f mm.o2r ] && { [ "2s2h.elf.${DEVICE_ARCH}" -nt mm.o2r ] || [ 2ship.o2r -nt mm.o2r ]; }; then
  rm -f mm.o2r
fi

if [ ! -f mm.o2r ]; then
  if ! ls "$GAMEDIR/baseroms/"*.*64 >/dev/null 2>&1; then
    pm_message "Majora's Mask needs its ROM. Copy it to Roms/Ports (PORTS)/soh2/baseroms on the SD card."
    sleep 8
    pm_finish
    exit 0
  fi
  pm_message "Building the game data from your ROM. This takes 5 to 10 minutes."
  export controlfolder DEVICE_ARCH
  bash "$GAMEDIR/assets/otrgen"
  if [ ! -f mm.o2r ]; then
    pm_message "That ROM could not be used. Only the USA N64 or USA GameCube versions work. See soh2/assets/otrlog.txt."
    sleep 8
    pm_finish
    exit 1
  fi
fi

# Keep the settings windows inside the 640x480 screen.
if [ -f imgui.ini ]; then
  awk '/^\[/ { main = ($0 ~ /^\[Window\]\[Main/) }
    !main && /^Pos=/ { $0 = "Pos=30,30" }
    !main && /^Size=/ { $0 = "Size=400,300" }
    { print }' imgui.ini > imgui.ini.tmp && mv -f imgui.ini.tmp imgui.ini
fi

$GPTOKEYB "2s2h.elf.${DEVICE_ARCH}" -c "soh2.gptk" &
pm_platform_helper "2s2h.elf.${DEVICE_ARCH}" >/dev/null
./2s2h.elf.${DEVICE_ARCH}

rm -rf "$GAMEDIR/logs"
pm_finish
