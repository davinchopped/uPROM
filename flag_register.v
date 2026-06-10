// ==========================================
// Módulo: Registro de Banderas (Status Register)
// ==========================================
module flag_register (
    input clk,          // Señal de reloj
    input rst,          // Reset
    input enaf,         // Enable Flags: 1 = Guarda, 0 = Mantiene
    input C_in,         // El Carry (Viene calculado por la PU)
    input [7:0] result, // El resultado de 8 bits de la PU
    output reg C,       // Carry guardado
    output reg N,       // Negative guardado
    output reg Z,       // Zero guardado
    output reg P        // Parity guardado
);

    // 1. Cálculos combinacionales INTERNOS (ocurren en tiempo real)
    wire calc_N = result[7];                // El bit más significativo indica el signo
    wire calc_Z = (result == 8'h00);        // Si todo es cero
    wire calc_P = ~^result;                 // Paridad par del resultado

    // 2. Lógica secuencial (Memoria controlada por reloj)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Borra todas las banderas si hay reset
            C <= 1'b0;
            N <= 1'b0;
            Z <= 1'b0;
            P <= 1'b0;
        end else if (enaf) begin
            // El puente: Guarda los valores de los cables 'calc_X' en los registros físicos
            C <= C_in;       
            N <= calc_N;     
            Z <= calc_Z;     
            P <= calc_P;     
        end
    end
endmodule