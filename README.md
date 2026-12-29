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

- `game/`: all rules and rendering, in Blood. It writes GPU vertices straight into shared memory.
- `psp/main.c`: input, GPU, sound and exit handling.
- `make SELFTEST=1 BUILD=build-selftest`: plays scripted input, dumps frames as raw RGBA and quits. Run it with `ppsspp --graphics=software`, or the dumps are black.
