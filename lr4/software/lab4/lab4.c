/* ЛР4. Проверка четырёх регистров APB из ЛР2 через Avalon-MM. */
#include "system.h"
#include "io.h"
#include "altera_avalon_pio_regs.h"
#include "sys/alt_stdio.h"
#include "unistd.h"

enum { PATTERN, DATE, SURNAME, NAME };
#define GROUP_NUMBER 15u
#define DATE_VALUE 0x18112026u
#define SURNAME_VALUE 0x4F726C6Fu /* Orlo */
#define NAME_VALUE 0x446D6974u   /* Dmit */

static const char *const labels[] = {"PATTERN", "DATE", "SURNAME", "NAME"};
static unsigned int errors;

static void write_reg(unsigned int reg, unsigned int value)
{
    IOWR(APB_REGS_BASE, reg, value);
}

static unsigned int read_reg(unsigned int reg)
{
    return IORD(APB_REGS_BASE, reg);
}

static void expect(unsigned int reg, unsigned int expected)
{
    unsigned int actual = read_reg(reg);

    if (actual == expected)
        alt_printf("OK %s = %x\n", labels[reg], actual);
    else {
        alt_printf("ERROR %s = %x, expected %x\n", labels[reg], actual, expected);
        ++errors;
    }
}

static void load_profile(void)
{
    write_reg(PATTERN, GROUP_NUMBER);
    write_reg(DATE, DATE_VALUE);
    write_reg(SURNAME, SURNAME_VALUE);
    write_reg(NAME, NAME_VALUE);
}

static void run_tests(void)
{
    write_reg(PATTERN, 0x12345678);
    expect(PATTERN, 0xAAAAAAAA);
    write_reg(PATTERN, 1);
    expect(PATTERN, 0x55555555);

    load_profile();
    expect(PATTERN, 0x55555555);
    expect(DATE, DATE_VALUE);
    expect(SURNAME, SURNAME_VALUE);
    expect(NAME, NAME_VALUE);

    if (errors == 0)
        alt_putstr("TEST PASSED\n");
    else
        alt_printf("TEST FAILED, errors: %x\n", errors);
}

static void show_register(unsigned int selected)
{
    unsigned int value = read_reg(selected);
    unsigned int low_byte = value & 0xFF;

    IOWR_ALTERA_AVALON_PIO_DATA(HEX_BCD_BASE, low_byte);
    IOWR_ALTERA_AVALON_PIO_DATA(LEDR_BASE, low_byte | (errors ? 0x200 : 0));
    IOWR_ALTERA_AVALON_PIO_DATA(LEDG_BASE, 1u << selected);
    alt_printf("%s = %x, HEX = %x\n", labels[selected], value, low_byte);
}

int main(void)
{
    unsigned int previous = 0;
    unsigned int selected = PATTERN;

    alt_putstr("LR4: APB registers over Avalon-MM\n---- tests ----\n");
    run_tests();
    alt_putstr("---- board ----\n");
    alt_putstr("KEY1: write SW7-0 to PATTERN, KEY2: load profile, KEY3: next register\n");
    show_register(selected);

    for (;;) {
        unsigned int keys = ~IORD_ALTERA_AVALON_PIO_DATA(KEYS_BASE) & 7;
        unsigned int pressed = keys & ~previous;
        previous = keys;

        if (pressed & 1) {
            unsigned int data = IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE) & 0xFF;
            write_reg(PATTERN, data);
            selected = PATTERN;
            alt_printf("KEY1 WRITE = %x\n", data);
            show_register(selected);
        }
        if (pressed & 2) {
            load_profile();
            selected = PATTERN;
            alt_putstr("KEY2 PROFILE LOADED\n");
            show_register(selected);
        }
        if (pressed & 4) {
            selected = (selected + 1) & 3;
            show_register(selected);
        }
        usleep(20000);
    }
}
