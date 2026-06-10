module mdr_unit (
    input clk,
    input rst,
    input mdr_en,       // Habilita carga del registro que va a la RAM
    input mdr_alu_n,    // Selector del MUX (0: ALU, 1: RAM)
    input [7:0] bus_alu,    // Entrada desde la ALU
    input [7:0] data_ex_in, // Entrada desde la RAM (r_data)
    output [7:0] busC,      // Hacia el bus interno
    output [7:0] bus_data_out // Hacia w_data de la RAM
);
    reg [7:0] reg_to_ram;
    reg [7:0] reg_from_ram;

    // Registro para escribir en RAM (D-FF de abajo en la Fig 4)
    always @(posedge clk or posedge rst) begin
        if (rst) reg_to_ram <= 8'b0;
        else if (mdr_en) reg_to_ram <= bus_alu;
    end
    assign bus_data_out = reg_to_ram;

    // Registro para leer de RAM (D-FF de arriba en la Fig 4)
    always @(posedge clk or posedge rst) begin
        if (rst) reg_from_ram <= 8'b0;
        else if (mdr_en) reg_from_ram <= data_ex_in;
    end

    // Mux de salida al BusC
    assign busC = (mdr_alu_n) ? reg_from_ram : bus_alu;

endmodule