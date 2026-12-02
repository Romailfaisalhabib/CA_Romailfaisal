`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 06:26:08 PM
// Design Name: 
// Module Name: tb_Demo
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


module tb_Demo;
    reg clk;
    reg rst;

    reg [15:0] physical_sw;
    wire [15:0] physical_leds;

    TopLevelProcessor uut (
        .clk(clk),
        .rst(rst),
        .switches(physical_sw),
        .leds(physical_leds)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        physical_sw = 16'h4231;

        #40;
        rst = 1'b0;

        #2000;
        physical_sw = 16'h9876;

        #2000;
        physical_sw = 16'hF0A3;

        #2000;
        physical_sw = 16'h2021;

        #2000;
        $finish;

    end

endmodule