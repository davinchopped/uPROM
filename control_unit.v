
module control_unit (
    input clk, rst,
    input [4:0] opcode,
    input INT,
    input C, N, Z, P,

    output reg bank_wr_en, ir_en, mar_en, mdr_en, mdr_alu_n, wr_rdn, enaf,
    output reg [2:0] BusB_addr, BusC_addr, selop,
    output reg [1:0] shamt,

    output reg iom,
    output reg inta
);

    // ---- Opcodes -----------------------------------------------
    localparam OP_MOV_ACC_CTE = 5'h01;
    localparam OP_MOV_DPTR_ACC= 5'h02;
    localparam OP_MOV_ACC_MEM = 5'h03;
    localparam OP_MOV_MEM_ACC = 5'h04;
    localparam OP_MOV_A_ACC   = 5'h05;
    localparam OP_MOV_ACC_A   = 5'h06;
    localparam OP_ANDI_ACC_CTE= 5'h07;
    localparam OP_XOR_ACC_A   = 5'h08;
    localparam OP_JZ          = 5'h09;
    localparam OP_JMP         = 5'h0A;
    localparam OP_CALL        = 5'h0B;
    localparam OP_RET         = 5'h0C;
    localparam OP_CPL2_ACC    = 5'h0D;
    localparam OP_ADD_ACC_A   = 5'h0E;
    localparam OP_SLR_ACC     = 5'h0F;
    localparam OP_ADDI_ACC_CTE= 5'h10;
    localparam OP_SLR_A       = 5'h11;
    localparam OP_OR_ACC_A    = 5'h12;
    localparam OP_MOV_A_MEM   = 5'h13;
    localparam OP_HALT        = 5'h1F;

    // ---- Estados FSM -------------------------------------------
    // Los primeros 48 estados son iguales al original;
    // se agrega EXEC_CALL_4 = 49.
    localparam FETCH_0=0, FETCH_1=1, FETCH_2=2, FETCH_3=48, DECODE=3;

    localparam EXEC_MOV_ACC_CTE_0=4,  EXEC_MOV_ACC_CTE_1=5,
               EXEC_MOV_ACC_CTE_2=6,  EXEC_MOV_ACC_CTE_3=7;

    localparam EXEC_MOV_DPTR_ACC_0=8;

    localparam EXEC_MOV_ACC_MEM_0=9,  EXEC_MOV_ACC_MEM_1=10,
               EXEC_MOV_ACC_MEM_2=11;

    localparam EXEC_MOV_MEM_ACC_0=12, EXEC_MOV_MEM_ACC_1=13,
               EXEC_MOV_MEM_ACC_2=14;

    localparam EXEC_MOV_A_ACC_0=15;
    localparam EXEC_MOV_ACC_A_0=16;   // Bug #4 fix aquí

    localparam EXEC_ANDI_ACC_CTE_0=17, EXEC_ANDI_ACC_CTE_1=18,
               EXEC_ANDI_ACC_CTE_2=19, EXEC_ANDI_ACC_CTE_3=20,
               EXEC_ANDI_ACC_CTE_4=21;

    localparam EXEC_XOR_ACC_A_0=22;

    localparam EXEC_JZ_0=23,  EXEC_JZ_1=24,  EXEC_JZ_2=25;
    localparam EXEC_JMP_0=26, EXEC_JMP_1=27, EXEC_JMP_2=28;

    // Bug #1: CALL ahora tiene 5 estados (0-4)
    localparam EXEC_CALL_0=29, EXEC_CALL_1=30, EXEC_CALL_2=31,
               EXEC_CALL_3=32, EXEC_CALL_4=49;  // <-- nuevo

    localparam EXEC_RET_0=33;

    localparam EXEC_CPL2_ACC_0=34;
    localparam EXEC_ADD_ACC_A_0=35;
    localparam EXEC_SLR_ACC_0=36;

    localparam EXEC_ADDI_ACC_CTE_0=37, EXEC_ADDI_ACC_CTE_1=38,
               EXEC_ADDI_ACC_CTE_2=39, EXEC_ADDI_ACC_CTE_3=40,
               EXEC_ADDI_ACC_CTE_4=41;

    localparam EXEC_SLR_A_0=42;
    localparam EXEC_OR_ACC_A_0=43;

    localparam EXEC_MOV_A_MEM_0=44, EXEC_MOV_A_MEM_1=45,
               EXEC_MOV_A_MEM_2=46;

    localparam EXEC_HALT_0=47;

    reg [5:0] state, next_state;

    // ---- Registro de estado ------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) state <= FETCH_0;
        else     state <= next_state;
    end

    // ---- Lógica combinacional ----------------------------------
    always @(*) begin
        // Defaults
        bank_wr_en=0; ir_en=0; mar_en=0; mdr_en=0;
        mdr_alu_n=0; wr_rdn=0; enaf=0;
        BusB_addr=3'b000; BusC_addr=3'b000;
        selop=3'b000; shamt=2'b00;
        iom=0; inta=0;
        next_state = state;

        case (state)

            // ------------------------------------------------
            // FETCH  (4 ciclos)
            // ------------------------------------------------
            FETCH_0: begin
                if (INT) begin
                    BusB_addr=3'b110; selop=3'b000;
                    BusC_addr=3'b000; bank_wr_en=1; inta=1;
                end else begin
                    BusC_addr=3'b000; mar_en=1;
                    next_state=FETCH_1;
                end
            end

            FETCH_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=FETCH_2;
            end

            FETCH_2: begin
                mdr_alu_n=1; ir_en=1;
                next_state=FETCH_3;
            end

            // PC = PC + 1
            FETCH_3: begin
                BusB_addr=3'b000; selop=3'b110;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=DECODE;
            end

            // ------------------------------------------------
            // DECODE
            // ------------------------------------------------
            DECODE: begin
                case (opcode)
                    OP_MOV_ACC_CTE:  next_state=EXEC_MOV_ACC_CTE_0;
                    OP_MOV_DPTR_ACC: next_state=EXEC_MOV_DPTR_ACC_0;
                    OP_MOV_ACC_MEM:  next_state=EXEC_MOV_ACC_MEM_0;
                    OP_MOV_MEM_ACC:  next_state=EXEC_MOV_MEM_ACC_0;
                    OP_MOV_A_ACC:    next_state=EXEC_MOV_A_ACC_0;
                    OP_MOV_ACC_A:    next_state=EXEC_MOV_ACC_A_0;
                    OP_ANDI_ACC_CTE: next_state=EXEC_ANDI_ACC_CTE_0;
                    OP_XOR_ACC_A:    next_state=EXEC_XOR_ACC_A_0;
                    OP_JZ:           next_state=EXEC_JZ_0;
                    OP_JMP:          next_state=EXEC_JMP_0;
                    OP_CALL:         next_state=EXEC_CALL_0;
                    OP_RET:          next_state=EXEC_RET_0;
                    OP_CPL2_ACC:     next_state=EXEC_CPL2_ACC_0;
                    OP_ADD_ACC_A:    next_state=EXEC_ADD_ACC_A_0;
                    OP_SLR_ACC:      next_state=EXEC_SLR_ACC_0;
                    OP_ADDI_ACC_CTE: next_state=EXEC_ADDI_ACC_CTE_0;
                    OP_SLR_A:        next_state=EXEC_SLR_A_0;
                    OP_OR_ACC_A:     next_state=EXEC_OR_ACC_A_0;
                    OP_MOV_A_MEM:    next_state=EXEC_MOV_A_MEM_0;
                    OP_HALT:         next_state=EXEC_HALT_0;
                    default:         next_state=FETCH_0;
                endcase
            end

            // ------------------------------------------------
            // MOV ACC, CTE  (lee operando de memoria)
            // ------------------------------------------------
            EXEC_MOV_ACC_CTE_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_MOV_ACC_CTE_1;
            end
            EXEC_MOV_ACC_CTE_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_MOV_ACC_CTE_2;
            end
            EXEC_MOV_ACC_CTE_2: begin
                mdr_alu_n=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=EXEC_MOV_ACC_CTE_3;
            end
            // Avanza PC (saltó el operando)
            EXEC_MOV_ACC_CTE_3: begin
                BusB_addr=3'b000; selop=3'b110;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV DPTR, ACC
            // ------------------------------------------------
            EXEC_MOV_DPTR_ACC_0: begin
                BusB_addr=3'b111; selop=3'b000;
                BusC_addr=3'd2; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV ACC, [DPTR]
            // ------------------------------------------------
            EXEC_MOV_ACC_MEM_0: begin
                BusB_addr=3'd2; selop=3'b000; mar_en=1;
                next_state=EXEC_MOV_ACC_MEM_1;
            end
            EXEC_MOV_ACC_MEM_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_MOV_ACC_MEM_2;
            end
            EXEC_MOV_ACC_MEM_2: begin
                mdr_alu_n=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV [DPTR], ACC
            // ------------------------------------------------
            EXEC_MOV_MEM_ACC_0: begin
                BusB_addr=3'd2; selop=3'b000; mar_en=1;
                next_state=EXEC_MOV_MEM_ACC_1;
            end
            EXEC_MOV_MEM_ACC_1: begin
                BusB_addr=3'b111; selop=3'b000;
                mdr_alu_n=0; mdr_en=1;
                next_state=EXEC_MOV_MEM_ACC_2;
            end
            EXEC_MOV_MEM_ACC_2: begin
                wr_rdn=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV A, ACC  (ACC → registro A)
            // ------------------------------------------------
            EXEC_MOV_A_ACC_0: begin
                BusB_addr=3'b111; selop=3'b000;
                BusC_addr=3'd3; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV ACC, A  (registro A → ACC)
            // BUG #4 FIX: se activa enaf=1 para que Z flag
            // refleje el valor que entra en ACC.
            // ------------------------------------------------
            EXEC_MOV_ACC_A_0: begin
                BusB_addr=3'd3; selop=3'b000;
                enaf=1;                          // <-- CORRECCIÓN Bug #4
                BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // ANDI ACC, CTE
            // ------------------------------------------------
            EXEC_ANDI_ACC_CTE_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_ANDI_ACC_CTE_1;
            end
            EXEC_ANDI_ACC_CTE_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_ANDI_ACC_CTE_2;
            end
            EXEC_ANDI_ACC_CTE_2: begin
                // Guarda operando en TEMP (reg 5)
                mdr_alu_n=1; BusC_addr=3'd5; bank_wr_en=1;
                next_state=EXEC_ANDI_ACC_CTE_3;
            end
            // Avanza PC (saltó el operando)
            EXEC_ANDI_ACC_CTE_3: begin
                BusB_addr=3'b000; selop=3'b110;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=EXEC_ANDI_ACC_CTE_4;
            end
            // ACC AND TEMP → ACC
            EXEC_ANDI_ACC_CTE_4: begin
                BusB_addr=3'd5; selop=3'b010;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // XOR ACC, A
            // ------------------------------------------------
            EXEC_XOR_ACC_A_0: begin
                BusB_addr=3'd3; selop=3'b100;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // JZ  (salta si Z=1)
            // ------------------------------------------------
            EXEC_JZ_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_JZ_1;
            end
            EXEC_JZ_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_JZ_2;
            end
            EXEC_JZ_2: begin
                if (Z) begin
                    // PC = MDR (dirección del salto)
                    mdr_alu_n=1; BusC_addr=3'b000; bank_wr_en=1;
                end else begin
                    // PC = PC + 1  (saltó el operando)
                    BusB_addr=3'b000; selop=3'b110;
                    BusC_addr=3'b000; bank_wr_en=1;
                end
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // JMP  (salto incondicional)
            // ------------------------------------------------
            EXEC_JMP_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_JMP_1;
            end
            EXEC_JMP_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_JMP_2;
            end
            EXEC_JMP_2: begin
                mdr_alu_n=1; BusC_addr=3'b000; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ================================================================
            // CALL  — BUG #1 FIX
            //
            // Flujo corregido:
            //   EXEC_CALL_0 : MAR = PC  (PC apunta al operando = dir. destino)
            //   EXEC_CALL_1 : MDR ← RAM[MAR]  (MDR = dir. destino)
            //   EXEC_CALL_2 : TEMP = PC + 1   (dir. retorno = dir_operando + 1)
            //                 (BusB=PC, selop=110 → PC+1 → TEMP/reg5)
            //   EXEC_CALL_3 : PC = PC + 1     (avanza PC sobre el operando)
            //   EXEC_CALL_4 : PC = MDR        (salta al destino)
            //
            // Con esto TEMP guarda la dirección correcta de retorno,
            // que es la instrucción inmediatamente después del operando.
            // ================================================================
            EXEC_CALL_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_CALL_1;
            end
            EXEC_CALL_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_CALL_2;
            end
            // Guardar PC+1 en TEMP (registro 5) = dirección de retorno
            EXEC_CALL_2: begin
                BusB_addr=3'b000; selop=3'b110;   // BusB+1 = PC+1
                BusC_addr=3'd5;   bank_wr_en=1;   // → TEMP
                next_state=EXEC_CALL_3;
            end
            // Avanzar PC sobre el operando (PC = PC+1)
            EXEC_CALL_3: begin
                BusB_addr=3'b000; selop=3'b110;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=EXEC_CALL_4;
            end
            // Saltar al destino (PC = MDR)
            EXEC_CALL_4: begin
                mdr_alu_n=1; BusC_addr=3'b000; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // RET  (PC = TEMP)
            // ------------------------------------------------
            EXEC_RET_0: begin
                BusB_addr=3'd5; selop=3'b000;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // CPL2 ACC   (NOT ACC + 1)
            // ------------------------------------------------
            EXEC_CPL2_ACC_0: begin
                BusB_addr=3'b111; selop=3'b111;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // ADD ACC, A
            // ------------------------------------------------
            EXEC_ADD_ACC_A_0: begin
                BusB_addr=3'd3; selop=3'b101;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // SLR ACC  (shift right lógico del acumulador)
            // ------------------------------------------------
            EXEC_SLR_ACC_0: begin
                BusB_addr=3'b111; selop=3'b000;
                shamt=2'b01; enaf=1;
                BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // ADDI ACC, CTE
            // ------------------------------------------------
            EXEC_ADDI_ACC_CTE_0: begin
                BusC_addr=3'b000; mar_en=1;
                next_state=EXEC_ADDI_ACC_CTE_1;
            end
            EXEC_ADDI_ACC_CTE_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_ADDI_ACC_CTE_2;
            end
            EXEC_ADDI_ACC_CTE_2: begin
                mdr_alu_n=1; BusC_addr=3'd5; bank_wr_en=1;
                next_state=EXEC_ADDI_ACC_CTE_3;
            end
            // Avanza PC (saltó el operando)
            EXEC_ADDI_ACC_CTE_3: begin
                BusB_addr=3'b000; selop=3'b110;
                BusC_addr=3'b000; bank_wr_en=1;
                next_state=EXEC_ADDI_ACC_CTE_4;
            end
            // ACC + TEMP → ACC
            EXEC_ADDI_ACC_CTE_4: begin
                BusB_addr=3'd5; selop=3'b101;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // SLR A  (shift right lógico del registro A)
            // ------------------------------------------------
            EXEC_SLR_A_0: begin
                BusB_addr=3'd3; selop=3'b000;
                shamt=2'b01; enaf=1;
                BusC_addr=3'd3; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // OR ACC, A
            // ------------------------------------------------
            EXEC_OR_ACC_A_0: begin
                BusB_addr=3'd3; selop=3'b011;
                enaf=1; BusC_addr=3'b111; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // MOV A, [DPTR]   (Bug #3 — ya correcto)
            // ------------------------------------------------
            EXEC_MOV_A_MEM_0: begin
                BusB_addr=3'd2; selop=3'b000; mar_en=1;
                next_state=EXEC_MOV_A_MEM_1;
            end
            EXEC_MOV_A_MEM_1: begin
                mdr_alu_n=1; mdr_en=1;
                next_state=EXEC_MOV_A_MEM_2;
            end
            EXEC_MOV_A_MEM_2: begin
                mdr_alu_n=1; BusC_addr=3'd3; bank_wr_en=1;
                next_state=FETCH_0;
            end

            // ------------------------------------------------
            // HALT
            // ------------------------------------------------
            EXEC_HALT_0: next_state=EXEC_HALT_0;

        endcase
    end
endmodule
