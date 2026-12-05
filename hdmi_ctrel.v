`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/23 21:36:10
// Design Name: 
// Module Name: hdmi_ctrl
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module hdmi_ctrl(
input clk_1,        //25MHZ
input clk_2,        //125MHZ
input sys_rst_n,    //系统复位
input hsync,//行同步
input vsync,//场同步
input de,//使能
input [7:0]rgb_red,
input [7:0]rgb_green,
input [7:0]rgb_blue,

output wire hdmi_clk_p ,
//output wire hdmi_clk_n , //时钟差分信号
output wire hdmi_r_p ,
//output wire hdmi_r_n , //红色分量差分信号
output wire hdmi_g_p ,
//output wire hdmi_g_n , //绿色分量差分信号
output wire hdmi_b_p 
//output wire hdmi_b_n //蓝色分量差分信号
    );
    
  /*parameter and internal signal*/  
wire [9:0] red ; //8b转10b后的红色分量
wire [9:0] green ; //8b转10b后的绿色分量
wire [9:0] blue ; //8b转10b后的蓝色分量
 
 //instantiate
 encode encode_inst0(
 .encode_clk(clk_1),
 .sys_rst_n(sys_rst_n),
 .c0(hsync),
 .c1(vsync),
 .de(de),
 .data_in(rgb_red),
 .data_out(red)
 );
 
 encode encode_inst1(
 .encode_clk(clk_1),
 .sys_rst_n(sys_rst_n),
 .c0(hsync),
 .c1(vsync),
 .de(de),
 .data_in(rgb_green),
 .data_out(green)
 );
 
 encode encode_inst2(
 .encode_clk(clk_1),
 .sys_rst_n(sys_rst_n),
 .c0(hsync),
 .c1(vsync),
 .de(de),
 .data_in(rgb_blue),
 .data_out(blue)
 );
 
 //--------------par_to_ser_inst0----------------
 par_to_ser par_to_ser_inst0(
 .clk_2(clk_2),
 .par_data(red),
 .ser_data_p(hdmi_r_p),
// .ser_data_n(hdmi_r_n),
 .rst_n(sys_rst_n)
 );
 
  //--------------par_to_ser_inst1----------------
 par_to_ser par_to_ser_inst1(
 .clk_2(clk_2),
 .par_data(green),
 .ser_data_p(hdmi_g_p),
// .ser_data_n(hdmi_g_n),
 .rst_n(sys_rst_n)
 );
 
  //--------------par_to_ser_inst2----------------
 par_to_ser par_to_ser_inst2(
 .clk_2(clk_2),
 .par_data(blue),
 .ser_data_p(hdmi_b_p),
 //.ser_data_n(hdmi_b_n),
 .rst_n(sys_rst_n)
 );
 
  //--------------par_to_ser_inst3----------------
 par_to_ser #(.USE_HD(0)) par_to_ser_inst3(
    .clk_2(clk_2),
    .par_data(10'b11111_00000),
    .ser_data_p(hdmi_clk_p),
    .rst_n(sys_rst_n)
);

 
 
endmodule
