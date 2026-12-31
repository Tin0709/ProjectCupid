# Project Cupid · Classic Prototype · 31/12/2026

## Concept nhân vật chính · Chờ duyệt

Ba hướng mới trong [art/characters/player/concepts](../art/characters/player/concepts/). A tóc đen áo navy, B đuôi ngựa nâu đỏ áo burgundy, C tóc tím đen áo kem. Mở [so sánh](../art/characters/player/concepts/Player_Concept_Comparison.png), [chân dung](../art/characters/player/concepts/Player_Concept_Faces.png) và [mẫu 243 px](../art/characters/player/concepts/Player_Concept_Gameplay.png). Chưa chọn bản chính thức, chưa đưa vào Godot hoặc làm hoạt ảnh.

Minh họa mới từ ImageGen tích hợp, đầu vào 1024 × 1536. Chuẩn hóa bằng Core Graphics, tách vùng thủ công theo đường bao rồi ghép trong Krita MCP trực tiếp. Mỗi KRA và PNG RGBA 2048 × 3072. A/B có 17 layer, C có 18. Lớp Expression_Base lót vùng mắt và miệng. Các phần khác chỉ có pixel nhìn thấy, vùng giao nhau cần sửa và vẽ bù trước khi rig. Chưa tách từng ngón, khớp, mắt trái/phải hay từng lọn tóc. B dễ nhận ở kích thước nhỏ. Cần duyệt thiết kế trước khi sản xuất tiếp.

Bản đang chơi bằng F5. Xem [kết quả thử local và thông số Classic](../research/CLASSIC.md). Ưu tiên tài liệu này khi số liệu khác Phase 1.5. Đã tích hợp điều khiển trỏ chuột, camera nhìn trước, thời gian phản ứng 0,52 s và nhịp vào 0,15 s, HUD gọn, diễn hoạt theo nhịp 18 Hz, nhân vật anime và hành lang thư viện. Giữ logic cốt lõi, màn còn lại và điều khiển cảm ứng. Ba bộ thử có 34 + 41 + 22 kiểm tra. Chờ duyệt hình và playtest trên máy thật trước khi mở rộng.

## Lịch sử Phase 1.5


**Bản 1.5** — mở game/project.godot và F5. Bản này thay thế các thông số Phase 1 bên dưới. [Kỹ thuật người chơi](../research/PLAYER_TRICKS.md) · [Đo video và cân bằng](../research/GAMEPLAY_MEASUREMENTS.md) · [Concept chờ duyệt](../research/ART_DIRECTION.md).

- Nhả sớm lưu riêng tiến trình trên từng NPC. Có thể chuẩn bị nhiều người, rời khu vực rồi quay lại. Cảnh báo tính theo thời gian giữ liên tục. Khi đã đấu, nhả để chạm liên tiếp. Thua làm mất tiến trình của đích đó, va chạm giữ nguyên.
- 6 đối thủ phân bố theo cụm. Tối đa 3 người phát tia, vào lệch nhịp. Thắng cho điểm đích và rơi tim cấp 1–4. Đi qua tim trong 10 giây để hồi sức và cộng điểm. Khi đã có 2/3, nhặt tim cấp 3–4 lúc tự do để vào Fever sớm. Mở balance.tres, nhóm Timing và Heart pickups để tinh chỉnh.
- Giảm nhãn nổi khi đang đấu. Thay hàm vẽ tim bằng hình tròn và đa giác đơn giản, bỏ hạt quá nhỏ để tránh lỗi triangulation ghi nhận sau Phase 1. Ảnh nhân vật và cảnh vẫn tạm. Chưa duyệt mỹ thuật cuối.
- Godot 4.7.2 chạy 34 kiểm tra hồi quy và 41 kiểm tra bổ sung. Từ gốc repo dùng cùng lệnh headless bên dưới với từng script test_loop.gd và test_tricks.gd. Đã dựng lại tình huống bằng input cảm ứng mô phỏng ở 960×720, 1280×720, 1680×720. Không thấy lỗi vẽ tim trong các lượt kiểm tra mới. Chưa thử điện thoại thật hoặc bản Web.
- Việc cần chơi thử tiếp là mức dễ đọc khi ba thanh cảnh báo chồng nhau, lợi ích nhả từng nhịp so với đấu thẳng và khả năng tích trữ tim. Chờ duyệt hướng anime người trưởng thành trước khi sản xuất artwork. Auto Sync giữ nguyên.

## Lịch sử Phase 1

**Đã có prototype chơi được.** Trạng thái này thay cho định hướng hội chợ trong tài liệu nghiên cứu. Người chơi là sinh viên trưởng thành tại khuôn viên đại học. Mở game/project.godot bằng Godot 4.7.2 rồi F5. Xem [điều khiển](../README.md).

### Phạm vi đã triển khai ở Phase 1

- Một scene chính, ba khu vực nối liền trên tuyến ngang 4.800 px. Thư viện, sân trường và nhạc viện. Camera bám mượt, cây và nền cuộn khác tốc độ. Hình vẽ và hoạt ảnh tạm tự tạo bằng Canvas 2D, không chép asset hoặc mã bên thứ ba.
- Di chuyển, giữ chọn, tranh chấp chạm nhanh, tuần tra, né và miễn nhiễm. 16 sinh viên và 5 đối thủ mặc định. Ba mức điểm 100/180/450. Số kết nối tính toàn ván, chỉ vẽ tối đa năm người theo sau để giảm che khuất.
- Một ván 120 giây, điểm, năng lượng, combo, Fever, tạm dừng khi mất focus, kết quả, kỷ lục local và chơi lại. Các tham số chính nằm ở game/balance.tres. Mở bằng Inspector và thử lại ván mới sau khi thay đổi.
- Logic trong main.gd, nhân vật ở actors.gd và cảnh ở campus.gd. Tách hàm vẽ để có thể thay bằng sprite sau. Không thay đổi Git Auto Sync.

### Kiểm chứng Phase 1

Từ gốc repo chạy `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game -s test_loop.gd`. Bộ thử dùng cùng main scene, mô phỏng bước thời gian và sự kiện chuột/cảm ứng, dùng file kỷ lục thử riêng. 34 kiểm tra đạt gồm đi/chạy, đổi hướng, camera, giữ/nhả, chọn ngoài tầm, tranh chấp thắng/thua, đoàn theo, va chạm, né khi đứng yên, miễn nhiễm, mục tiêu hiếm, sinh lại, Fever, hết chuỗi, pause, tải lại kỷ lục, cạn năng lượng và ba lần hết giờ/chơi lại.

Đã chạy một lượt headless theo thời gian thực từ lần giữ đầu đến lúc đồng hồ về 0, khoảng 119,9 giây. Đã thử kéo và chạm mô phỏng qua viewport, liên kết ba mục tiêu đạt 475 điểm và bật Fever. Đã render bằng Compatibility trên Mac ở 960×720, 1280×720 và 1680×720. Đã chỉnh nhãn và kích thước đoàn theo, bổ sung miễn nhiễm khi né qua tuần tra. Không phát hiện lỗi runtime trong log các lần chạy cuối.

Chưa kiểm thử thiết bị cảm ứng thật, xuất Web/Android, đo hiệu năng mobile hay thao tác F5 trực tiếp trong cửa sổ editor. Bài thử dùng Godot chạy main scene. Cần người chơi đánh giá nhịp tranh chấp, giới hạn tầm, mật độ tuần tra, độ dài ván và chỗ đông nhân vật. Chưa làm artwork cuối.

## Đồng bộ Git trên macOS

Ngày 31/12/2026, LaunchAgent đã nhận diện index được stage thủ công và tự đẩy commit cài đặt `9a5d986` lên GitHub. Đầu phiên làm việc, kiểm tra `tools/git-autosync/control status` và `git status -sb`. Các lệnh quản lý và quy trình xử lý khi tạm dừng nằm trong [README](../README.md).

## 2026-12-31 · Character Showcase B

Concept B được chọn để thử sản xuất. Tranh Krita riêng trong art/characters/player/production. Mở game/showcase/CharacterShowcase.tscn bằng F6 để duyệt Idle, Walk, Run và Flirt. Xem [điều khiển và giới hạn](CHARACTER_SHOWCASE.md). Giữ nguyên ba concept, nhân vật Classic và main scene cho tới khi duyệt.

## 2026-12-31 · Motion V2

Bản B V2 chỉ ở CharacterShowcase.tscn. V so sánh với V1 (6beae3e), H xem hành lang, giữ chuột ngoài nút để thử Flirt. Đã lưu Player_B_V2.kra riêng. Xem [cách duyệt](CHARACTER_SHOWCASE.md). Chờ duyệt trước khi tích hợp vào gameplay.

## 2026-12-31 · First Modern Anime Gameplay

F5 mở chế độ Anime. M đổi sang Classic giữa lượt. B dùng rig V2. Nam sinh navy và Rival C có tranh riêng. Nền hành lang dùng chung để duyệt. [Cách thử và giới hạn](MODERN.md). Thêm test_anime.gd đối chiếu hai chế độ. Bản trước tích hợp ở 296baef.

## 2026-12-31 · Pilot tầng trệt

F5 chạy GroundFloor. Cảnh mới kế thừa vòng chơi Project Cupid và dùng bản sao cấu hình riêng, không nạp nội dung Flash. Art từ các PNG Tin duyệt trong Desktop/Concepts, Koharu Brown và nền 01-Ground. Giữ nguyên bản nguồn. Các tệp c0–7 là dàn nam trường chính, c8–9 trường trắng, c10–11 quốc tế, c12–16 đối thủ, c17 giám thị. Không chuyển tầng.

- Quan sát qua Ruffle chạy cục bộ, tắt tiếng. Đồng hồ đi một vòng trong khoảng 90 giây khi đứng yên rồi chuyển sang cộng điểm. Bước đi khoảng 0,44 giây, chạy khoảng 0,22–0,27 giây. Một lượt phát tia tăng dần đến 20, mục tiêu tối màu co chân rồi ngã. Va chạm làm nhân vật ngồi ngã. Mẫu va chạm lấy ở tầng 2, chưa xác nhận lịch tuần tra tầng trệt.
- Đối chiếu thêm research/GAMEPLAY_MEASUREMENTS.md cho nhả/giữ, tranh giành, nhặt tim. Các mức chênh điểm đã thấy không chứng minh công thức. 16 điểm/giây phát tia, 1,25 giây cho mục tiêu thường và ánh xạ bốn mức điểm tim là ước lượng. Cơ chế năng lượng, Fever, thời gian phạt, số người theo, vị trí và tốc độ NPC, trọng số tranh giành vẫn dựa trên Cupid. Chưa có phần thưởng cuối ván kiểu bản tham khảo.
- Chạy test ground/test_ground.gd cùng các test cũ. NPC dùng rig cắt lớp đơn giản, thân và tay còn liền trong dáng đi, giám thị dùng tư thế bước có sẵn. Chưa có animation riêng từng góc cho NPC.
