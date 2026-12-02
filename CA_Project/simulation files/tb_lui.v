`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 11:23:49 PM
// Design Name: 
// Module Name: tb_lui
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
// Create Date: 11/18/2026 11:22:00 PM
// Design Name: 
// Module Name: tb_lui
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

module tb_lui;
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

        // Cycle 1 (20-25 ns): PC = 0x00 (lui x1, 0x00002 -> writes 0x00002000 to x1)
        #2;
        if (uut.Lui === 1'b1 && uut.writeBack === 32'h00002000)
            $display("PASS [LUI 1]: Loaded upper immediate 0x00002000 into x1");
        else
            $display("FAIL [LUI 1]: Expected writeBack = 0x00002000 (Lui=1), got 0x%h (Lui=%b)", uut.writeBack, uut.Lui);

        // Cycle 2 (25-35 ns): PC = 0x04 (lui x2, 0x12343 -> writes 0x12343000 to x2)
        #10;
        if (uut.Lui === 1'b1 && uut.writeBack === 32'h12343000)
            $display("PASS [LUI 2]: Loaded upper immediate 0x12343000 into x2");
        else
            $display("FAIL [LUI 2]: Expected writeBack = 0x12343000 (Lui=1), got 0x%h (Lui=%b)", uut.writeBack, uut.Lui);

        // Cycle 3 (35-45 ns): PC = 0x08 (add x3, x1, x2 -> writes 0x12345000 to x3)
        #10;
        if (uut.writeBack === 32'h12345000)
            $display("PASS [LUI + ADD]: Added x1 + x2 = 0x12345000 into x3");
        else
            $display("FAIL [LUI + ADD]: Expected writeBack = 0x12345000, got 0x%h", uut.writeBack);

        // Cycle 4 (45-55 ns): PC = 0x0C (sw x3, 512(x0) -> writes lower 16 bits 0x5000 to LEDs)
        // Cycle 5 (55-65 ns): PC = 0x10 (beq x0, x0, 0 -> halt loop, LEDs latched)
        #20;
        if (physical_leds === 16'h5000)
            $display("PASS [LUI LEDs]: Stored lower 16 bits to LEDs = 0x5000");
        else
            $display("FAIL [LUI LEDs]: Expected LEDs = 0x5000, got 0x%h (PC = 0x%h)", physical_leds, uut.PC);

        #20;
        $finish;
    end

endmodule
//fsm program mem used
//B7 20 00 00
//37 31 34 12
//B3 81 20 00
//23 20 30 20
//63 00 00 00
