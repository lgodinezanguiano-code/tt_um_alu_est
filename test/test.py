# SPDX-License-Identifier: Apache-2.0
import cocotb
from cocotb.triggers import Timer


def modelo(a, b, s):
    """Modelo de referencia (UnAr / UnLog / Mux2a1)."""
    if s & 4:  # unidad logica
        op = s & 3
        f = [a & b, a | b, (~a) & 0xF, a ^ b][op]
        cout = 0
    else:      # unidad aritmetica
        if s == 0:
            r = a + b
        elif s == 1:
            r = (a - b) & 0x1F
        elif s == 2:
            r = a + 1
        else:
            r = (~a) & 0xF
        f = r & 0xF
        cout = (r >> 4) & 1 if s != 3 else 0
    return f | (cout << 4)


@cocotb.test()
async def test_alu_exhaustivo(dut):
    dut.ena.value = 1
    dut.clk.value = 0
    dut.rst_n.value = 1

    for s in range(8):
        for a in range(16):
            for b in range(16):
                dut.ui_in.value = (b << 4) | a
                dut.uio_in.value = s
                await Timer(1, unit="ns")
                esperado = modelo(a, b, s)
                assert dut.uo_out.value == esperado, (
                    f"S={s:03b} A={a} B={b}: "
                    f"obtuve {int(dut.uo_out.value):#04x}, esperaba {esperado:#04x}"
                )
