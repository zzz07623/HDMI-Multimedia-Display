`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/22 20:58:49
// Design Name: 
// Module Name: vga_ctrl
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



module vga_ctrl(
    input  wire        vga_clk,
    input  wire        sys_rst_n,

    // RGB888输入
    input  wire [23:0] pix_data,

    output wire [9:0]  pix_x,
    output wire [9:0]  pix_y,

    output wire        hsync,
    output wire        vsync,

    // RGB888输出
    output wire [23:0] rgb,

    output wire        rgb_valid,

    // 提前一个像素时钟的FIFO读取请求
    output wire        pix_data_req
);

// 时序参数
parameter H_SYNC  = 10'd96,
          H_BACK  = 10'd40,
          H_LEFT  = 10'd8,
          H_VALID = 10'd640,
          H_RIGHT = 10'd8,
          H_FRONT = 10'd8,
          H_TOTAL = 10'd800;

parameter V_SYNC   = 10'd2,
          V_BACK   = 10'd25,
          V_TOP    = 10'd8,
          V_VALID  = 10'd480,
          V_BOTTOM = 10'd8,
          V_FRONT  = 10'd2,
          V_TOTAL  = 10'd525;

// 计数器
reg [9:0] cnt_h;
reg [9:0] cnt_v;

// 行计数
always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        cnt_h <= 10'd0;
    else if (cnt_h == H_TOTAL - 1'b1)
        cnt_h <= 10'd0;
    else
        cnt_h <= cnt_h + 1'b1;
end

assign hsync = (cnt_h <= H_SYNC - 1'b1);

// 场计数
always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        cnt_v <= 10'd0;
    else if ((cnt_v == V_TOTAL - 1'b1) &&
             (cnt_h == H_TOTAL - 1'b1))
        cnt_v <= 10'd0;
    else if (cnt_h == H_TOTAL - 1'b1)
        cnt_v <= cnt_v + 1'b1;
end

assign vsync = (cnt_v <= V_SYNC - 1'b1);

// 有效显示区域
assign rgb_valid =
    ((cnt_h >= H_SYNC + H_BACK + H_LEFT) &&
     (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID) &&
     (cnt_v >= V_SYNC + V_BACK + V_TOP) &&
     (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID));

// 提前一个像素时钟请求数据
assign pix_data_req =
    ((cnt_h >= H_SYNC + H_BACK + H_LEFT - 1'b1) &&
     (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID - 1'b1) &&
     (cnt_v >= V_SYNC + V_BACK + V_TOP) &&
     (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID));

// 像素坐标
assign pix_x = pix_data_req ?
    (cnt_h - (H_SYNC + H_BACK + H_LEFT - 1'b1)) :
    10'h3ff;

assign pix_y = pix_data_req ?
    (cnt_v - (V_SYNC + V_BACK + V_TOP)) :
    10'h3ff;

// RGB888输出
assign rgb = rgb_valid ? pix_data : 24'd0;

endmodule


