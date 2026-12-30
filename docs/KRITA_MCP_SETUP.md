# Krita MCP trên máy Tin · 31/12/2026

## Bản cài local

- [Krita stable 5.3.5](https://krita.org/en/download/) (git 1706bc8), Qt 5.15.7, Python nhúng 3.13.5, chạy arm64 tại `/Applications/krita.app`. SHA-256 DMG khớp KDE, codesign hợp lệ, Gatekeeper chấp nhận Notarized Developer ID. [Python API](https://docs.krita.org/en/user_manual/python_scripting/introduction_to_python_scripting.html).
- Cơ sở tham khảo MIT [nanayax3/krita-mcp](https://github.com/nanayax3/krita-mcp/tree/5019f58852176aeeb11805126360ff749cd70dce) lưu tại `/Users/tin/Desktop/Dev/Tools/krita-mcp/upstream`. Đây là bản tùy chỉnh cục bộ. Không chạy trực tiếp server upstream vì HTTP không xác thực, không giới hạn đường dẫn, thiếu thao tác layer và khởi tạo nền đục. Không tự cập nhật đè bản tùy chỉnh.
- Thư mục công cụ `/Users/tin/Desktop/Dev/Tools/krita-mcp` chứa server.py, plugin/, LICENSE, requirements.lock, check.py và .venv (CPython 3.13.5, MCP SDK 1.30.0, Pillow 13.0.0 để kiểm thử). Không cần API key, model hoặc dịch vụ ảnh. Không đưa thư mục này hay bản sao cấu hình vào Git.
- Plugin đã cài ở `/Users/tin/Library/Application Support/krita/pykrita/kritamcp/__init__.py` kèm `kritapykrita_kritamcp.desktop` trong pykrita. Cờ `enable_kritamcp=true` thuộc nhóm python trong `/Users/tin/Library/Preferences/kritarc`. Tên hiển thị Krita MCP Bridge trong Python Plugin Manager. Bản sao cấu hình trước cài tại private/config.toml.before và private/kritarc.before, chỉ chủ tài khoản đọc được.
- [Codex MCP](https://developers.openai.com/codex/mcp/) dùng mục mcp_servers.krita của `/Users/tin/.codex/config.toml`, stdio với `/Users/tin/Desktop/Dev/Tools/krita-mcp/.venv/bin/python` chạy `/Users/tin/Desktop/Dev/Tools/krita-mcp/server.py`. Đã đối chiếu toàn bộ mục có trước đó, gồm Blender.

## Mở và xác minh

Mở Krita trước. Codex khởi tạo server stdio khi nạp MCP. Không cần Terminal chạy nền. Nếu phiên hiện tại chưa có công cụ, thoát hẳn rồi mở lại Codex Desktop, mở phiên mới và yêu cầu gọi krita_health, krita_canvas_info và krita_preview. Không tự đóng Codex khi đang làm việc. Để khởi động lại plugin, lưu các tranh đang làm rồi thoát hẳn Krita và mở lại. Nếu mất kết nối, kiểm tra Python Plugin Manager và chạy các lệnh sau.

```sh
open /Applications/krita.app
codex mcp get krita
cd /Users/tin/Desktop/Dev/Tools/krita-mcp
.venv/bin/python check.py
```

check.py thực hiện bắt tay MCP, liệt kê 15 tool và hỏi phiên bản Krita qua plugin, không chỉnh tranh. Lúc cài đặt đã xác minh bằng client MCP độc lập. Phiên Codex Desktop đang mở trước khi cài chưa cung cấp namespace mới. Không coi kết quả CLI là kiểm thử trực tiếp của Desktop.

## Các công cụ đã gọi qua MCP

| Công cụ | Hành vi |
|---|---|
| krita_health | Phiên bản ứng dụng, Python và kết nối |
| krita_canvas_info | Tệp hiện hành, kích thước, màu, layer từ dưới lên |
| krita_new_canvas | RGBA U8 trong suốt, tối đa 4096 mỗi chiều |
| krita_create_layer | Tạo paint layer tên duy nhất |
| krita_layer_settings | Đổi tên, opacity 0–255, ẩn hoặc hiện |
| krita_move_layer | Đặt trên layer khác, kiểm tra lại thứ tự sau thao tác |
| krita_delete_layer | Phải lặp lại tên trong confirm, giữ tối thiểu một layer |
| krita_draw | line, stroke cọ tròn, path Bézier, rect, ellipse, fill toàn layer |
| krita_transform | Tịnh tiến, xoay, scale quanh tâm, cắt ở biên canvas |
| krita_import_png | Nạp PNG cùng kích thước vào layer mới |
| krita_export_layer | PNG thô nguyên kích thước từng layer, kể cả layer ẩn |
| krita_export_png | PNG tổng hợp có alpha |
| krita_save | Save As sang tên .kra mới |
| krita_open_file | Mở .kra chưa mở trong Krita |
| krita_preview | Ảnh thu nhỏ qua MCP, có thể cắt viền trống |

Ví dụ tham số krita_draw cho một layer có sẵn.

```json
{"name":"Lineart","items":[{"kind":"stroke","points":[[80,140],[210,20,290,170]],"stroke":"#251e42","width":8},{"kind":"ellipse","box":[180,200,70,85],"fill":"#329899"}]}
```

## Giới hạn và lưu an toàn

Socket Unix private/krita.sock quyền 0600 trong thư mục 0700. Không có HTTP, TCP hay endpoint thực thi Python. Các tiến trình cùng tài khoản vẫn có thể truy cập socket. Chỉ dùng với tranh tin cậy. Dùng đường dẫn tuyệt đối trong `/Users/tin/Desktop/Dev/ProjectCupid/art` hoặc `/Users/tin/Desktop/Dev/Tools/krita-mcp/exchange`. Server từ chối ghi đè và đường dẫn ra ngoài. Thử nghiệm đã xác minh hai trường hợp từ chối. Chỉ chỉnh tài liệu đang hoạt động, layer sơn cấp gốc, tên duy nhất. Kiểm tra tên tài liệu trước khi sửa. Dùng phiên bản mới cho mỗi lần lưu vì các thao tác pixel không đảm bảo Undo. Gói lệnh tối đa 2 MiB. Nét cọ dùng QPainter rồi ghi pixel qua Krita Python API, chưa điều khiển preset hay lực bút native. Chưa có mask, nhóm hay timeline. Có thể bổ sung bằng API Node, View và Document khi sản xuất cần.

Lưu bản nháp ở exchange, đo kích thước rồi mới chép sang art. File lớn hơn 20 MiB giữ ngoài Git. Auto Sync có thể đẩy ngay sau khi lưu. Không lưu dữ liệu cá nhân hoặc tài liệu tham khảo chưa có quyền chia sẻ trong art/references. Tách characters, backgrounds, effects, references, tests và exports. Chỉ đưa asset game đã duyệt vào game/.

## Kết quả

[Tranh thử](../art/tests/Krita_MCP_Test.kra) và [PNG](../art/tests/Krita_MCP_Test.png) 2048 × 2048. Đã thử đổi tên, đảo thứ tự, xóa, opacity, ẩn/hiện, fill, import và transform trên layer tạm. Đã vẽ, xuất riêng 9 layer, lưu và mở lại KRA từ thư mục dự án. Sketch ẩn, opacity 90. Ảnh xuất lại khớp toàn bộ pixel RGBA với PNG ban đầu, alpha có cả 0 và 255. Thử riêng canvas mới cho alpha 0 toàn bộ. KRA khoảng 4,90 MiB. Đây là mẫu kiểm thử, chưa phải thiết kế nhân vật chính thức.

## Gỡ cài đặt

1. Lưu tranh. Tắt Krita MCP Bridge trong Python Plugin Manager rồi thoát Krita.
2. Chạy `codex mcp remove krita`, kiểm tra `codex mcp list`, khởi động lại Codex. Không thay nguyên cấu hình bằng bản sao cũ nếu đã có thay đổi khác.
3. Chuyển đúng thư mục kritamcp và tệp kritapykrita_kritamcp.desktop trong pykrita vào Thùng rác. Sao lưu artwork trong exchange nếu cần trước khi gỡ thư mục công cụ. Không cần gỡ Krita hay thay Blender.
