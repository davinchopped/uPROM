module shift_unit (
    input [7:0] dataa,
    input [1:0] shamt,
    output reg [7:0] dataout
);
    always @(*) begin
        case (shamt)
            2'b00: dataout = dataa;                 
            2'b01: dataout = {1'b0, dataa[7:1]};    
            2'b10: dataout = {dataa[6:0], 1'b0};    
            2'b11: dataout = 8'h00;                 
            default: dataout = dataa;
        endcase
    end
endmodule