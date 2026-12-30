# Kỹ thuật cho bản thử đầu

## Những gì đã kiểm tra

Máy có Godot 4.7.2 standard. Dự án trống import được ở chế độ headless. Có adb trong Android SDK nhưng chưa kiểm tra JDK, cấu hình ký hay thiết bị. Thư mục export_templates mặc định trống. Chưa có bản build.

Theo [Godot Web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html), Web yêu cầu Compatibility và WebGL 2.0. Chọn GDScript, xuất đơn luồng trước để giảm yêu cầu máy chủ. Thử trên Safari di động sớm, kiểm tra chạm mở âm thanh và mất focus. [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) cần kiểm tra SDK, JDK và cấu hình export riêng. Ưu tiên Web trên điện thoại, kiểm tra Android native sau. iOS native và ký phát hành nằm ngoài mục tiêu 48 giờ.

## Thiết kế đề xuất, chưa triển khai

| Thành phần | Trách nhiệm và giới hạn |
|---|---|
| Round | Sở hữu thời gian, năng lượng, điểm, chuỗi và danh sách ID đã thưởng. Khi hết giờ, khóa nhập và kết sổ một lần. Nếu hết giờ cùng lúc hoàn tất, chỉ nhận thành công đã ghi trước hạn. Tạo lượt mới sạch thay vì giữ biến toàn cục. |
| World và Camera2D | Một trục ngang, biên trái/phải, vùng chết nhỏ. Nền xa cuộn chậm. Giữ HUD trên CanvasLayer. Mốc thử 1280×720, canvas_items và expand đã đặt trong project. Kiểm tra tỷ lệ rộng để không lộ khoảng trống hoặc tăng tầm chọn. |
| Input và Target | [ScreenTouch và ScreenDrag](https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html) cùng chuột sinh một luồng thao tác. UI nhận trước. Khi nhấn, chọn vùng tương tác hợp lệ gần tâm nhất, hòa thì ưu tiên ID ổn định. Nếu trống mới kéo di chuyển. Đổi tọa độ màn hình sang thế giới trước khi so. |
| Interaction | Rảnh → giữ → cảnh báo → tranh chấp → giải quyết. Khóa theo ID đích, tách khỏi ngón đang chạm để nhả và chạm lại khi tranh. Không tính đồng thời chuột giả lập và touch. Hủy khi ra khỏi tầm, đích biến mất hoặc đổi tab. Giới hạn số lần chạm có ích trong một nhịp. |
| NPC và đối thủ | Đi tuần → phát hiện → báo hiệu → can thiệp → nghỉ. Dùng khoảng cách và thời gian có thể chỉnh. Đặt trước các điểm sinh, chỉ tái dùng vị trí ngoài khung nhìn. Không thu hồi đích đang khóa. Dùng cùng hạt giống khi so hai bản thử. |
| Hiển thị | HUD và VFX nghe sự kiện sau khi luật đã chốt. Không cộng điểm từ callback kết thúc hoạt ảnh. Đốm sáng lấy mẫu đường vừa đi theo quãng đường tích lũy, không theo số khung. Giới hạn số mẫu và số đốm vẽ, xóa lịch sử khi dịch chuyển tức thời. |

**Lỗi cần thử chủ động.** Đang giữ thì camera trượt, hai NPC giao nhau, ngón thứ hai đè HUD, chuyển tab khi tranh, bấm chơi lại hai lần, quay đầu khi đoàn dài. Mỗi tình huống phải giữ đúng đích hoặc hủy có phản hồi. Đo thời gian bằng giây, so kết quả ở 30 và 60 FPS. Mục tiêu thử 60 FPS tương đương khoảng 16,7 ms mỗi khung, chưa phải số đo.

## Chọn công cụ theo chi phí

1. Đọc [danh mục local](OPEN_SOURCE_REFERENCES.md) theo thứ tự Dodge, multitouch, Interaction và gd-rhythm. Lấy ý tưởng quản lý lượt, chọn đích, xử lý ngón tay và chấm nhịp. Viết luật riêng. Không cần framework ở bản đầu.
2. Ưu tiên Krita → PNG → SpriteFrames, AnimatedSprite2D và AnimationPlayer. Giới hạn lớp bán trong suốt và vùng shader. Nếu máy yếu, giảm hạt và lớp nền trước khi giảm độ rõ của dấu chọn.
3. Chỉ thử State Charts khi luồng gián đoạn khó kiểm soát, Phantom Camera khi cần chuyển nhiều camera, Skeleton2D khi dùng lại được rig. Đánh giá thời gian tích hợp so với làm thủ công trên một nhân vật.
4. Chưa tìm được mẫu được cấp phép đủ sát cho cả tranh chấp và đoàn theo sau. [Thảo luận Godot về đường đi của đoàn](https://forum.godotengine.org/t/fixing-code-for-follower-trail-system-for-my-rpg-adventurers-party/136286) là ví dụ lỗi cần thử, không dùng làm thư viện. Khi đứng yên không ghi thêm điểm trùng. Khi đảo hướng, kiểm tra khoảng cách và cắt góc.
