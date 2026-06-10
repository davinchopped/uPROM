`timescale 1ns/1ps

module control_unit_tb();
    reg clk, rst, INT;
    reg [4:0] opcode;
    
    wire bank_wr_en, ir_en, mar_en, mdr_en, mdr_alu_n, wr_rdn, enaf;
    wire [2:0] BusB_addr, BusC_addr, selop;
    wire [1:0] shamt;

    // Instancia de la Unidad de Control
    control_unit CU (
        .clk(clk), .rst(rst), .opcode(opcode), .INT(INT),
        .bank_wr_en(bank_wr_en), .ir_en(ir_en), .mar_en(mar_en), 
        .mdr_en(mdr_en), .mdr_alu_n(mdr_alu_n), .wr_rdn(wr_rdn), 
        .enaf(enaf), .BusB_addr(BusB_addr), .BusC_addr(BusC_addr), 
        .selop(selop), .shamt(shamt)
    );

    // Reloj
    always #5 clk = ~clk;

    initial begin
        // Inicialización
        clk = 0; rst = 1; INT = 0; opcode = 5'h00;
        #15 rst = 0;

        $display("Iniciando prueba de Unidad de Control...");

        // 1. Simular instrucción MOV CTE (Supongamos Opcode 01)
        // Damos tiempo suficiente para FETCH (3 ciclos) + DECODE (1) + EXEC (1)
        #10 opcode = 5'h01; 
        #50; 

        // 2. Simular instrucción ADDI (Supongamos Opcode 02)
        // FETCH (3) + DECODE (1) + EXEC (4)
        #10 opcode = 5'h02;
        #80;

        // 3. Simula tu instrucción personalizada del Proyecto 1 aquí
        // #10 opcode = 5'hXX;
        // #100;

        $stop;
    end
endmodule