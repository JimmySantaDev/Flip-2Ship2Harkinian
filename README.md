# 2 Ship 2 Harkinian for the Miyoo Flip

Zelda: Majora's Mask as a native port, set up for the Miyoo Flip running JimmyOS or Zlyme. The release zip copies straight onto the SD card. No game data is included: you add your own ROM.

## Install

1. Download `Flip-2Ship2Harkinian.zip` from the latest release.
2. Unzip it onto the root of the Flip's main SD card. It adds `Roms/Ports (PORTS)/Ship of Harkinian 2.sh` and the `soh2` folder.
3. Copy your Majora's Mask ROM into `Roms/Ports (PORTS)/soh2/baseroms/`. Only two versions work: the USA N64 cartridge and the USA GameCube Collector's Edition.
4. On the Flip, open Ports and start Ship of Harkinian 2. The first start builds `mm.o2r` from the ROM, which takes 5 to 10 minutes. Then the game starts.

Unzipping a newer release over the card replaces the launcher, the game and `2ship2harkinian.json`. It leaves your ROM and saves alone, and the launcher rebuilds `mm.o2r` when the game needs it.

## Flip settings

| Setting | Value | Why |
| --- | --- | --- |
| Frame rate | 20 (original) | Steady on the RK3566. Try 30 in the menu once it is tested |
| Internal resolution | 1.0 (640x480) | The Flip's screen; nothing is scaled |
| Anti-aliasing | Off | Saves GPU time |
| Texture filter | Linear | One texture read; three-point costs more GPU |
| VSync | On | No tearing; 20 divides the 60 Hz panel evenly |
| D-pad items and ocarina | On | Uses the Flip's D-pad |
| Settings windows | Kept inside 640x480 | The launcher moves them on screen |

## Controls

| Flip | Game |
| --- | --- |
| A / B | A / B |
| Right stick | C buttons |
| L2 or R2 | Z target |
| L1 / R1 | L / R |
| D-pad | Extra item slots, ocarina notes |
| Start | Start |
| Select | Settings menu |
| Menu + Start | Quit to the Flip menu |

## How this repo works

`port.lock` pins the PortMaster Multiverse build by URL and SHA-256. `files/` holds the Flip launcher and settings. `build.py` downloads the pin, checks it, drops the x86_64 builds and writes the SD card zip. Pushing a tag such as `v1` builds the zip in GitHub Actions and publishes it as a release.

The port itself is by [HarbourMasters](https://github.com/HarbourMasters/2ship2harkinian), packaged for handhelds by the [PortMaster](https://portmaster.games) team. This repo only adds the Flip setup.
