#include <stdio.h>
#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"

#define ALARM_BASE   XPAR_ALARM_IP_0_S00_AXI_BASEADDR

#define REG_CTRL     (ALARM_BASE + 0x00)
#define REG_PRESC    (ALARM_BASE + 0x04)
#define REG_CNT      (ALARM_BASE + 0x08)
#define REG_STATUS   (ALARM_BASE + 0x0C)
#define REG_ALARM0   (ALARM_BASE + 0x10)
#define REG_ALARM1   (ALARM_BASE + 0x14)
#define REG_ALARM2   (ALARM_BASE + 0x18)
#define REG_ALARM3   (ALARM_BASE + 0x1C)

int main() {
    xil_printf("\r\n=== DEMO DE TAI 30: ALARM_IP (4 KENH) ===\r\n");

    Xil_Out32(REG_CTRL, 0x02);
    Xil_Out32(REG_CTRL, 0x00);

    Xil_Out32(REG_PRESC, 99999999);

    Xil_Out32(REG_ALARM0, 2);
    Xil_Out32(REG_ALARM1, 4);
    Xil_Out32(REG_ALARM2, 6);
    Xil_Out32(REG_ALARM3, 8);

    Xil_Out32(REG_CTRL, 0x0FF1);

    u32 reported = 0;
    while (1) {
        u32 status = Xil_In32(REG_STATUS) & 0x0F;
        u32 cnt    = Xil_In32(REG_CNT);

        for (int ch = 0; ch < 4; ch++) {
            if ((status & (1 << ch)) && !(reported & (1 << ch))) {
                xil_printf("[t = %2d s] >>> ALARM KENH %d KICH HOAT! (LED %d SANG)\r\n", cnt, ch, ch);
                reported |= (1 << ch);
            }
        }

        if (reported == 0x0F && cnt >= 11) {
            xil_printf("--- Xoa co W1C va bat dau chu ky moi ---\r\n");
            Xil_Out32(REG_STATUS, 0x0F);
            Xil_Out32(REG_CTRL, 0x02);
            Xil_Out32(REG_CTRL, 0x0FF1);
            reported = 0;
        }
    }
    return 0;
}
