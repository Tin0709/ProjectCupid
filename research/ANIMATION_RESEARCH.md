# Hoạt ảnh và phản hồi của Project Cupid

**Khuyến nghị:** dùng một ảnh tĩnh mỗi vai để thử điều khiển, sau đó vẽ các dáng chính và phát bằng AnimatedSprite2D. Dùng AnimationPlayer cho nhịp phụ kiện và hiệu ứng. Chỉ cân nhắc bộ xương chung sau khi biết cần bao nhiêu biến thể.

## So sánh kỹ thuật đã đối chiếu với tài liệu

| Kỹ thuật | Khả năng có tài liệu | Đánh đổi cho dự án |
|---|---|---|
| Vẽ từng khung | [Krita](https://docs.krita.org/en/user_manual/animation.html) có timeline và onion skin để so khung lân cận. | Chủ động bóp, kéo, đổi đường bao khi giật mình. Tốn công sửa nếu thay trang phục. Dành nét vẽ mới cho dáng quan trọng. |
| Ảnh rời hoặc sprite sheet | [Godot 2D sprite animation](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html) hướng dẫn tạo SpriteFrames từ ảnh rời hoặc lưới và dùng AnimationPlayer với Sprite2D. | Sheet là cách đóng gói, có thể chứa cả khung vẽ tay và khung kết xuất từ rig. Dùng ảnh rời khi sửa nhiều, gom lưới đều sau khi chốt. |
| Xương 2D | [Godot 2D skeletons](https://docs.godotengine.org/en/stable/tutorials/animation/2d_skeletons.html) trình bày Skeleton2D, Bone2D và trọng số trên Polygon2D. | Hữu ích nếu nhiều NPC cùng tỷ lệ dùng chung bước đi. Phải thử khuỷu, đầu gối và tóc khi gập. Có nguy cơ hở khớp và biến dạng nét. |
| Trộn và chuyển trạng thái | [AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html) hỗ trợ state machine và blend space với clip từ AnimationPlayer. | Trộn góc xoay hoặc vị trí trên cùng rig. Chỉ số khung rời không tự sinh tư thế trung gian. Dùng đổi khung theo pha cho sprite. |

Không có bằng chứng về rig, tốc độ phát hay số khung nội bộ của School Flirting. [Hướng dẫn công khai](https://www.play-games.com/game/17266/school-flirting.html) mô tả đổi từ giữ sang nhấp khi bị tranh. Vì thế ưu tiên thử **chuyển động báo đổi thao tác** trước khi trau chuốt dáng đứng.

## Bảng nhịp đề xuất để thử

Các con số là **ước lượng mỹ thuật**, độc lập với tốc độ cập nhật game. Không để clip quyết định thời điểm tính điểm hay khóa điều khiển.

| Trạng thái | Dáng chính và nhịp thử | Chuyển tiếp |
|---|---|---|
| Đứng | 2 dáng thở luân phiên trong khoảng 1,2 giây. Chớp mắt bằng lớp mặt riêng. | Đổi ngay khi nhận hướng. |
| Đi | 8 khung ở 10–12 khung/giây. Mỗi nửa vòng có chạm đất, hạ thân, chân vượt qua, nâng thân. | Giữ chân trụ khi tăng tốc. |
| Chạy | 6 khung ở 12–16 khung/giây. Nghiêng thân, có pha cả hai chân rời đất, khăn kéo ra sau. | Đổi từ đi sang chạy tại cùng bên chân. Dùng ngưỡng vào cao hơn ngưỡng ra để tránh đổi liên tục. |
| Nhắm và giữ | Đưa thư lên, duỗi tay, giữ dáng cuối. Vòng chọn hiện ngay từ lúc nhấn. | Thả hoặc mất mục tiêu thì tắt tia ngay, thu tay sau. |
| Tranh chấp | Nhún vai và đẩy tay theo lần chạm hợp lệ. Mày nhíu, má phồng. | Khi chạm dồn, chỉ làm sáng đầu tia, tránh phát lại toàn thân liên tục. |
| Thành công, hụt, bị cản | 3–4 dáng mỗi phản ứng. Co người, bật quá đà rồi ổn định. Hụt thì rũ vai, bị cản thì mắt mở tròn và tóc dựng. | Cho phép di chuyển khi luật chơi cho phép dù phản ứng chưa hết. |

**Chống trượt chân.** Đo quãng đường nhân vật đi được trong một vòng bước ở tỷ lệ hiển thị. Ví dụ thử nếu đi 80 px mỗi vòng và di chuyển 120 px/giây thì cần 1,5 vòng/giây, tức 12 khung/giây với 8 khung. Kiểm tra bàn chân trụ so với đường gạch cố định trong thế giới. Khi tốc độ quá thấp, chuyển về đứng.

**Chuyển động phụ.** Khăn và đuôi tóc theo sau thân 1–2 khung, vượt nhẹ rồi về vị trí nghỉ khi dừng. Có thể vẽ thêm hai dáng đầu tóc hoặc xoay một lớp quanh nút buộc. Giới hạn góc để tóc không che vòng chọn. Đảo hướng nhanh phải ngắt đà cũ. Giảm chi phí bằng cách cho người đi theo dùng chung vòng bước lệch pha, bỏ chuyển động tóc riêng.

## Hiệu ứng theo sự kiện

| Tín hiệu | Cách dựng đề xuất | Giảm tải và khả năng tiếp cận |
|---|---|---|
| Bắt đầu giữ | Nối tay với mục tiêu bằng Line2D, lõi sáng trên viền tối, chấm sáng ở đầu nhận. | Vầng sáng bằng ảnh trong suốt. Không phụ thuộc bloom toàn màn hình. |
| Đối thủ chen vào | Tia thứ hai có nét đứt hoặc đầu tam giác, vạch tốc độ hướng vào điểm tranh. | Giữ khoảng trống sau thanh tiến độ. Tránh nháy toàn màn hình. |
| Hoàn tất | Nổ hình dấu sáp, vài hạt tim bay ra rồi mờ dần. Dùng một đợt phát theo [hướng dẫn hạt 2D](https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html). | Giới hạn số đợt đồng thời. Nếu giật, thay bằng sprite nổ ngắn. |
| Va chạm mạnh | Thử giữ riêng dáng va chạm khoảng 50 ms để tạo hit stop, rung camera nhẹ một nhịp. | Giữ đồng hồ, nhập liệu và HUD ổn định. Cho tắt rung và vạch tốc độ. |
| Chuyển cảnh | Khép màn theo hình phong thư khi kết ván. Khi đổi khu vực chỉ làm mờ ngắn. | Bỏ qua trang trí nếu người chơi chọn chơi lại ngay. |

## Bàn giao và kiểm tra khi bước sang sản xuất

1. Đặt gốc giữa hai chân, canvas cùng cỡ, chừa chỗ cho tay và tóc vươn hết. Xuất PNG RGBA đánh số liên tiếp. Ghi tên clip, kích thước ô, thứ tự khung, nhịp, vòng lặp và điểm gắn tia cùng tệp nguồn. Không cắt viền từng khung nếu mất thông tin gốc.
2. Xem chậm hai vòng bước, lật trái phải và chuyển đi → chạy → giữ → bị ngắt. So gốc chân, vị trí tay, độ dày nét, điểm nối vòng và viền alpha. Không để hai bộ điều khiển cùng ghi một thuộc tính.
3. Trên web và điện thoại, thử lúc nhiều NPC và hạt nhất, so thời gian mỗi khung khi bật/tắt hiệu ứng. Nếu chậm, cắt lớp sáng chồng và số hạt trước khi giảm phản hồi chọn mục tiêu. Đây là kế hoạch kiểm thử, chưa có số đo thiết bị.
