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
