# Timer báo thức 4 kênh

Thiết kế `alarm_ip` dùng bộ đếm 32 bit, bốn mốc hẹn, cờ W1C và tín hiệu `irq`. Hệ thống sử dụng MicroBlaze và AXI4-Lite trên Arty A7-35T.

## File bổ sung

- `ip_repo/alarm_ip_1_0/` chứa IP đã đóng gói, RTL trong thư mục `hdl` và driver C.
- `vivado/design_1/` chứa sơ đồ khối Vivado.
- `sim/tb_alarm_core.v` chứa testbench lõi Timer.

## Mở thiết kế

Trong Vivado 2022.2, tạo dự án cho đúng FPGA, thêm `ip_repo` vào IP Repositories trong Project Settings. Thêm `design_1.bd` vào Design Sources, kiểm tra IP trong sơ đồ khối, sau đó tạo HDL Wrapper. Thêm `arty_a7.xdc` của bộ dự án và đặt wrapper làm top thiết kế.

Để mô phỏng riêng lõi, thêm `hdl/alarm_core.v` từ IP gốc vào nguồn mô phỏng nếu Vivado chưa nhận module. Thêm testbench vào Simulation Sources và đặt `tb_alarm_core` làm simulation top. Chạy Behavioral Simulation.

Ứng dụng Vitis dùng `helloworld.c` của bộ dự án và nền tảng xuất từ phần cứng. Chương trình hiện đọc trạng thái bằng polling; ngõ ra `irq` được kiểm tra ở lõi.
