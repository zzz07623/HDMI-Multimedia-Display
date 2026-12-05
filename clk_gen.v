module clk_gen(
input wire sys_clk,
input wire sys_rst_n,
output wire clk_1,//25mhz像素时钟
output wire clk_2,//125mhz
output locked
 );

PLLF6F1D0P0_0  clk_wiz_0(
 .refclk(sys_clk),   
 .reset(~sys_rst_n),
 .clk0_out(clk_1),
 .clk1_out(clk_2),
 .lock(locked)
    
);

endmodule
