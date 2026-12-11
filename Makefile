NASM    := nasm
CC      := gcc
NASMFLAGS := -f elf64 -g -F dwarf
CFLAGS  := -O2 -Wall -Wextra
LDFLAGS := -Wl,-Bsymbolic-functions

SRC     := src/step_cell.asm
OBJ     := build/step_cell.o
LIB     := build/libstepcell.so
TEST    := build/test

.PHONY: all lib test verify clean run

all: lib test verify

build:
mkdir -p build

$(OBJ): $(SRC) | build
$(NASM) $(NASMFLAGS) $< -o $@

$(LIB): $(OBJ)
$(CC) -shared $(LDFLAGS) -o $@ $<

$(TEST): test/test.c $(OBJ) | build
$(CC) $(CFLAGS) -o $@ $< $(OBJ)

lib: $(LIB)
test: $(TEST)
verify:
python3 tools/verify_magic.py
run: $(TEST)
./$(TEST)
clean:
rm -rf build
