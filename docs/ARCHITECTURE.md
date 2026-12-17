# Kiến trúc Hệ thống — The Unwritten Tale

Tài liệu này mô tả kiến trúc kỹ thuật của **The Unwritten Tale** (game giải đố 3D giấy thủ công, 12 chương × 50 màn = 600 màn) theo chuẩn quy định tại [AGENTS.md](../AGENTS.md), đồng thời đối chiếu với trạng thái triển khai thực tế trong repository.

---

## 1. Tech Stack & Nền tảng

- **Engine:** Godot 4.8 stable (bản chuẩn, không `.NET`).
- **Ngôn ngữ:** Typed GDScript là mặc định. Chỉ dùng C++/GDExtension khi profiler chứng minh có nút thắt hiệu năng không giải quyết được bằng GDScript/API native.
- **Renderer:** Mobile Renderer (ưu tiên Metal trên Apple Silicon/iOS và Vulkan trên Android).
- **Nền tảng mục tiêu:** Ưu tiên iOS/iPadOS và macOS Apple Silicon; giữ khả năng export Android và Windows.
- **Chế độ vận hành:** Single-player, offline-first, không backend, không telemetry/quảng cáo, không dependency trả royalty.

---

## 2. Nguyên tắc Kiến trúc

1. **Ưu tiên công cụ native của Godot:** Dùng Nodes, Scenes, typed Signals và custom Resources trước khi tự xây ECS hoặc EventBus toàn cục.
2. **Tách biệt logic thuần khỏi render/I/O:** Luật câu đố (`systems/puzzle/`) hoạt động độc lập với animation, scene 3D và lưu trữ, đảm bảo deterministic để chạy unit test trên headless.
3. **Không phụ thuộc vòng (No Dependency Cycles):** Autoload chỉ dùng cho dịch vụ xuyên scene thật sự cần thiết.
4. **Luồng lệnh câu đố chuẩn:** `validate -> apply -> snapshot/delta undo -> signal`. Không dùng `_process()` cho các node tĩnh.
5. **Data-driven:** Dữ liệu màn chơi chuẩn là custom typed Resource `LevelDefinition` (`.tres`) kết hợp scene `.tscn` để preview/biên tập. Chuỗi hiển thị dùng localization key (`vi`/`en`), không nhúng cứng trong logic cơ chế.

---

## 3. Cấu trúc Thư mục

### 3.1. Kiến trúc chuẩn theo `AGENTS.md`

```text
project.godot
AGENTS.md
README.md
CHANGELOG.md
THIRD_PARTY_LICENSES.md
core/                  # Contracts, scene/session lifecycle, shared types
systems/
  puzzle/              # State, rules, commands, undo, goals, solver interface
  interaction/         # Input routing, hit tests, selection
  rendering/           # Quality profile, shared paper rendering & shaders
  camera/              # Pan/zoom/rotate constraints
  character/           # Movement, paper puppet presentation
  story/               # Dialogue, cutscene, flags
  save/                # Profiles, migrations, backup
  content/             # Catalog, loading, validation, asset registry
  audio/               # Buses, music, ambience, SFX
mechanics/             # Mỗi cơ chế puzzle một module riêng (fold, merge, rotate, light...)
scenes/                # Boot, menu, chapter select, gameplay shell, shared prefabs
ui/                    # Reusable Control scenes, paper theme, accessibility
assets/                # Shared models, textures, materials, shaders, audio, fonts
content/
  chapters/ch01/       # Manifest, story, levels, chapter-specific resources
  chapters/ch02/       # ... đến ch12
  localization/        # vi, en translation keys
addons/                # Editor plugins (chỉ thêm khi có nhu cầu thực tế)
tools/                 # Import/export, validation, audio synthesis, benchmarks
tests/                 # Unit, integration, fixtures, regression
build/                 # Local build artifacts (ignored in git)
docs/                  # Art bible, architecture, narrative, puzzle catalog, progress
```

### 3.2. Đối chiếu với bản thử Chương I

| Thành phần | Hiện trạng | Hướng phát triển |
|---|---|---|
| Boot và tải cảnh | scenes/boot.tscn tải một scene làng ở content/chapters/ch01/levels/l001.tscn | Giữ entry point và cho một khu có thể phục vụ nhiều màn. Thêm đường chuyển giữa các khu. |
| Chương và thoại | game/chapter.gd chứa đề từ và mười màn. game/story_book.gd có mục lục và lời dẫn cho các chương sau. | Di chuyển khai báo và khóa thoại sang resource theo khu vực. Giữ ID màn hiện có. |
| NPC và chuyển cảnh | game/village.gd chọn đạo cụ, NPC, camera và các tween theo chỉ số màn trong cùng scene. NPC có thoại và pose theo màn, chưa có tuyến vị trí xuyên khu. | Tách đặt nhân vật và chuyển địa điểm khỏi luật giải đố. Dùng cờ để khôi phục đúng trạng thái khu. |
| Đi lại | systems/character/village_walking.gd tìm đường trên lưới, giữ giới hạn cầu/cổng và cho camera theo Lumi trong làng | Dùng lại cơ chế trong từng khu. Dữ liệu điểm ra và điểm đến nối các lưới. |
| Câu đố | systems/puzzle chứa luật thử nghiệm, trạng thái độc lập với các tween | Dùng lại luật và mã cơ chế khi tách khu. Chỉ bổ sung module cho khả năng chưa có. |
| Save | systems/save/progress.gd dùng file user://village_v1.json. Phiên bản 1 lưu completed theo ID và intro_seen. | Bổ sung cờ thế giới, trạng thái NPC và checkpoint địa điểm qua migration có backup. |
| Kiểm thử | tests gồm các bài hồi quy và review chụp cảnh | Thêm đường đi qua lối ra, mở khóa, quay lại, hồ sơ cũ và khôi phục trạng thái NPC. |

Kiểm tra chi tiết hiện trạng tại [tiến độ](PROGRESS.md).

## 4. Hợp đồng Dữ liệu & Hệ thống Câu đố

- **ID ổn định:** Dạng `ch01_l001` đến `ch12_l050` (display index `1–600`). Thứ tự màn lấy từ manifest chương, không đoán theo tên file.
- **Chuẩn câu đố:** Tra cứu 120 loại cơ chế (`P001–P120`) tại [PUZZLE_MECHANICS_CATALOG.md](puzzle/PUZZLE_MECHANICS_CATALOG.md).
- **Yêu cầu mỗi màn:**
  - Có mục tiêu rõ ràng, lời giải xác định, feedback trực quan, `undo` và `reset`.
  - Hệ thống gợi ý 4 cấp theo trạng thái hiện tại (định hướng → vật thể liên quan → nguyên lý → lời giải từng bước).
  - Không softlock, không phụ thuộc duy nhất vào màu sắc hoặc âm thanh, cho phép replay.
- **Kịch bản:** Đối chiếu tuyến truyện `EM01–EM12` tại [Narrative System V3.1](narrative/NARRATIVE_SYSTEM_V3_1.md), lộ trình tại [Hành trình thế giới V2](narrative/WORLD_JOURNEY_V2.md) và contract tại [Hồ sơ kịch bản từng màn](narrative/LEVEL_NARRATIVE_BIBLE.md).

---

## 5. Rendering, Input, Audio & Save

- **Rendering & Art Direction:** Thế giới diorama 3D giấy bìa cắt/xếp lớp thật (xem [ART_DIRECTION.md](ART_DIRECTION.md)). Bóng tiếp xúc (`contact.gdshader`) và phân tầng màu bắt buộc; tránh hậu kỳ nặng, tránh overdraw. Dùng `MultiMesh` cho cụm tĩnh, tách riêng vật thể tương tác.
- **Camera & Input:** Camera gameplay nhìn xuống 35–55° (FOV thấp), góc cinematic thấp hơn cho phân cảnh truyện. `InputMap` thống nhất cho chuột, bàn phím và cảm ứng; chặn gesture khi UI xử lý.
- **Audio:** Bus tách biệt (`Master`, `Music`, `Ambience`, `SFX`, `UI`, `Voice`) cấu hình trong `default_bus_layout.tres`. Âm thanh giấy thủ công phân biệt rõ trạng thái thao tác/đúng/sai/hoàn thành.
- **Save & Migration:** Lưu trong `user://` kèm `schema_version`, ghi qua file tạm và giữ backup hợp lệ. Tiến độ mở khóa lưu theo stable ID, không phụ thuộc index mảng.

---

## 6. Performance Budget & Quản lý Bộ nhớ

| Chỉ số | Mục tiêu |
|---|---|
| Mid-range mobile | 60 FPS (~16.67 ms/frame, p95 ≤ 16.67 ms) |
| Low-end fallback | 30 FPS ổn định (~33.33 ms/frame) |
| Visible geometry | < 100k triangles / màn tiêu chuẩn |
| Draw calls | < 100 / màn tiêu chuẩn |
| RAM | < 500 MB trên thiết bị baseline |
| Level transition | < 2 giây (warm load) |

- **Streaming & Memory:** Chỉ tải màn hiện tại + asset dùng chung + preload có giới hạn bằng `ResourceLoader.load_threaded_request`. Giải phóng scene cũ khi chuyển màn; không cache toàn bộ 600 màn trong RAM.

---

## 7. Lộ trình Chuẩn hóa trước khi Mở rộng 600 Màn

1. Chuyển định nghĩa màn chơi từ code cứng sang custom Resource `LevelDefinition` (`.tres`) + manifest chương.
2. Tách các script trong `game/` về đúng ranh giới `core/`, `mechanics/`, `ui/`, `content/chapters/ch01/`.
3. Hoàn thiện localization (`vi`/`en`) bằng translation keys thay vì chuỗi trực tiếp.
4. Đo đạc hiệu năng thực tế (p95 frame time, RAM, nhiệt) và kiểm thử cảm ứng trên thiết bị iOS/Android thật.


## 8. Kiến trúc hành trình dự kiến

Tách trách nhiệm theo bảng dưới. Các tên tiếng Anh trong đề xuất là nhóm trách nhiệm, có thể dùng scene component, resource hoặc service hiện có. Chỉ tách class hoặc autoload khi có điểm sử dụng thực tế.

| Nhóm | Ranh giới |
|---|---|
| NarrativeManager, ChapterManager, StoryArcManager | Đọc manifest chương và tuyến. Giải điều kiện từ ID và cờ để chọn màn hoặc sự kiện. |
| LocationManager, TransitionManager | Giữ khu hiện tại, xuất nhập theo edge, chọn đi bộ hay tải scene. Khi tải thành công, đặt Lumi tại entry marker. Khi lỗi, giữ cảnh cũ và cho thử lại. |
| WorldStateManager, StoryEventManager, QuestManager | Giữ cờ và mục tiêu hiện tại. Áp dụng hậu quả một lần từ completion event. Làm lối đi, đạo cụ và lời thoại đọc cùng một trạng thái. |
| NPCStateManager, CompanionManager | Từ trạng thái và lịch sự kiện, chọn khu, điểm đứng, vai trò hoặc tình trạng đi cùng. Chơi lại dùng một snapshot theo thời điểm. |
| DialogueManager, CutsceneManager | Hàng đợi thoại theo trigger, khóa bản địa hóa, bảo toàn điểm lưu khi bỏ qua. Gửi tín hiệu hoàn thành cho luồng sự kiện. |

**Cạnh bản đồ.** Một Location tham chiếu scene dùng chung, các marker và danh sách lối ra. Mỗi lối ra có ID, điểm đi, điểm đến, quy tắc mở, phương tiện và tín hiệu đọc được. Đi trong cùng scene giữ lưới và camera. Chuyển scene nạp tài nguyên khu đến, xác nhận entry marker tồn tại và chỉ bỏ khu cũ sau khi khu mới sẵn sàng. Khi resume, dùng checkpoint hợp lệ, nếu thiếu marker thì dùng điểm vào mặc định của khu.

**Lưu và chơi lại.** Hậu quả kịch bản và completed cùng được commit sau khi hoàn tất màn, theo khóa sự kiện ổn định để không phát lại quà hoặc cờ. Hồ sơ v1 giữ nguyên completed và intro_seen. Khi nâng schema, suy cờ có thể tái tạo từ các màn đã hoàn thành. Ví dụ, hồ sơ đã xong màn 10 được mở lối chợ dù phiên bản cũ chưa có cờ địa điểm. Cờ chưa thể suy ra dùng mặc định an toàn. Replay chạy trạng thái tạm và không sửa hành trình chính.

**Lát cắt đầu tiên.** Dùng màn 10–11 để kiểm thử hoàn thành tại dãy mái, đi tới biển chợ, chuyển khu, tương tác Cúc và resume. Chỉ sau khi vòng này ổn mới dùng cùng cơ chế cho bưu cục và xóm hồ.
