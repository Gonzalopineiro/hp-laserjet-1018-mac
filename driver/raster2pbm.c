// CUPS raster (1-bit K, from macOS cgpdftoraster) on stdin -> concatenated PBM (P4) pages on stdout.
#include <cups/raster.h>
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    cups_raster_t *r = cupsRasterOpen(0, CUPS_RASTER_READ);
    cups_page_header2_t h;
    int pages = 0;
    while (cupsRasterReadHeader2(r, &h)) {
        if (h.cupsBitsPerPixel != 1) {
            fprintf(stderr, "ERROR: raster2pbm needs 1-bit raster, got %u\n", h.cupsBitsPerPixel);
            return 1;
        }
        unsigned char *line = malloc(h.cupsBytesPerLine);
        printf("P4\n%u %u\n", h.cupsWidth, h.cupsHeight);
        for (unsigned y = 0; y < h.cupsHeight; y++) {
            cupsRasterReadPixels(r, line, h.cupsBytesPerLine);
            // PBM rows are ceil(width/8) bytes; raster rows may be padded.
            fwrite(line, 1, (h.cupsWidth + 7) / 8, stdout);
        }
        free(line);
        pages++;
    }
    cupsRasterClose(r);
    return pages ? 0 : 1;
}
