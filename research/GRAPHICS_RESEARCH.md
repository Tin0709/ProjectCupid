# Đồ họa 2D cho Project Cupid

**Đề xuất cho 48 giờ:** kiểm tra bằng hình khối trước. Khi thao tác chọn mục tiêu và tranh chấp đã dễ hiểu, hoàn thiện một cảnh đại diện có người chơi, hai NPC, một đối thủ và một vật cản. Chỉ mở rộng bộ hình sau khi cảnh này đọc được ở kích thước điện thoại.

## Bằng chứng và bài học

| Nguồn | Dữ kiện hoặc quan sát | Suy luận áp dụng |
|---|---|---|
| [School Flirting, hướng dẫn Play-Games](https://www.play-games.com/game/17266/school-flirting.html) | Hướng dẫn xác nhận giữ chuột để phát tia, chuyển sang nhấp liên tục khi bị tranh, có người đi theo, giáo viên, thanh tiến độ và đồng hồ. | Cần cho thấy cả hai đầu tia, ai đang thắng và lúc đổi thao tác. Nếu chỉ đổi màu thanh, người chơi dễ tiếp tục giữ. |
| [Flirting on School, hình minh họa bản web](https://tw.pigame.cc/game/flirting-on-school) | Ảnh tham khảo cho thấy hành lang, các tia hồng hội tụ và dãy tim ở mép trên. Chưa xác định ảnh thuộc đúng bản Flash gốc. | Đặt phản hồi tức thời cạnh mục tiêu, dành mép trên cho thông tin cả ván. Không suy ra kỹ thuật dựng hình từ ảnh tĩnh. |
| [Epic Battle Fantasy trên Newgrounds](https://www.newgrounds.com/portal/view/493714) và [ảnh nhiều phần của loạt game Flash](https://indiehellzone.com/2020/12/03/looking-back-at-epic-battle-fantasy/) | Trong ảnh chiến đấu, trang phục có mảng màu lớn, phụ kiện nhô rõ khỏi dáng người. Đội hình tách khỏi bảng thông số. | Học cách phân vai bằng đường bao. Bảng chi tiết phù hợp lượt đánh nhưng sẽ che hành lang khi cuộn. |
| [CookieRun: OvenBreak, Devsisters](https://play.google.com/store/apps/details?id=com.devsisters.gb) và [ảnh hướng dẫn](https://www.talkandroid.com/19115-cookie-run-ovenbreak-the-ultimate-guide-2023/) | Hướng dẫn dùng mũi tên chỉ thao tác nhảy tại chỗ, trong cảnh chạy ngang. | Chỉ dẫn ngắn ngay lần đầu đổi từ giữ sang chạm. Ẩn sau khi nhận đúng thao tác. |

Các quan sát ảnh dựa trên hình minh họa và mô tả ảnh được lập chỉ mục. Chưa đo tỷ lệ, lấy mẫu màu hay phân tích khung hình từ bản gốc. Các thông số bên dưới là **đề xuất thử nghiệm**.

## Hướng mỹ thuật nguyên bản

Thử bối cảnh hội chợ thư tay ngoài trời. Người đưa thư có túi đeo chéo và khăn lệch, đối thủ cầm quạt gấp, khách đeo thẻ tròn, người cản đường đẩy xe hàng. Dùng biểu tượng phong thư và dấu sáp để liên kết trang phục, HUD và hiệu ứng.

- **Dáng và nét.** Anime cách điệu, cao khoảng 4 đầu để dành chỗ cho mắt và tay. Xoay thân ba phần tư, chân nhìn ngang. Tách khuỷu tay khỏi thân. Viền ngoài tím than đậm hơn nét trong. Kiểm tra bằng bóng đen trước khi tô. Chia tóc thành mái, khối sau và một lọn động. Giữ phụ kiện bất đối xứng trên lớp riêng nếu lật hướng làm sai biểu tượng.
- **Màu và sáng.** Thử nét #302947, áo chính #147B80, nền kem #FFF1D9, điểm nhấn san hô #EF536A và vàng #FFCD55. Chừa màu rực nhất cho sự kiện. Một mảng tối dưới mái tóc và cằm, một vệt sáng trên tóc theo đèn từ trái trên. Tránh vẽ từng sợi gây nhấp nháy. Đối chiếu ở thang xám.
- **Biểu cảm.** Tách mắt, mày và miệng. Khi ngắm, hạ mày và nghiêng người. Khi thắng, mắt cong và tay giơ cao. Khi hụt, mắt tròn và vai sụp. Dáng phải truyền đạt được kết quả cả khi không nhìn rõ mặt.

## Bố cục và chiều sâu

Giữ đường chân ở một cao độ cho cùng làn. Dùng phối cảnh nhẹ trên mái quầy và gạch sàn, tránh thay tỷ lệ nhân vật theo chiều ngang. Từ xa đến gần, thử trời cố định, mái xa cuộn 0,25 lần tốc độ cảnh, quầy 0,65 lần, sàn và vật tương tác 1 lần. Đặt bóng elip mềm ngay dưới chân, giảm tương phản nền sau đầu. Cờ tiền cảnh chỉ chạm mép trên. Kiểm tra mối nối khi đổi chiều và khi màn hình rộng hơn một ô nền. [Godot hướng dẫn Parallax2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_parallax.html) giải thích scroll_scale và repeat_size. Nếu phiên bản dự án thiếu node này, giữ nền tĩnh cho bản thử.

## HUD và cảm ứng

- Đồng hồ ở giữa phía trên, điểm bên phải, chỉ báo tiến độ cả ván bên trái, chừa vùng khuyết màn hình. Dùng chữ số cùng độ rộng. Không dùng cùng hình thanh cho điểm tích lũy và cuộc tranh đang diễn ra.
- Chạm NPC để hiện vòng chọn, giữ để vòng đầy. Lúc tranh, đổi sang thanh hai đầu có vạch giữa và biểu tượng ngón tay nhấp. Đặt thanh cao hơn vùng ngón tay che. Khi kết thúc, cho biết điểm tăng hoặc nguyên nhân ngắt trước khi xóa vòng.
- **Giả thuyết cần thử:** kéo vùng trống để đi, ưu tiên NPC khi bắt đầu chạm lên nhân vật. Khóa lựa chọn trong lúc giữ, hủy khi vuốt ra xa. Nếu hai NPC chồng nhau, ưu tiên tâm gần nhất và làm sáng đường viền trước khi tính tiến độ. Người đi theo không nhận chạm.
- Thử một tay hai phía, màn hình hẹp, tắt tiếng và giảm chuyển động. Ghi lỗi chọn nhầm, số lần giữ tiếp khi cần chạm, tình huống không thấy đồng hồ. Nếu người mới bỏ lỡ chuyển trạng thái, sửa tín hiệu trước khi thêm hiệu ứng.

## Quy trình tài sản và AI

1. Vẽ một bảng mẫu bằng Krita gồm dáng đứng, bước chân, ba khuôn mặt, bảng màu, hướng sáng, đường chân và vị trí tay. Dùng lại mẫu cho NPC bằng thay tóc, áo và phụ kiện. Giữ tệp lớp gốc, xuất PNG trong suốt theo [quy trình hoạt ảnh](ANIMATION_RESEARCH.md).
2. Có thể thử [Krita AI Diffusion](https://github.com/Acly/krita-ai-diffusion) chạy cục bộ nếu máy đã sẵn sàng. Công cụ hỗ trợ sửa theo vùng và mở rộng ảnh. Chỉ dùng phác thảo tự tạo để thử biển quầy, phối màu hoặc phần nền thiếu. Khóa bố cục bằng phác thảo, chọn một phương án rồi vẽ lại theo bảng mẫu. Không cần AI để hoàn thành bản thử.
3. Tránh sinh độc lập từng khung vì tóc, tay, đường viền và phụ kiện dễ đổi hình. Kiểm tra nhấp nháy bằng cách chồng hai khung. Soi viền trên nền đen và trắng. Nếu phải sửa nhiều hơn vẽ tay, dừng thử nghiệm.
4. Trước khi đưa vào game, lưu nguồn, tác giả, giấy phép, quyền phân phối của từng đầu vào và mô hình, phiên bản, tham số và phần sửa tay. Giấy phép tiện ích không xác nhận quyền với mô hình hay đầu ra. Không dùng dịch vụ trả phí, ảnh chụp game hoặc tài sản bên thứ ba chưa rõ quyền làm đầu vào. Chưa cài hay chạy mô hình trong đợt nghiên cứu này.

## Bổ sung từ walkthrough đã xem

Ở [0:32](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=32s) nền cửa lặp màu nhạt, bóng chân elip, nhân vật điều khiển đậm và đoàn theo sau bán trong suốt. [0:49](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=49s) ánh sao và quầng chân nhắc trạng thái đặc biệt ngay cả khi mắt rời HUD. [1:46](https://www.youtube.com/watch?v=Cw9wFIvkwvI&t=106s) nhiều NPC che nhau nhưng dấu ngắm nổi lên trên. Với Cupid, thử giảm độ tương phản đoàn đốm sáng, đặt điểm neo chỉ báo trên đầu và giữ viền chọn ở lớp vẽ cuối. Không suy ra shader hay kỹ thuật rig từ các hình này.
