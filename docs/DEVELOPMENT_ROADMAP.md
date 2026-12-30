# Kế hoạch 48 giờ sau khi bắt đầu prototype

Ước lượng cho một người, tính theo giờ làm tích lũy từ khi được yêu cầu triển khai. Mục tiêu là bản thử có thể chia sẻ. Chưa cam kết phát hành trên cửa hàng.

| Giờ | Việc và thứ tự | Điều kiện chuyển bước |
|---|---|---|
| 0–4 | Kiểm tra template đúng phiên bản, xuất Web tối thiểu qua HTTP cục bộ. Dựng một tuyến bằng hình khối, camera và thử kéo. | Mở trên trình duyệt, kéo bằng chuột và thiết bị cảm ứng. Nếu thiếu thiết bị, ghi rõ phần chưa thử. |
| 4–12 | Thêm hai đích, giữ, cảnh báo, chạm, tính năng lượng và điểm, hết giờ và chơi lại. | Chơi liên tục ba lượt, mỗi đích chỉ trả thưởng một lần. Nhả tay và đổi tab không gây kẹt. |
| 12–18 | Thử điều khiển và nhịp trận theo bảng dưới, sửa nguyên nhân chọn nhầm lớn nhất. | Người mới tự chuyển được từ giữ sang tranh chấp và giải thích một lần thất bại. Nếu chưa đạt, lấy giờ mở rộng để sửa. |
| 18–26 | Thêm đoàn đốm sáng, xe hàng báo trước, chuỗi thưởng. Thử một mục tiêu hiếm. | Có lý do quay lại tuyến cũ. Chỉ tăng áp lực một yếu tố mỗi lần. Hoãn đối thủ thứ hai, sự kiện ngẫu nhiên, power-up và ván dài nếu chưa đủ thời gian. |
| 26–38 | Chốt một cảnh mẫu, làm pose đi/chạy/phản ứng, nền nhiều lớp, HUD, vòng phản hồi, âm báo tự tạo nếu còn giờ. | Nhìn rõ đích trên màn nhỏ khi tắt âm và giảm chuyển động. Giữ ảnh tĩnh cho vai phụ nếu thiếu giờ. |
| 38–44 | Kiểm tra Web desktop, Web di động và Android nếu môi trường sẵn sàng. Đo lúc nhiều đốm sáng, chuyển tab, xoay máy và restart. | Không văng, không nhân đôi điểm, HUD không mất. Ghi thiết bị, trình duyệt, thời gian khung hình và lỗi còn lại. |
| 44–48 | Dự phòng sửa lỗi, rà quyền phân phối, đóng gói build Web và hướng dẫn chạy. | Mở từ bản đóng gói sạch, chơi lại được. Chưa đăng công khai. |

## Phiếu thử nhanh

Dùng cùng bố trí mục tiêu. Đổi thứ tự A/B giữa người chơi để giảm hiệu ứng học. Thử thao tác trước, giữ luật thắng cố định khi thay độ dài.

| Biến | A / B | Ghi lại và cách quyết định |
|---|---|---|
| Tranh chấp | Chạm liên tiếp có trần / chạm vào nhịp sáng | Số lần lỡ tín hiệu, mức mỏi tay, cảm nhận công bằng. Ưu tiên dễ hiểu và ít mỏi khi tỷ lệ thắng gần nhau. |
| Thời lượng | 60 / 90 giây | Thời gian trống, số lần đổi chiến thuật, tự chọn chơi lại. Chỉ kéo dài nếu có thêm quyết định. |
| Rủi ro | Hồi sức dễ / thưởng cao có đối thủ trong cùng lượt | Ghi lựa chọn theo năng lượng còn lại. Nếu một đích luôn thắng, sửa chi phí hoặc giá trị trước khi tăng số NPC. |

Mẫu ghi mỗi lượt gồm mã bản thử, thiết bị, kiểu nhập, biến thể, chọn nhầm, số lần tranh, kết quả, lý do dừng, có tự chơi lại và một nhận xét. Không cần dịch vụ phân tích hay dữ liệu định danh.
