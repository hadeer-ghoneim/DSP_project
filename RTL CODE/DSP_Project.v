module DSP_Project 
//Parameters
#(
    parameter A0REG = 0 , A1REG = 1 ,
    parameter B0REG = 0 , B1REG = 1 ,
    parameter CREG = 1 , DREG = 1 ,
    parameter MREG = 1 , PREG = 1 ,
    parameter CARRYINREG = 1 , CARRYOUTREG = 1 ,
    parameter OPMODEREG = 1 ,
    parameter CARRYINSEL = "OPMODE5" ,
    parameter B_INPUT = "DIRECT" ,
    parameter RSTTYPE = "SYNC" 
)
//ports (inputs and outputs)
(
input [17:0]A,B,D,BCIN,
input [47:0]C,PCIN,
input [7:0]OPMODE,
input CLK,CARRYIN,
input RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,
input RSTCARRYIN,RSTOPMODE,
input CEA,CEB,CEM,CEP,CEC,CED,
input CECARRYIN, CEOPMODE,

output [17:0]BCOUT,
output [47:0]PCOUT,P,
output [35:0]M,
output CARRYOUT,CARRYOUTF
);

//internal signals

reg [47:0] MUX_X, MUX_Z;
reg [17:0] B0REG_IN;
reg CARRY_MUX_OUT;

wire [48:0] POST_OUT;
wire [17:0] A0, B0, D0, B1, A1, PRE_OUT, MUX2_OUT;
wire [47:0] C0, M0, P0, RESULT, MULTIPLIER_OUT;
wire CIN, CYO, COUT;
wire [7:0] OPMODE_MUX;


//instantiations                                                     // (input, clk, rst, enable, output)

reg_mux #(.Bit_size(18), .rst_type(RSTTYPE), .selector(A0REG)) reg_mux_1 (A, CLK, RSTA, CEA, A0);
reg_mux #(.Bit_size(18), .rst_type(RSTTYPE), .selector(B0REG)) reg_mux_2 (B0REG_IN, CLK, RSTB, CEB, B0);
reg_mux #(.Bit_size(48), .rst_type(RSTTYPE), .selector(CREG)) reg_mux_3 (C, CLK, RSTC, CEC, C0);
reg_mux #(.Bit_size(18), .rst_type(RSTTYPE), .selector(DREG)) reg_mux_4 (D, CLK, RSTD, CED, D0);
reg_mux #(.Bit_size(8), .rst_type(RSTTYPE), .selector(PREG)) reg_mux_5 (OPMODE, CLK, RSTOPMODE, CEOPMODE, OPMODE_MUX);
reg_mux #(.Bit_size(18), .rst_type(RSTTYPE), .selector(A1REG)) reg_mux_6 (A0, CLK, RSTA, CEA, A1);
reg_mux #(.Bit_size(18), .rst_type(RSTTYPE), .selector(B1REG)) reg_mux_7 (MUX2_OUT, CLK, RSTB, CEB, B1);
reg_mux #(.Bit_size(48), .rst_type(RSTTYPE), .selector(MREG)) reg_mux_8 (MULTIPLIER_OUT, CLK, RSTM, CEM, M0);
reg_mux #(.Bit_size(1), .rst_type(RSTTYPE), .selector(CARRYINREG)) reg_mux_9 (CARRY_MUX_OUT, CLK, RSTCARRYIN, CECARRYIN, CIN);
reg_mux #(.Bit_size(1), .rst_type(RSTTYPE), .selector(CARRYOUTREG)) reg_mux_10 (COUT, CLK, RSTCARRYIN, CECARRYIN, CYO);
reg_mux #(.Bit_size(48), .rst_type(RSTTYPE), .selector(PREG)) reg_mux_11 (RESULT, CLK, RSTP, CEP, P0);


// Select B input source: use direct input B or cascade input BCIN based on B_INPUT setting
always @(*) begin
    B0REG_IN = (B_INPUT == "DIRECT") ? B : BCIN;
end


// Select carry input source: either from OPMODE bit 5 or from external CARRYIN based on CARRYINSEL
always @(*) begin
    CARRY_MUX_OUT = (CARRYINSEL == "OPMODE5") ? OPMODE_MUX[5] : CARRYIN;
end


// MUX_X and MUX_Z
always @(*) begin

    case (OPMODE_MUX[1:0])
    2'b00 : MUX_X = 0;
    2'b01 : MUX_X = M0;
    2'b10 : MUX_X = P;
    2'b11 : MUX_X = { D[11:0], A, B };
    endcase

    case (OPMODE_MUX[3:2])
    2'b00 : MUX_Z = 0;
    2'b01 : MUX_Z = PCIN;
    2'b10 : MUX_Z = P;
    2'b11 : MUX_Z = C;
    endcase

end

// Pre-processing
assign PRE_OUT  = (OPMODE_MUX[6]) ? (D0 - B0) : (D0 + B0);
assign MUX2_OUT = (OPMODE_MUX[4]) ? PRE_OUT   : B0;

// Post-processing
assign POST_OUT = (OPMODE_MUX[7]) ? (MUX_Z - (MUX_X + CIN)) : (MUX_Z + (MUX_X + CIN));
assign RESULT = POST_OUT[47:0];
assign COUT   = POST_OUT[48];

// Bypass & Output Signals
assign BCOUT       = B1;
assign MULTIPLIER_OUT  = A1 * B1;
assign M           = M0[35:0];
assign P           = P0;
assign PCOUT       = P0;
assign {CARRYOUT, CARRYOUTF} = {COUT, COUT};

endmodule