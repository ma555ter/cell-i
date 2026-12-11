#include <stdio.h>
#include <stdint.h>
#include <string.h>

typedef struct {
    uint32_t phase, mod_24, direction, entropy_arrow;
    uint32_t next_unpack, next_archive, turns_to_close, closed;
    uint32_t sector, phase_total;
} Cell;

extern uint32_t step_cell(Cell*);
extern uint32_t step_cell_fallback(Cell*);
extern uint32_t step_cell_mulx(Cell*);

static Cell initial_cell(void) {
    Cell c = {1, 1, 0, 0, 2, 0, 504, 0, 0, 1};
    return c;
}

int main(void) {
    Cell a = initial_cell();
    Cell b = initial_cell();
    Cell c = initial_cell();
    for (int i = 0; i < 504; i++) {
        uint32_t ra = step_cell(&a);
        uint32_t rb = step_cell_fallback(&b);
        uint32_t rc = step_cell_mulx(&c);
        if (ra != rb || memcmp(&a, &b, sizeof(Cell)) != 0) {
            printf("MISMATCH IFUNC vs fallback at step %d\n", i);
            return 1;
        }
        if (rb != rc || memcmp(&b, &c, sizeof(Cell)) != 0) {
            printf("MISMATCH fallback vs mulx at step %d\n", i);
            return 1;
        }
    }
    printf("OK: 504 steps identical across IFUNC, fallback, mulx\n");
    return 0;
}
