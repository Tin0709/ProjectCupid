# Hành lang anime · 31/12/2026

Chạy F5 từ game/project.godot. M đổi giữa Anime và Classic ngay trong lượt, không đặt lại đồng hồ. R chơi lại sau khi hết lượt. Giữ chuột lên sinh viên trong tầm để kết nối, nhả để giữ tiến độ. Khi có đối thủ, bấm nhanh. Di chuyển qua tim để nhặt. Space né tuần tra. Vẫn có thể mở CharacterShowcase.tscn bằng F6.

## Tổ chức hình ảnh

- main.gd gọi gallery.sync sau bước mô phỏng. Khi vẽ, gallery.effects dùng vị trí tay và điểm neo trên thân mục tiêu. HUD và lớp tạm dừng vẫn dùng chung. M không thay cfg, va chạm, dữ liệu trận hay RNG.
- anime/stage.gd quản lý các bản thể đang thấy, thứ tự theo chân, bóng, cảnh báo, vệt sáng và hiệu ứng. Tất cả vị trí sinh viên dùng một mẫu nam. Tuần tra dùng lại mẫu có tông tối và nhãn cảnh báo. Các đối thủ dùng một mẫu C. Mẫu B vẫn gọi hàm vẽ V2. Nền cửa kính lặp ở mọi khu để thử nghiệm. Tên khu, phạm vi và điểm xuất hiện không đổi.
- anime/cast.gd kế thừa motion.gd. Dùng lại bộ giải IK, pha bước và chuyển trạng thái. Từng mẫu có bảng khớp nguồn, độ rộng, điểm gắn đầu, vai, áo và giày riêng. Tóc C dùng dải biến dạng từ trên xuống. Mỗi PNG là một phần vẽ sẵn. Mỗi biểu cảm dùng cả đầu. Ý tưởng gắn trang phục theo vị trí tham khảo [Spine Skins](https://esotericsoftware.com/spine-skins). Không yêu cầu cài Spine.
- Nguồn mới từ ImageGen, ghép bằng Krita MCP trong art/characters/modern. Không sửa concept. KRA lưu dáng chuẩn. Ẩn face và bật một trong các lớp face1–3 để thay biểu cảm. Texture runtime nằm trong game/anime. Lưu KRA không tự ghi vào texture.
- Khi thêm nhân vật, trước tiên chọn các điểm vai, khuỷu, cổ tay, hông, gối, mắt cá trên tranh. Chừa chồng khớp và thử tư thế gập. Đổi thông số LIMBS, tỷ lệ thân và các điểm neo phụ kiện. tools/modern-art/layers.gd kết xuất lớp bằng Godot với hai đối số sau -- là thư mục đầu ra có sẵn và mã m hoặc c.

## Kiểm tra

Chạy test_loop.gd, test_tricks.gd, test_classic.gd và test_anime.gd bằng Godot --headless --path game -s <tên script>. Bài cuối chạy hai trận cùng seed và cùng chuỗi input qua 780 khung, so sánh dữ liệu gameplay cùng trạng thái RNG. Video dùng _input và _process với bước 1/60 giây, khóa input vật lý khi quay và tắt lưu kỷ lục. Không dùng bản ghi này để đo FPS.

Chuyển tốc, quay đầu, đổi người theo sau và né có thể còn trượt hình. Các nhân vật ở sát nhau có thể che nhau. Chưa có dáng xoay nhiều góc hay bộ trang phục riêng cho tuần tra. Kiểm tra trên Mac, chưa đánh giá thiết bị di động.
