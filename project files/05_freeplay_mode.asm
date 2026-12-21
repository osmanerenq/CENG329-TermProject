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
