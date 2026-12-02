`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/16/2026 12:27:38 PM
// Design Name: 
// Module Name: tb_jal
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

module tb_jal;

    reg         clk;
    reg         rst;
    reg  [15:0] physical_sw;
    wire [15:0] physical_leds;

    TopLevelProcessor uut (
        .clk      (clk),
        .rst      (rst),
        .switches (physical_sw),
        .leds     (physical_leds)
    );

    // 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    initial begin
        clk         = 1'b0;
        rst         = 1'b1;
        physical_sw = 16'h0000;

        // Hold reset for 2 clock edges, release on falling edge
        #15;
        rst = 1'b0;

        // Cycle 1: PC = 0x00 (addi x5, x0, 1)
        #10;
        // Cycle 2: PC = 0x04 (jal x1, 12 -> writes x1 = 0x08, jumps to 0x10)
        #10;
        // Cycle 3: PC = 0x10 (sw x1, 512(x0) -> writes 0x0008 to LEDs)
        #10;
        if (physical_leds === 16'h0008)
            $display("PASS [Forward JAL]: Skipped trap instructions and linked PC+4 = 0x0008");
        else
            $display("FAIL [Forward JAL]: Expected LEDs = 0x0008, got 0x%h (PC = 0x%h)", physical_leds, uut.PC);

        // Cycle 4: PC = 0x14 (jal x2, 8 -> writes x2 = 0x18, jumps to 0x1C)
        #10;
        // Cycle 5: PC = 0x1C (jal x3, -4 -> writes x3 = 0x20, jumps backward to 0x18)
        #10;
        // Cycle 6: PC = 0x18 (sw x2, 512(x0) -> writes 0x0018 to LEDs)
        #10;
        if (physical_leds === 16'h0018)
            $display("PASS [Backward JAL]: Negative offset jumped to 0x18 and linked PC+4 = 0x0018");
        else
            $display("FAIL [Backward JAL]: Expected LEDs = 0x0018, got 0x%h (PC = 0x%h)", physical_leds, uut.PC);

        #20;
        $finish;
    end

endmodule
//fsm program mem used
//13 07 00 20
//EF 00 C0 00
//93 00 F0 0F
//93 00 E0 0E
//23 20 17 00
//6F 01 80 00
//23 20 27 00
//EF F1 DF FF