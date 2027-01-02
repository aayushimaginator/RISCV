#define REG(a)  (*(volatile unsigned int *)(a))
#define BYTE(a) (*(volatile unsigned char *)(a))
#define LED     0x10000000u
#define TX      0x10000004u
#define STAT    0x10000008u
#define MUL_A   0x10000020u
#define MUL_B   0x10000024u
#define MUL_LO  0x10000028u

static void putch(char c)
{
    while (REG(STAT) & 1u) {
    }
    REG(TX) = c;
}

static void print(const char *s)
{
    while (*s) {
        putch(*s);
        s++;
    }
}

static unsigned int fencei(void)
{
    unsigned int r;
    __asm__ volatile (
        "la t0, 1f\n"
        "lw t2, 0(t0)\n"
        "li t1, 0x06400693\n"
        "sw t1, 0(t0)\n"
        "fence.i\n"
        "1: li a3, 1\n"
        "mv %0, a3\n"
        "sw t2, 0(t0)\n"
        "fence.i\n"
        : "=r"(r) : : "t0", "t1", "t2", "a3", "memory");
    return r;
}

int main(void)
{
    unsigned int f, l, m;

    f = fencei();

    REG(LED) = 0;
    BYTE(LED + 1) = 0x5A;
    l = REG(LED);

    REG(MUL_A) = 3;
    BYTE(MUL_A) = 7;
    REG(MUL_B) = 5;
    __asm__ volatile ("nop\n nop\n nop\n nop");
    m = REG(MUL_LO);

    REG(LED) = (f == 100 && l == 0x5A00 && m == 15) ? 0xAAAA : 0x0001;

    while (1) {
        print(f == 100 ? "fence.i ok\r\n" : "fence.i FAIL\r\n");
        print(l == 0x5A00 ? "sb mmio ok\r\n" : "sb mmio FAIL\r\n");
        print(m == 15 ? "mul guard ok\r\n" : "mul guard FAIL\r\n");
        if (f == 100 && l == 0x5A00 && m == 15)
            print("ALL PASS\r\n");
        for (volatile int i = 0; i < 2000000; i++) {
        }
    }
}
