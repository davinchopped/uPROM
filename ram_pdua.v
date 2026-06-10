module ram_pdua (
    input clk,
    input wr_rdn,       // 1: Write, 0: Read
    input [7:0] addr,
    input [7:0] w_data,
    output [7:0] r_data
);
    reg [7:0] memory [255:0];
 initial begin
        $readmemh("C:/Users/david/Downloads/Proyectico/Proyecto2Orga/ram_init.txt", memory); 
    end
    // ---------------------------------------------

    always @(posedge clk) begin
        if (wr_rdn)
            memory[addr] <= w_data;
    end

    assign r_data = memory[addr];
endmodule