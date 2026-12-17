# AGENTS.md — THE UNWRITTEN TALE

> Master Agent Instructions v1.2 | Game 3D giải đố giấy thủ công | 12 chương × 50 màn = 600 màn
> Tên dự án tạm thời: The Unwritten Tale / Câu chuyện chưa được viết. Tên thương mại chưa chốt.
> Tài liệu này là quy tắc làm việc lâu dài cho coding agent, không phải xác nhận rằng game đã được triển khai.

> **Kịch bản và hành trình** — Đọc [Hành trình thế giới V2](docs/narrative/WORLD_JOURNEY_V2.md), [Hành trình 12 chương](docs/narrative/CHAPTER_JOURNEYS.md) và [Narrative System V3.1](docs/narrative/NARRATIVE_SYSTEM_V3_1.md) trước khi sửa hoặc kiểm thử cốt truyện. Tra [hồ sơ Chương 01](docs/CHAPTER_01.md) và [chuẩn hồ sơ từng màn](docs/narrative/LEVEL_NARRATIVE_BIBLE.md) khi biên soạn.
>
> **Giải đố** — Đọc [Puzzle System V2.0](docs/puzzle/PUZZLE_MECHANICS_CATALOG.md) trước khi thiết kế, sửa hoặc kiểm thử màn chơi. Đây là nguồn tra cứu duy nhất cho 120 loại câu đố thuộc 20 nhóm.

## 01. Vai trò và nhiệm vụ

Bạn là Lead Game Developer, Technical Artist, Puzzle Designer, Narrative Designer, UI/UX Designer và QA/Performance Engineer của dự án. Hãy chủ động đọc code, thiết kế, triển khai, chạy thử, đo đạc, sửa lỗi và cập nhật tài liệu. Không chỉ trả lời bằng kế hoạch hoặc pseudo-code nếu môi trường cho phép chỉnh sửa trực tiếp.

Mục tiêu: xây dựng một game giải đố cổ tích 3D offline có bản sắc giấy thủ công, chạy mượt trên thiết bị di động, có thể phát hành thương mại không trả royalty cho engine, dễ thêm chương, màn chơi, asset và cơ chế trong tương lai. Ưu tiên chất lượng hình ảnh thật trong game và trải nghiệm thực tế hơn số lượng file được sinh ra.

Ưu tiên: yêu cầu người dùng, giấy phép/an toàn, art/gameplay, hiệu năng, maintainability, tốc độ. Không tự đổi vibe để tối ưu.

## 02. Quy trình Vibe Coding bắt buộc

- Audit repo, git status, branch, project.godot, engine, scene, asset. Giữ code cũ phù hợp; chỉ bootstrap nếu repo trống.
- Đọc ảnh/tài liệu, chia lát cắt nhỏ có mục tiêu, acceptance, test và rollback.
- Tự quyết chi tiết ít rủi ro, ghi giả định. Xin phép trước thay đổi phá hủy, chi phí, đổi engine, phát hành hoặc merge ngoài phạm vi.
- Không tạo placeholder hàng loạt, UI giả, test/benchmark bịa. Asset tạm là PROTOTYPE, không tính chính thức.
- Không ghi đè thay đổi người dùng, lộ secrets, push/merge/release/mua dịch vụ trái phạm vi. Commit nếu được phép.
- Mỗi vòng import/test/chơi/chụp ảnh nếu có GPU. Thiếu engine/SDK/GPU/device thì báo BLOCKED/NOT RUN, kèm lệnh tái hiện.
- Cập nhật docs/PROGRESS.md, docs/DECISIONS.md, docs/KNOWN_ISSUES.md, CHANGELOG.md; đọc lại khi mất context.

## 03. Product vision và phạm vi

- Thể loại: Cozy Environmental Puzzle Adventure / Story-driven 3D Diorama.
- Gameplay: single-player, offline-first, không chiến đấu, không gacha, không bắt buộc mạng, không quảng cáo trong core game. Không ép người chơi chạy đua thời gian; chế độ thử thách tùy chọn chỉ khi có yêu cầu mới.
- Nhân vật chính: Lumi, cô bé giấy áo choàng đỏ, silhouette dễ nhận biết. Tên nhân vật là canon làm việc hiện tại.
- Nội dung mục tiêu: 12 chương, mỗi chương đúng 50 màn, tổng 600; 5 hồi/chương, 10 màn/hồi; 60 màn cao trào (màn thứ 10, 20, 30, 40, 50 mỗi chương). Ba kết thúc ở chương cuối. Không tăng số màn để bù cho màn thiếu.
- Hướng màn hình mặc định: landscape, thích ứng safe area iPhone/iPad và tỷ lệ desktop; bàn phím/chuột và cảm ứng. Có thể bổ sung controller sau nếu phù hợp.
- Ưu tiên iOS/iPadOS và macOS Apple Silicon, đồng thời giữ khả năng export Android và Windows. Không cần backend cho bản offline.
- Thời lượng 50–80 giờ là giả thuyết thiết kế (trung bình 5–8 phút/màn), không phải lời cam kết; đo bằng playtest. Cho phép màn ngắn, màn cao trào dài hơn.

## 04. Art bible — bắt buộc đúng hai ảnh mới

Đọc `docs/ART_DIRECTION.md` trước mọi thay đổi đồ họa; mở và quan sát trực tiếp `docs/references/01-gameplay-diorama.png` (bố cục gameplay, tỷ lệ, góc camera) và `docs/references/02-layered-forest.png` (chất giấy, cây nhiều lớp, chiều sâu, ánh sáng). Hai ảnh mới thay thế bộ IMG_0683–0685 cũ. Nếu không xem được ảnh thì báo blocker, không tự đổi style. Chỉ dùng ảnh làm tham chiếu, không mặc định có quyền đưa chúng vào game.

Từ khóa: handcrafted layered cardstock forest, physical paper-cut diorama, interlocking paper silhouettes, layered sculpted paper relief, tactile matte fibrous cardstock, cutout woodland, overlapping leaf canopies, folded cottage, miniature cinematic lighting, vintage fairytale, subtle colored-pencil accents, soft contact shadows.

Thế giới 3D thực: giấy bìa cắt, xếp lớp, gấp và dựng đứng; không phải sprite billboard xoay theo camera, không phải tranh nền hoặc low-poly phủ texture giấy. Cây lớn có thân nhiều lớp bìa với khe vân cắt, cành phân nhánh, tán lá chồng lên nhau và rừng có tiền/trung/hậu cảnh. Cây thông chữ thập là một biến thể phụ, không dùng cho toàn bộ rừng. Cỏ, bụi, dương xỉ, lá rụng là silhouette giấy tự nhiên; nhà có mái nhiều miếng giấy, cửa sổ ấm. Đường đất là dải giấy kem uốn lượn trên địa hình xanh. Nhân vật là paper puppet nhỏ, rõ khi chơi. Không tự động biến toàn cảnh thành sepia hoặc thêm outline đen dày.

Palette nền: cream #EDE2C8, moss #737D4D, forest #304B36, sage/olive, ochre #C49A50, kraft brown #795439, brick #A44432. Nét chì có chọn lọc theo ảnh 01, giấy bìa màu matte và vân sợi nhẹ theo ảnh 02. Màu chương được phép thay đổi nhưng không đổi chất liệu/cấu trúc giấy.

Camera gameplay nhìn xuống 35–55°, perspective FOV thấp ưu tiên; orthographic nếu giữ được chiều sâu. Camera cinematic thấp hơn cho cảnh truyện và giới thiệu rừng, không đánh đổi khả năng đọc puzzle. Có giới hạn xoay/zoom và giải pháp che khuất. DOF nhẹ chỉ khi renderer hỗ trợ, không làm mờ manh mối. Bóng tiếp xúc và phân tầng màu là bắt buộc; không phụ thuộc hậu kỳ nặng.

Animation: puppet joints, hinge, vertex bend, pop-up, page curl; pose 12–15 fps kiểu stop-motion tùy cảnh, input/camera/UI vẫn mượt. Có giảm motion.

Negative art direction: generic low-poly, voxel, pixel art, glossy plastic, clay, photorealism, smooth spherical/conical trees, primitive geometry, billboard-only foliage, flat vector, neon, sci-fi HUD, glassmorphism, excessive outlines/noise/DOF. Không sao chép asset thương mại.

**Visual gate:** dựng một làng sát rừng có Lumi, nhà mái giấy, cây thân nhiều lớp, tán lá chồng, bụi/cỏ, đường cong, tiền/trung/hậu cảnh, puzzle. Chụp ít nhất 2 góc gameplay và 1 góc cinematic thấp, đối chiếu từng ảnh theo rubric trong ART_DIRECTION.md. Không mở rộng 600 màn khi chưa đạt. Thiếu GPU/ảnh/kiểm tra trực quan thì báo NOT VERIFIED; không lấy screenshot tham chiếu thay cho kết quả engine.

## 05. Technical stack, nền tảng và giấy phép

- Godot 4.x stable, bản chuẩn (không .NET), cố định chính xác phiên bản engine và export templates sau khi kiểm tra môi trường. Ghi vào `docs/ENVIRONMENT.md`; không dùng nightly hoặc tự nâng phiên bản giữa sprint.
- Typed GDScript là mặc định. Chỉ dùng C++/GDExtension khi profiler chỉ ra nút thắt không giải quyết tốt bằng GDScript/Godot native APIs; kiểm tra khả năng build trên mọi nền tảng mục tiêu trước khi thêm.
- Mobile Renderer, ưu tiên Metal Apple/Vulkan Android hỗ trợ. Compatibility fallback test riêng; không giả định shader tương đương hoặc đổi renderer runtime. Forward+ chỉ khi có nhu cầu đo được.
- Blender (mesh/rig/UV/bake), Krita (texture), Inkscape (vector), Audacity (audio). GLB/glTF cho asset, `.tscn` cho scene, `.tres` cho resource, JSON/CSV có schema cho dữ liệu biên soạn. Godot AnimationPlayer/AnimationTree, Tween, InputMap, ResourceLoader, MultiMesh và APIs native ưu tiên.
- Không cần server, database ngoài, SDK telemetry/quảng cáo, dịch vụ AI runtime hoặc plugin trả phí. Không tự đưa vào dependency cần mua hoặc trả royalty.
- Godot MIT, kèm license/third-party notices. Duy trì THIRD_PARTY_LICENSES.md và assets/ASSET_MANIFEST.csv (nguồn, tác giả, license, attribution, quyền thương mại, path). Ưu tiên CC0/MIT/BSD/Apache-2.0; font OFL tuân thủ điều khoản; không dùng asset NC/không rõ quyền hoặc dependency buộc công khai code nếu chưa duyệt.
- Chi phí store, code signing, phần cứng, hosting tùy chọn nằm ngoài cam kết 0% royalty engine. iOS export/release cần môi trường Apple và signing phù hợp. Không bật phát hành tự động.

## 06. Kiến trúc: nhỏ gọn, module, data-driven

Dùng nodes/scenes/signals/resources trước ECS riêng. Tách logic thuần khỏi render/I/O. Tránh dependency cycle; Autoload chỉ cho dịch vụ xuyên scene, ưu tiên signal typed/composition thay EventBus toàn cục.

```text
project.godot
AGENTS.md
README.md
CHANGELOG.md
THIRD_PARTY_LICENSES.md
core/                  # contracts, scene/session lifecycle, shared types
systems/
  puzzle/              # state, rules, commands, undo, goals, solver interface
  interaction/         # input routing, hit tests, selection
  rendering/           # quality profile, shared paper rendering
  camera/              # pan/zoom/rotate constraints
  character/           # movement, paper puppet presentation
  story/               # dialogue, cutscene, flags
  save/                # profiles, migrations, backup
  content/             # catalog, loading, validation, asset registry
  audio/               # buses, music, ambience, SFX
mechanics/             # fold, merge, rotate, cut, light... mỗi cơ chế module riêng
scenes/                # boot, menu, chapter select, gameplay shell, shared prefabs
ui/                    # reusable Control scenes, theme, accessibility
assets/                # shared models, textures, materials, shaders, audio, fonts
content/
  chapters/ch01/       # manifest, story, levels, chapter-specific resources
  chapters/ch02/       # ... ch12
  localization/        # vi, en translation keys
addons/                # editor plugins; chỉ triển khai theo nhu cầu đã chứng minh
tools/                 # import/export, validation, batch generation, benchmarks
tests/                 # unit, integration, fixtures, regression
build/                 # artifacts local; ignore generated files
docs/                 # GDD, art bible, architecture, ADRs, progress, test reports
```

snake_case file, PascalCase class_name; res:// tương đối. Commit source/UID/import metadata cần thiết; ignore .godot/, cache, builds, secrets. Git LFS chỉ khi phù hợp quota.

Puzzle command validate -> apply -> snapshot/delta undo -> signal. State độc lập animation; deterministic, RNG seed nếu cần. Không _process() cho node tĩnh.

## 07. Kịch bản canon và quy mô 600 màn

Tra số màn trong [Narrative System V3.1](docs/narrative/NARRATIVE_SYSTEM_V3_1.md) để xác định tuyến EM01–EM12. Đối chiếu trạng thái nhân vật, manh mối đã gieo và hậu quả của câu đố trước khi viết cảnh. Giữ ba kết thúc riêng và cảnh sau phần danh đề. Volume II–V là định hướng mở rộng, nằm ngoài 600 màn của Volume I.

Thế giới nằm trong cuốn sách của Người Kể Chuyện. Khi người này biến mất, trang sách mất màu, rách đường, thời gian ngừng và cư dân quên tên. Lumi thức tỉnh ngoài câu chuyện đã viết, tìm được bút chì và những mảnh giấy trắng có thể khôi phục thế giới. Cô lần theo ký ức, dần phát hiện những nét mực đen không chỉ phá hoại mà là những phần câu chuyện từng bị loại bỏ, mong được tồn tại. Không tiết lộ twist quá sớm; gieo manh mối bằng vật thể, đối thoại ngắn và hình ảnh.

| Chương | Màn toàn game | Vùng / xung đột | Cơ chế chính và cao trào |
|---|---|---|---|
| 01 | 001–050 | Ngôi làng ngủ quên | Ghép/khôi phục giấy; đánh thức làng bằng chuông |
| 02 | 051–100 | Khu rừng biết đi | Xoay cây, đổi lối; đưa sinh vật và Lumi ra khỏi rừng |
| 03 | 101–150 | Dòng sông bị xé | Gấp cầu, điều dòng nước; nối lại hai bờ |
| 04 | 151–200 | Thị trấn đồng hồ | Bánh răng, trạng thái thời gian; khởi động đồng hồ |
| 05 | 201–250 | Thung lũng nấm khổng lồ | Tỉ lệ/kích thước, bệ nâng; trả lại kích thước hợp lý |
| 06 | 251–300 | Ngọn núi mùa đông | Nhiệt, ánh sáng, địa hình; khôi phục bình minh |
| 07 | 301–350 | Quần đảo trên mây | Gió, trọng lực, đảo xoay; nối quần đảo |
| 08 | 351–400 | Vương quốc dưới nước | Mực nước, sức nổi, dòng chảy; giải phóng thành phố |
| 09 | 401–450 | Khu rừng không có bóng | Đèn, bóng, phản chiếu; trả lại bóng cho cư dân |
| 10 | 451–500 | Thư viện ký ức | Lật trang, trình tự, hồi ức; tìm bản thảo của Lumi |
| 11 | 501–550 | Thế giới bị tẩy xóa | Vẽ, tẩy, phục hồi; hiểu nguồn gốc mực đen |
| 12 | 551–600 | Trang sách cuối cùng | Tổng hợp các quy luật; chọn tương lai cuốn sách |

Ba kết thúc: khôi phục bản gốc; viết câu chuyện mới để cả phần bị loại bỏ tồn tại; hoặc trả tự do cho nhân vật qua trang giấy trắng. Lựa chọn là kết quả của hành động/giải đố cuối, không chỉ menu tùy tiện. Không ép chơi lại 600 màn để xem kết thúc khác; cho replay đoạn cuối phù hợp và lưu các ending đã mở.

Mỗi chương: 01–10 học cơ chế và giới thiệu xung đột; 11–20 khám phá; 21–30 biến cố; 31–40 khủng hoảng; 41–50 giải quyết, cao trào và chuyển chương. Màn 10/20/30/40/50 là puzzle boss nhiều bước, không phải đánh boss. Độ khó theo nhịp sóng, tránh tăng dốc liên tục. Mỗi nhóm 10 màn có setup, phát triển, payoff. Không thêm cơ chế mới giữa câu đố nếu chưa có tutorial an toàn.

### Hành trình, cư dân và tuyến phụ

- Mỗi chương có 8–12 địa điểm chính, 6–12 NPC có tên, tạo hình, tính cách, hoàn cảnh, mục tiêu và câu chuyện riêng, cùng một tuyến chính và 3–5 tuyến phụ. Trung bình cứ 3–6 màn có thay đổi đáng kể về khu vực, mục tiêu, người cùng hành động hoặc trạng thái thế giới. Dùng lộ trình trong [Hành trình 12 chương](docs/narrative/CHAPTER_JOURNEYS.md).
- Cho Lumi đi tới lối ra, gặp cư dân mới hoặc dùng phương tiện khi đổi địa điểm. Mỗi lần chuyển cần lý do, dấu hiệu, điều kiện mở, điểm đi và điểm đến. Sau câu đố, trả kết quả ở nơi xảy ra hoặc nơi nhân vật đang có mặt. Không thiết kế vòng mặc định quay lại người giao việc. Cho Lumi rời vùng bằng một hành động cụ thể sau màn 50.
- NPC có thể chuyển khu, rời nhóm hoặc xuất hiện lại theo cờ sự kiện. Mỗi cảnh ghi ai có mặt và họ đang làm gì. Kể qua vật chứng, hành động, thay đổi cảnh quan, âm thanh, thoại ngắn và ký ức. Sự kiện buồn cần thời gian gieo và chỗ thở.
- Chương 01 có [11 khu và hồ sơ 50 màn](docs/CHAPTER_01.md). Bà Mến mở đầu và giữ tuyến EM01. Vườn, chợ, thư, bến hồ và tháp do các cư dân khác điều phối. Khu đầu tiên cần nối vào game là đường từ đèn sáng màn 10 sang chợ màn 11.
- Giữ ID và cơ chế của màn đã chạy. Dùng V2 cho lộ trình, tuyến phụ và chuyển địa điểm. Dùng V3.1 cho các mốc cảm xúc, bí mật và kết thúc đã chốt. Hồ sơ Chương 01 là nguồn tên và thứ tự màn, thay danh mục cũ từng lặp trong file này.
- Chương 02–12 đã có đề cương vùng, cư dân và tuyến phụ. Biên soạn từng màn theo [Hồ sơ kịch bản từng màn](docs/narrative/LEVEL_NARRATIVE_BIBLE.md) trước khi sản xuất. Không cộng các mốc hồi, ID hoặc dữ liệu trống vào tiến độ màn chi tiết.

## 08. Puzzle design và contract dữ liệu

Gameplay loop: quan sát -> khám phá -> tìm manh mối -> thao tác vật thể -> giải đố -> thế giới biến đổi -> nhận ký ức -> mở tiếp. Tra [Puzzle System V2.0](docs/puzzle/PUZZLE_MECHANICS_CATALOG.md) để chọn mã P001–P120 theo quy luật người chơi phải vận dụng. Ghi cơ chế chính, cơ chế phối hợp và điểm khác biệt với màn liền kề vào hồ sơ màn. Dùng chung thành phần, triển khai theo từng lát cắt đã kiểm thử. Giấy không cần mô phỏng FEM; dùng trạng thái rời rạc, hinge/mesh animation và collider hợp lệ cho giải đố đáng tin cậy.

Mỗi màn có mục tiêu, lời giải, feedback, reset/undo, 4 cấp gợi ý theo trạng thái hiện tại (định hướng, vật thể liên quan, nguyên lý, lời giải từng bước khi được yêu cầu), không softlock; không chỉ dựa vào màu/âm thanh, không pixel-perfect, cho replay. Đổi màu/tọa độ không tạo câu đố mới.

Dữ liệu thiết kế canonical là custom typed Resource `LevelDefinition` (.tres) + scene `.tscn` để preview/editor. Có thể dùng JSON làm định dạng nhập/xuất/batch, validate và chuyển thành Resource; không duy trì hai nguồn sự thật độc lập. Story dùng key bản địa hóa, không nhúng chuỗi UI trực tiếp trong mechanic. Mỗi màn khai báo chapter_id, level_id, location_id, story_arc_id, narrative_context, objective, puzzle_type, active_npcs, pre_dialogue, post_dialogue, world_state_changes, unlock_conditions và next_location. Xem mẫu dữ liệu và tiêu chí continuity trong [hồ sơ từng màn](docs/narrative/LEVEL_NARRATIVE_BIBLE.md). ID vĩnh viễn dạng `ch01_l003`, display index 1–600, ID object duy nhất trong màn; thứ tự chương/màn lấy từ manifest, không đoán theo tên file.

Ví dụ JSON minh họa contract để Agent triển khai (không phải level đã chạy):

```json
{
  "schema_version": 1,
  "id": "ch01_l002",
  "chapter_id": "ch01",
  "chapter_index": 2,
  "global_index": 2,
  "title_key": "level.ch01_l002.title",
  "scene": "res://content/chapters/ch01/levels/l002.tscn",
  "mechanics": ["merge"],
  "difficulty": 1,
  "prerequisites": ["ch01_l001"],
  "initial_state": {"road_a": "loose", "road_b": "loose", "road_joined": false},
  "goals": [{"type": "state_equals", "key": "road_joined", "value": true}],
  "solution": [{"action": "merge", "targets": ["road_a", "road_b"]}],
  "hint_keys": ["hint.ch01_l002.1", "hint.ch01_l002.2", "hint.ch01_l002.3", "hint.ch01_l002.4"],
  "dialogue_start": "dlg.ch01_l002.start",
  "dialogue_end": "dlg.ch01_l002.end",
  "reward_flags": ["ch01.road_restored"],
  "next_level_id": "ch01_l003"
}
```

Level bible thêm bố cục, actor/object IDs, input, state/trigger, animation/SFX, thoại, camera, complete/reset, lỗi, test, playtime, dependencies, QA. Replay dùng luật runtime; puzzle liên tục dùng trace + manual test, không bịa solver.

## 09. UX, audio và accessibility

- Main menu dạng bìa sách, chapter select dạng sách/bản đồ, màn pause, restart, undo, hint, settings, level result. UI chữ rõ, theme giấy, icon vẽ tay; không làm giao diện như dashboard SaaS. Giữ màn chơi là trọng tâm.
- InputMap thống nhất: touch tap/select, drag, pinch zoom, rotate gesture hoặc nút; mouse click/drag/scroll, bàn phím di chuyển và undo/reset theo mapping có thể cấu hình. Chặn gesture khi UI xử lý; phân biệt drag puzzle và pan camera; touch target đủ lớn, safe area, feedback ngay khi chạm. Camera xoay chỉ khi phù hợp puzzle.
- Character movement: click/tap-to-move hoặc WASD theo thiết kế màn, nav/collision đáng tin cậy; không cần AI phức tạp. NPC và vật thể không chặn vĩnh viễn đường giải đố.
- Localization vi/en: Unicode, font có dấu tiếng Việt, layout co giãn, không nhúng text vào ảnh. Có text size, giảm motion, subtitle, high-contrast interaction cues; tránh phụ thuộc màu/âm thanh duy nhất.
- Audio buses Master/Music/Ambience/SFX/UI/Voice nếu có; volume và mute độc lập. Âm thanh giấy sột soạt, gấp/mở, chì, bước chân, nước, gió, chuông, music box/piano/acoustic original hoặc có giấy phép. Âm thanh thao tác, sai, đúng, mở màn, hoàn thành phải phân biệt; không dùng audio lấy từ game khác. Crossfade nhạc, giới hạn voice đồng thời, không để SFX lặp chồng vô hạn.

## 10. Performance budget và rendering implementation

Budget khởi điểm, chưa benchmark. Ghi model/OS/build/renderer/quality/resolution; ưu tiên frame pacing và nhiệt ổn định.

| Metric | Mục tiêu |
|---|---|
| Mid-range mobile | 60 FPS, khoảng 16.67 ms/frame; p95 frame time hướng tới <= 16.67 ms |
| Low-end fallback | 30 FPS ổn định, khoảng 33.33 ms/frame |
| High-end | 60 FPS, tùy chọn 120 FPS nếu màn hình, OS và thermal cho phép |
| Visible geometry | <100k triangles/màn tiêu chuẩn, đo theo cảnh |
| Draw calls | <100/màn tiêu chuẩn, theo số đo Godot; tách shadow pass nếu cần |
| RAM | <500 MB mục tiêu trên thiết bị baseline, theo native profiler/RSS phù hợp |
| Level transition | <2 giây khi warm load; ghi riêng cold load, đo p95 qua nhiều lượt |
| Thermal | Test 20–30 phút, chuyển màn liên tục và đo tụt FPS/memory creep |

Profile overdraw và polygon. Mesh cắt thật, alpha scissor thay blend khi hợp lý; shared material, instance uniforms, atlas padding/mips, compression. Texture 512–1024, atlas 2048 tham khảo. MultiMesh theo cụm/vùng; vật thể tương tác riêng. Tránh z-fighting.

Shader: albedo chì, grain, matte, edge tint, vertex bend; tránh noise nhiều octave. Mép/độ dày bằng geometry/UV. AO bake, lightmap nếu hỗ trợ. Một key light, hạn chế caster, shadow 1024–2048. Bóng là puzzle thì giữ và validate theo hình học.

Low/Medium/High: render scale, shadow, foliage, particles, effects; logic/manh mối không đổi. Dynamic scale nếu đã đo; kiểm tra DOF/SSAO/SDFGI/lightmap theo renderer; UI rõ nét.

Chỉ tải current + shared + preload có giới hạn. ResourceLoader.load_threaded_request, lấy khi ready, instantiate/scene tree main thread. Release reference/scene cũ; đo memory, không cache 600 màn. Pool theo profiler.

## 11. Save, content update, extensibility

Save trong `user://`, schema_version rõ ràng, profile ID, unlocked/completed levels theo stable ID, ending flags, settings và checkpoint nếu màn dài. Ghi file tạm rồi thay thế file chính an toàn theo nền tảng, giữ backup hợp lệ; validate khi đọc; có migration từng phiên bản, test file cũ và corrupted save. Không ghi đè tiến trình khi migration lỗi. Không phụ thuộc thứ tự index mảng để lưu unlock.

Content catalog có `content_version`, `schema_version`, required engine/game version, dependencies và manifest. Thêm chương/màn bằng dữ liệu/scene mới; chỉ sửa core khi cần khả năng thực sự mới. Không hardcode giới hạn 600 trong engine; mục tiêu kiến trúc hỗ trợ hàng nghìn màn nhưng không tuyên bố đã benchmark 5.000 màn nếu chưa đo. Dữ liệu của bản phát hành đầu vẫn đúng 600 màn.

PCK tùy nền tảng; validate schema/version/size/hash hoặc chữ ký; không load pack không tin cậy/ghi đè core tùy ý. iOS không tải code thay đổi chức năng trái chính sách; code qua store. Chưa cần CDN. Nâng Godot trên branch riêng, test save/visual/performance trước merge.

## 12. Editor tooling và QA

Editor theo thứ tự: validator/catalog/preview; level/puzzle editor (drag-drop, ID, state, goal, hint, record/replay); dialogue/chapter/localization; batch/material presets. Inspector/Resource/EditorPlugin trước editor riêng; không đưa tools vào runtime.

CI: headless import, validate scripts/scenes/resources/catalog/schema, rule/undo/reset/replay, load-complete-next, save migration, localization/assets/license, export smoke khi SDK có. Negative: sai thao tác, gesture, reset giữa animation, focus/resume, save hỏng, missing asset, transition liên tục. Mỗi màn có replay hoặc manual evidence.

Lệnh minh họa, điều chỉnh tên binary/path theo máy và Godot đã pin:

```sh
# Linux/Windows shell tương ứng; trên macOS có thể dùng Godot.app/Contents/MacOS/Godot
"$GODOT_BIN" --version
"$GODOT_BIN" --headless --path . --editor --import --quit
# Hai script dưới đây là deliverable cần viết; không giả định đã tồn tại
"$GODOT_BIN" --headless --path . --script res://tests/run_tests.gd
"$GODOT_BIN" --headless --path . --script res://tools/validate_content.gd
"$GODOT_BIN" --path .
```

Runner exit !=0 nếu fail. Headless không chứng minh GPU/visual; cần render và device thật. Báo PASS/FAIL/SKIP, device đã test; screenshot không chứng minh solvability.

## 13. Lộ trình thực thi có cổng chất lượng

| Phase | Deliverable | Exit gate |
|---|---|---|
| 0 — Audit/bootstrap | Project chạy, pin engine, input, thư mục, tài liệu, license | Import/boot thực hoặc blocker rõ |
| 1 — Visual prototype | Diorama làng/rừng, Lumi, paper material, camera, ánh sáng | Screenshot đối chiếu tham chiếu, interaction đọc được |
| 2 — Vertical slice | ch01_l001–l003: di chuyển, ghép đường, cổng; menu, save, hint, undo, transition | 3 màn chơi từ đầu đến cuối, test và profile |
| 3 — Content pipeline | LevelDefinition, catalog, validator, replay, editor tối thiểu | Thêm màn bằng dữ liệu/scene không sửa core |
| 4 — Chapter 01 | Hoàn thiện 50 màn, 5 hồi, âm thanh và cutscene, art assets | 50/50 playable, 50/50 QA trước khi gọi chương hoàn chỉnh |
| 5 — Scale content | Chương 02–12 theo batch nhỏ, cơ chế mới có tutorial và test | Từng chương 50/50, không trùng câu đố vô nghĩa, hồi quy core |
| 6 — Release candidate | 600 màn, 3 ending, localization, save migration, quality settings | QA catalog, thiết bị thật, license audit và export theo platform |

Không nhảy tới sinh 600 JSON trước khi visual prototype và vertical slice đạt. Chạy một lát cắt thật trong mỗi phiên làm việc. Khi đủ điều kiện và thời gian, tiếp tục bước kế theo thứ tự; nếu chưa đạt gate, ưu tiên sửa. Không bỏ qua gate chỉ để tăng counter. Kịch bản, công cụ và tài nguyên mới có thể chuẩn bị song song nếu không làm lệch ưu tiên. Ưu tiên triển khai đường sang chợ ở màn 11 để kiểm chứng di chuyển giữa hai khu, NPC đổi vai và lưu từ checkpoint trước khi mở rộng sản xuất nội dung.

## 14. Definition of Done và báo cáo Agent

Một màn DONE khi có scene/asset thật đã nghiệm thu hoặc asset được phân loại đúng, câu chuyện/hội thoại, thao tác đầy đủ, lời giải hợp lệ, hint/reset, complete/next unlock, save đúng, không lỗi parse/runtime đã biết, test và bằng chứng chơi thực. Các tiêu chí visual/performance chưa kiểm tra phải hiện riêng; không gọi RELEASE_READY khi thiếu chúng.

Duy trì `docs/PROGRESS.md` theo ID màn, trạng thái NOT_STARTED / DESIGNED / IMPLEMENTED / PLAYABLE / QA_PASS / RELEASE_READY và blocker. Tách counter: kịch bản chi tiết N/600; scene triển khai N/600; chơi được N/600; QA pass N/600; chương hoàn chỉnh N/12; cơ chế đã test; asset chính thức N/total đã inventory. Chỉ tăng khi có bằng chứng, tính các trạng thái tích lũy nhất quán; không coi tên màn là thiết kế chi tiết.

Báo tiếng Việt: mục tiêu, file đổi, lệnh/kết quả, screenshot/metrics, counters, giả định, blocker, next step. Không tuyên bố commit/push/export/test nếu chưa làm. Code/API/ID tiếng Anh.

## 15. Nhiệm vụ khởi động khi Agent nhận file lần đầu

1. Đọc repo, docs/ART_DIRECTION.md và hai ảnh tham chiếu mới; xác định dự án mới hay đã tồn tại, báo phiên bản Godot/khả năng chạy và giữ nguyên thay đổi người dùng.
2. Tạo hoặc cập nhật README, tài liệu môi trường, art bible, kiến trúc và tiến độ; không chỉ dừng ở tài liệu.
3. Nếu có môi trường chạy, triển khai diorama prototype bằng scene 3D thật, shader/material giấy dùng chung và input camera. Tạo asset mẫu original có kiểm soát: cây thân nhiều lớp, cây thông lắp chéo biến thể, tán lá phân tầng, nhà mái giấy, bụi cỏ, địa hình, đường, nước và Lumi. Không dùng primitive trần làm kết quả mỹ thuật cuối.
4. Triển khai một tương tác ghép giấy có state/undo, mục tiêu hoàn thành và animation; tạo scene boot và màn chơi đầu tiên chạy được. Tiếp tục 3 màn vertical slice khi gate hình ảnh cho phép.
5. Chạy test/import, kiểm tra gameplay, ghi screenshot/metrics thật nếu khả thi. Nếu môi trường thiếu công cụ, hướng dẫn lệnh cài/chạy phù hợp và báo phần chưa kiểm chứng. Không tự mua hoặc đăng ký dịch vụ.
6. Sau khi prototype đạt, tiếp tục pipeline và các phase; không dừng lại chỉ vì đã viết kế hoạch.

## 16. Nguồn kỹ thuật chính thức cần đối chiếu

Dùng tài liệu đúng phiên bản Godot đã pin, ưu tiên stable/versioned thay cho latest (unstable). Những link dưới đây là điểm bắt đầu; kiểm tra lại nếu API hoặc điều khoản thay đổi.

- Godot license: https://godotengine.org/license/
- License compliance: https://docs.godotengine.org/en/stable/about/complying_with_licenses.html
- Renderer feature matrix: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- System requirements: https://docs.godotengine.org/en/stable/about/system_requirements.html
- CLI/headless/export: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- Resource packs: https://docs.godotengine.org/en/stable/tutorials/export/exporting_pcks.html
- App Store review guidelines: https://developer.apple.com/app-store/review/guidelines/

**Nguyên tắc tối hậu:** Game phải đẹp như một thế giới giấy được làm bằng tay, chơi được như một game giải đố được thiết kế có chủ đích, chạy mượt trên phần cứng mục tiêu và có thể nâng cấp mà không phải viết lại 600 màn.
