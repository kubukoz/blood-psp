# Hemo

A proof-of-concept PSP game written in [Blood](https://github.com/anomalyco/blood). You're a white blood cell: shoot viruses, don't shoot red cells, touch them to collect oxygen. Runs in PPSSPP and on a real PSP.

```sh
nix run                # play in PPSSPP
nix build              # result/PSP/GAME/HEMO/EBOOT.PBP
nix develop            # blood, psp-gcc, wasm2c and ppsspp; then `make`, `blood test`
```

Controls: D-pad or stick to move, X to shoot, START to begin or pause.

To play on a PSP with custom firmware, copy `result/PSP` to the root of its memory stick.

## How it works

Blood can't target the PSP's MIPS CPU, so: Blood → `wasm32` → C (`wasm2c`) → `psp-gcc` → `EBOOT.PBP`.

- `game/`: the whole game in Blood: rules, rendering, sound synthesis, and the GPU's command list.
- `psp/main.c`: only what needs the PSP's own API. It reads the controller, starts the GPU on what Blood wrote, plays the samples Blood made, and handles HOME and crashes.
