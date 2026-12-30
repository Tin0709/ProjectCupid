# School Flirting và bài học cho Project Cupid

**Kết luận thiết kế.** Quyết định đáng thử nhất là chọn giữa một mục tiêu an toàn để hồi sức và một mục tiêu giá trị cao có đối thủ sắp can thiệp. Nếu người chơi luôn thắng bằng cách bấm nhanh, việc đọc tình huống, chọn đường và quản lý năng lượng đều mất ý nghĩa.

## Cơ sở đối chiếu

- [NuMuKi · School Flirting](https://www.numuki.com/game/school-flirting-game/) (N, nội dung được lập chỉ mục) và [Play-Games · School Flirting](https://www.play-games.com/game/17266/school-flirting.html) (P) mô tả luật cho người chơi. Đây là các cổng game, không phải tài liệu kỹ thuật của tác giả.
- [Kim Tokki · How To Win, 2015](https://www.youtube.com/watch?v=Cw9wFIvkwvI) (K) cung cấp lộ trình và mẹo trong phần mô tả công khai. [School Flirting Gameplay](https://www.youtube.com/watch?v=A56cLIVkrnQ) là video đối chiếu bổ sung, phần mô tả nhắc tới chuông trường. Đã xem các mốc của K trực tiếp trên YouTube. Clip bổ sung chỉ dùng mô tả.
- [Dcard · phân tích ba bối cảnh, mục tiêu và kết cục](https://www.dcard.tw/f/game/p/261658570/b/1) (D) có ghi nhận chi tiết của người chơi. [Bài chơi thử tiếng Nhật năm 2007](https://plaza.rakuten.co.jp/wolvin/diary/200706250000/) (J) và [thảo luận Bahamut năm 2007](https://forum.gamer.com.tw/G2.php?bsn=60183&sn=2334) (B) giúp kiểm tra cách chơi thời Flash.

**Cách đọc.** “Đối chiếu” nghĩa là nhiều nguồn cùng mô tả. “Ghi nhận” là quan sát của người viết nguồn, có thể phụ thuộc phiên bản. Chưa chạy game gốc hoặc kiểm tra mã nguồn. Các nhận định về động lực chơi là giả thuyết thiết kế.

## Một lượt chơi ở trường

| Tình huống | Điều người chơi thấy hoặc làm | Bằng chứng và giới hạn |
|---|---|---|
| Di chuyển và cuộn cảnh | Trỏ trái hoặc phải. Trỏ gần nhân vật để đi bộ, xa để chạy. Hành lang trải ngang qua nhiều tầng, lên cao gặp nhóm cạnh tranh đông hơn. | Đối chiếu N, P, D, J. [Hồi ức người chơi](https://www.reddit.com/r/tipofmyjoystick/comments/rfqdvc) mô tả cuộn ngang. Chưa rõ ngưỡng chạy, vùng camera đứng yên, cách kích hoạt chuyển tầng hay độ trễ bám. |
| Nhắm và giữ | Rê lên NPC để thấy tâm ngắm. Giữ chuột trên mục tiêu, tia làm đầy trái tim riêng của NPC. | N, P, D, B. N mô tả bấm tiếp, P và D phân biệt rõ giữ lúc bình thường với bấm liên tục khi tranh chấp. |
| Bị phát hiện | Đối thủ gần đó có thể cùng nhắm vào NPC. Chuyển sang bấm liên tục để thắng tranh chấp. Nhiều đối thủ làm tăng áp lực. | N, P, D. Chưa biết góc nhìn, bán kính phát hiện, thời gian phản ứng hay cách tính lực mỗi lần bấm. |
| Thành công | NPC gia nhập đoàn bay phía sau. Nhặt tim rơi để bù năng lượng. Độ dài đoàn cho biết thành tích ngay khi đang di chuyển. | N, P, D, J. Chưa rõ cách xếp hàng, giới hạn hiển thị và việc follower có va chạm hay không. |
| Va chạm | Giáo viên di chuyển qua hành lang, va phải sẽ bị hất ngã và mất nhịp. | N, D, B, [hướng dẫn tiếng Nhật](https://gameflash.blog37.fc2.com/blog-entry-820.html). N nói mất năng lượng, P nói mất điểm và follower. Chưa xác nhận các phạt này cùng xảy ra. |
| Tích năng lượng | Tia tiêu hao thanh LOVE chung. Hết thanh kết thúc sớm. Theo D, khi đầy thì vào Beauty Time, thanh đổi thành đồng hồ hiệu lực, tia nhanh và mạnh hơn. | N, D, K. K ghi nhận tránh bị hất ngã nếu bắt đầu trạng thái đúng lúc giáo viên đi qua. Chưa đủ căn cứ để coi là miễn nhiễm suốt trạng thái hoặc có hệ số combo liên tiếp. |
| Kết thúc | Đồng hồ chạy hết vòng thì tổng kết. Cạn năng lượng hoặc hết giờ mà không có follower dẫn tới kết cục xấu theo D. Điểm cao thay đổi cảnh kết. | N, D, [thảo luận về điểm và đoạn kết](https://bloggame.blog90.fc2.com/blog-entry-291.html). P mô tả đầy thanh là thắng màn, trái với việc tiếp tục chơi trong Beauty Time. Không giả định có chiến dịch nhiều màn. |

### Điểm, sự xuất hiện của NPC và độ khó

N và D cùng nêu **1.000 điểm cho mục tiêu thường**. D ghi nhận tổng điểm còn phụ thuộc tim nhặt được, nhóm follower và năng lượng còn lại. Theo D, mục tiêu đặc biệt ở tầng 3 và sân thượng lần lượt trị giá 25.000 và 30.000, còn mục tiêu 40.000 ở tầng 1 xuất hiện sau lần Beauty Time đầu. Đây là số liệu cộng đồng, chưa kiểm chứng theo từng bản. Không đủ căn cứ để dùng chúng làm công thức tính điểm.

Mục tiêu thường phân bố trên nhiều tầng. Một sự kiện có thể khiến nơi đã đi qua đáng quay lại. Khi thành công, NPC đổi vai trò thành follower. Chưa xác định NPC ngoài màn hình có bị xoá, đặt lại khi đổi tầng, xuất hiện theo chu kỳ hay được giữ nguyên. Không nên suy từ chuyển động camera ra thuật toán sinh NPC.

### Đọc walkthrough theo nhịp trận

K gợi ý lần lượt tới các mốc **5, 15, 30, 45 phút trên mặt đồng hồ trong game** cho tầng đầu, tầng tiếp theo và hai mục tiêu đặc biệt, rồi dành phần còn lại cho mục tiêu cuối. Đây là mốc tích luỹ của một đường chơi. **Thời lượng thực chưa xác minh**. Con số khoảng 60 giây trong [hồi ức trên Reddit](https://www.reddit.com/r/tipofmyjoystick/comments/rfqdvc) chỉ là ước lượng. Bản ghi K cho ước lượng dài hơn bên dưới.

K và D cùng ghi nhận tiến độ mục tiêu vẫn còn khi nhả sớm. Người chơi có thể ngắt trước lúc đối thủ phản ứng rồi chấp nhận đấu ở sát đích để lấy thưởng. Đây là bằng chứng về lợi ích của việc căn thời điểm. Nếu nhả liên tục luôn có lợi, đối thủ gần như mất vai trò. Khi thử nghiệm cần so sánh cách chơi ngắt liên tục với giữ ổn định.

## Nhật ký xem trực tiếp video K

Thời gian theo trình phát, làm tròn đến giây. Các mốc rời không xác nhận tốc độ mô phỏng hoặc việc cắt dựng.

| Mốc | Quan sát | Ý nghĩa |
|---|---|---|
| [0:05](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=5s) → 0:09 | Điểm 0, bốn tim sáng trong chín ô, tâm hình tim trên NPC. Sau đó thấy một bóng tím bay theo, tia hồng nối tới mục tiêu mới. | Có thể đọc riêng trạng thái toàn ván và tiến độ một mục tiêu. |
| [0:32](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=32s) → 0:49 | Chạy sang trái, chân rời đất, đoàn phía sau. Dãy tim được thay bằng thanh Beauty Time và nhân vật lấp lánh. | Bản này vẫn chơi tiếp trong trạng thái đặc biệt. |
| [1:05](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=65s) → 1:23 | Khi thanh gần cạn vẫn thấy tia, tim có vạch và hình răng cưa quanh đích. Sau đó trở lại dãy tim. | Hai lớp tín hiệu cùng tồn tại, chưa đo được hệ số tăng tốc. |
| [1:38](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=98s) → 1:46 | Đi về cầu thang bên trái có biển 3F, sau đó chạy sang phải trên sân thượng. Cột lan can dịch trái trong khi người chơi gần cùng vị trí màn hình. | Có cuộn ngang và đổi cảnh. Chưa xác định cách kích hoạt cầu thang. |
| [1:52](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=112s) → 1:56 → 2:12 | Kim về đỉnh, nền tối, đoàn đi ngang, hiện số 1000. Điểm lần lượt 42.404, 140.404 và 150.904. | Phần cộng điểm kéo dài sau khi đồng hồ đã hết. Không lấy độ dài clip 2:43 làm độ dài ván. |

**Ước lượng cho riêng clip này** khoảng 100–110 giây từ đầu lượt đến lúc chuyển sang tổng kết, dựa trên mốc 0:05, 1:46 và 1:52. Không dùng làm hằng số. Điểm tăng mạnh cuối lượt cho thấy cần phân biệt điểm tức thời và thưởng tổng kết.

## Biến thể và giá trị chơi lại

- [Oriental Flirting](https://www.numuki.com/game/oriental-flirting-game/) dùng vòng hương cháy dần báo thời gian. D còn mô tả mục tiêu xuất hiện gián đoạn ở nghĩa trang và gây hệ quả sau khi thu phục. Một địa điểm có thể mang quyết định mới dù thao tác giữ nguyên.
- [Beach Flirting](https://www.numuki.com/game/beach-flirting-game/) chuyển sang bãi biển, giữ đi/chạy, nhắm, tranh chấp, nhặt tim và tổng kết. Đổi bối cảnh ít ảnh hưởng luật lõi. Nên thử thêm tình huống trước khi sản xuất bản đồ thứ hai.
- **Giả thuyết.** Đoàn follower cho phần thưởng nhìn thấy ngay. Mục tiêu hiếm và kết cục theo điểm đặt ra đích dài hơn. Sau một lượt suýt thành công, người chơi có thể chỉ ra một thay đổi cụ thể cho lần sau, chẳng hạn quay lại sớm hơn hoặc dành trạng thái mạnh cho đoạn đông đối thủ.

## Đề xuất thử cho Project Cupid

Dùng hình khối tạm và một tuyến ngang. Thử vai trò Cupid kết nối các cặp tín hiệu tương hợp. Mỗi cặp thành công thêm một đốm sáng theo sau. Chỉ dùng cơ chế phổ biến, tự thiết kế chủ đề, hình ảnh, bố cục, bản đồ, phần thưởng và thông số.

1. **Điều khiển trước.** Kéo trên nền để đi hoặc chạy theo độ lệch. Chạm NPC để khoá mục tiêu khi giữ. Ưu tiên vùng chọn NPC trước lệnh di chuyển. Kiểm tra ngón tay có che tiến độ, camera có làm trượt mục tiêu và thao tác nhả có khiến nhân vật chạy ngoài ý muốn.
2. **Đưa ra lựa chọn.** Một mục tiêu dễ hồi năng lượng, một mục tiêu giá trị cao có đối thủ báo trước. So sánh chạm theo nhịp với bấm nhanh có giới hạn. Ghi nhận chọn nhầm, số lần bỏ mục tiêu, lý do thua và cảm giác mỏi tay trên cả chuột lẫn cảm ứng.
3. **Thử nhịp trận.** So sánh lượt 60 và 90 giây như hai giả định riêng của Cupid. Giữ nguyên bố trí khi so sánh. Đếm số quyết định khác nhau, thời gian không có mục tiêu và số lần tự chọn chơi lại. Nếu đoạn cuối lặp lại, thay tình huống trước khi tăng thời lượng.
4. **Mở rộng có điều kiện.** Khi người thử phân biệt được giữ và tranh chấp, thử thêm một chướng ngại có báo trước và một mục tiêu xuất hiện khi đạt chuỗi. Tách điểm đã ghi khỏi hiệu ứng follower để rời màn hình không làm mất thành tích. Hoãn bản đồ nhiều tầng và nhiều loại AI cho đến khi lựa chọn ở một tuyến đã đủ thú vị.
