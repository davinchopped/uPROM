module pdua_system (
    input clk, 
    input rst,
    input INT,
    
    // Salidas de monitoreo
    output [4:0] ir_to_cu,
    output [7:0] AddressBus,
    output [7:0] BusDataOut,
    output [7:0] monitor_busC,
    output C, N, Z, P
);

    // CABLES INTERNOS DE CONTROL
    wire bank_wr_en, ir_en, mar_en, mdr_en, mdr_alu_n, wr_rdn, enaf;
    wire [2:0] BusB_addr, BusC_addr, selop;
    wire [1:0] shamt;
    wire iom, inta; // Extra signals

    // CABLES DE DATOS INTERNOS
    wire [7:0] BusA, BusB, BusC, BusALU, BusDataIn;
    wire [7:0] full_ir;
    
    assign monitor_busC = BusC;
    assign ir_to_cu = full_ir[4:0];

    // INSTANCIA DE LA UNIDAD DE CONTROL
micro_control_unit CU_MICRO (
        .clk(clk), .rst(rst),
        .opcode(ir_to_cu),   
        .INT(INT),           
        .C(C), .N(N), .Z(Z), .P(P), 
        
        .bank_wr_en(bank_wr_en), .ir_en(ir_en), .mar_en(mar_en),
        .mdr_en(mdr_en), .mdr_alu_n(mdr_alu_n), .wr_rdn(wr_rdn),
        .enaf(enaf), .BusB_addr(BusB_addr), .BusC_addr(BusC_addr),
        .selop(selop), .shamt(shamt), .iom(iom), .inta(inta)
    );

    // DATAPATH
    alu_pdua my_alu (
        .clk(clk), .rst(rst), .enaf(enaf),
        .busA(BusA), .busB(BusB),
        .selop(selop), .shamt(shamt),
        .busC(BusALU),
        .C(C), .N(N), .Z(Z), .P(P)
    );

    register_bank RB (
        .clk(clk), .rst(rst), .bank_wr_en(bank_wr_en),
        .BusB_addr(BusB_addr), .BusC_addr(BusC_addr),
        .wr_data(BusC), .BusA(BusA), .BusB(BusB)
    );

    registro_p_p MAR (.clk(clk), .rst(rst), .en(mar_en), .d(BusC), .q(AddressBus));
    
    registro_p_p IR (.clk(clk), .rst(rst), .en(ir_en), .d(BusC), .q(full_ir));

    mdr_unit MDR (
        .clk(clk), .rst(rst), .mdr_en(mdr_en), .mdr_alu_n(mdr_alu_n),
        .bus_alu(BusALU), .data_ex_in(BusDataIn),
        .busC(BusC), .bus_data_out(BusDataOut)
    );

    ram_pdua RAM (
        .clk(clk), .wr_rdn(wr_rdn),
        .addr(AddressBus), .w_data(BusDataOut),
        .r_data(BusDataIn)
    );

endmodule