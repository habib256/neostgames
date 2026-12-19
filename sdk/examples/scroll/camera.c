#include "ng_scroll.h"

/* Le moteur fournit le point d'entrée de la machine détectée.
   Toute la boucle par pixel reste dans le module 68000. */
void camera(ng_scroll_fn draw, const void *sky, void *page, unsigned long x)
{
    if (x > 64) x = 64;
    draw(sky, page, x, 192, 200);
}
