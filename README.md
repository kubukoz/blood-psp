# Hemo

A proof-of-concept PSP game written in [Blood](https://github.com/anomalyco/blood). You're a white blood cell: shoot viruses, don't shoot red cells, touch them to collect oxygen. Runs in PPSSPP and on a real PSP.

```sh
nix run                # play in PPSSPP
nix build              # result/PSP/GAME/HEMO/EBOOT.PBP
nix develop            # blood, psp-gcc, wasm2c and ppsspp; then `make`, `blood test`
```

Controls: D-pad or stick to move, X to shoot, START to begin or pause.

To play on a PSP with custom firmware, download the zip from the [latest release](https://github.com/kubukoz/blood-psp/releases/latest) and unpack it to the root of the memory stick, or build it and copy `result/PSP` there. The game appears under Game → Memory Stick.

### Over USB, without copying

Copy `share/psplink` from `nix build .#psplink` to `PSP/GAME` and launch it on the PSP. Then, in `nix develop`:

```sh
make psp-bridge        # leave this running
make psp               # build and start the game on the PSP
pspsh -e "scrshot host0:/screen.bmp"   # saves to build/
```

`make psp` resets PSPLINK first. A PSP once froze when reset while connected to Wi-Fi, so quit anything that's online before running it. If it freezes, hold the power switch for about 10 seconds.

## How it works

Blood can't target the PSP's MIPS CPU, so: Blood → `wasm32` → C (`wasm2c`) → `psp-gcc` → `EBOOT.PBP`.

- `game/`: the whole game in Blood: rules, rendering, sound synthesis, and the GPU's command list.
- `psp/main.c`: only what needs the PSP's own API. It reads the controller, starts the GPU on what Blood wrote, plays the samples Blood made, and handles HOME and crashes.

## Licence

Copyright 2026 Jakub Kozłowski. Licensed under the [Apache License 2.0](LICENSE).
