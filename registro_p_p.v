module registro_p_p (
    input clk,
    input rst,
    input en,
    input [7:0] d,
    output reg [7:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst) 
            q <= 8'b0;
        else if (en)
            q <= d;
    end
endmodule