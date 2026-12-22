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
