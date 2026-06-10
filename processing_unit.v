// ==========================================
// 1. Módulo base: Sumador Completo de 1 bit
// ==========================================
module full_adder (
    input a, 
    input b, 
    input cin,
    output s, 
    output cout
);
    assign s = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

// ==========================================
// 2. Módulo Aritmético: Sumador/Restador 8 bits
// ==========================================
module add_sub_8bit (
    input [7:0] a,
    input [7:0] b,
    input sub,         // 0 para Sumar, 1 para Restar
    output [7:0] s,
    output cout
);
    wire [7:0] b_xor;  
    wire [8:0] c;      

    assign c[0] = sub;

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : fa_loop
            assign b_xor[i] = b[i] ^ sub; 
            
            full_adder fa (
                .a(a[i]),
                .b(b_xor[i]),
                .cin(c[i]),
                .s(s[i]),
                .cout(c[i+1])
            );
        end
    endgenerate

    assign cout = c[8];
endmodule

// ==========================================
// 3. Módulo Principal: Processing Unit
// ==========================================
module processing_unit (
    input [7:0] busA,
    input [7:0] busB,
    input [2:0] selop,
    output reg [7:0] res, 
    output reg C          
);

    // ------------------------------------------------------------
    // 1. COMPUERTAS LÓGICAS (Parte superior de tu imagen RTL)
    // ------------------------------------------------------------
    wire [7:0] wire_not_b = ~busB;
    wire [7:0] wire_and   = busA & busB;
    wire [7:0] wire_or    = busA | busB;
    wire [7:0] wire_xor   = busA ^ busB;

    // ------------------------------------------------------------
    // 2. BLOQUES ARITMÉTICOS (Los 3 bloques del medio de la imagen)
    // ------------------------------------------------------------
    wire [7:0] res_add_ab, res_inc_b, res_not_b_plus_1;
    wire cout_add_ab, cout_inc_b, cout_not_b_plus_1;

    // Bloque Superior: A + B (selop 101)
    add_sub_8bit adder_ab (
        .a(busA), 
        .b(busB), 
        .sub(1'b0), 
        .s(res_add_ab), 
        .cout(cout_add_ab)
    );

    // Bloque Central: B + 1 (selop 110)
    // Metemos un 1 en 'a' y B en 'b'. 1 + B + 0 = B + 1
    add_sub_8bit adder_b_plus_1 (
        .a(8'h01), 
        .b(busB), 
        .sub(1'b0), 
        .s(res_inc_b), 
        .cout(cout_inc_b)
    );

    // Bloque Inferior: NOT B + 1 (selop 111)
    // Metemos 0 en 'a', B en 'b', y sub=1. 0 + ~B + 1 = NOT B + 1
    add_sub_8bit adder_not_b_plus_1 (
        .a(8'h00), 
        .b(busB), 
        .sub(1'b1), 
        .s(res_not_b_plus_1), 
        .cout(cout_not_b_plus_1)
    );

    // ------------------------------------------------------------
    // 3. MULTIPLEXORES DE SALIDA (El MUX grande y el MUX del Carry)
    // ------------------------------------------------------------
    always @(*) begin
        // Valor por defecto del carry para operaciones lógicas
        C = 1'b0; 
        
        case (selop)
            3'b000: res = busB;                 // Puerto 0: B
            3'b001: res = wire_not_b;           // Puerto 1: NOT B
            3'b010: res = wire_and;             // Puerto 2: A AND B
            3'b011: res = wire_or;              // Puerto 3: A OR B
            3'b100: res = wire_xor;             // Puerto 4: A XOR B
            
            3'b101: begin                       // Puerto 5: A ADD B
                res = res_add_ab; 
                C = cout_add_ab; 
            end
            
            3'b110: begin                       // Puerto 6: B + 1
                res = res_inc_b; 
                C = cout_inc_b;
            end
            
            3'b111: begin                       // Puerto 7: NOT B + 1
                res = res_not_b_plus_1; 
                C = cout_not_b_plus_1;
            end
            
            default: res = 8'h00;
        endcase
    end

endmodule