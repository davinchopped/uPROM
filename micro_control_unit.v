// ============================================================================
// MODULO: Unidad de Control Microprogramada (Reemplazo exacto PDUA)
// ============================================================================
module micro_control_unit (
    input clk,
    input rst,
    input INT,
    input [4:0] opcode,
    input C, N, Z, P,
    
    // Salidas de Control DataPath
    output bank_wr_en,
    output ir_en,
    output mar_en,
    output mdr_en,
    output mdr_alu_n,
    output wr_rdn,
    output enaf,
    output [2:0] BusB_addr,
    output [2:0] BusC_addr,
    output [2:0] selop,
    output [1:0] shamt,
    output iom,
    output inta
);

    reg [5:0] upc;               // Micro Program Counter
    wire [31:0] uword;           // Palabra extraída de la ROM

    // Instancia de la Memoria de Microcódigo
    urom mi_rom_de_control (
        .uaddr(upc),
        .uword(uword)
    );

    // =======================================================
    // EXTRACCIÓN Y LÓGICA CONDICIONAL (TRUCO PARA JZ)
    // =======================================================
    wire u_branch    = uword[31];
    wire [5:0] u_nxt = uword[30:25];
    wire cond_z      = uword[4];   // Bandera especial para el JZ

    assign mar_en     = uword[24];
    assign wr_rdn     = uword[23];
    assign ir_en      = uword[17];
    assign mdr_en     = uword[16];
    assign enaf       = uword[19];
    assign shamt      = uword[8:7];
    assign iom        = uword[6];
    assign inta       = uword[5];

    // LÓGICA PARA JZ: Si cond_z=1, sobreescribimos los cables dependiendo de Z
    assign selop      = cond_z ? (Z ? 3'b000 : 3'b110) : uword[22:20];
    assign mdr_alu_n  = cond_z ? (Z ? 1'b1   : 1'b0)   : uword[15];
    assign bank_wr_en = cond_z ? 1'b1                  : uword[18];
    assign BusB_addr  = cond_z ? 3'd0                  : uword[14:12];
    assign BusC_addr  = cond_z ? 3'd0                  : uword[11:9];

    // =======================================================
    // SECUENCIADOR Y DECODIFICADOR DE MACRO-INSTRUCCIONES
    // =======================================================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            upc <= 6'h00; // Reset
        end else begin
            if (u_branch == 1'b1) begin
                // DECODE COMPLETO: Opcode -> Dirección en la ROM
                case (opcode)
                    5'h01: upc <= 6'h04; // MOV ACC, CTE
                    5'h02: upc <= 6'h08; // MOV DPTR, ACC
                    5'h03: upc <= 6'h09; // MOV ACC, [DPTR]
                    5'h04: upc <= 6'h0C; // MOV [DPTR], ACC
                    5'h05: upc <= 6'h0F; // MOV A, ACC
                    5'h06: upc <= 6'h10; // MOV ACC, A
                    5'h07: upc <= 6'h11; // ANDI ACC, CTE
                    5'h08: upc <= 6'h16; // XOR ACC, A
                    5'h09: upc <= 6'h17; // JZ
                    5'h0A: upc <= 6'h1A; // JMP
                    5'h0B: upc <= 6'h1D; // CALL
                    5'h0C: upc <= 6'h22; // RET
                    5'h0D: upc <= 6'h23; // CPL2 ACC
                    5'h0E: upc <= 6'h24; // ADD ACC, A
                    5'h0F: upc <= 6'h25; // SLR ACC
                    5'h10: upc <= 6'h26; // ADDI ACC, CTE
                    5'h11: upc <= 6'h2B; // SLR A
                    5'h12: upc <= 6'h2C; // OR ACC, A
                    5'h13: upc <= 6'h2D; // MOV A, [DPTR]
                    5'h1F: upc <= 6'h3F; // HALT
                    default: upc <= 6'h00; // Seguridad
                endcase
            end else begin
                upc <= u_nxt; // Secuencia estándar
            end
        end
    end
endmodule