# Timer báo thức 4 kênh trên FPGA

Báo cáo môn **Thiết kế hệ thống nhúng** — Đề tài 30: thiết kế Timer so sánh bộ đếm với 4 giá trị hẹn và phát tín hiệu ngắt.                                                  
**Video Demo:**https://drive.google.com/drive/folders/1Bex-VBIzVOzvd2yMYLlMSt40GNRDErzO?usp=drive_link

## Giới thiệu

Lõi `alarm_ip` gồm bộ đếm 32 bit, bộ chia tần và bốn kênh so sánh. Khi bộ đếm đạt mốc hẹn, cờ của kênh tương ứng được đặt. Tín hiệu `irq` được tạo từ các cờ và mặt nạ ngắt. Phần mềm có thể cấu hình mốc hẹn và xóa cờ qua AXI4-Lite.

Hệ thống sử dụng MicroBlaze trên board Arty A7-35T. Chương trình C đọc trạng thái theo phương pháp polling và gửi thông báo qua UART. Tín hiệu `irq` của lõi được quan sát trong mô phỏng.

## Công cụ

- Vivado 2022.2
- Vitis 2022.2
- FPGA Digilent Arty A7-35T

## Các file chính

| File hoặc thư mục | Nội dung |
| --- | --- |
| `ip_repo/alarm_ip_1_0/` | IP đã đóng gói, RTL trong `hdl/` và driver C |
| `vivado/design_1/` | Block Design của hệ thống |
| `ip/`, `src/` | File IP và driver xuất từ dự án |
| `arty_a7.xdc` | Ràng buộc chân FPGA |
| `design_1_wrapper.xsa` | Nền tảng phần cứng xuất từ Vivado |
| `helloworld.c` | Chương trình điều khiển và đọc trạng thái trên MicroBlaze |
| `tb_alarm_core.v` | Testbench mô phỏng lõi Timer |
| `timer_simulation.png` | Dạng sóng mô phỏng |
| `arty_board.jpg`, `vitis_terminal.png`, `video.mp4` | Minh chứng thực nghiệm |
| `baocaotkhtn.pdf` | Báo cáo |

## Mô phỏng lõi

1. Tạo dự án RTL trong Vivado.
2. Thêm `ip_repo/alarm_ip_1_0/hdl/alarm_core.v` vào Design Sources.
3. Thêm `tb_alarm_core.v` vào Simulation Sources và đặt `tb_alarm_core` làm simulation top.
4. Chạy **Behavioral Simulation**. Quan sát `cnt_val`, `alarm_flag`, `irq` và `status_w1c`.

Testbench dùng các mốc 2, 4, 6, 8 và prescaler bằng 0 để mô phỏng nhanh.

## Mở hệ thống và chạy trên board

1. Tạo dự án Vivado cho Arty A7-35T. Trong Project Settings, thêm `ip_repo` vào IP Repositories.
2. Thêm `design_1.bd` trong `vivado/design_1/` vào Design Sources, kiểm tra các IP và tạo HDL Wrapper.
3. Thêm `arty_a7.xdc`, kiểm tra kết nối và tạo bitstream.
4. Trong Vitis, tạo Platform từ XSA tương ứng với phần cứng, tạo ứng dụng MicroBlaze và dùng `helloworld.c`.
5. Nạp bitstream và chạy ứng dụng. Mở Serial Terminal ở 9600 baud, 8N1 để xem thông báo.

## Kết quả

Khi chạy trên board, các kênh được cấu hình với mốc 2, 4, 6, 8. Do lõi đặt cờ đồng thời với việc tăng bộ đếm, phần mềm có thể đọc CNT lần lượt là 3, 5, 7, 9. Bốn cờ được đưa ra LED LD4–LD7. Phần mềm xóa cờ bằng W1C để bắt đầu chu kỳ tiếp theo.

![Dạng sóng mô phỏng Timer](timer_simulation.png)

![Ảnh thực nghiệm trên board](arty_board.jpg)
