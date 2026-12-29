`timescale 1ns / 1ps

module alarm_core (
    input  wire        clk,
    input  wire        rst_n,        // Active-low reset

    // ?i?u khi?n t? thanh ghi AXI
    input  wire        en,           // CTRL[0]
    input  wire        clr_pulse,    // CTRL[1]
    input  wire [3:0]  ch_en,        // CTRL[7:4]
    input  wire [31:0] prescaler,    // H? s? chia t?n
    input  wire        cnt_we,       // Xung ghi ?è CNT
    input  wire [31:0] cnt_wdata,    // D? li?u ghi CNT
    input  wire [3:0]  status_w1c,   // Xung xóa c? W1C
    input  wire [3:0]  irq_mask,     // CTRL[11:8]

    // 4 ng??ng báo th?c
    input  wire [31:0] alarm0,
    input  wire [31:0] alarm1,
    input  wire [31:0] alarm2,
    input  wire [31:0] alarm3,

    // Ngõ ra
    output reg  [31:0] cnt_val,
    output reg  [3:0]  alarm_flag,
    output wire        irq
);

    reg [31:0] presc_cnt;
    wire       tick_en;

    // 1. B? chia t?n (Prescaler)
    assign tick_en = en && (presc_cnt >= prescaler);

    always @(posedge clk) begin
        if (!rst_n || clr_pulse || !en) begin
            presc_cnt <= 32'd0;
        end else if (presc_cnt >= prescaler) begin
            presc_cnt <= 32'd0;
        end else begin
            presc_cnt <= presc_cnt + 32'd1;
        end
    end

    // 2. B? ??m chính 32-bit
    always @(posedge clk) begin
        if (!rst_n || clr_pulse) begin
            cnt_val <= 32'd0;
        end else if (cnt_we) begin
            cnt_val <= cnt_wdata;
        end else if (tick_en) begin
            cnt_val <= cnt_val + 32'd1;
        end
    end

    // 3. 4 kênh so sánh + W1C
    wire [3:0] match;
    assign match[0] = ch_en[0] && tick_en && (cnt_val == alarm0);
    assign match[1] = ch_en[1] && tick_en && (cnt_val == alarm1);
    assign match[2] = ch_en[2] && tick_en && (cnt_val == alarm2);
    assign match[3] = ch_en[3] && tick_en && (cnt_val == alarm3);

    integer i;
    always @(posedge clk) begin
        if (!rst_n || clr_pulse) begin
            alarm_flag <= 4'b0000;
        end else begin
            for (i = 0; i < 4; i = i + 1) begin
                if (match[i])
                    alarm_flag[i] <= 1'b1;
                else if (status_w1c[i])
                    alarm_flag[i] <= 1'b0;
            end
        end
    end

    // 4. Ngõ ra ng?t t?ng
    assign irq = |(alarm_flag & irq_mask);

endmodule