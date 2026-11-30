## How it works

This project implements an electronic die (`tt_um_DADO_ELECTRONICO`) that generates a pseudo-random face from `1` to `6` when a button is pressed and displays it on 7 LEDs.

* **Button input & debounce (`DADO_CONTROL`):** The push-button signal on `ui[0]` (`ui_in[0]`) is passed through a two-stage synchronizer (`boton_meta`, `boton_sync`) and a debounce counter (`DEBOUNCE_CYCLES = 100000` by default) to detect clean button presses without bounce.
* **Pseudo-random number generation (LFSR):** An 8-bit Linear Feedback Shift Register (`lfsr`, seeded with `8'hA5` on active-low reset `!rst_n`) shifts on every rising clock edge. When a press is detected (`lanzando` asserted), it waits until the lower 3 bits (`lfsr[2:0]`) fall within `1` to `6` (`3'b001`–`3'b110`), latches that value into `numero`, and completes the roll.
* **7-LED face decoder (`DECODIFICADOR_DADO`):** A combinational block maps `numero` (`1`–`6`) to a 7-bit pattern on `uo[6:0]` (`uo_out[6:0]`) representing each die face, keeping `uo[7]` (`uo_out[7]`) at `0` and outputting `7'b0000000` otherwise (such as right after reset).

## How to test

1. Apply an active-low reset (`rst_n = 0`) and enable the design (`ena = 1`), then release reset (`rst_n = 1`). Initially `uo[6:0]` reads `0`.
2. Provide a clock signal on `clk` and press the button on `ui[0]` (`ui_in[0] = 1`), holding it long enough to pass `DEBOUNCE_CYCLES` (`100000` clock cycles by default), then release it (`ui_in[0] = 0`).
3. Observe `uo[6:0]` (`uo_out[6:0]`): once a valid `1`–`6` value is captured from the LFSR, it displays one of the six 7-bit die face patterns (`7'b0001000`, `7'b1000001`, `7'b1001001`, `7'b1010101`, `7'b1011101`, or `7'b1110111`).

## External hardware

* **Push button** connected to `ui[0]` (`ui_in[0]`) to trigger a die roll.
* **7 LEDs** (with current-limiting resistors) connected to `uo[6:0]` (`uo_out[6:0]`) to display the die face pattern.
* 
