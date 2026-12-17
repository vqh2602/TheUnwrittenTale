# The Unwritten Tale

> Game giải đố phiêu lưu 3D phong cách **giấy thủ công (handcrafted paper-cut diorama)** · 12 chương × 50 màn = 600 màn · Offline-first · Godot 4.8 stable.

---

## Tổng quan

**The Unwritten Tale** (*Câu chuyện chưa được viết*) đưa người chơi theo chân **Lumi** — cô bé giấy khoác áo choàng đỏ — bước vào cuốn sách bị bỏ dở của Người Kể Chuyện để khôi phục màu sắc, ký ức và những trang giấy bị xé rách.

- **Thể loại:** Cozy Environmental Puzzle Adventure / Story-driven 3D Diorama.
- **Trải nghiệm:** Single-player, offline-first, không chiến đấu, không gacha, không quảng cáo, không ép thời gian.
- **Quy mô mục tiêu:** 12 chương × 50 màn (600 màn), 60 màn cao trào, 3 kết thúc ở chương cuối.
- **Công nghệ:** Godot 4.8 stable (Standard, Typed GDScript, Mobile Renderer — ưu tiên Metal/Vulkan).

---

## Trạng thái hiện tại (Prototype Chương I)

Bản thử hiện có **5/600 màn chơi được** thuộc Chương I (`Ngôi làng ngủ quên`) trên cùng một cảnh làng giấy thủ công:

1. `ch01_l001` — **Cô bé giấy:** Đổi chỗ 6 mảnh để khôi phục chân dung.
2. `ch01_l002` — **Lối đi đầu tiên:** Thắp sáng 6 đèn liên kết bằng cách đảo trạng thái đèn kề nhau.
3. `ch01_l003` — **Cánh cổng gãy:** Suy luận thứ tự 4 con dấu từ 2 manh mối để vào làng.
4. `ch01_l004` — **Người hàng xóm.** Đọc lời kể và đối chiếu đồ trong ba túi áo.
5. `ch01_l005` — **Khu vườn lộn xộn.** Xếp và xoay chậu để ghép bóng lá.

Tiến độ lưu tự động tại `user://village_v1.json` (có bản sao dự phòng). Chơi lại không làm khóa màn đã mở.

---

## Cách chạy & Điều khiển

1. Mở [project.godot](project.godot) bằng **Godot 4.8 stable** và nhấn **F5**.
2. Lần đầu mở game: đọc lời dẫn và chọn **Bắt đầu** (hoặc nhấn `Enter`). Các lần sau game tự mở đoạn đường tiếp theo chưa hoàn thành.
3. Điều khiển:
   - **Chuột / Chạm:** Bấm vào ngôi sao, mảnh giấy, cánh cổng, mảnh tranh, đèn, con dấu, người hàng xóm hoặc giá áo để tương tác.
   - **Bàn phím:** `Enter` (hành động chính), `1–6` (chọn ô/đèn/dấu trong câu đố), `Esc` (hoàn tác), `R` (làm lại), `H` (xem lần lượt 4 cấp gợi ý), `M` (mở/đóng Nhật ký), `→` (đổi góc nhìn).
   - **Nhật ký:** Vuốt ngang, bấm **Chương trước / Chương sau** hoặc dùng `←` `→` để lật chương (Chương II–XII hiện chỉ có lời dẫn).

---

## Kiểm thử tự động

Chạy từ thư mục gốc chứa `project.godot` (macOS):

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --import
"$GODOT" --headless --script tests/memory_rules.gd
"$GODOT" --headless --script tests/story_flow.gd
"$GODOT" --headless --script tests/prototype.gd
```

Xem thêm chi tiết môi trường và lệnh xuất video/ảnh kiểm duyệt tại [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md).

---

## Tài liệu dự án

- **Quy tắc làm việc & Phạm vi:** [AGENTS.md](AGENTS.md)
- **Kiến trúc hệ thống:** [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- **Định hướng mỹ thuật (Art Bible):** [docs/ART_DIRECTION.md](docs/ART_DIRECTION.md)
- **Hệ thống kịch bản (600 màn):** [docs/narrative/NARRATIVE_SYSTEM_V3_1.md](docs/narrative/NARRATIVE_SYSTEM_V3_1.md)
- **Danh mục cơ chế giải đố (P001–P120):** [docs/puzzle/PUZZLE_MECHANICS_CATALOG.md](docs/puzzle/PUZZLE_MECHANICS_CATALOG.md)
- **Đề cương 50 màn Chương I:** [docs/CHAPTER_01.md](docs/CHAPTER_01.md)
- **Tiến độ, Quyết định & Hạn chế:** [docs/PROGRESS.md](docs/PROGRESS.md) · [docs/DECISIONS.md](docs/DECISIONS.md) · [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md)
