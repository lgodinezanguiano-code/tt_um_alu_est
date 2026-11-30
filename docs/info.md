<!---
Este archivo se usa para generar la pagina de documentacion del proyecto.
-->

## How it works

ALU combinacional de 4 bits construida de forma estructural (traduccion de los proyectos
VHDL ALUest, UnAr, UnLog y Mux2a1). Una unidad aritmetica y una unidad logica operan en paralelo
y un mux 2 a 1 elige el resultado segun `S[2]`.

| S[2:0] | Operacion | cout |
|--------|-----------|------|
| 000 | A + B | acarreo |
| 001 | A - B | borrow (bit 4 de la resta en 5 bits) |
| 010 | A + 1 | acarreo |
| 011 | NOT A | 0 |
| 100 | A AND B | 0 |
| 101 | A OR B | 0 |
| 110 | NOT A | 0 |
| 111 | A XOR B | 0 |

## How to test

Poner A en `ui[3:0]`, B en `ui[7:4]` y S en `uio[2:0]`; leer F en `uo[3:0]` y cout en `uo[4]`.

## External hardware

Ninguno (switches y LEDs de la tarjeta de demostracion).
