# Simple ASM skeleton 

Here's a clean AVR assembly skeleton for the ATmega328P, plus the full toolchain walkthrough.

---

## The Program — `skeleton.asm`---

## Toolchain — Step by Step

### 1. Install the GNU AVR toolchain

**Ubuntu / Debian (or WSL)**
```bash
sudo apt install gcc-avr binutils-avr avrdude
```

**macOS (Homebrew)**
```bash
brew tap osx-cross/avr
brew install avr-binutils avr-gcc avrdude
```

**Windows** — install [WinAVR](https://winavr.sourceforge.net/) or use the Arduino IDE's bundled toolchain at `~/.arduino15/packages/arduino/tools/avr-gcc/`.

---

### 2. Assemble → Object file

```bash
avr-as -mmcu=atmega328p -o skeleton.o skeleton.asm
```

| Flag | Meaning |
|------|---------|
| `-mmcu=atmega328p` | sets the target CPU |
| `-o skeleton.o` | output object file |

---

### 3. Link → ELF executable

```bash
avr-ld -m avr5 -o skeleton.elf skeleton.o
```

`avr5` is the linker architecture name for the ATmega328P (AVR with 128 KB flash).

---

### 4. Convert ELF → Intel HEX (what the programmer flashes)

```bash
avr-objcopy -O ihex -R .eeprom skeleton.elf skeleton.hex
```

---

### 5. Inspect the output (optional but useful for students)

```bash
# Human-readable disassembly
avr-objdump -d skeleton.elf

# Symbol/section map
avr-nm skeleton.elf

# Section sizes (flash vs. SRAM usage)
avr-size --format=avr --mcu=atmega328p skeleton.elf
```

---

### 6. Flash to the Arduino Uno via avrdude

```bash
avrdude -c arduino -p m328p -P /dev/ttyUSB0 -b 115200 -U flash:w:skeleton.hex:i
```

Adjust `-P` to your port (`/dev/ttyACM0` on Linux, `COM3` on Windows, `/dev/cu.usbmodem...` on macOS).

---

### Makefile (convenience wrapper)

```makefile
MCU     = atmega328p
ARCH    = avr5
PORT    = /dev/ttyUSB0
BAUD    = 115200
TARGET  = skeleton

all: $(TARGET).hex

$(TARGET).o: $(TARGET).asm
	avr-as -mmcu=$(MCU) -o $@ $

$(TARGET).elf: $(TARGET).o
	avr-ld -m $(ARCH) -o $@ $

$(TARGET).hex: $(TARGET).elf
	avr-objcopy -O ihex -R .eeprom $< $@

flash: $(TARGET).hex
	avrdude -c arduino -p m328p -P $(PORT) -b $(BAUD) -U flash:w:$<:i

disasm: $(TARGET).elf
	avr-objdump -d $

clean:
	rm -f *.o *.elf *.hex
```

Run `make`, `make flash`, or `make disasm` as needed.

---

### Key concepts the skeleton illustrates

- **Vector table** — must start at address `0x0000`; each slot is an `rjmp` to the appropriate handler
- **Stack pointer init** — the hardware does *not* initialize SP on reset; it must be done in software before any `call`/`push`
- **Sections** — `.vectors`, `.text`, `.data`, `.bss` map directly to what the linker places in flash vs. SRAM
- **`r1` as the zero register** — GCC and most AVR conventions keep `r1 = 0` at all times; `eor r1,r1` establishes that
