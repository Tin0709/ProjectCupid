# Classic Prototype · 31/12/2026

## Bằng chứng từ bản local

Bản trường học tiếng Nhật lưu ở [Internet Archive](https://archive.org/details/school_flirting_game), SHA-1 e88490f8fa0c15d2a7b0aee1f7ca2454976d873c. Ruffle 0.8.0 trên Mac. Giữ SWF, trình chạy và ảnh tham khảo ngoài Git. Chỉ đọc header, xem hình và thử đầu vào. Không dùng mã nguồn nội bộ của trò chơi.

- **Đo trực tiếp**. Header FWS 8, 600 × 300, nhịp danh nghĩa 18 fps (55,56 ms/khung). Đây không phải tần số lấy mẫu chuột hay bằng chứng mọi logic đều chạy theo frame. Desktop ở 1200 × 600 cho thấy 4/9 tim và điểm 0 đầu lượt. Suspend dừng được. Chưa xác nhận Step Once vì cửa sổ mất kết nối khi thử.
- **Thử lại cùng file qua Ruffle Web local**, vùng 720 × 360. Sau nhấn ngắn trên nền và nhả, trỏ x≈240 trùng nhân vật thì đứng yên, cách khoảng 110–130 px thấy đi bộ, xa hơn 400 px thấy chạy. Khi chạy sang phải, nhân vật có lúc giữ quanh x≈240 trong lúc cửa sổ nền trượt trái. Đổi hướng thấy nhân vật tiến sang x≈480 và nền dịch ngược. Sát cầu thang, nền có thể đứng yên. Đây là các mẫu quan sát, chưa xác định ngưỡng hay đường cong tăng tốc.
- **Đo theo chuỗi ảnh**. Gần cầu thang 1F với con trỏ (685,321), các mẫu ở khoảng 0, 32, 65, 112, 156 ms có tâm bóng chân x≈347, 361, 376, 376, 390. Lúc đi trái với trỏ (351,333), biển 1F ở x≈600, 606, 606, 612 tại 0, 40, 82, 123 ms. Ước lượng bước chạy 14–15 px và bước đi 6 px mỗi lần đổi ảnh ở mức 1,2×. Mẫu trùng và độ trễ chụp khiến không thể coi đây là vận tốc chính xác. Tỷ lệ xấp xỉ 2,4 là gợi ý thiết kế.
- **Thử chưa kết luận**. Hai nhịp 310 và 390 ms ở (543,200) hụt NPC đã di chuyển. Không suy ra tốc độ tăng tim hoặc kết luận mất tiến trình từ lần hụt này. Cần đo lại trên một đích đứng lâu, thử A → B → A, lặp lại với một và hai đối thủ. Không đoán phạm vi phát hiện từ góc màn hình.
- **Video người chơi**. Xem [bảng mốc](GAMEPLAY_MEASUREMENTS.md) và [đối chiếu cộng đồng](PLAYER_TRICKS.md). Cảnh báo đến tia vàng khoảng 0,4–0,5 s, thấy hai tia, tim có nhiều cỡ và có thể để lại sau khi rơi. Các bước điểm +500, +1.500, +3.000, +25.000 không đủ để kết luận bảng thưởng theo số đối thủ. Chưa tách hiệu ứng đích hiếm, biến thiên năng lượng, độ bền tiến trình khi đổi tầng hay miễn va chạm trong Beauty Time. Không xác nhận thêm mẹo mới từ lượt đo này.
- **Hình ảnh**. Ở ảnh 720 × 360, nhân vật chính cao khoảng 135 px, gần 38% chiều cao cảnh. Màu tóc và tư thế nghiêng truyền hướng chuyển động. Các làn có đường chân khác nhau, nền cửa lặp, ít nhãn. Cupid dùng thiết kế riêng với blazer đỏ rượu, nơ vàng, tóc buộc, áo tím của đối thủ, áo xanh của đích thường, tuần tra cam, dãy kính nhìn ra tháp đồng hồ. Không lấy hình hay bố cục màn chơi gốc.

## Quyết định của Cupid

Dùng game/balance.tres trong Inspector. Đây là thông số riêng, thay các mục tương ứng của Phase 1.5.

- Chuột sau lần nhấn đầu, bán kính dừng 22, chạy khi xa hơn 225 px, tốc độ 180/450 px/s, tăng tốc 3450 và hãm 4800 px/s². Camera hướng về mốc 36% hoặc 64%, có giới hạn tốc độ cuộn. Nhả dừng cho tới lần rê mới. Touch vẫn phải kéo. Mouse Follow có thể tắt. Chuyển động cập nhật mỗi lượt xử lý, chỉ lấy mẫu tư thế ở 18 Hz. Dùng nét vẽ và khớp 2D cho tóc, vạt áo, tay chân, xoay người, phản ứng thắng, thua, khuỵu và đoàn theo sau.
- Mỗi NPC giữ bank độc lập. Giữ lại chờ 0,10 s. Thử 0,4–0,45 s mỗi nhịp, nhả rồi đổi mục tiêu. Mỗi đối thủ cần 0,52 s liên tục trong 230 px, lượt kế cách tối thiểu 0,15 s. Vào trận bắt đầu từ 0,29 + 0,52 × bank, chặn trong 0,32–0,82. Nếu tích quá nhiều sẽ thắng trước khi bị tranh. Chừa hơn 0,42 s công giữ khi nối lại nếu muốn đối thủ kịp vào.
- Nhịp chạm cách tối thiểu 90 ms. Có thể chờ người thứ ba trước khi chốt để tăng cấp, phải chịu sức ép trong khi chờ. Tối đa 3 người thực sự tham chiến. Cấp tim, hồi sức và điểm như bảng Phase 1.5. Có thể đi khỏi tim trước khi đáp 0,48 s và quay lại trước 10 s. Khi có 2/3, nhặt cấp 3–4 lúc tự do để bật Fever trước tuần tra. Fever 8 s, miễn va chạm, không bị tranh, tốc độ liên kết ×1,8, điểm kết nối ×2. Va chạm ngắt tranh nhưng còn bank, thua trực tiếp xóa bank của đích đó.
- Ba khu vẫn liên thông. Phần nền mới chỉ áp dụng hành lang đầu. Màu nền sân và nhạc viện còn khác, người đi ngang có thể che nhau. Đợi duyệt trước khi mở rộng. Kiểm tra trực tiếp cảm giác quay đầu, độ dễ chọn đích khi sát nhau và liệu chờ người thứ ba có đáng rủi ro.

## Tái hiện

Chạy lần lượt test_loop.gd, test_tricks.gd và test_classic.gd với Godot --headless --path game -s từ gốc repo. Bộ Classic thử cả đầu vào chuột, touch, đổi hướng, mất focus, canh nhịp sát ngưỡng, chờ ba người, va chạm giữa đấu, nối lại sau khi đứng dậy và thay đổi độ rộng viewport. Bản quay minh họa dùng đầu vào mô phỏng với seed 18, bước 1/54 s, xuất 18 hình/s. Tại hành lang, tích mục tiêu đầu, chạy nhặt tim đạt 125 điểm, tích đích thứ hai rồi bị tuần tra ngắt. Đây là kịch bản kiểm thử, không đo độ trễ phần cứng.
