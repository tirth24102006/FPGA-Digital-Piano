`timescale 1ns / 1ps
module tb_dsphproject;
reg clk, rst;
reg [6:0] key_in;
wire audio_out;       // UPDATED: Changed from [15:0] to a 1-bit wire
wire audio_en;        // UPDATED: Added 1-bit wire for the amp un-mute switch
wire [7:0] an;        // UPDATED: Added 8-bit wire for the 7-segment display digit control
wire [6:0] seg7;
wire [7:0] led;
initial begin
        clk = 1'b0;
        rst = 1'b0;
end
always #5 clk = ~clk;
digital_instrument dut(.audio_out(audio_out),.audio_en(audio_en),.an(an),.seg7(seg7),.led(led),.key_in(key_in),.rst(rst),.clk(clk));
initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_dsphproject);
        $monitor("at Time=%t, key_in=%b, audio_out=%b, 7seg=%b, led=%b", $time, key_in, audio_out, seg7, led);
        rst = 1'b1; #20;
        rst = 1'b0; key_in = 7'b0000000; #100;
        key_in = 7'b0000001; #1000000;
        key_in = 7'b0000010; #1000000;
        key_in = 7'b0000100; #1000000;
        key_in = 7'b0001000; #1000000;
        key_in = 7'b0010000; #1000000;
        key_in = 7'b0100000; #1000000;
        key_in = 7'b1000000; #1000000;   
        $finish;
end
endmodule