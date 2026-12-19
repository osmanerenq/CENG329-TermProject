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
