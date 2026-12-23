next_rand_key:
        mov.w   &RAND_IDX, R13
        add.w   &TICK_CNT, R13
        and.w   #0x000F, R13
        mov.b   GAME_SEQ(R13), R12
        inc.w   &RAND_IDX
        ret

miss_animation:
        push.w  R5
        mov.w   #7692, &TA0CCR0
        mov.w   #3846, &TA0CCR1
        mov.w   #OUTMOD_7, &TA0CCTL1
        mov.w   #TASSEL_2|MC_1|TACLR, &TA0CTL

        mov.w   #7142, &TA1CCR0
        mov.w   #3571, &TA1CCR1
        mov.w   #OUTMOD_7, &TA1CCTL1
        mov.w   #TASSEL_2|MC_1|TACLR, &TA1CTL

        mov.w   #3, R5
ma_loop:
        call    #all_leds_off
        bis.b   #BIT0|BIT2|BIT4|BIT7, &P1OUT
        mov.w   #10, R12
        call    #delay_ticks

        call    #all_leds_off
        bis.b   #BIT1|BIT3|BIT5, &P1OUT
        bis.b   #BIT0, &P2OUT
        mov.w   #10, R12
        call    #delay_ticks

        dec.w   R5
        jnz     ma_loop

        call    #stop_sound
        call    #all_leds_off
        pop.w   R5
        ret

show_score_bar:
        call    #all_leds_off
        tst.w   R12
        jz      ssb_zero
        mov.b   SCORE_P1_BAR(R12), R13
        bis.b   R13, &P1OUT
        cmp.w   #8, R12
        jl      ssb_hold
        bis.b   #BIT0, &P2OUT
ssb_hold:
        mov.w   #1, R12
        call    #play_note
        mov.w   #15, R12
        call    #delay_ticks
        mov.w   #3, R12
        call    #play_note
        mov.w   #15, R12
        call    #delay_ticks
        mov.w   #5, R12
        call    #play_note
        mov.w   #20, R12
        call    #delay_ticks
        call    #stop_sound
        mov.w   #180, R12
        call    #delay_ticks
        call    #all_leds_off
        ret
ssb_zero:
        mov.w   #2, R12
        call    #mode_cue
        ret

run_game:
        call    #stop_sound
        call    #all_leds_off
        clr.w   &GAME_SCORE

        mov.w   #1, R6
rg_intro:
        mov.w   R6, R12
        call    #show_led
        mov.w   #5, R12
        call    #delay_ticks
        inc.w   R6
        cmp.w   #9, R6
        jl      rg_intro
        call    #all_leds_off
        mov.w   #25, R12
        call    #delay_ticks

        mov.w   #GAME_ROUNDS, R7

rg_round:
rg_wait_rel:
        call    #read_key_debounced
        tst.w   R12
        jnz     rg_wait_rel

        call    #next_rand_key
        mov.w   R12, R8
        call    #show_led
        mov.w   &TICK_CNT, R9

rg_wait_hit:
        call    #read_key_debounced
        cmp.w   #9, R12
        jeq     rg_abort

        tst.w   R12
        jnz     rg_key_got

        mov.w   &TICK_CNT, R13
        sub.w   R9, R13
        cmp.w   #GAME_WIN_TKS, R13
        jlo     rg_wait_hit

        call    #miss_animation
        jmp     rg_next

rg_key_got:
        cmp.w   R8, R12
        jne     rg_wrong

        inc.w   &GAME_SCORE
        mov.w   R8, R12
        call    #play_note
        mov.w   #18, R12
        call    #delay_ticks
        call    #stop_sound
        call    #all_leds_off
        jmp     rg_next

rg_wrong:
        call    #miss_animation

rg_next:
        mov.w   #20, R12
        call    #delay_ticks
        dec.w   R7
        jnz     rg_round

        mov.w   &GAME_SCORE, R12
        call    #show_score_bar
        mov.w   #MODE_FREE, &CUR_MODE
        ret

rg_abort:
        call    #stop_sound
        call    #all_leds_off
        call    #wait_mode_release
        mov.w   #MODE_FREE, &CUR_MODE
        ret

WDT_ISR:
        inc.w   &TICK_CNT
        reti

        .org    WDT_VECTOR
        .word   WDT_ISR

        .org    RESET_VECTOR
        .word   RESET
