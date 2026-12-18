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

        .org    0xC000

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
