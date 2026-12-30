# Project Cupid · B / Charming Heroine

Mở game/project.godot trong Godot 4.7.2. Trong FileSystem, mở res://showcase/CharacterShowcase.tscn rồi nhấn F6 (Fn + F6 nếu macOS giữ phím chức năng). F5 vẫn mở Classic. Mọi nút trên màn hình đều bấm được.

| Phím | Chức năng |
|---|---|
| 1 / 2 / 3 / 4 | Idle / Walk / Run / Flirt |
| Space / R | Tạm dừng hoặc tiếp tục / phát lại từ đầu |
| 5 / 6 / 7 / 8 | 0.25× / 0.5× / 1× / 2× |
| − / = hoặc cuộn | Thu nhỏ / phóng to về phía mặt |
| F / B | Đổi hướng / đổi nền |
| G / S | Chiều cao Idle khoảng 243 px ở cửa sổ 1280 × 720 / hiện khớp |

## Cách dựng

Artwork B gốc là mẫu cho các tấm vẽ mới từ ImageGen. Đuôi tóc lấy từ B. Krita MCP ghép 18 lớp trên canvas 1536 × 2304 trong art/characters/player/production/Player_B_Production.kra. Khi sửa biểu cảm, ẩn face và bật blink hoặc wink. Hai tay và hai chân có lớp riêng. KRA lưu dáng trung tính. Fist là biến thể trong thư mục parts. Godot dùng trực tiếp 13 PNG riêng, vì thế lưu KRA không tự cập nhật texture.

hero.gd quy định pivot theo pixel trong từng ảnh, dựng gối bằng IK và đặt góc tay theo pha. Đuôi tóc và váy dùng 24 đoạn biến dạng mỗi phần. gaze.gdshader dịch ánh mắt. S hiển thị chuỗi khớp điều khiển. Các vạch dưới chân mô phỏng mặt đất. Khi đi hoặc chạy đều, bàn chân tiếp đất chạy cùng tốc độ với vạch. Khi chuyển tốc độ, hai chu kỳ được nội suy nên có thể xê dịch. Cẳng chân, đầu gối và cổ tay có thể lộ viền khi phóng lớn. Bàn tay và khuôn mặt đổi hình theo mốc. Đây là bản thử chuyển động chờ duyệt.
