module reg_mux (input_reg_mux, CLK, rst, enable_reg_mux, output_reg_mux);

parameter selector = 1;
parameter Bit_size = 1;
parameter rst_type = "SYNC";

input [Bit_size-1:0] input_reg_mux;
input CLK, rst, enable_reg_mux;
output reg [Bit_size-1:0] output_reg_mux;

reg [Bit_size-1:0] register;  //internal signal

always @(*) begin
    if (selector == 1) 
        output_reg_mux = register;
    else 
        output_reg_mux = input_reg_mux;
end

generate 
    if (rst_type == "SYNC") begin                         //synchronous
        always @(posedge CLK) begin
            if (rst) 
                register <= 0;
            else if (enable_reg_mux) 
                register <= input_reg_mux;
        end
    end 
    else begin
        always @(posedge CLK or negedge rst) begin       //asynchronous
            if (rst) 
                register <= 0;
            else if (enable_reg_mux) 
                register <= input_reg_mux;
        end
    end
endgenerate
endmodule