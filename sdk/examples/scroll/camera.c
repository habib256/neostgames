#include "ng_scroll.h"

/* Vérifier à la compilation la largeur des arguments empilés par GCC. */
_Static_assert(sizeof(void *) == 4 && sizeof(unsigned long) == 4 && sizeof(ng_scroll_fn) == 4, "Expected 32-bit m68k ABI");

/* Le moteur fournit le point d'entrée de la machine détectée.
   Toute la boucle par pixel reste dans le module 68000. */
void camera(ng_scroll_fn draw, const void *sky, void *page, unsigned long x)
{
    if (x > 64) x = 64;
    draw(sky, page, x, 192, 200);
}
