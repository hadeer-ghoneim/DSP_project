module DSP_TB_Project ();

// Inputs
reg [17:0]A,B,D,BCIN;
reg [47:0]C,PCIN;
reg [7:0]OPMODE;
reg CLK,CARRYIN;
reg RSTA,RSTB,RSTM,RSTP,RSTC,RSTD;
reg RSTCARRYIN,RSTOPMODE;
reg CEA,CEB,CEM,CEP,CEC,CED;
reg CECARRYIN, CEOPMODE;

// Outputs
wire [17:0]BCOUT;
wire [47:0]PCOUT,P;
wire [35:0]M;
wire CARRYOUT,CARRYOUTF;

// Instantiation
DSP_Project DSP_DUT (A, B, D, BCIN, C, PCIN, OPMODE, CLK, CARRYIN, 
         RSTA, RSTB, RSTM, RSTP, RSTC, RSTD, RSTCARRYIN, RSTOPMODE, 
         CEA, CEB, CEM, CEP, CEC, CED, CECARRYIN, CEOPMODE,  
         BCOUT, PCOUT, P, M, CARRYOUT, CARRYOUTF);

// Clock generation
initial begin
    CLK = 0;
    forever begin
        #5 CLK = ~CLK;
    end
end


initial begin

 //initial values
 A = 0; B = 0; C = 0; D = 0;
 BCIN = 0; PCIN = 0; CARRYIN = 0;
 OPMODE = 0;

 CEA = 0; CEB = 0; CEC = 0; CED = 0;
 CECARRYIN = 0; CEOPMODE = 0; CEM = 0; CEP = 0;

 RSTA = 1; RSTB = 1; RSTC = 1; RSTD = 1;
 RSTCARRYIN = 1; RSTOPMODE = 1; RSTM = 1; RSTP = 1;

 repeat (10) @(negedge CLK);

 RSTA = 0; RSTB = 0; RSTC = 0; RSTD = 0;
 RSTCARRYIN = 0; RSTOPMODE = 0; RSTM = 0; RSTP = 0;
   
 repeat (5) @(negedge CLK);

 CEA = 1; CEB = 1; CEC = 1; CED = 1;
 CECARRYIN = 1; CEOPMODE = 1; CEM = 1; CEP = 1;

 // 2.1 Reset Verification with Random Inputs
  repeat(5) begin
  A = $random; 
  B = $random; 
  D = $random; 
  BCIN = $random;
  C = $random; 
  PCIN = $random; 
  OPMODE = $random;
  CARRYIN = $random;
  end

  @(negedge CLK);

  if (BCOUT !== 0 || M !== 0 || P !== 0 || PCOUT !== 0 || CARRYOUT !== 0 || CARRYOUTF !== 0)
    $display("[RESET FAIL] Outputs not zero with random inputs! → BCOUT=%h M=%h P=%h PCOUT=%h CARRYOUT=%b",
            BCOUT, M, P, PCOUT, CARRYOUT);
  else
    $display("[RESET PASS] Outputs zero even with random inputs.");


 // Deassert Reset and Enable all
  {RSTA, RSTB, RSTM, RSTP, RSTC, RSTD, RSTCARRYIN, RSTOPMODE} = 0;
  {CEA, CEB, CEM, CEP, CEC, CED, CEOPMODE, CECARRYIN} = 1;


 // 2.2 DSP Path 1
  A=20; 
  B=10; 
  D=25; 
  C=350; 
  OPMODE=8'b11011101;
  BCIN=18'hF; 
  PCIN=48'hF0F0F0F0F0; 
  CARRYIN=1;

  repeat(4) @(negedge CLK);

  if (BCOUT !== 18'hF || M !== 36'h12c || P !== 48'h32 || PCOUT !== 48'h32 || CARRYOUT !== 0)
    $display("[PATH 1 FAIL] Unexpected output.");
  else
    $display("[PATH 1 PASS]");


 // 2.3 DSP Path 2
  A=20; 
  B=10; 
  D=25; 
  C=350; 
  OPMODE=8'b00010000;
  BCIN=18'h23; 
  PCIN=48'hAAAA5555AAAA; 
  CARRYIN=0;

  repeat(3) @(negedge CLK);

  if (BCOUT !== 18'h23 || M !== 36'h2bc || P !== 0 || PCOUT !== 0 || CARRYOUT !== 0)
    $display("[PATH 2 FAIL] Unexpected output.");
  else
    $display("[PATH 2 PASS]");


 // 2.4 DSP Path 3
  A=20; 
  B=10; 
  D=25; 
  C=350; 
  OPMODE=8'b00001010;
  BCIN=18'ha; 
  PCIN=48'hBBBBCCCCDDDD; 
  CARRYIN=1;

  repeat(3) @(negedge CLK);

  if (BCOUT !== 18'ha || M !== 36'hc8) 
    $display("[PATH 3 FAIL] Unexpected output.");
  
  else if (P !== PCOUT || CARRYOUT !== CARRYOUTF)
    $display("[PATH 3 FAIL] Feedback mismatch → P=%h PCOUT=%h CARRYOUT=%b CARRYOUTF=%b", P, PCOUT, CARRYOUT, CARRYOUTF);
  else
    $display("[PATH 3 PASS]");


 // 2.5 DSP Path 4
  A=5; 
  B=6; 
  D=25; 
  C=350; 
  PCIN=48'd3000; 
  OPMODE=8'b10100111;
  BCIN=18'h11; 
  CARRYIN=1;

  repeat(3) @(negedge CLK);

  if (BCOUT !== 18'h6 || M !== 36'h1e || CARRYOUT !== 1 || CARRYOUTF !== 1)
    $display("[PATH 4 FAIL] Partial check failed → BCOUT=%h M=%h CARRYOUT=%b", BCOUT, M, CARRYOUT);
  else
    $display("[PATH 4 PASS] (PCOUT assumed correct)");

end

endmodule