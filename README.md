# Project Cupid · Tầng trệt

F5 mở `ground/GroundFloor.tscn`. Nếu editor vẫn giữ cấu hình trước, mở lại project. Trước khi bắt đầu, nhấn M để sang cảnh cũ hoặc mở `main.tscn` bằng F6. Trong cảnh cũ M đổi Modern và Classic.

Chạy bằng A/D, giữ S để đi bộ. Hoặc nhấn nền rồi rê chuột. Giữ chuột trên nam sinh, nhấp liên tục khi bị tranh, đi qua tim để thu điểm. Space né giám thị. Esc tạm dừng. Bản thử chỉ có tầng trệt và lưu kỷ lục riêng.

## Project Cupid · Modern Anime Preview

Cảnh main.tscn mở bản Anime. Nhấn **M** để so với Classic trong cùng lượt. Trên bản Anime, mục tiêu hiếm có sao vàng và người tuần tra có biển cảnh báo dưới chân. [Chi tiết hình ảnh và kiểm tra](docs/MODERN.md).

Arcade 2D trong khuôn viên đại học. Mở Godot 4.7.2, Import `game/project.godot` và chạy main.tscn bằng F6. Nếu editor đã mở trước khi cập nhật, tải lại dự án để nhận main scene. Đồng hồ 120 giây bắt đầu khi thao tác lần đầu.

- Nhấn nền để bắt đầu, sau đó rê chuột để đi. Đưa trỏ xa để chạy, gần nhân vật để dừng. Trên cảm ứng, giữ và kéo trên nền.
- Giữ vào sinh viên hoặc đích hiếm trong tầm. Nhả sớm để lưu phần trăm riêng của từng người. Thanh vàng trên đối thủ báo thời gian trước khi họ phát tia. Khi xuất hiện thanh hai màu, nhả rồi chạm liên tục trong vùng chơi để đẩy màu hồng đến hết thanh. Hết phần hồng thì thua.
- Nhấn **NÉ** hoặc Space trước khi chạm người tuần tra. Esc hoặc nút góc phải để tạm dừng. Chạm để tiếp tục.
- Kết nối liên tiếp trong 8 giây để tăng combo. Đi qua tim trong 10 giây để nhận thêm điểm và năng lượng. Chỉ tính đối thủ đã phát tia khi chốt, tối đa ba. Nhặt tim cấp 3 hoặc 4 lúc tự do và đã tích 2/3 để kích hoạt sớm. Mỗi 3 kết nối ngoài Fever kích hoạt 8 giây nhân đôi điểm, kết nối nhanh hơn và miễn va chạm. Dấu sao trên bản đồ chỉ mục tiêu hiếm.
- Hết giờ hoặc cạn năng lượng sẽ hiện kết quả. Nhấn Chơi lại, Enter hoặc R. Điểm cao lưu ở `user://cupid_record.cfg`.

**Cân bằng** — mở `game/balance.tres` trong Inspector, hoặc chọn node Cupid của `main.tscn` rồi mở Cfg. Rewards và Effort theo thứ tự thường, khó, đặc biệt. Đơn vị thời gian là giây, khoảng cách là pixel logic. Mã thay thế hình nhân vật nằm trong `game/actors.gd`, bối cảnh ở `game/campus.gd`. Xem tiến độ mới nhất trước khi dùng các đề xuất nghiên cứu cũ.

- [Phạm vi ban đầu](PROJECT_BRIEF.txt)
- `docs/` lưu quyết định, tiến độ và lộ trình.
- `research/` lưu phân tích. Các bản tham khảo ở `research/references/` chỉ có trên máy này và nằm ngoài vùng import của Godot.

## Đọc tiếp

[Classic · đo bản local, thông số mới, bài tập và giới hạn](research/CLASSIC.md)

[Tricks và bài tập](research/PLAYER_TRICKS.md) · [Số đo từ video](research/GAMEPLAY_MEASUREMENTS.md) · [Định hướng mỹ thuật Phase 1.5](research/ART_DIRECTION.md)

1. [Tiến độ và việc tiếp theo](docs/PROGRESS.md) · [Tầm nhìn](docs/GAME_VISION.md) · [Lộ trình 48 giờ](docs/DEVELOPMENT_ROADMAP.md)
2. [Gameplay và mốc video](research/GAMEPLAY_RESEARCH.md) · [Mỹ thuật](research/GRAPHICS_RESEARCH.md) · [Hoạt ảnh](research/ANIMATION_RESEARCH.md)
3. [Kiến trúc đề xuất](research/TECHNICAL_RECOMMENDATIONS.md) · [Mười kho mã nguồn](research/OPEN_SOURCE_REFERENCES.md) · [Nguồn tra cứu](research/SOURCES.md)

Kiểm tra import trên máy này từ thư mục gốc bằng `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import`. Không chạy lệnh này trên thư mục tham khảo.

## Đồng bộ Git tự động trên máy của Tin

[GitHub ProjectCupid](https://github.com/Tin0709/ProjectCupid) dùng nhánh main. LaunchAgent người dùng `com.tin0709.projectcupid.autosync` chạy sau đăng nhập, độc lập với Terminal, VS Code và Codex. Khi máy thức, launchd gọi một lượt mỗi 10 giây. Giữa các lượt, `state = not running` là bình thường nếu job vẫn loaded, runs tăng và lần trước thoát thành công. Khi ngủ hoặc đăng xuất, lượt tiếp theo chờ máy thức hoặc đăng nhập.

Chạy từ thư mục gốc ProjectCupid trên máy này.

```sh
tools/git-autosync/control start
tools/git-autosync/control stop
tools/git-autosync/control restart
tools/git-autosync/control status
tools/git-autosync/control logs
tools/git-autosync/control uninstall
```

Stop dỡ job trong phiên hiện tại. Uninstall gỡ cả plist và bản cài, giữ mã trong repo, log và cờ tạm dừng an toàn. Cài lại bằng `tools/git-autosync/control install`. Cần Xcode hoặc Command Line Tools, Git, Python hệ thống và quyền Desktop cho ProjectCupidSync. Bản cài cố định tại máy Tin, clone trên máy khác không tự kích hoạt. Install biên dịch trình khởi chạy nhỏ, chép worker riêng và nạp LaunchAgent. Restart không cập nhật mã đã cài.

### Những gì được đồng bộ

- Lưu file có thể tạo checkpoint và push ngay trong lượt sau, kể cả công việc chưa hoàn chỉnh. Khi cần kiểm tra trước khi đưa lên GitHub, dừng service trước khi sửa. Checkpoint dùng Git plumbing với index riêng và khóa độc quyền, không chạy hook pre-commit hay bộ test dự án. Không có thay đổi thì không tạo commit.
- Chỉ main và URL HTTPS đã định. Bỏ qua index đang stage, branch khác, merge, cherry-pick, rebase, revert, bisect hoặc lock. Không pull, reset, rebase, ép đẩy hay tự sửa xung đột. Không cần AI hoặc API. Dùng xác thực Git hiện có, tắt prompt tương tác.
- Trước thay đổi hoặc push, kiểm tra main trên server. Khi rảnh kiểm tra remote khoảng 5 phút một lần. Lỗi kết nối hoặc xác thực vẫn giữ checkpoint local, thử lại sau 10, 20, 40 giây rồi tăng dần đến 15 phút. Nếu có lịch sử mới bên ngoài, job tạo cờ paused. Xem `git fetch origin` và `git log --left-right --oneline main...origin/main` để chẩn đoán. Chỉ sau khi chủ repo giải quyết và kiểm tra xong mới dùng `tools/git-autosync/control resume`. Restart không xóa cờ.
- Mỗi file tối đa 20 MiB cho đồng bộ tự động. Kiểm tra đường dẫn, dạng file, chuỗi credential và nội dung mới trong các commit chờ push. Link, repo lồng, archive, binary ngoài danh sách asset hoặc dấu hiệu bí mật sẽ chặn lượt. Xem logs, kiểm tra file và xử lý thủ công. Nếu bí mật đã vào lịch sử, thu hồi ngay và rà toàn bộ commit chờ push. Xóa ở commit sau chưa đủ. Bộ lọc có thể báo nhầm hoặc bỏ sót, nhất là metadata và chuỗi lạ. Luôn giữ bí mật ngoài repo.
- Log và trạng thái ở `~/Library/Application Support/ProjectCupidSync/`. Log sync.log xoay khi đạt 512 KiB, giữ 3 bản cũ. Plist ở `~/Library/LaunchAgents/com.tin0709.projectcupid.autosync.plist`. Không cần tạo checkpoint thủ công khi service hoạt động.

Kiểm thử cô lập bằng `/usr/bin/python3 -B tools/git-autosync/test_sync.py`. Repo tạm dùng remote trên đĩa, không push lên GitHub.
