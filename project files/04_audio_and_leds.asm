all_leds_off:
        bic.b   #0xBF, &P1OUT
        bic.b   #BIT0, &P2OUT
        ret

show_led:
        call    #all_leds_off
        tst.w   R12
        jz      sl_ret
        cmp.w   #8, R12
        jeq     sl_led8
        jge     sl_ret
        mov.b   LED_P1_MASK(R12), R13
        bis.b   R13, &P1OUT
        ret
sl_led8:
        bis.b   #BIT0, &P2OUT
sl_ret:
        ret

stop_sound:
        mov.w   #0, &TA0CTL
        mov.w   #0, &TA1CTL
        mov.w   #OUTMOD_0, &TA0CCTL1
        mov.w   #OUTMOD_0, &TA1CCTL1
        ret

play_note:
        tst.w   R12
        jz      pn_silent
        cmp.w   #9, R12
        jge     pn_silent

        mov.w   R12, R13
        rla.w   R13

        mov.w   MELODY_CCR0(R13), R14
        mov.w   R14, &TA0CCR0
        rra.w   R14
        mov.w   R14, &TA0CCR1
        mov.w   #OUTMOD_7, &TA0CCTL1
        mov.w   #TASSEL_2|MC_1|TACLR, &TA0CTL

        mov.w   HARMONY_CCR0(R13), R14
        mov.w   R14, &TA1CCR0
        rra.w   R14
        mov.w   R14, &TA1CCR1
        mov.w   #OUTMOD_7, &TA1CCTL1
        mov.w   #TASSEL_2|MC_1|TACLR, &TA1CTL
        ret

pn_silent:
        call    #stop_sound
        ret

delay_ticks:
        mov.w   &TICK_CNT, R13
dt_loop:
        mov.w   &TICK_CNT, R14
        sub.w   R13, R14
        cmp.w   R12, R14
        jlo     dt_loop
        ret

mode_cue:
        push.w  R5
        mov.w   R12, R5
        call    #stop_sound
mc_loop:
        bis.b   #0xBF, &P1OUT
        bis.b   #BIT0, &P2OUT
        mov.w   #8, R12
        call    #delay_ticks
        call    #all_leds_off
        mov.w   #8, R12
        call    #delay_ticks
        dec.w   R5
        jnz     mc_loop
        pop.w   R5
        ret
