/*
 * Copyright (c) Bootcamp ITD 2026 2026 
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// ---------------------------------------------------------------
// Mux2a1 
// Selecciona FL cuando sM[2] = 1, y FA cuando sM[2] = 0
// ---------------------------------------------------------------
module Mux2a1 (
    input  wire [3:0] FA,
    input  wire [3:0] FL,
    input  wire [2:0] sM,
    output wire [3:0] F
);
    assign F = sM[2] ? FL : FA;
endmodule

// ---------------------------------------------------------------
// UnAr
//   000 : A + B          (cout = acarreo)
//   001 : A - B          (cout = bit 4 de la resta en 5 bits, "borrow")
//   010 : A + 1          (cout = acarreo)
//   011 : NOT A          (cout = 0)
//   1xx : 0              (cout = 0)
// ---------------------------------------------------------------
module UnAr (
    input  wire [3:0] aA,
    input  wire [3:0] bA,
    input  wire [2:0] sA,
    output reg  [3:0] FA,
    output reg        cout
);
    reg [4:0] v_temp;

    always @(*) begin
        // Valores por defecto para evitar latches
        v_temp = 5'd0;
        FA     = 4'd0;
        cout   = 1'b0;

        case (sA)
            3'b000: begin
                v_temp = {1'b0, aA} + {1'b0, bA};
                FA     = v_temp[3:0];
                cout   = v_temp[4];
            end
            3'b001: begin
                v_temp = {1'b0, aA} - {1'b0, bA};
                FA     = v_temp[3:0];
                cout   = v_temp[4];
            end
            3'b010: begin
                v_temp = {1'b0, aA} + 5'd1;
                FA     = v_temp[3:0];
                cout   = v_temp[4];
            end
            3'b011: begin
                FA   = ~aA;
                cout = 1'b0;
            end
            default: begin
                FA   = 4'd0;
                cout = 1'b0;
            end
        endcase
    end
endmodule

// ---------------------------------------------------------------
// UnLog  
//   100 : A AND B
//   101 : A OR  B
//   110 : NOT A
//   111 : A XOR B
//   0xx : 0
// ---------------------------------------------------------------
module UnLog (
    input  wire [3:0] aL,
    input  wire [3:0] bL,
    input  wire [2:0] sL,
    output reg  [3:0] FL
);
    always @(*) begin
        FL = 4'd0;
        case (sL)
            3'b100:  FL = aL & bL;
            3'b101:  FL = aL | bL;
            3'b110:  FL = ~aL;
            3'b111:  FL = aL ^ bL;
            default: FL = 4'd0;
        endcase
    end
endmodule

module ALUest (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire [2:0] S,
    output wire       cout,
    output wire [3:0] F
);
    wire [3:0] s_FA;
    wire [3:0] s_FL;

    UnAr  U1 (.aA(A), .bA(B), .sA(S), .FA(s_FA), .cout(cout));
    UnLog U2 (.aL(A), .bL(B), .sL(S), .FL(s_FL));
    Mux2a1 U3 (.FA(s_FA), .FL(s_FL), .sM(S), .F(F));
endmodule

// ---------------------------------------------------------------
// Top-level Tiny Tapeout
//   ui_in[3:0]  = A            uo_out[3:0] = F
//   ui_in[7:4]  = B            uo_out[4]   = cout
//   uio_in[2:0] = S            uo_out[7:5] = 0
//   uio_in[7:3] = sin uso
// ---------------------------------------------------------------
module tt_um_alu_est (
    input  wire [7:0] ui_in,    // Entradas dedicadas
    output wire [7:0] uo_out,   // Salidas dedicadas
    input  wire [7:0] uio_in,   // Entradas del bus bidireccional
    output wire [7:0] uio_out,  // Salidas del bus bidireccional
    output wire [7:0] uio_oe,   // Habilitacion (1 = salida, 0 = entrada)
    input  wire       ena,      // siempre 1 cuando el diseno esta energizado
    input  wire       clk,      // reloj
    input  wire       rst_n     // reset activo en bajo
);

    wire       cout;
    wire [3:0] F;

    ALUest alu (
        .A    (ui_in[3:0]),
        .B    (ui_in[7:4]),
        .S    (uio_in[2:0]),
        .cout (cout),
        .F    (F)
    );

    assign uo_out  = {3'b000, cout, F};
    assign uio_out = 8'h00;     // uio no se usa como salida
    assign uio_oe  = 8'h00;     // todos los uio son entradas

    // Evita warnings por entradas sin usar
    wire _unused = &{ena, clk, rst_n, uio_in[7:3], 1'b0};

endmodule
