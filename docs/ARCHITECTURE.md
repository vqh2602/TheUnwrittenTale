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

### 3.2. Đối chiếu trạng thái hiện tại (Prototype 3 màn Chương I)

Hiện tại repo đang ở giai đoạn prototype 3 màn đầu (`ch01_l001` – `ch01_l003`) với các module đã có:

| Thư mục hiện tại | Vai trò thực tế | Hướng chuẩn hóa |
|---|---|---|
| `scenes/boot.tscn` | Scene khởi chạy chính | Giữ làm entry point |
| `game/` | Tập hợp prototype điều phối (`boot.gd`, `village.gd`, `chapter.gd`, `story_book.gd`, `memory_page.gd`, `portrait_scene.gd`, `lantern_scene.gd`, `gate_scene.gd`, `paper_button.gd`, `art/`, `audio/`) | Tách dần về `core/`, `mechanics/`, `ui/`, `assets/`, `content/chapters/ch01/` trước khi mở rộng |
| `systems/puzzle/` | Logic câu đố thuần (`memory.gd`: hoán vị chân dung, đảo đèn, suy luận con dấu, undo, gợi ý 4 cấp) | Mở rộng thêm command/goal/solver interface dùng chung |
| `systems/rendering/` | Vật liệu và shader giấy thủ công (`paper.gd`, `paper.gdshader`, `contact.gdshader`) | Giữ và bổ sung quality profile (Low/Medium/High) |
| `systems/save/` | Lưu tiến độ và phục hồi bản sao (`progress.gd`, lưu tại `user://village_v1.json`) | Bổ sung migration theo `schema_version` |
| `tests/` | Kiểm thử tự động headless & render (`prototype.gd`, `memory_rules.gd`, `story_flow.gd`, `portrait_review.gd`, `lantern_review.gd`) | Duy trì regression suite cho mọi màn mới |
| `tools/` | Script tạo âm thanh procedural (`synthesize_audio.py`, `portrait_audio.py`, `lantern_audio.py`, `gate_audio.py`) | Bổ sung tool validate dữ liệu màn chơi |

---

## 4. Hợp đồng Dữ liệu & Hệ thống Câu đố

- **ID ổn định:** Dạng `ch01_l001` đến `ch12_l050` (display index `1–600`). Thứ tự màn lấy từ manifest chương, không đoán theo tên file.
- **Chuẩn câu đố:** Tra cứu 120 loại cơ chế (`P001–P120`) tại [PUZZLE_MECHANICS_CATALOG.md](puzzle/PUZZLE_MECHANICS_CATALOG.md).
- **Yêu cầu mỗi màn:**
  - Có mục tiêu rõ ràng, lời giải xác định, feedback trực quan, `undo` và `reset`.
  - Hệ thống gợi ý 4 cấp theo trạng thái hiện tại (định hướng → vật thể liên quan → nguyên lý → lời giải từng bước).
  - Không softlock, không phụ thuộc duy nhất vào màu sắc hoặc âm thanh, cho phép replay.
- **Kịch bản:** Đối chiếu tuyến truyện `EM01–EM12` tại [NARRATIVE_SYSTEM_V3_1.md](narrative/NARRATIVE_SYSTEM_V3_1.md).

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
