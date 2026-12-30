# Project Cupid · Đề xuất mỹ thuật Phase 1.5

**Chờ duyệt concept.** Đề xuất “Bưu điện cuối giờ” lấy bối cảnh ngày hội thư tay ở một trường đại học. Vệt nắng qua mái kính, tà áo chuyển động và con dấu trên phong thư tạo điểm nhận diện cho cảnh chơi. Giữ nét gọn, mảng màu phẳng và những tư thế giàu biểu cảm của game Flash Nhật. Thay hướng nhân vật cao bốn đầu trong [nghiên cứu trước](GRAPHICS_RESEARCH.md) bằng tỷ lệ anime thanh thoát hơn. Hình trong prototype vẫn là hình tạm.

## Cảnh dùng để duyệt

Trên cầu nối giữa thư viện và khu câu lạc bộ, người đưa thư quay lại nhìn một sinh viên vừa gấp sách. Một đối thủ đã bước tới, người thứ hai còn ở phía xa. Qua cửa kính, bóng tháp đồng hồ đổ lên sân. Trong khung hình này người chơi cần thấy ngay ai sắp đáp lại, ai đang đến tranh và còn bao nhiêu năng lượng.

Ở ảnh thử Phase 1 rộng 1280 × 720, nhân vật chính cao khoảng 150 px tính cả tóc, gần 21% chiều cao màn hình. Thử **210–230 px ở chiều cao 720 px** (29–32%), giữ điểm đặt chân và kiểm tra chồng hình ở khung 960 × 720. So sánh hai cỡ trên cùng cảnh đông người. Nếu mặt dễ đọc nhưng người đứng sau bị khuất, ưu tiên cỡ nhỏ hơn và tách dáng bằng khoảng trống quanh vai.

## Nhân vật và nét vẽ

Dàn nhân vật đề xuất đều là sinh viên trưởng thành, 20–24 tuổi. Dựng hình cao 6,5–7 đầu, tính từ đỉnh sọ đến cằm cho mỗi đơn vị. Giữ cổ và khớp cổ tay rõ, vai thả tự nhiên, chân trụ chịu lực. Mắt có mí trên đậm, mống mắt có một đốm sáng, cằm thu nhẹ. Ở kích thước chơi, đổi cả hướng mặt và đường vai theo cảm xúc.

| Vai | Dáng nhận diện khi nhìn bóng đen | Phản ứng trong cảnh |
|---|---|---|
| An, người đưa thư | Tóc buộc thấp lệch bên, áo khoác ngắn, túi thư vuông đeo chéo | Nghiêng vai đưa thư, nhướng mày khi bị tranh, thở phào khi thành công |
| Lam, đối thủ | Tóc thẳng ngang vai, áo dài xẻ sau, quạt giấy gấp | Liếc sang trước khi bước tới, bật quạt khi nhập cuộc |
| Vân, đối thủ | Búi tóc cao, tay áo phồng, ống đựng tranh sau lưng | Dừng chân, xoay người và giơ thẻ câu lạc bộ khi tham gia |
| Minh và Kha, NPC | Minh tóc rẽ ngôi, cặp tài liệu ôm sát ngực. Kha tóc xoăn, máy ảnh đeo hông | Minh khép sách dần, Kha hạ máy ảnh. Khi nối lại tương tác, cả hai nhìn về phía An |

Dùng nét mực tím than `#302947`, viền ngoài dày gấp khoảng đôi nét nếp vải. Chia tóc thành mái, khối sau và vài lọn lệch nhịp. Vẽ một dải sáng gãy theo khối tóc, bóng cứng dưới mái, cằm và ve áo. Dồn chi tiết vào khóa túi hình tem, đường may cổ tay và nếp gấp ở khuỷu. Thử áo xanh cổ vịt `#147B80` cho An, tím mận cho đối thủ, nền kem `#FFF1D9`. Dành san hô `#EF536A` và vàng `#FFCD55` cho tín hiệu tương tác.

## Chiều sâu và nhịp chuyển động

- **Xa** — tháp đồng hồ và mái nhà xanh xám trượt ở 0,2 lần tốc độ camera. **Giữa** — tán cây và sân trong ở 0,55 lần. **Gần** — sàn, cột và nhân vật cùng hệ tọa độ, tốc độ 1 lần. Đây là giá trị thử theo nguyên lý [Parallax2D của Godot](https://docs.godotengine.org/en/stable/tutorials/2d/2d_parallax.html#scroll-scale).
- Đường ron sàn và xà mái cùng hướng về một điểm tụ. Giữ dải sau đầu ít chi tiết, đưa bảng tin về khoảng giữa hai cụm cửa. Bóng tiếp xúc nằm sát chân. Dành phần tiền cảnh cho mép mái trên cao để không che tim rơi.
- Khi đổi hướng, thân chuyển trước, tóc và dây túi theo sau một nhịp. Giữ tư thế nhận thư trong khoảnh khắc để người chơi kịp nhận kết quả khi camera đang cuộn.

## HUD và hiệu ứng tương tác

Gom năng lượng và Fever ở trái, đồng hồ giữa, điểm, số tim và tạm dừng bên phải. Chỉ hiện tên khu vực khi đi qua mốc. Bỏ nhãn “ĐỐI THỦ” thường trực và các bảng điểm nổi trên từng đầu. Hiện giá trị chính xác khi nhắm hoặc nhận thưởng. Giữ nút né ở vùng ngón cái, tách khỏi vùng chạm NPC.

| Tình huống | Tín hiệu tại chỗ |
|---|---|
| Giữ, thả, tiếp tục | Một nét mực nối tay An với phong thư. Tim viền trên NPC đầy từ dưới lên. Thả thì nét mực tan, mức đầy giữ nguyên. Tiếp tục từ đúng mép mực cũ. |
| Chuẩn bị nhiều NPC | Tim của mục tiêu đang chọn có hai nét nhấn ở hai bên. Tim chờ thu nhỏ, vẫn thấy mức đầy. Nếu trùng, đẩy lệch ngang và nối bằng nét ngắn về đúng chủ thể. |
| Đối thủ sắp đến và đã vào tranh | Trong thời gian phản ứng, đối thủ nhìn sang và xuất hiện dấu chéo rỗng. Khi nhập cuộc, dấu chéo đặc lại. Một thanh tranh chấp chung có vạch giữa, mỗi đối thủ đang tham gia thêm một dấu. Chỉ dẫn nhấp hiện khi đổi thao tác lần đầu. |
| Rơi và nhặt thưởng | Tim có thể nhặt nằm sát sàn, có bóng và dấu sáp. Bốn cấp thử đường kính 40, 50, 60, 70 px ở chiều cao 720 px, thêm số cấp từ 1 đến 4. Chỉ khi nhặt mới cho dấu sáp bay về bộ đếm. |
| Cạn năng lượng hoặc Fever | Khi thiếu năng lượng, dải năng lượng có vạch chéo và An hạ tay. Fever dùng viền sáng quanh túi và vệt tem sau bước chân. Khi giảm chuyển động, thay vệt bay bằng biểu tượng tĩnh. |

## Căn cứ và giới hạn

[GameNora](https://www.gamenora.com/game/school-flirting-game/) là bản đối chiếu chính. Đã mở được trò chơi trong trình duyệt. Video người chơi ở 0:53–0:56 cho thấy nhóm đông dễ che tia và mặt. Ở 1:45–1:46, tim rơi vẫn phải đọc được trong khi người chơi nhắm NPC mới. Do đó đề xuất tách tim rơi ở mặt đất khỏi chỉ báo chuẩn bị trên đầu. Các mốc hình ảnh sau dựa trên ghi chép có sẵn trong [GRAPHICS_RESEARCH.md](GRAPHICS_RESEARCH.md) về walkthrough, gồm [nền nhạt và bóng chân ở 0:32](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=32s), [quầng sáng ở 0:49](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=49s) và [dấu ngắm giữa đám đông ở 1:46](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=106s). Dùng các quan sát này để phân cấp độ nổi bật. Tên, tạo hình, bảng màu và tỷ lệ trên là đề xuất riêng. Kết hợp màu với hình dạng theo [hướng dẫn của W3C](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html).

## Tiêu chí duyệt concept

Sau khi thống nhất hướng, chỉ cần một bảng nhân vật với ba biểu cảm, hai cỡ nhân vật trên cùng một cảnh và ba khung liên tiếp thể hiện thả, tranh, nhặt. Chưa sản xuất bộ hình hoàn chỉnh. Các ngưỡng dưới đây là mục tiêu kiểm tra, chưa có kết quả thử nghiệm.

- [ ] Ở 4:3 và 16:9, thấy đủ chân, nét mặt và tim. Thu nhỏ còn 640 × 360 vẫn phân biệt An, hai đối thủ và NPC bằng dáng.
- [ ] Khi xem cảnh hai giây, ít nhất 4/5 người thử chỉ đúng NPC gần hoàn thành nhất và số đối thủ đã nhập cuộc.
- [ ] Ở thang xám và khi tắt tiếng, phân biệt được tim tiến độ, bốn cấp tim rơi và lúc chuyển từ giữ sang nhấp.
- [ ] Khi hai NPC đứng sát và hai đối thủ nhập cuộc, ngón tay không che thanh tranh chấp, HUD không đè lên mặt và các nét dẫn không gây nhầm mục tiêu.
- [ ] Chủ dự án duyệt tỷ lệ cơ thể, gương mặt, cỡ hiển thị và ánh sáng sân trường trước khi mở rộng sang các tư thế và khu vực khác.
