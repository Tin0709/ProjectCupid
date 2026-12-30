# Bàn giao ngày 31/12/2026

**Đã xong phần chuẩn bị.** Repo local độc lập trên main, commit khởi tạo c9e12e1. Godot 4.7.2 import được cấu hình trống. Không có scene, script game hay plugin đã cài. Repo chính đã nối GitHub qua origin/main.

- Đã phân tích gameplay và biến thể, xem các mốc video, ghi giả thuyết và cách thử.
- Đã so sánh đồ họa, hoạt ảnh, công cụ và cách dùng AI có giới hạn.
- Đã lưu 10 kho tham khảo chọn lọc ngoài Git chính. Xem [danh mục](../research/OPEN_SOURCE_REFERENCES.md) để khôi phục trên máy khác.
- Đã đề xuất [hướng game](GAME_VISION.md) và [lộ trình](DEVELOPMENT_ROADMAP.md). Các mốc giờ là dự toán.

**Còn mở.** Chưa biết chính xác thuật toán spawn, camera, công thức điểm, phạt va chạm và thời lượng chuẩn của từng phiên bản gốc. Không cần chờ các con số này để thử thiết kế riêng. Chưa thử plugin, kiểm tra build Web/Mobile hay đo hiệu năng. Chưa có số đo quota của phiên.

**Khi được yêu cầu code** bắt đầu bằng mốc 0–4 giờ. Kiểm tra export template, thử kéo nền và chọn hai đích chồng nhau trên điện thoại. Cập nhật đây bằng kết quả thực tế trước khi tăng phạm vi.

## Đồng bộ Git trên macOS

Ngày 31/12/2026, LaunchAgent đã nhận diện index được stage thủ công và tự đẩy commit cài đặt `9a5d986` lên GitHub. Đầu phiên làm việc, kiểm tra `tools/git-autosync/control status` và `git status -sb`. Các lệnh quản lý và quy trình xử lý khi tạm dừng nằm trong [README](../README.md).
