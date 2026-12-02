`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 12:02:38 AM
// Design Name: 
// Module Name: tb_blt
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

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 11:57:00 PM
// Design Name: 
// Module Name: tb_blt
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

module tb_blt;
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

        // Release reset 
        #20;
        rst = 1'b0;

        // Cycle 1 (20-25 ns): PC = 0x00 (addi x1, x0, 5)
        // Cycle 2 (25-35 ns): PC = 0x04 (addi x2, x0, -5)
        // Cycle 3 (35-45 ns): PC = 0x08 (blt x1, x2, 12 -> 5 < -5 is false)
        #20; // t = 40 ns (mid-Cycle 3)
        if (uut.PC === 32'h08 && uut.Branch === 1'b1 && uut.PCSrc === 1'b0)
            $display("PASS [BLT Not Taken]: 5 < -5 evaluated false (Branch=1, PCSrc=0)");
        else
            $display("FAIL [BLT Not Taken]: PC=0x%h, Branch=%b, PCSrc=%b (expected PCSrc=0)", uut.PC, uut.Branch, uut.PCSrc);

        // Cycle 4 (45-55 ns): PC = 0x0C (addi x3, x0, 1)
        // Cycle 5 (55-65 ns): PC = 0x10 (sw x3, 512(x0) -> writes 0x0001 to LEDs)
        // Cycle 6 (65-75 ns): PC = 0x14 (blt x2, x1, 8 -> -5 < 5 is true)
        #30; // t = 70 ns (mid-Cycle 6)
        if (physical_leds === 16'h0001 && uut.Branch === 1'b1 && uut.PCSrc === 1'b1)
            $display("PASS [BLT Taken (Signed)]: Fall-through LEDs=0x0001 and -5 < 5 asserted PCSrc=1");
        else
            $display("FAIL [BLT Taken (Signed)]: LEDs=0x%h, PC=0x%h, Branch=%b, PCSrc=%b", physical_leds, uut.PC, uut.Branch, uut.PCSrc);

        // Cycle 7 (75-85 ns): PC = 0x1C (addi x3, x3, 4 -> skipped trap at 0x18)
        #10; // t = 80 ns (mid-Cycle 7)
        if (uut.PC === 32'h1C)
            $display("PASS [BLT Target PC]: Jumped to PC = 0x1C and skipped trap instruction");
        else
            $display("FAIL [BLT Target PC]: Expected PC = 0x1C, got 0x%h", uut.PC);

        // Cycle 8 (85-95 ns): PC = 0x20 (sw x3, 512(x0) -> writes 0x0005 to LEDs)
        // Cycle 9 (95-105 ns): PC = 0x24 (beq x0, x0, 0 -> halt loop)
        #20; // t = 100 ns
        if (physical_leds === 16'h0005)
            $display("PASS [BLT LEDs]: Final LEDs = 0x0005");
        else
            $display("FAIL [BLT LEDs]: Expected LEDs = 0x0005, got 0x%h (PC = 0x%h)", physical_leds, uut.PC);

        #20;
        $finish;
    end

endmodule
//fsm program mem used
//93 00 50 00
//13 01 B0 FF
//63 C6 20 00
//93 01 10 00
//23 20 30 20
//63 44 11 00
//93 01 F0 0F
//93 81 41 00
//23 20 30 20
//63 00 00 00
