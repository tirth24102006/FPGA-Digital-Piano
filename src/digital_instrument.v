module digital_instrument (audio_out, audio_en, an, seg7, led, key_in, rst, clk);
input clk, rst;
input [6:0] key_in;  
output audio_out,audio_en;        
output [7:0] an,led;        
output wire [6:0] seg7;   
reg [13:0] clk_counter;
reg audio_tick;
reg [2:0] note_selector;
assign audio_en = 1'b1;       
assign an       = 8'b11111110;  
always @(posedge clk or posedge rst) begin
        if (rst) begin
                clk_counter <= 14'b0;
                audio_tick  <= 1'b0;
        end else begin
                if (clk_counter == 14'd12499) begin
                        clk_counter <= 14'b0;
                        audio_tick  <= 1'b1;
                end else begin
                        clk_counter <= clk_counter + 14'b1;
                        audio_tick  <= 1'b0;
                end
        end
end
always @(*) begin
        casez (key_in)
                7'b0000001: note_selector = 3'd0; // Sa
                7'b000001?: note_selector = 3'd1; // Re
                7'b00001??: note_selector = 3'd2; // Ga
                7'b0001???: note_selector = 3'd3; // Ma
                7'b001????: note_selector = 3'd4; // Pa
                7'b01?????: note_selector = 3'd5; // Dha
                7'b1??????: note_selector = 3'd6; // Ni
                7'b0000000: note_selector = 3'd7; // Silence
                default:    note_selector = 3'd7; // Silence
        endcase
end
reg [15:0] addr_sa, addr_re, addr_ga, addr_ma, addr_pa, addr_dh, addr_ni;
wire [15:0] sa_data, re_data, ga_data, ma_data, pa_data, dh_data, ni_data;
reg signed [15:0] internal_audio_bus;
reg sa_done, re_done, ga_done, ma_done, pa_done, dh_done, ni_done;
wire [6:0] seg7_active_high;
outputencoder encoder(.seg7(seg7_active_high), .led(led), .key_in(key_in), .rst(rst), .clk(clk));
assign seg7 = ~seg7_active_high;
audio_rom #(.FILE_NAME("sa.mem"), .DEPTH(35157)) rom_sa (.clk(clk), .addr(addr_sa), .data_out(sa_data));
audio_rom #(.FILE_NAME("re.mem"), .DEPTH(35157)) rom_re (.clk(clk), .addr(addr_re), .data_out(re_data));
audio_rom #(.FILE_NAME("ga.mem"), .DEPTH(12000)) rom_ga (.clk(clk), .addr(addr_ga), .data_out(ga_data));
audio_rom #(.FILE_NAME("ma.mem"), .DEPTH(12000)) rom_ma (.clk(clk), .addr(addr_ma), .data_out(ma_data));
audio_rom #(.FILE_NAME("pa.mem"), .DEPTH(12000)) rom_pa (.clk(clk), .addr(addr_pa), .data_out(pa_data));
audio_rom #(.FILE_NAME("dh.mem"), .DEPTH(12000)) rom_dh (.clk(clk), .addr(addr_dh), .data_out(dh_data));
audio_rom #(.FILE_NAME("ni.mem"), .DEPTH(12000)) rom_ni (.clk(clk), .addr(addr_ni), .data_out(ni_data));
always @(posedge clk) begin
        if (rst) begin
                addr_sa <= 16'b0; addr_re <= 16'b0; addr_ga <= 16'b0; addr_ma <= 16'b0;
                addr_pa <= 16'b0; addr_dh <= 16'b0; addr_ni <= 16'b0;
                sa_done <= 1'b0;  re_done <= 1'b0;  ga_done <= 1'b0;  ma_done <= 1'b0;
                pa_done <= 1'b0;  dh_done <= 1'b0;  ni_done <= 1'b0;
                internal_audio_bus <= 16'sd0;
        end else begin
                case (note_selector)
                3'd0: begin // Sa
                        if (!sa_done) begin
                                internal_audio_bus <= sa_data;
                                if (audio_tick) begin
                                        if (addr_sa >= 16'd35156) begin
                                                sa_done <= 1'b1;
                                                addr_sa <= 16'd0;
                                        end else begin
                                                addr_sa <= addr_sa + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_re <= 0; addr_ga <= 0; addr_ma <= 0; addr_pa <= 0; addr_dh <= 0; addr_ni <= 0;
                        re_done <= 0; ga_done <= 0; ma_done <= 0; pa_done <= 0; dh_done <= 0; ni_done <= 0;
                end
                3'd1: begin // Re
                        if (!re_done) begin
                                internal_audio_bus <= re_data;
                                if (audio_tick) begin
                                        if (addr_re >= 16'd35156) begin
                                                re_done <= 1'b1;
                                                addr_re <= 16'd0;
                                        end else begin
                                                addr_re <= addr_re + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_ga <= 0; addr_ma <= 0; addr_pa <= 0; addr_dh <= 0; addr_ni <= 0;
                        sa_done <= 0; ga_done <= 0; ma_done <= 0; pa_done <= 0; dh_done <= 0; ni_done <= 0;
                end
                3'd2: begin // Ga
                        if (!ga_done) begin
                                internal_audio_bus <= ga_data;
                                if (audio_tick) begin
                                        if (addr_ga >= 16'd11999) begin
                                                ga_done <= 1'b1;
                                                addr_ga <= 16'd0;
                                        end else begin
                                                addr_ga <= addr_ga + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_re <= 0; addr_ma <= 0; addr_pa <= 0; addr_dh <= 0; addr_ni <= 0;
                        sa_done <= 0; re_done <= 0; ma_done <= 0; pa_done <= 0; dh_done <= 0; ni_done <= 0;
                end
                3'd3: begin // Ma
                        if (!ma_done) begin
                                internal_audio_bus <= ma_data;
                                if (audio_tick) begin
                                        if (addr_ma >= 16'd11999) begin
                                                ma_done <= 1'b1;
                                                addr_ma <= 16'd0;
                                        end else begin
                                                addr_ma <= addr_ma + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_re <= 0; addr_ga <= 0; addr_pa <= 0; addr_dh <= 0; addr_ni <= 0;
                        sa_done <= 0; re_done <= 0; ga_done <= 0; pa_done <= 0; dh_done <= 0; ni_done <= 0;
                end
                3'd4: begin // Pa
                        if (!pa_done) begin
                                internal_audio_bus <= pa_data;
                                if (audio_tick) begin
                                        if (addr_pa >= 16'd11999) begin
                                                pa_done <= 1'b1;
                                                addr_pa <= 16'd0;
                                        end else begin
                                                addr_pa <= addr_pa + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_re <= 0; addr_ga <= 0; addr_ma <= 0; addr_dh <= 0; addr_ni <= 0;
                        sa_done <= 0; re_done <= 0; ga_done <= 0; ma_done <= 0; dh_done <= 0; ni_done <= 0;
                end
                3'd5: begin // Dha
                        if (!dh_done) begin
                                internal_audio_bus <= dh_data;
                                if (audio_tick) begin
                                        if (addr_dh >= 16'd11999) begin
                                                dh_done <= 1'b1;
                                                addr_dh <= 16'd0;
                                        end else begin
                                                addr_dh <= addr_dh + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_re <= 0; addr_ga <= 0; addr_ma <= 0; addr_pa <= 0; addr_ni <= 0;
                        sa_done <= 0; re_done <= 0; ga_done <= 0; ma_done <= 0; pa_done <= 0; ni_done <= 0;
                end
                3'd6: begin // Ni
                        if (!ni_done) begin
                                internal_audio_bus <= ni_data;
                                if (audio_tick) begin
                                        if (addr_ni >= 16'd11999) begin
                                                ni_done <= 1'b1;
                                                addr_ni <= 16'd0;
                                        end else begin
                                                addr_ni <= addr_ni + 1;
                                        end
                                end
                        end else begin
                                internal_audio_bus <= 16'sd0;
                        end
                        addr_sa <= 0; addr_re <= 0; addr_ga <= 0; addr_ma <= 0; addr_pa <= 0; addr_dh <= 0;
                        sa_done <= 0; re_done <= 0; ga_done <= 0; ma_done <= 0; pa_done <= 0; dh_done <= 0;
                end
                default: begin // All switches OFF -> re-arm all notes
                        internal_audio_bus <= 16'sd0;
                        addr_sa <= 0; addr_re <= 0; addr_ga <= 0; addr_ma <= 0;
                        addr_pa <= 0; addr_dh <= 0; addr_ni <= 0;
                        sa_done <= 0; re_done <= 0; ga_done <= 0; ma_done <= 0;
                        pa_done <= 0; dh_done <= 0; ni_done <= 0;
                        end
                endcase
        end
end
wire [15:0] unsigned_audio = {~internal_audio_bus[15], internal_audio_bus[14:0]};
reg [9:0] pwm_accumulator;
always @(posedge clk or posedge rst) begin
        if (rst) begin
                pwm_accumulator <= 10'd0;
        end else begin
                pwm_accumulator <= pwm_accumulator + 10'd1;
        end
end
assign audio_out = (pwm_accumulator < unsigned_audio[15:6]) ? 1'b1 : 1'b0;
endmodule