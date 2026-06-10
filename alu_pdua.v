// ==========================================
// Módulo Top ALU 
// ==========================================
module alu_pdua (
    input clk, rst, enaf,
    input [7:0] busA, busB,
    input [2:0] selop,
    input [1:0] shamt,
    output [7:0] busC,
    output C, N, Z, P
);
    wire [7:0] internal_res; 
    wire internal_carry;     

    processing_unit PU (
        .busA(busA), .busB(busB),
        .selop(selop),
        .res(internal_res), 
        .C(internal_carry)
    );

    shift_unit SU (
        .dataa(internal_res), .shamt(shamt),
        .dataout(busC)       
    );

    flag_register FR (
        .clk(clk), .rst(rst), .enaf(enaf),         
        .C_in(internal_carry),
        .result(internal_res), 
        .C(C), .N(N), .Z(Z), .P(P)
    );
endmodule
