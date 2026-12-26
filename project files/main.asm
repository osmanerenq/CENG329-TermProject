        .cdecls C,LIST,"msp430.h"
        .def    RESET

MODE_FREE       .equ    0
MODE_RECORD     .equ    1
MODE_PLAYBACK   .equ    2
MODE_GAME       .equ    3

DEBOUNCE_TICKS  .equ    3
DOUBLE_TAP_TKS  .equ    40
LONG_PRESS_TKS  .equ    50
GAME_ROUNDS     .equ    8
GAME_WIN_TKS    .equ    150
MAX_EVENTS      .equ    192

TICK_CNT        .equ    0x0200
CUR_MODE        .equ    0x0202
REC_LEN         .equ    0x0204
CUR_KEY         .equ    0x0206
RAW_KEY         .equ    0x0208
DEB_CNT         .equ    0x020A
ACTIVE_NOTE     .equ    0x020C
NOTE_START      .equ    0x020E
REC_STARTED     .equ    0x0210
GAME_SCORE      .equ    0x0212
RAND_IDX        .equ    0x0214
REC_BUF         .equ    0x0220

        .text
        .retain
        .retainrefs

MELODY_CCR0:
        .word   0, 3821, 3404, 3033, 2862, 2550, 2272, 2024, 1910

HARMONY_CCR0:
        .word   0, 2550, 2272, 2024, 1910, 1702, 1516, 1350, 1275

LED_P1_MASK:
        .byte   0x00, BIT0, BIT1, BIT2, BIT3, BIT4, BIT5, BIT7, 0x00

SCORE_P1_BAR:
        .byte   0x00, 0x01, 0x03, 0x07, 0x0F, 0x1F, 0x3F, 0xBF, 0xBF

GAME_SEQ:
        .byte   1, 5, 3, 7, 2, 8, 4, 6, 3, 1, 6, 4, 8, 2, 7, 5
        .align  2

RESET:
        mov.w   #__STACK_END, SP

        mov.b   &CALBC1_1MHZ, &BCSCTL1
        mov.b   &CALDCO_1MHZ, &DCOCTL

        mov.w   #WDT_MDLY_8, &WDTCTL
        bis.b   #WDTIE, &IE1

        mov.b   #0xFF, &P1DIR
        mov.b   #0x00, &P1OUT
        mov.b   #BIT6, &P1SEL

        mov.b   #BIT1, &P2SEL
        mov.b   #BIT0|BIT1|BIT2|BIT3|BIT4, &P2DIR
        mov.b   #BIT5|BIT6|BIT7, &P2REN
        mov.b   #BIT2|BIT3|BIT4|BIT5|BIT6|BIT7, &P2OUT

        mov.w   #0, &TA0CTL
        mov.w   #OUTMOD_7, &TA0CCTL1
        mov.w   #0, &TA1CTL
        mov.w   #OUTMOD_7, &TA1CCTL1

        clr.w   &TICK_CNT
        mov.w   #MODE_FREE, &CUR_MODE
        clr.w   &REC_LEN
        clr.w   &CUR_KEY
        clr.w   &RAW_KEY
        clr.w   &DEB_CNT
        clr.w   &ACTIVE_NOTE
        clr.w   &REC_STARTED
        clr.w   &GAME_SCORE
        clr.w   &RAND_IDX

        eint

main_loop:
        mov.w   &CUR_MODE, R4
        cmp.w   #MODE_FREE, R4
        jeq     do_freeplay
        cmp.w   #MODE_RECORD, R4
        jeq     do_record
        cmp.w   #MODE_PLAYBACK, R4
        jeq     do_playback
        jmp     do_game

do_freeplay:
        call    #run_freeplay
        jmp     main_loop

do_record:
        call    #run_record
        jmp     main_loop

do_playback:
        call    #run_playback
        jmp     main_loop

do_game:
        call    #run_game
        jmp     main_loop

scan_matrix:
        bis.b   #BIT2|BIT3|BIT4, &P2OUT
        bic.b   #BIT2, &P2OUT
        nop
        mov.b   &P2IN, R13
        bit.b   #BIT5, R13
        jz      sm_k1
        bit.b   #BIT6, R13
        jz      sm_k2
        bit.b   #BIT7, R13
        jz      sm_k3

        bis.b   #BIT2, &P2OUT
        bic.b   #BIT3, &P2OUT
        nop
        mov.b   &P2IN, R13
        bit.b   #BIT5, R13
        jz      sm_k4
        bit.b   #BIT6, R13
        jz      sm_k5
        bit.b   #BIT7, R13
        jz      sm_k6

        bis.b   #BIT3, &P2OUT
        bic.b   #BIT4, &P2OUT
        nop
        mov.b   &P2IN, R13
        bit.b   #BIT5, R13
        jz      sm_k7
        bit.b   #BIT6, R13
        jz      sm_k8
        bit.b   #BIT7, R13
        jz      sm_k9

        bis.b   #BIT4, &P2OUT
        clr.w   R12
        ret

sm_k1:  mov.w   #1, R12
        jmp     sm_done
sm_k2:  mov.w   #2, R12
        jmp     sm_done
sm_k3:  mov.w   #3, R12
        jmp     sm_done
sm_k4:  mov.w   #4, R12
        jmp     sm_done
sm_k5:  mov.w   #5, R12
        jmp     sm_done
sm_k6:  mov.w   #6, R12
        jmp     sm_done
sm_k7:  mov.w   #7, R12
        jmp     sm_done
sm_k8:  mov.w   #8, R12
        jmp     sm_done
sm_k9:  mov.w   #9, R12
sm_done:
        bis.b   #BIT2|BIT3|BIT4, &P2OUT
        ret

read_key_debounced:
        mov.w   &TICK_CNT, R14
rk_wait:
        cmp.w   &TICK_CNT, R14
        jeq     rk_wait

        call    #scan_matrix
        cmp.w   &RAW_KEY, R12
        jeq     rk_same
        mov.w   R12, &RAW_KEY
        clr.w   &DEB_CNT
        mov.w   &CUR_KEY, R12
        ret

rk_same:
        inc.w   &DEB_CNT
        cmp.w   #DEBOUNCE_TICKS, &DEB_CNT
        jl      rk_keep
        mov.w   R12, &CUR_KEY
        mov.w   #DEBOUNCE_TICKS, &DEB_CNT
rk_keep:
        mov.w   &CUR_KEY, R12
        ret

wait_mode_release:
        mov.w   &TICK_CNT, R15
wmr_loop:
        call    #read_key_debounced
        cmp.w   #9, R12
        jeq     wmr_loop
        mov.w   &TICK_CNT, R12
        sub.w   R15, R12
        ret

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

run_freeplay:
        clr.w   R6
        call    #stop_sound
        call    #all_leds_off

fp_loop:
        call    #read_key_debounced

        cmp.w   #9, R12
        jeq     fp_mode_pressed

        cmp.w   R6, R12
        jeq     fp_loop

        mov.w   R12, R6
        call    #show_led
        mov.w   R6, R12
        call    #play_note
        jmp     fp_loop

fp_mode_pressed:
        call    #stop_sound
        call    #all_leds_off
        call    #wait_mode_release
        cmp.w   #LONG_PRESS_TKS, R12
        jge     fp_go_playback

        mov.w   &TICK_CNT, R15
fp_dtap_wait:
        call    #read_key_debounced
        cmp.w   #9, R12
        jeq     fp_go_game
        mov.w   &TICK_CNT, R13
        sub.w   R15, R13
        cmp.w   #DOUBLE_TAP_TKS, R13
        jlo     fp_dtap_wait

        mov.w   #MODE_RECORD, &CUR_MODE
        ret

fp_go_game:
        call    #wait_mode_release
        mov.w   #MODE_GAME, &CUR_MODE
        ret

fp_go_playback:
        mov.w   #MODE_PLAYBACK, &CUR_MODE
        ret

store_event:
        tst.w   R13
        jz      se_done
        mov.w   &REC_LEN, R14
        cmp.w   #MAX_EVENTS, R14
        jge     se_done

        mov.w   R14, R15
        rla.w   R15
        mov.b   R12, REC_BUF(R15)
        mov.b   R13, REC_BUF+1(R15)
        inc.w   &REC_LEN
se_done:
        ret

run_record:
        mov.w   #2, R12
        call    #mode_cue

        clr.w   &REC_LEN
        clr.w   &ACTIVE_NOTE
        clr.w   &REC_STARTED
        mov.w   &TICK_CNT, &NOTE_START

rec_loop:
        call    #read_key_debounced

        cmp.w   #9, R12
        jeq     rec_finish

        tst.w   &REC_STARTED
        jnz     rec_running
        tst.w   R12
        jz      rec_loop
        mov.w   #1, &REC_STARTED
        mov.w   R12, &ACTIVE_NOTE
        mov.w   &TICK_CNT, &NOTE_START
        call    #show_led
        mov.w   &ACTIVE_NOTE, R12
        call    #play_note
        jmp     rec_loop

rec_running:
        cmp.w   &ACTIVE_NOTE, R12
        jne     rec_changed

        mov.w   &TICK_CNT, R13
        sub.w   &NOTE_START, R13
        cmp.w   #255, R13
        jlo     rec_loop
        push.w  R12
        mov.w   &ACTIVE_NOTE, R12
        mov.w   #255, R13
        call    #store_event
        mov.w   &TICK_CNT, &NOTE_START
        pop.w   R12
        jmp     rec_loop

rec_changed:
        push.w  R12
        mov.w   &TICK_CNT, R13
        sub.w   &NOTE_START, R13
        mov.w   &ACTIVE_NOTE, R12
        call    #store_event

        pop.w   R12
        mov.w   R12, &ACTIVE_NOTE
        mov.w   &TICK_CNT, &NOTE_START
        call    #show_led
        mov.w   &ACTIVE_NOTE, R12
        call    #play_note
        jmp     rec_loop

rec_finish:
        tst.w   &REC_STARTED
        jz      rec_exit
        mov.w   &ACTIVE_NOTE, R12
        tst.w   R12
        jz      rec_exit
        mov.w   &TICK_CNT, R13
        sub.w   &NOTE_START, R13
        call    #store_event

rec_exit:
        call    #stop_sound
        call    #all_leds_off
        call    #wait_mode_release
        mov.w   #MODE_PLAYBACK, &CUR_MODE
        ret

run_playback:
        call    #stop_sound
        call    #all_leds_off

        tst.w   &REC_LEN
        jz      pb_empty

        mov.w   #1, R12
        call    #mode_cue
        mov.w   #20, R12
        call    #delay_ticks

        clr.w   R7

pb_next:
        cmp.w   &REC_LEN, R7
        jge     pb_done

        mov.w   R7, R8
        rla.w   R8
        mov.b   REC_BUF(R8), R12
        mov.b   REC_BUF+1(R8), R9

        push.w  R12
        call    #show_led
        pop.w   R12
        call    #play_note

        mov.w   R9, R12
        call    #delay_ticks

        inc.w   R7
        jmp     pb_next

pb_empty:
        mov.w   #3, R12
        call    #mode_cue

pb_done:
        call    #stop_sound
        call    #all_leds_off
        mov.w   #MODE_FREE, &CUR_MODE
        ret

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

        .sect   ".int10"
        .word   WDT_ISR

        .sect   ".reset"
        .word   RESET

        .end
