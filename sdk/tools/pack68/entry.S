.text
.global _start
_start:
    move.l %d1,-(%sp)
    move.l %d0,-(%sp)
    move.l %a1,-(%sp)
    move.l %a0,-(%sp)
    bsr.w unpack
    lea 16(%sp),%sp
    rts
