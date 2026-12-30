# Mã nguồn thực tế trên máy

Ngày kiểm tra 31/12/2026. Mười bản Git shallow, sparse checkout trong `research/references/`. Đã đọc tĩnh, chưa chạy hoặc cài plugin. Liên kết tên dẫn về kho gốc, liên kết SHA dẫn tới đúng phiên bản. Đường dẫn file tính từ từng kho.

**Áp dụng cho từng mục MIT dưới đây** — khi đưa bản sao hoặc phần đáng kể của mã vào sản phẩm, giữ nguyên thông báo bản quyền và toàn văn giấy phép trong tệp được chỉ ra. Ghi lại file, phiên bản và thay đổi trong danh mục bên thứ ba của build. Kiểm tra riêng mọi phụ thuộc, hình, âm thanh và font. Không coi giấy phép gốc là giấy phép chung cho mọi tài nguyên.

## [Godot Demo Projects](https://github.com/godotengine/godot-demo-projects) · Godot Engine contributors, Juan Linietsky, Ariel Manzur

`godot/demos` · [`64e8cd6dd1495acf1dfa1461d632b9b18abeab0e`](https://github.com/godotengine/godot-demo-projects/tree/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e) · [MIT](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/LICENSE.md) · `LICENSE.md`

Timer tách sinh NPC và tính điểm, dọn nhóm khi chơi lại. Đọc tiếp chuyển trạng thái qua signal và liên kết tốc độ với AnimationTree. Ưu tiên đầu tiên.

- `2d/dodge_the_creeps/main.gd`
- `2d/finite_state_machine/state_machine/state_machine.gd`
- `2d/skeleton/player/player.gd`
- `mobile/multitouch_view/main.gd`

Phạm vi chọn ngoài tệp gốc — `2d/dodge_the_creeps`, `2d/finite_state_machine`, `2d/glow`, `2d/kinematic_character`, `2d/particles`, `2d/role_playing_game`, `2d/skeleton`, `2d/sprite_shaders`, `2d/tween`, `mobile/multitouch_view`.

## [Pipalo Lite](https://github.com/pnscripts/godot-pipalo-lite) · PN Scripts

`gameplay/touch` · [`4f09a65930a077da98d9bdf47116d9e28d88e8b5`](https://github.com/pnscripts/godot-pipalo-lite/tree/4f09a65930a077da98d9bdf47116d9e28d88e8b5) · [MIT](https://github.com/pnscripts/godot-pipalo-lite/blob/4f09a65930a077da98d9bdf47116d9e28d88e8b5/LICENSE.md) · `LICENSE.md`

Theo dõi từng ngón, giải phóng thao tác khi ẩn. Thử mất focus giữa lúc giữ và màn hình khuyết.

- `addons/pipalo_lite/pipalo_touch_control.gd`
- `addons/pipalo_lite/pipalo_safe_area.gd`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [Interaction System CS](https://github.com/VOID-VVK/InteractionSystem-CS) · VOID-VVK, bản quyền V

`gameplay/interaction` · [`3f8070daf960cd794028e0189c807943a1c41493`](https://github.com/VOID-VVK/InteractionSystem-CS/tree/3f8070daf960cd794028e0189c807943a1c41493) · [MIT](https://github.com/VOID-VVK/InteractionSystem-CS/blob/3f8070daf960cd794028e0189c807943a1c41493/LICENSE) · `LICENSE`

Area2D và sự kiện vào ra. Bản mẫu thay đích theo lần vào cuối, nên tự chọn theo tâm khi chồng lấn. Chỉ học cách tổ chức, không phụ thuộc C#.

- `addons/interaction_system/InteractionComponent.cs`
- `addons/interaction_system/IInteractable.cs`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [gd-rhythm](https://github.com/scenent/gd-rhythm) · scenent

`gameplay/rhythm` · [`8a9b57f1fc1240f1e851e06852e73d8a9f92678b`](https://github.com/scenent/gd-rhythm/tree/8a9b57f1fc1240f1e851e06852e73d8a9f92678b) · [MIT](https://github.com/scenent/gd-rhythm/blob/8a9b57f1fc1240f1e851e06852e73d8a9f92678b/LICENSE) · `LICENSE`

Đọc addCombo, resetCombo và comboMax cho chạm đúng nhịp. Tránh quy đổi theo 60 khung cố định. Chỉ lấy hai script và license.

- `main.gd`
- `note.gd`

Phạm vi chọn ngoài tệp gốc — `/LICENSE`, `/main.gd`, `/note.gd`.

## [Godot State Charts](https://github.com/derkork/godot-statecharts) · Jan Thomä

`gameplay/statecharts` · [`76d226a3efac66a72aea825382b320c94808f409`](https://github.com/derkork/godot-statecharts/tree/76d226a3efac66a72aea825382b320c94808f409) · [MIT](https://github.com/derkork/godot-statecharts/blob/76d226a3efac66a72aea825382b320c94808f409/LICENSE) · `LICENSE`

Xử lý sự kiện và trạng thái phân cấp. Chỉ cân nhắc nếu các nhánh ngắt và phục hồi vượt khả năng của máy trạng thái nhỏ.

- `addons/godot_state_charts/state_chart.gd`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [Phantom Camera](https://github.com/ramokz/phantom-camera) · Marcus Skov

`godot/phantom` · [`83f3b1a780460bb484e0732dfede9a1f9f6f1e9f`](https://github.com/ramokz/phantom-camera/tree/83f3b1a780460bb484e0732dfede9a1f9f6f1e9f) · [MIT](https://github.com/ramokz/phantom-camera/blob/83f3b1a780460bb484e0732dfede9a1f9f6f1e9f/LICENSE) · `LICENSE`

Theo dõi vùng chết và chuyển cách bám. Dùng Camera2D trước, chỉ thử plugin khi cần nhiều góc quay.

- `addons/phantom_camera/scripts/phantom_camera/phantom_camera_2d.gd`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [Godot Skeleton2D Helper](https://github.com/folt-a/godot-skeleton2d-helper) · Folta

`animation/skeleton` · [`5b9203776863795163e6119031e91ef7f5273198`](https://github.com/folt-a/godot-skeleton2d-helper/tree/5b9203776863795163e6119031e91ef7f5273198) · [MIT](https://github.com/folt-a/godot-skeleton2d-helper/blob/5b9203776863795163e6119031e91ef7f5273198/LICENSE) · `LICENSE`

Tham khảo chỉnh polygon cho rig nhiều bộ đồ. Chưa cần ở lượt vẽ đầu.

- `addons/godot-skeleton2d-helper/polygon_viewer.gd`
- `addons/godot-skeleton2d-helper/polygon_points.gd`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [Stylized 2D VFX Lite](https://github.com/REEBO0/godot-stylized-2d-vfx-lite) · REEBOO Labs

`shaders/vfx` · [`0fb078c21e463fe16e93ee25dbb8ca970196e2d3`](https://github.com/REEBO0/godot-stylized-2d-vfx-lite/tree/0fb078c21e463fe16e93ee25dbb8ca970196e2d3) · [MIT](https://github.com/REEBO0/godot-stylized-2d-vfx-lite/blob/0fb078c21e463fe16e93ee25dbb8ca970196e2d3/LICENSE) · `LICENSE`

Đọc cách tách vòng xung và hiệu ứng ngắn. Thử một vòng báo thành công, đo trên Web trước khi chồng hạt.

- `addons/reeboo_fx2d/reeboo_fx2d.gd`
- `addons/reeboo_fx2d/shaders/fx2d_ring.gdshader`

Phạm vi chọn ngoài tệp gốc — `addons`.

## [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) · Orama Interactive và cộng tác viên

`graphics/pixelorama` · [`f6ea1d2ec4a82f9d6c6f0835140dba0f165cb7fa`](https://github.com/Orama-Interactive/Pixelorama/tree/f6ea1d2ec4a82f9d6c6f0835140dba0f165cb7fa) · [MIT](https://github.com/Orama-Interactive/Pixelorama/blob/f6ea1d2ec4a82f9d6c6f0835140dba0f165cb7fa/LICENSE) · `LICENSE`

Nghiên cứu xuất lưới, tách tag và layer để tránh nhầm thứ tự pose. Đây là mã tham khảo, chưa cài ứng dụng.

- `src/Autoload/Export.gd`
- `src/Autoload/Import.gd`

Phạm vi chọn ngoài tệp gốc — `src/Autoload`, `src/UI/Dialogs`.

## [Aseprite Wizard](https://github.com/viniciusgerevini/godot-aseprite-wizard) · Vinicius Gerevini

`tools/wizard` · [`eede800f161bbadc10d01a736421c9efbfee9757`](https://github.com/viniciusgerevini/godot-aseprite-wizard/tree/eede800f161bbadc10d01a736421c9efbfee9757) · [MIT](https://github.com/viniciusgerevini/godot-aseprite-wizard/blob/eede800f161bbadc10d01a736421c9efbfee9757/LICENSE) · `LICENSE`

Chuyển thời lượng khung thành SpriteFrames. Chỉ dùng khi có sẵn quy trình Aseprite hợp lệ, ưu tiên PNG từ Krita.

- `addons/AsepriteWizard/creators/sprite_frames/sprite_frames_creator.gd`
- `addons/AsepriteWizard/importers/sprite_frames_import_plugin.gd`

Phạm vi chọn ngoài tệp gốc — `addons`.

## Ngoại lệ và cách phục hồi

Ví dụ cụ thể trong [README Dodge](https://github.com/godotengine/godot-demo-projects/tree/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/2d/dodge_the_creeps) ghi hình Kenney CC0, font Xolonium SIL OFL 1.1 và âm thanh nền HorrorPen CC BY 3.0. Không đưa các tài nguyên demo vào Cupid. Giữ cả giấy phép phụ nếu tái sử dụng thành phần khác.

Trên máy mới, tạo lại thư mục tương ứng, dùng Git init trong đó, thêm origin theo URL kho, fetch --depth 1 --filter=blob:none origin với SHA đầy đủ ở trên. Đặt sparse-checkout set --cone theo danh sách từng mục, riêng gd-rhythm dùng --no-cone với ba mẫu bắt đầu bằng dấu /. Checkout --detach FETCH_HEAD. So sánh git rev-parse HEAD, kiểm tra license và đọc mã trước khi mở bằng editor. Các bản chọn lọc có thể thiếu phụ thuộc để chạy.
