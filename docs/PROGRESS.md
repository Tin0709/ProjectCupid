# Project Cupid · Phase 1 · 31/12/2026

**Đã có prototype chơi được.** Trạng thái này thay cho định hướng hội chợ trong tài liệu nghiên cứu. Người chơi là sinh viên trưởng thành tại khuôn viên đại học. Mở game/project.godot bằng Godot 4.7.2 rồi F5. Xem [điều khiển](../README.md).

## Phạm vi đã triển khai

- Một scene chính, ba khu vực nối liền trên tuyến ngang 4.800 px. Thư viện, sân trường và nhạc viện. Camera bám mượt, cây và nền cuộn khác tốc độ. Hình vẽ và hoạt ảnh tạm tự tạo bằng Canvas 2D, không chép asset hoặc mã bên thứ ba.
- Di chuyển, giữ chọn, tranh chấp chạm nhanh, tuần tra, né và miễn nhiễm. 16 sinh viên và 5 đối thủ mặc định. Ba mức điểm 100/180/450. Số kết nối tính toàn ván, chỉ vẽ tối đa năm người theo sau để giảm che khuất.
- Một ván 120 giây, điểm, năng lượng, combo, Fever, tạm dừng khi mất focus, kết quả, kỷ lục local và chơi lại. Các tham số chính nằm ở game/balance.tres. Mở bằng Inspector và thử lại ván mới sau khi thay đổi.
- Logic trong main.gd, nhân vật ở actors.gd và cảnh ở campus.gd. Tách hàm vẽ để có thể thay bằng sprite sau. Không thay đổi Git Auto Sync.

## Kiểm chứng

Từ gốc repo chạy `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game -s test_loop.gd`. Bộ thử dùng cùng main scene, mô phỏng bước thời gian và sự kiện chuột/cảm ứng, dùng file kỷ lục thử riêng. 34 kiểm tra đạt gồm đi/chạy, đổi hướng, camera, giữ/nhả, chọn ngoài tầm, tranh chấp thắng/thua, đoàn theo, va chạm, né khi đứng yên, miễn nhiễm, mục tiêu hiếm, sinh lại, Fever, hết chuỗi, pause, tải lại kỷ lục, cạn năng lượng và ba lần hết giờ/chơi lại.

Đã chạy một lượt headless theo thời gian thực từ lần giữ đầu đến lúc đồng hồ về 0, khoảng 119,9 giây. Đã thử kéo và chạm mô phỏng qua viewport, liên kết ba mục tiêu đạt 475 điểm và bật Fever. Đã render bằng Compatibility trên Mac ở 960×720, 1280×720 và 1680×720. Đã chỉnh nhãn và kích thước đoàn theo, bổ sung miễn nhiễm khi né qua tuần tra. Không phát hiện lỗi runtime trong log các lần chạy cuối.

Chưa kiểm thử thiết bị cảm ứng thật, xuất Web/Android, đo hiệu năng mobile hay thao tác F5 trực tiếp trong cửa sổ editor. Bài thử dùng Godot chạy main scene. Cần người chơi đánh giá nhịp tranh chấp, giới hạn tầm, mật độ tuần tra, độ dài ván và chỗ đông nhân vật. Chưa làm artwork cuối.

## Đồng bộ Git trên macOS

Ngày 31/12/2026, LaunchAgent đã nhận diện index được stage thủ công và tự đẩy commit cài đặt `9a5d986` lên GitHub. Đầu phiên làm việc, kiểm tra `tools/git-autosync/control status` và `git status -sb`. Các lệnh quản lý và quy trình xử lý khi tạm dừng nằm trong [README](../README.md).
