# Làm việc với Project Cupid

- Đọc PROJECT_BRIEF.txt và docs/PROGRESS.md trước. Đã chuẩn bị dự án, nghiên cứu và cài đồng bộ Git. Classic Prototype đã chơi được. Đọc research/CLASSIC.md trước vì đã thay một số thông số Phase 1.5. Xem research/PLAYER_TRICKS.md và GAMEPLAY_MEASUREMENTS.md trong research/ trước khi đổi luật. Giữ kỹ thuật nhả và tiếp tục, phân biệt cảnh báo với tham chiến. Chạy test_loop.gd, test_tricks.gd và test_classic.gd khi sửa gameplay. Hướng mỹ thuật trong research/ART_DIRECTION.md chờ duyệt. Tầm nhìn và roadmap là đề xuất.
- Chỉ chỉnh repo này, độc lập với GameAssetFactory. Chỉ đồng bộ main với origin https://github.com/Tin0709/ProjectCupid.git. Không mua asset hoặc dùng dịch vụ trả phí.
- Godot 4.7.2, Compatibility, ưu tiên GDScript và Web/cảm ứng. Mở game/project.godot. Giữ tài liệu, file nguồn mỹ thuật chưa xuất và bản tham khảo ngoài game/. Theo dõi .uid và file .import cần thiết, bỏ cache .godot và khóa ký.
- Xem research/SOURCES.md và OPEN_SOURCE_REFERENCES.md trong research/ trước khi tải lại. Kho con chỉ để đọc, không chạy script hoặc bật plugin chưa rà soát. Kiểm tra license từng file và phụ thuộc trước khi dùng. Không lấy tài sản độc quyền, không tái tạo nguyên bản game tham khảo.
- Gắn nhãn quan sát, dữ kiện có nguồn, ước lượng, giả thuyết và đề xuất. Ghi nguồn, ngày, SHA khi thay kho. Cập nhật docs/PROGRESS.md khi đổi trạng thái.
- Trước commit, kiểm tra import theo README, git diff --cached --check, danh sách file stage và git status. Không thêm nội dung kho con. Chỉ báo đã kiểm tra trên thiết bị nếu thật sự chạy. Báo cáo bằng tiếng Việt.

## Auto Commit + Auto Push

- Trước khi sửa, đọc README và chạy `tools/git-autosync/control status`, `git status -sb`. LaunchAgent quét mỗi 10 giây khi đăng nhập. Nếu đang bật, không cần tạo checkpoint thủ công liên tục. File vừa lưu có thể lên GitHub trước khi hoàn tất công việc.
- Khi cần thay đổi nguyên khối hoặc kiểm thử trước khi công bố, dùng `control stop` trước khi sửa, kiểm tra diff rồi dùng `control start` nếu ban đầu service đang bật. Không chạm vào index do người dùng stage. Không tự bỏ qua bộ lọc hoặc xóa lock.
- Khi paused, báo người dùng và dừng đồng bộ. Không tự xử lý phân kỳ, reset, rebase, force push hay dùng resume khi chưa thống nhất. Không đưa bí mật vào working tree. Commit checkpoint không chứng minh đã test.
- Worker là bản cài độc lập. Sau khi sửa công cụ, chạy `/usr/bin/python3 -B tools/git-autosync/test_sync.py`, rà lại mã rồi dùng `tools/git-autosync/control install` để cập nhật bản cài khi được phép. Giữ nguyên quyền riêng tư của macOS.

## Artwork Krita MCP

Đọc docs/KRITA_MCP_SETUP.md. Mở Krita rồi kiểm tra krita_health, krita_canvas_info và krita_preview trước khi chỉnh. Nếu phiên thiếu tool, dùng client độc lập check.py để chẩn đoán và phân biệt với kết nối Desktop. Dùng tên layer duy nhất, lưu phiên bản mới ở exchange rồi kiểm tra dung lượng trước khi đưa vào art/. Không đưa file trên 20 MiB, cấu hình riêng, tài liệu chưa có quyền chia sẻ hoặc dependency vào Git. Không dùng mẫu art/tests làm nhân vật chính thức.
