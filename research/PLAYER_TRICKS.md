# Project Cupid · Kỹ thuật người chơi

## Đọc kết quả

Chỉ xét bản trường học. **Cao** nghĩa là nhiều nguồn độc lập mô tả cùng hành vi. **Vừa** là một hướng dẫn cụ thể hoặc nhiều lời kể chưa thống nhất chi tiết. **Thấp** là suy luận cần thử. Mức này đánh giá bằng chứng cộng đồng. Kết quả trực tiếp trên [GameNora](https://www.gamenora.com/game/school-flirting-game/) và số đo của Cupid được tách riêng trong [GAMEPLAY_MEASUREMENTS.md](GAMEPLAY_MEASUREMENTS.md). Cột cuối là đề xuất thiết kế, không khẳng định mọi ý tưởng đã được triển khai.

## Những quyết định tạo khác biệt

| Kỹ thuật | Điều kiện và cách thực hiện | Kết quả và giá trị | Nguồn · độ tin cậy | Vận dụng vào Cupid |
|---|---|---|---|---|
| A · Tích từng nhịp | Khi quanh mục tiêu có đối thủ, giữ ngắn rồi nhả trước khi họ phát tia. Chọn lại đúng NPC và lặp lại. | Tim vẫn còn phần đã tích. Có thể lấy mục tiêu khó mà tránh đấu kéo dài. | [Kim](https://www.youtube.com/watch?v=Cw9wFIvkwvI), [Dcard](https://www.dcard.tw/f/game/p/261658570/b/3), [candy88825](https://www.i-gamer.net/bbs/?Page=2&id=1259) · cao | Lưu riêng từng NPC. Cho người chơi thấy mức đã tích khi quay lại. |
| B · Mời đối thủ vào muộn | Chừa đủ tiến trình để đối thủ kịp phản ứng. candy88825 gợi ý còn 2–3 ô thì giữ liên tục, chuyển sang nhấp nhanh khi đối phương nhập cuộc. | Đấu với lợi thế có sẵn, giảm thời gian đấu mà vẫn có cơ hội nhận thưởng. Nếu chốt quá sớm, không có tranh chấp. | Kim, Dcard, candy88825 · cao về thao tác, vừa về số ô | Báo hiệu lúc đối thủ chú ý. Không xoá phần đã tích khi chuyển sang đấu. |
| C · Đổi rủi ro lấy tim lớn | Khi còn đủ năng lượng, chọn nhóm đông và để đối thủ thực sự tham chiến trước khi chốt. Khi sắp cạn, ưu tiên thắng nhanh. | Hướng dẫn mô tả điểm thưởng và tim lớn sau tranh chấp. NPC đặc biệt cũng thường đi với nhóm đông, nên chưa thể quy hết kích thước tim cho số người đấu. | Kim, Dcard, [Guia de Jogos](https://omelhorguiadejogosdetonados.blogspot.com/2009/01/como-jogar-school-flirting-game.html) · vừa | Cho kích thước phản ánh giá trị. Tách điểm của NPC khỏi cấp tim để cân bằng độc lập. |
| D · Canh lúc tăng sức mạnh | Gần đầy thanh năng lượng, nhặt tim cuối ngay trước nhóm khó hoặc khi giáo viên sắp đi ngang. | Đầy thanh kích hoạt Beauty Time, giúp tranh giành nhanh hơn. Kim cho biết giáo viên không làm ngã trong trạng thái này. | [i-Gamer](https://www.i-gamer.net/play/1259.html), Dcard, Kim · cao về kích hoạt, vừa về chống ngã | Để người chơi chọn thời điểm qua đường đi nhặt tim. Báo rõ thời gian còn lại. |
| Để dành tim lớn | Vừa thắng khi Beauty Time sắp hết, đứng gần tim mà chưa chạm, đợi hết hiệu lực rồi nhặt. | Có thể dùng tim cho chu kỳ kế tiếp. Đợi quá lâu có thể mất thời gian hoặc bỏ lỡ tim. | Guia de Jogos, 15/01/2009 · vừa, chưa rõ thời hạn | Tách lúc rơi và lúc nhận. Báo trước khi tim biến mất. |
| Giữ năng lượng dự phòng | Khi thanh thấp, chọn NPC ít người cạnh tranh gần đường đi và thu tim trước khi mở trận khó. | Phát tia tốn năng lượng, nhặt tim bù lại, cạn thanh có thể kết thúc lượt. Tránh để một trận đấu làm hỏng cả đường chạy. | [NuMuKi](https://www.numuki.com/game/school-flirting-game/), Dcard · cao về cơ chế, vừa về chiến thuật | Hiển thị mức thấp rõ ràng. Đảm bảo luôn có lựa chọn ít tốn sức. |
| Đổi đường theo mục tiêu đặc biệt | Tích năng lượng dọc đường lên tầng 3, lên sân thượng rồi về tầng 1 sau lần tăng sức mạnh đầu tiên. | Nhiều người dùng tuyến này để tập trung ba mục tiêu giá trị cao. Dcard mô tả mục tiêu cuối chỉ xuất hiện sau khi đã kích hoạt tăng sức mạnh. | [rose29 và jill33133276](https://www.i-gamer.net/bbs/?Page=2&id=1259), i-Gamer, Dcard · cao về tuyến, vừa về điều kiện xuất hiện | Đặt mục tiêu khó trên những tuyến có chi phí di chuyển khác nhau. |
| Chia quỹ thời gian | Dùng mặt đồng hồ làm mốc. Kim gợi ý qua hai tầng đầu ở phút 5 và 15 trên mặt số, rồi dành các mốc 30 và 45 cho mục tiêu khó. | Phát hiện sớm khi chậm tiến độ để bỏ qua một cuộc đấu phụ. Đây là mốc trong game, không phải phút ngoài đời hay tuyến tối ưu duy nhất. | Kim · vừa | Giữ đồng hồ dễ đọc ngay cả khi đang tranh giành. |
| Chấp nhận va chạm | Nếu không kịp tăng sức mạnh, so thời gian quay đầu với thời gian phục hồi sau khi ngã. | Kim khuyên tính luôn một va chạm vào lộ trình, còn candy88825 khuyên quay đầu. Chưa có bằng chứng một cách luôn nhanh hơn. | [GameFlash Nhật, 2007](https://gameflash.blog37.fc2.com/blog-entry-820.html), Kim, candy88825 · cao về bị hất, thấp về phương án tối ưu | Cho vật cản có tín hiệu đủ sớm để lựa chọn né hoặc chịu phạt. |

## Những điều nguồn công khai chưa phân giải

- **A** — Không có số đo đáng tin cho tốc độ đầy, độ trễ lần đầu và lần tiếp theo, kể cả giả thuyết khoảng một giây. Giữ được qua một lần nhả ngắn chưa chứng minh giữ vô hạn, đổi tầng, đổi nhiều NPC hay sau khi thua. Thử A → B → A, thay riêng thời gian chờ và khoảng cách.
- **B** — Chưa biết bán kính phát hiện tính từ ai, độ trễ từng đối thủ, thời gian họ quên và việc nhả khi đã vào đấu. Guia de Jogos kể một trận với bốn đối thủ. Dcard mô tả nhóm bốn và năm người đi cùng NPC đặc biệt. Số người đi cùng không cho biết số đang đấu hoặc trần hệ thống.
- **C** — Chưa xác lập được công thức 0/1/2/3 đối thủ → cấp 1/2/3/4, trần cấp, điểm và năng lượng từng cấp, hạn nhặt, thời điểm đếm hay việc tính người đã rời. Cần giữ nguyên loại NPC, thay số đối thủ rồi so kích thước, điểm và thanh năng lượng ở cả lúc thắng lẫn lúc nhặt. Thử thêm lượt có người rời trước khi thắng.
- **D** — i-Gamer ghi 10 tim và khoảng 10 giây. Không dùng hai con số này như phép đo GameNora. Chưa rõ hệ số tăng tốc, nhân thưởng, miễn nhiễm ngoài va chạm giáo viên hay khả năng tích tiếp khi đang mạnh.

## Phạm vi tra cứu

Đã đọc phần mô tả [How To Win của Kim Tokki, 2015](https://www.youtube.com/watch?v=Cw9wFIvkwvI) và đối chiếu với bình luận tiếng Hoa năm 2013 cùng hướng dẫn cũ. [Video điểm cao năm 2011](https://www.youtube.com/watch?v=xKWu-dzRBjM) và [video tổng hợp kết cục năm 2025](https://www.youtube.com/watch?v=xZqSwwPMm_I&t=600s) là đầu mối xem thêm. Mốc 10:00 của video sau lấy từ mô tả. Điểm 181.421 do rose29 tự báo, không dùng làm kỷ lục được xác thực.

Tra theo School Flirting Game, 聖ロマンス学園 恋のトキメキ♪大作戦 và 電眼美女（校園篇）chưa tìm được bảng speedrun có luật và thời gian kiểm chứng, đặc tả kỹ thuật chính thức hoặc mã nguồn do chủ sở hữu công khai kèm quyền sử dụng. Không suy ra thông số từ bản làm lại hay các phần lễ hội, bãi biển.

## Bài tập trong Project Cupid 1.5

1. Ở thư viện, giữ một NPC rồi nhả khi thanh vàng cảnh báo vẫn còn trống một phần. Chuẩn bị NPC thứ hai. Quay lại người thứ nhất và kiểm tra phần trăm đã lưu.
2. Tại nhạc viện, thử hai lượt với mục tiêu vàng. Lượt đầu nhả trước khi đối thủ vào ở từng nhịp. Lượt sau chừa đủ tiến trình cho họ phát tia. Đợi thêm người có thể tăng cấp tim nhưng cũng làm thanh hồng tụt nhanh hơn. Chạm dồn để thắng.
3. Nhận điểm kết nối trước, sau đó quyết định nhặt tim. Nếu đã tích hai kết nối ngoài Fever, chạy qua tim cấp 3–4 khi không giữ đích để kích hoạt sớm. Có thể để tim khi đang được tăng sức mạnh nhưng phải quay lại trước 10 giây.
4. Xem [đối chiếu video và thông số riêng](GAMEPLAY_MEASUREMENTS.md). Bản thử giữ nguyên tiến trình khi bị tuần tra cắt ngang. Chỉ thất bại trong đấu mới xóa tiến trình của đích đó.
