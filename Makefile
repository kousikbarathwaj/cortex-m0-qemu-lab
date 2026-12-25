CC      := arm-none-eabi-gcc
SIZE    := arm-none-eabi-size
OBJDUMP := arm-none-eabi-objdump
READELF := arm-none-eabi-readelf
NM      := arm-none-eabi-nm
QEMU    := qemu-system-arm
GDB     := gdb-multiarch

CPU      ?= cortex-m0
LDSCRIPT := qemu_m0.ld
TARGET   := firmware
GDB_PORT ?= 1234

CFLAGS  := -mcpu=$(CPU) -mthumb -O0 -ffreestanding -Wall -Wextra -g
LDFLAGS := -T $(LDSCRIPT) -nostdlib -Wl,-Map=$(TARGET).map

SRCS    := startup.c main.c
OBJS    := $(SRCS:.c=.o)

.PHONY: all elf size dump headers symbols qemu gdb clean

all: elf size

elf: $(TARGET).elf

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).elf: $(OBJS) $(LDSCRIPT)
	$(CC) $(LDFLAGS) $(OBJS) -o $@

size: $(TARGET).elf
	$(SIZE) -A $<

dump: $(TARGET).elf
	$(OBJDUMP) -d -S $<

headers: $(TARGET).elf
	$(READELF) -a $<

symbols: $(TARGET).elf
	$(NM) -n -S $<

qemu: $(TARGET).elf
	$(QEMU) -M microbit -kernel $< -nographic -S -gdb tcp::$(GDB_PORT)

gdb: $(TARGET).elf
	$(GDB) -q $< \
		-ex "set pagination off" \
		-ex "target remote :$(GDB_PORT)"

clean:
	rm -f $(OBJS) $(TARGET).elf $(TARGET).map