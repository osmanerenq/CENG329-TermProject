# Keypad Music Box (MSP430 Assembly)

CENG361 project: a small music toy written in MSP430 assembly language.
8 keypad keys play notes and light up LEDs, and there are 4 modes:
free play, record, playback and a bonus game.

## Team
- Ignas KIRKILIONIS 202626901
- Osman Eren Şahin 202311065
- Görkem Çelik 202211018
- Burak Metin 202111416
- Furkan Ünver 202311081

The simple schema of the breadboard:
<img width="1061" height="323" alt="image" src="https://github.com/user-attachments/assets/ebcbb34b-7775-462c-81b2-dec746703759" />

## What is done
- [x] project started: memory map, constants and note frequency tables (01_config_and_data.asm)
- [x] clock, timer and IO init, main loop that switches between modes (02_init_and_main.asm)
- [x] matrix keypad scanning with debounce (03_matrix_keypad.asm)
- [x] sound via timers and LED helper routines (04_audio_and_leds.asm)
- [x] freeplay mode, mode switch works with long press and double tap (05_freeplay_mode.asm)
- [x] record mode, saves note events into a buffer (06_record_mode.asm)
- [x] playback mode, replays the recording (07_playback_mode.asm)
- [x] bonus game mode, watchdog ISR and final combined file (08_bonus_game_and_isr.asm, main_combined.asm)

## Done!
Project finished on Dec 23. Everything is combined in main_combined.asm.
