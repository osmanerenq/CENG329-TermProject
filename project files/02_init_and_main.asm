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
