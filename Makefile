# Blood -> WebAssembly -> C -> MIPS -> EBOOT.PBP. Run inside `nix develop`, or use `nix build`.
BUILD ?= build
GEN := $(BUILD)/gen
CC := psp-gcc
PSPSDK := $(shell psp-config --pspsdk-path)
WASM2C_RT ?= $(dir $(shell command -v wasm2c))../share/wabt/wasm2c
WASM2C_INCLUDE ?= $(dir $(shell command -v wasm2c))../include

CFLAGS := -O2 -G0 -Wall -std=gnu11 -DNDEBUG -D_PSP_FW_VERSION=600 \
	-DWASM_RT_USE_MMAP=0 -DWASM_RT_TRAP_HANDLER=hemo_trap \
	-Ipsp/include -I$(GEN) -I$(WASM2C_RT) -I$(WASM2C_INCLUDE) -I$(PSPSDK)/include
LDFLAGS := -specs=$(PSPSDK)/lib/prxspecs -Wl,-q,-T$(PSPSDK)/lib/linkfile.prx -Wl,-zmax-page-size=128
LIBS := -L$(PSPSDK)/lib -lpspdebug -lpspdisplay -lpspge -lpspctrl -lpspaudio -lm

OBJS := $(addprefix $(BUILD)/,main.o hemo_wasm.o wasm-rt-impl.o wasm-rt-mem-impl.o)

.DELETE_ON_ERROR:
.PHONY: all clean psp psp-bridge
all: $(BUILD)/EBOOT.PBP

$(GEN)/hemo.wasm: package.blood $(wildcard game/*.blood)
	mkdir -p $(GEN)
	BLOOD_CPU=-mno-simd128 blood build hemo --target wasm32-unknown-unknown --emit cdylib \
		--opt 2 --emit-header $(GEN)/hemo.h -o $@

$(GEN)/hemo_wasm.c: $(GEN)/hemo.wasm
	wasm2c $< -n hemo -o $@

$(BUILD)/%.o: psp/%.c $(GEN)/hemo_wasm.c
	$(CC) $(CFLAGS) -c $< -o $@
$(BUILD)/%.o: $(GEN)/%.c
	$(CC) $(CFLAGS) -Wno-unused -c $< -o $@
$(BUILD)/%.o: $(WASM2C_RT)/%.c $(GEN)/hemo_wasm.c
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/hemo.elf: $(OBJS)
	$(CC) $(LDFLAGS) $^ $(PSPSDK)/lib/prxexports.o $(LIBS) -o $@
	psp-fixup-imports $@

$(BUILD)/hemo.prx: $(BUILD)/hemo.elf
	psp-prxgen $< $@

$(BUILD)/EBOOT.PBP: $(BUILD)/hemo.prx
	mksfoex -d MEMSIZE=1 Hemo $(BUILD)/PARAM.SFO
	pack-pbp $@ $(BUILD)/PARAM.SFO NULL NULL NULL NULL NULL $< NULL

# On a real PSP running PSPLINK: keep `make psp-bridge` running, then `make psp` loads the latest build.
PSPSH := pspsh -h $(BUILD)/.pspsh.hist -t 10000
psp-bridge:
	mkdir -p $(BUILD)
	usbhostfs_pc $(BUILD)
psp: $(BUILD)/hemo.prx
	$(PSPSH) -e reset
	sleep 4
	$(PSPSH) -e "ldstart host0:/hemo.prx"

clean:
	rm -rf $(BUILD)
