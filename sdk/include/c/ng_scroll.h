#ifndef NG_SCROLL_H
#define NG_SCROLL_H
/* ABI m68k-elf GCC, arguments sur la pile. Les long et pointeurs font 32 bits.
   Utiliser une base paire, 320 pixels minimum, pas multiple de 8 (<= 664).
   Pour le STE, appeler en superviseur au début du retour vertical. */
typedef void (*ng_scroll_fn)(const void *source, void *target,
                             unsigned long x, unsigned long pitch,
                             unsigned long height);
void ng_scroll_st(const void *, void *, unsigned long, unsigned long, unsigned long);
void ng_scroll_ste(const void *, void *, unsigned long, unsigned long, unsigned long);
#endif
