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

## V2 · 31/12/2026

V2 mở mặc định. Nhấn V để so sánh với V1 tại cùng pha, H để xem B trên nền hành lang Classic. H dùng nền tĩnh của campus.gd với chân ở y = 563. G dùng sân khấu trống. Mốc 243 px áp dụng cho Idle ở cửa sổ 1280 × 720. Tóc và độ cao thay đổi theo tư thế.

Giữ chuột trái ở khoảng trống để Flirt, nhả để trở về trạng thái trước. Nút 4 giữ tư thế để quan sát. F khi đang chạy sẽ hãm, đổi hướng rồi lấy đà. R phát lại. Video so sánh chạy hai phiên bản theo nhịp riêng.

Bản gốc ở checkpoint 6beae3e. V1 vẫn dùng hero.gd. V2 kế thừa rig, thêm motion.gd, silk.gdshader và bàn tay relaxed lấy từ tấm tay ImageGen đã có. Bản Krita 18 lớp là Player_B_V2.kra. Các pha trụ dùng điểm neo gót hoặc mũi, chuyển động chân trên không dùng đường Hermite, chân có IK hai đoạn. Phím S hiển thị khớp. Đổi hướng dùng lật hình giữa nhịp hãm nên vẫn thấy đổi góc nhanh. Ở lúc hãm hoặc đổi tốc độ có thể còn xê dịch chân. Flirt chỉ hoạt động trong showcase.

Tham khảo [Spine về bước đi và tiếp đất](https://en.esotericsoftware.com/spine-twitch), [trọng số lưới](https://esotericsoftware.com/spine-weights), [đường cong](https://esotericsoftware.com/spine-graph), [Live2D về quán tính](https://docs.live2d.com/en/cubism-editor-manual/physics-operation/) và [Animation Mentor về dáng chạy](https://www.animationmentor.com/blog/animating-dynamic-run-cycles/page/2/?et_blog=). Dự án không cần cài các công cụ này.
