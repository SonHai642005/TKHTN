`timescale 1ns / 1ps

module tb_alarm_core;

    reg clk;
    reg rst_n;
    reg en;
    reg clr_pulse;
    reg [3:0] ch_en;
    reg [31:0] prescaler;
    reg cnt_we;
    reg [31:0] cnt_wdata;
    reg [3:0] status_w1c;
    reg [3:0] irq_mask;

    reg [31:0] alarm0, alarm1, alarm2, alarm3;

    wire [31:0] cnt_val;
    wire [3:0] alarm_flag;
    wire irq;

    alarm_core dut (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .clr_pulse(clr_pulse),
        .ch_en(ch_en),
        .prescaler(prescaler),
        .cnt_we(cnt_we),
        .cnt_wdata(cnt_wdata),
        .status_w1c(status_w1c),
        .irq_mask(irq_mask),
        .alarm0(alarm0),
        .alarm1(alarm1),
        .alarm2(alarm2),
        .alarm3(alarm3),
        .cnt_val(cnt_val),
        .alarm_flag(alarm_flag),
        .irq(irq)
    );

    // Clock 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst_n      = 0;
        en         = 0;
        clr_pulse  = 0;
        ch_en      = 4'b1111;
        prescaler  = 0;
        cnt_we     = 0;
        cnt_wdata  = 0;
        status_w1c = 0;
        irq_mask   = 4'b1111;

        alarm0 = 2;
        alarm1 = 4;
        alarm2 = 6;
        alarm3 = 8;

        // Reset
        repeat (3) @(negedge clk);
        rst_n = 1;
        en = 1;

        // Wait for all four alarms
        wait (alarm_flag == 4'b1111);
        @(negedge clk);

        if (irq !== 1'b1)
            $display("FAIL: IRQ should be high");
        else
            $display("PASS: All alarms and IRQ active");

        // Clear all flags using W1C
        status_w1c = 4'b1111;
        @(negedge clk);
        status_w1c = 0;

        if (alarm_flag !== 4'b0000 || irq !== 1'b0)
            $display("FAIL: W1C clear");
        else
            $display("PASS: Flags and IRQ cleared");

        repeat (3) @(negedge clk);
        $finish;
    end

    // Prevent simulation from waiting forever
    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule