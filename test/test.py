# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

# Patrones válidos en uo_out[6:0] para las caras 1 a 6 del dado
PATRONES_VALIDOS = {
    0b0001000,  # Cara 1
    0b1000001,  # Cara 2
    0b1001001,  # Cara 3
    0b1010101,  # Cara 4
    0b1011101,  # Cara 5
    0b1110111,  # Cara 6
}

DEBOUNCE_CYCLES = 100000


async def pulsar_boton(dut, ciclos_debounce=DEBOUNCE_CYCLES):
    # Mantener botón presionado (ui_in[0] = 1) más allá del tiempo de antirrebote
    dut.ui_in.value = 1
    await ClockCycles(dut.clk, ciclos_debounce + 5)

    # Soltar botón (ui_in[0] = 0) y esperar estabilización
    dut.ui_in.value = 0
    await ClockCycles(dut.clk, ciclos_debounce + 10)


@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    # Reloj de 10 us (100 kHz)
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset activo en bajo
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # Tras el reset, numero = 0 -> LED = 7'b0000000
    assert int(dut.uo_out.value) == 0, f"Esperado 0 tras reset, obtenido {dut.uo_out.value.binstr}"

    dut._log.info("Probando lanzamientos del dado electrónico")
    for intento in range(3):
        await pulsar_boton(dut)
        uo_val = int(dut.uo_out.value)
        leds_dado = uo_val & 0x7F
        bit_alto = (uo_val >> 7) & 0x1

        dut._log.info(
            f"Intento {intento + 1}: uo_out={uo_val:#04x} ({dut.uo_out.value.binstr}), leds={leds_dado:#09b}"
        )

        assert bit_alto == 0, "uo_out[7] debería mantenerse en 0"
        assert leds_dado in PATRONES_VALIDOS, (
            f"Patrón inválido en uo_out[6:0]: {leds_dado:#09b}"
        )
