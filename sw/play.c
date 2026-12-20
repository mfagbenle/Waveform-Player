/*
 * play.c - load a waveform into the waveform player's memory.
 *
 * Usage:   sudo ./play <file.bin>
 * Build:   gcc -O2 -Wall -o play play.c
 *
 * The file must be exactly 1,048,576 bytes: 524,288 int16 samples,
 * little-endian, sample 0 first.
 *
 * The FPGA loops this memory to the DAC nonstop, so the new waveform
 * starts playing as the copy runs. Load the bitstream and run the clock
 * script first. If this dies with "Bus error", the bitstream isn't loaded
 * or PLAYER_BASE doesn't match the block design.
 */

#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

#define PLAYER_BASE  0xA0200000UL        /* AXI BRAM controller, from the block design */
#define PLAYER_BYTES (1024 * 1024)       /* 1 MiB = 32,768 words of 256 bits          */
#define PLAYER_WORDS (PLAYER_BYTES / 4)  /* copied as 32-bit words                    */

int main(int argc, char **argv)
{
    if (argc != 2) {
        fprintf(stderr, "usage: %s <file.bin>\n", argv[0]);
        return 1;
    }
    const char *path = argv[1];

    /* 1. Check the size, then read the whole file into RAM.
     *    A bad file is rejected before anything touches the hardware. */
    struct stat st;
    if (stat(path, &st) != 0) {
        perror(path);
        return 1;
    }
    if (st.st_size != PLAYER_BYTES) {
        fprintf(stderr, "%s is %lld bytes; it must be exactly %d\n",
                path, (long long)st.st_size, PLAYER_BYTES);
        return 1;
    }

    uint32_t *buf = malloc(PLAYER_BYTES);
    FILE *f = fopen(path, "rb");
    if (!buf || !f) {
        perror(path);
        return 1;
    }
    size_t got = fread(buf, 1, PLAYER_BYTES, f);
    fclose(f);
    if (got != PLAYER_BYTES) {
        fprintf(stderr, "%s: short read (%zu bytes)\n", path, got);
        return 1;
    }

    /* 2. Map the player's memory through /dev/mem. */
    int fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd < 0) {
        perror("/dev/mem (run with sudo)");
        return 1;
    }
    void *map = mmap(NULL, PLAYER_BYTES, PROT_READ | PROT_WRITE, MAP_SHARED,
                     fd, (off_t)PLAYER_BASE);
    if (map == MAP_FAILED) {
        perror("mmap");
        return 1;
    }
    volatile uint32_t *mem = map;

    /* 3. Copy one 32-bit word at a time. */
    for (size_t i = 0; i < PLAYER_WORDS; i++)
        mem[i] = buf[i];

    /* 4. Read it all back to prove it landed where we think it did. */
    size_t bad = 0;
    for (size_t i = 0; i < PLAYER_WORDS; i++)
        if (mem[i] != buf[i])
            bad++;

    munmap(map, PLAYER_BYTES);
    close(fd);
    free(buf);

    if (bad) {
        fprintf(stderr, "verify FAILED: %zu of %d words differ\n",
                bad, PLAYER_WORDS);
        return 1;
    }
    printf("loaded %s at 0x%08lX, all %d words verified\n",
           path, PLAYER_BASE, PLAYER_WORDS);
    return 0;
}
