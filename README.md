# Keypad Music Box (MSP430 Assembly)

CENG 329 project: an eight-key musical instrument written **100% in MSP430G2553 assembly language**. 8 push-button matrix keys play one octave of the C major scale (C4–C5) with synchronized LEDs and dual passive buzzers (melody + harmonic fifth), supporting 4 modes: **Free Play**, **Record**, **Playback**, and the **Follow the Lights** bonus game.

## Team
- Ignas KIRKILIONIS — 202626901
- Osman Eren Şahin — 202311065
- Görkem Çelik — 202211018
- Burak Metin — 202111416
- Furkan Ünver — 202311081

## Demo Video
- Unlisted YouTube Demonstration: https://www.youtube.com/watch?v=o0csU0jh1eE

## Breadboard & Circuit Diagram
![Circuit Diagram](report%20files/circuit_diagram.png)

## Toolchain & Setup
- **IDE:** Texas Instruments Code Composer Studio (CCS 12.x)
- **Compiler / Assembler:** TI MSP430 CGT (`ti-cgt-msp430_21.6.1.LTS`, `cl430`)
- **Target Device:** `MSP430G2553` (MSP-EXP430G2ET LaunchPad + TT T-ECHNI-C BB-4T7D breadboard, 1 MHz calibrated DCO)

## Hardware Connections
- **Power:** LaunchPad `3V3` & `GND` connected to breadboard `+3.3V` and `GND` rails. (LaunchPad on-board `P1.0`/`P1.6` jumpers may optionally be removed for maximum buzzer volume.)
- **8 Note LEDs (active-high, each through 330 Ω to GND):** `P1.0` (C4), `P1.1` (D4), `P1.2` (E4), `P1.3` (F4), `P1.4` (G4), `P1.5` (A4), `P1.7` (B4), `P2.0` (C5).
- **2 Passive Buzzers (each through 100 Ω to GND):**
  - Buzzer 1 (Melody, `TA0.1` PWM): `P1.6`
  - Buzzer 2 (Harmonic Fifth, `TA1.1` PWM): `P2.1`
- **3×3 Push-Button Matrix (6 pins, internal `P2REN` pull-ups, `P2SEL` bits 6 & 7 cleared):**
  - Rows (Outputs): `P2.2` (`R0`: C4, D4, E4), `P2.3` (`R1`: F4, G4, A4), `P2.4` (`R2`: B4, C5, MODE)
  - Cols (Inputs w/ pull-up): `P2.5` (`C0`), `P2.6` (`C1`), `P2.7` (`C2`)

## Build & Flash Instructions
1. Open **Code Composer Studio** and import this project (`Project -> Import CCS Projects...`) or create an **Empty Assembly-only Project** for `MSP430G2553` with `main.asm`.
2. Connect the **MSP-EXP430G2ET** LaunchPad via USB.
3. Build (`Ctrl+B`) and flash (`F11` Debug -> `F8` Resume).

## Controls
- **Keys K1–K8 (`C4`–`C5`):** Hold to play note + harmonic fifth and light matching LED; release to stop.
- **`MODE` Key (`K9` — `P2.4` × `P2.7`):**
  - **Single short press (in Free Play):** Enter **Record** mode (2 flashes). Play your melody; press `MODE` again to stop and auto-start **Playback** (1 flash).
  - **Long press (~0.5 s in Free Play):** Replay stored recording (**Playback**; 3 flashes if empty).
  - **Double short press (in Free Play):** Start **Follow the Lights** bonus game (8 random cues, 8-LED alternating miss animation, LED bar final score, auto-return to Free Play).
