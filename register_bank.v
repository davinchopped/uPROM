module register_bank (
    input clk,
    input rst,
    input bank_wr_en,
    input [2:0] BusB_addr,
    input [2:0] BusC_addr,
    input [7:0] wr_data,
    output [7:0] BusA,
    output [7:0] BusB
);
    // Definición de direcciones de registros (Equivalente a #define)
    localparam PC   = 3'd0;
    localparam SP   = 3'd1;
    localparam DPTR = 3'd2;
    localparam A    = 3'd3;
    localparam AVI  = 3'd4;
    localparam TEMP = 3'd5;
    localparam CTE1 = 3'd6;
    localparam ACC  = 3'd7;

    reg [7:0] registers [7:0];
    integer i;

    // Escritura sincrónica e Inicialización
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Inicialización de todos los registros a valores específicos
            registers[PC]   <= 8'h01;
            registers[SP]   <= 8'hFF;
            registers[DPTR] <= 8'h00;
            registers[A]    <= 8'h00;
            registers[AVI]  <= 8'h00;
            registers[TEMP] <= 8'h00;
            registers[CTE1] <= 8'hFF;
            registers[ACC]  <= 8'h00;
				
        end else if (bank_wr_en) begin
            registers[BusC_addr] <= wr_data;
        end
    end

    // Lectura combinacional
    assign BusA = registers[ACC]; // BusA siempre ve al Acumulador
    assign BusB = registers[BusB_addr];

endmodule