module audio_rom #(parameter FILE_NAME = "sa.mem",parameter DEPTH = 12000)(clk,addr,data_out);
input clk;
input [15:0] addr;
output reg [15:0] data_out;
reg [15:0] rom_mem [0:DEPTH-1]; 
initial begin
$readmemh(FILE_NAME, rom_mem);
end
always @(posedge clk) begin
        data_out <= rom_mem[addr];
end
endmodule