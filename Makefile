CC      := arm-none-eabi-gcc
SIZE    := arm-none-eabi-size
OBJDUMP := arm-none-eabi-objdump
READELF := arm-none-eabi-readelf
NM      := arm-none-eabi-nm
QEMU    := qemu-system-arm

CPU     ?= cortex-m0
LDSCRIPT:= qemu_m0.ld
TARGET  := firmware

CFLAGS  := -mcpu=$(CPU) -mthumb -O0 -ffreestanding -Wall -Wextra -g
LDFLAGS := -T $(LDSCRIPT) -nostdlib -Wl,-Map=$(TARGET).map

SRCS    := startup.c main.c
OBJS    := $(SRCS:.c=.o)

.PHONY: all elf size dump headers symbols qemu clean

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
	$(QEMU) -M microbit -kernel $< -nographic -S -gdb tcp::1234

clean:
	rm -f $(OBJS) $(TARGET).elf $(TARGET).map