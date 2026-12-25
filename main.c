#include <stdint.h>

volatile uint32_t result = 0;

int main(void) {
    uint32_t a = 17;
    uint32_t b = 25;
    result = (a + b) * 2;
    while (1) {}
}
