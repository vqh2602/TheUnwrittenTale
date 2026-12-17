# Tiến độ 17/12/2026

[Đề cương chương 1](CHAPTER_01.md) gồm 50 màn. Bản thử giai đoạn 2 có mười màn chơi chung một cảnh làng. Chưa nghiệm thu phát hành. Kịch bản thử nghiệm 10/600, màn đã triển khai 10/600, màn chơi được 10/600, QA đầy đủ 0/600, chương hoàn chỉnh 0/12. Asset chính thức 0/39 mục kiểm kê theo nhóm.

| ID | Trạng thái | Luật và bằng chứng |
|---|---|---|
| ch01_l001 | PLAYABLE | [Cô bé giấy](screenshots/ch01_l001/puzzle.png) · Đổi chỗ sáu mảnh để [khôi phục chân dung](screenshots/ch01_l001/restored.png) |
| ch01_l002 | PLAYABLE | [Lối đi đầu tiên](screenshots/ch01_l002/puzzle.png) · Đảo trạng thái đèn kề nhau để thắp sáng cả sáu đèn |
| ch01_l003 | PLAYABLE | [Cánh cổng gãy](screenshots/ch01_l003/puzzle.png) · Suy ra thứ tự bốn con dấu từ hai manh mối để [vào làng](screenshots/ch01_l003/arrival.png) |
| ch01_l004 | PLAYABLE | [Người hàng xóm](screenshots/ch01_l004/porch.png) · Đối chiếu đồ trong túi áo với lời kể để [tìm tạp dề](screenshots/ch01_l004/puzzle.png) |
| ch01_l005 | PLAYABLE | [Khu vườn lộn xộn](screenshots/ch01_l005/garden.png) · Đổi chỗ và xoay lá để ghép bóng thành giọt nước |
| ch01_l006 | PLAYABLE | [Chiếc giếng cạn](screenshots/ch01_l006/well.png) · Đong 4 cốc bằng hai bình để nâng phao |
| ch01_l007 | PLAYABLE | [Những bông hoa trắng](screenshots/ch01_l007/bed.png) · Dùng số nụ theo hàng và cột để gieo dấu chân mèo |
| ch01_l008 | PLAYABLE | [Mái nhà bị thủng](screenshots/ch01_l008/puzzle.png) · Lật và ghép ngói giấy theo mép và vân |
| ch01_l009 | PLAYABLE | [Chú mèo đi lạc](screenshots/ch01_l009/tracks.png) · Đọc dấu móng và vệt len qua ba chỗ rẽ |
| ch01_l010 | PLAYABLE | [Ngôi nhà thức tỉnh](screenshots/ch01_l010/house.png) · Đọc vòng cổ và bóng lá để sắp bốn đèn |

Game mở [đoạn đường tiếp theo](screenshots/resume.png) từ tiến độ đã lưu. [Nhật ký](screenshots/journal.png) cho đọc ký ức của mười màn đã triển khai. Kiểm thử tải lại sau từng màn và sau khi chọn chơi lại đã qua trên headless. tests/prototype.gd kiểm tra khóa màn, bốn cấp gợi ý màn 01, bấm vật thể, sai thứ tự con dấu, hoàn tác cả khi đang qua cầu, làm lại và phục hồi từ bản sao. Đây là kiểm thử tự động, chưa có playtest độc lập.

## So sánh mỹ thuật

Giữ [ảnh cũ](screenshots/baseline/gameplay-wide.png) để đối chiếu. PASS dưới đây là tự đánh giá bản thử.

| Tiêu chí | Kết quả | Bằng chứng |
|---|---|---|
| Hình khối giấy | PASS | [Góc xoay](screenshots/gameplay-rotated.png) thấy mép cầu, mái và từng lớp thân |
| Cây | PASS | [Góc rộng](screenshots/gameplay-wide.png) có rễ xòe, vân theo thân cong và mắt gỗ trên cây bên phải |
| Chất liệu | PASS | Bề mặt mờ, hạt giấy nhẹ trên tán lá |
| Chiều sâu | PASS | Bóng dưới gốc, bụi và chân nhà, cây dịch tương đối theo camera, lớp sương xa |
| Gameplay | PASS | Nhìn rõ Lumi và mảnh đường ở hai góc cao. Góc rộng còn che một phần mái đỏ |
| Cinematic | PASS | [Góc thấp](screenshots/forest-cinematic.png) có cành lá đóng khung, lối đi giữa hai nhà, rừng phía sau. Lá vẫn ít chi tiết hơn ảnh 02 |
| Tương tác | PASS | Bấm vật thể ở góc mặc định và hoàn thành cả ba màn trong test |
| Hiệu năng | NOT VERIFIED | Apple M1 Pro, Metal Mobile 1280 × 720, mesh cảnh tĩnh 43.773 tam giác, 15–71 draw call ở các khung chụp. Chưa đo p95, bộ nhớ, nhiệt hoặc thiết bị di động |

Tiếp theo cần playtest điều khiển, kiểm tra thiết bị thật và chuyển định nghĩa màn sang Resource trước khi mở rộng.

## Điều khiển trong màn chơi

Godot 4.8, Apple M1 Pro, Metal Mobile. tests/prototype.gd PASS cả ba màn bằng chuột, gồm đổi góc, ẩn thoại, mở và đóng trang, gợi ý, hoàn tác, làm lại và chuyển màn. 15–89 draw calls tại các khung chụp. [Màn đầu](screenshots/hud/first-step.png) và [gợi ý dài](screenshots/hud/portrait-hint.png) giữ trống vùng thao tác. [Góc rộng](screenshots/hud/gameplay-wide.png), [góc xoay](screenshots/hud/gameplay-rotated.png) và [góc thấp](screenshots/hud/forest-cinematic.png) đều thấy rõ Lumi và cầu. Giữ nguyên đánh giá mỹ thuật và số màn.

## Mở đầu và âm thanh

[Ảnh mở sách](screenshots/opening.png) từ Godot 4.8 Mobile Metal, Apple M1 Pro, 47 draw calls ở khung hình này. Kiểm thử headless `tests/prototype.gd` qua màn tải, xác nhận nút khóa im lặng, chọn màn phát tiếng và hoàn thành ba màn. Chưa đánh giá cảm nhận âm thanh trên thiết bị.

## Lời dẫn và nhật ký chương

[Lời dẫn lần đầu](screenshots/prologue.png) giới thiệu Người Kể Chuyện, ngôi làng và mảnh áo đỏ. [Trang Chương II](screenshots/chapter-two.png) minh họa cách đọc trước. Ba màn chơi được vẫn thuộc Chương I. Chạy `Godot --headless --script tests/story_flow.gd` để kiểm tra lần mở thứ hai, vuốt trang, giới hạn 12 chương và hồ sơ cũ.

## ch01_l001 · Bản được duyệt ngày 17/12/2026

- [Bờ suối](screenshots/ch01_l001/bank.png), [góc xoay](screenshots/ch01_l001/view1.png) và [góc thấp](screenshots/ch01_l001/view2.png) đạt tự kiểm tra bố cục. Thấy chim, Lumi, sao và các lớp cây ở cả ba góc. Tán lá vẫn đơn giản hơn ảnh rừng tham chiếu.
- [Chạm chim](screenshots/ch01_l001/bird.png) hoặc mở tranh trực tiếp. Đổi ô 1–2, 2–4, 3–6, 4–5 từ trạng thái đầu. Gợi ý cuối tính lại theo từng lượt. [Lật tranh](screenshots/ch01_l001/name.png) rồi [nhớ tên](screenshots/ch01_l001/ending.png). Chưa đo thời lượng chơi độc lập.
- Godot 4.8 Mobile Metal trên M1 Pro, 1280×720. Ghi 566 khung hình ở 30 fps cố định. 62 draw calls ở bờ suối, 81 khi ghép và 88 ở mặt sau. GPU trung bình 3,42 ms trong lần quay. Chưa đo p95 hoặc nhiệt trên thiết bị di động.
- Headless kiểm tra 720 hoán vị, hoàn tác khi đang lật, lưu và chuyển màn. Tạo lại âm thanh bằng `python3 -B tools/portrait_audio.py`. Ghi lại bản duyệt với hồ sơ tạm riêng bằng lệnh sau.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1280x720 --write-movie /tmp/tale-portrait.avi --fixed-fps 30 --script tests/portrait_review.gd
```

## ch01_l002 · Bản được duyệt ngày 17/12/2026

- [Bờ suối](screenshots/ch01_l002/bank.png), [góc xoay](screenshots/ch01_l002/view1.png) và [góc thấp](screenshots/ch01_l002/view2.png) cho thấy Lumi và chim giấy. Phản chiếu dễ đọc hơn từ góc gameplay cao.
- [Câu đố sáu đèn](screenshots/ch01_l002/puzzle.png), [mũi chỉ đầu tiên](screenshots/ch01_l002/stitches.png) và [Lumi sang bờ bên kia](screenshots/ch01_l002/ending.png). Lời giải từ đầu là 2, 4, 5. Bốn cấp gợi ý, cấp cuối tính lại theo trạng thái hiện tại.
- Headless PASS cả 64 trạng thái gợi ý, hoàn tác giữa cảnh qua cầu, lưu và mở màn 03. Godot 4.8 Mobile Metal, M1 Pro, 1280×720. Bản quay có 54 draw calls ở bờ suối, 95 khi ghép đèn và 75 ở cảnh kết. Chưa thử hiệu năng và trộn âm trên điện thoại.

## ch01_l003 · Bản chờ duyệt ngày 17/12/2026

- [Cổng gãy](screenshots/ch01_l003/gate.png), [góc xoay](screenshots/ch01_l003/view1.png) và [góc thấp](screenshots/ch01_l003/view2.png). Ổ dấu có bốn vết dập xuất hiện theo số dấu đã đặt.
- [Hai lời hẹn](screenshots/ch01_l003/puzzle.png) dẫn đến một thứ tự duy nhất. [Thứ tự sai](screenshots/ch01_l003/wrong_order.png) có phản hồi bằng chữ và âm thanh. Người chơi có thể rút dấu, hoàn tác, làm lại hoặc xem bốn cấp gợi ý.
- [Hai cánh được dựng lại](screenshots/ch01_l003/opening.png) rồi xoay mở. [Người lạ](screenshots/ch01_l003/arrival.png) gọi đúng tên Lumi. Có tiếng dập dấu, báo sai, bật chốt và bản lề giấy. Lời thoại hiển thị bằng chữ.
- Kiểm thử sai thứ tự, lấy gợi ý từ trạng thái sai, hoàn tác khi đang mở cổng, lưu xong và tải lại có NPC. Bản quay dùng Godot 4.8 Mobile Metal trên M1 Pro ở 1280×720. Chưa thử trên điện thoại.

## Chuyển động gió trong cảnh làng

- [Góc rộng](screenshots/wind/wide.png), [góc xoay](screenshots/wind/rotated.png), [góc thấp trước cơn gió](screenshots/wind/before.png) và [lá bay qua đường](screenshots/wind/gust.png). Cảnh làng của cả ba màn dùng chung hiệu ứng.
- Godot 4.8 Mobile Metal, M1 Pro, 1280×720. Góc thấp có 62 draw calls trước cơn gió và 63 khi lá bay. Kiểm tra một cơn gió tự chạy, thu hồi lá khi cơn kết thúc và hoãn cơn mới trong trang ghép tranh. Bộ kiểm thử ba màn vẫn PASS.

## ch01_l004 · Bản được duyệt

- [Hiên nhà](screenshots/ch01_l004/porch.png), [góc xoay](screenshots/ch01_l004/view1.png) và [góc thấp](screenshots/ch01_l004/view2.png). Bàn trà có hai tách và một ghế trống. Chạm người hàng xóm để nghe câu dẫn bằng chữ.
- [Đối chiếu túi áo](screenshots/ch01_l004/puzzle.png). Đáp án là áo khoác → người giao thư, tạp dề → người làm vườn, áo gile → thợ bánh. Có bốn cấp gợi ý, [phản hồi khi ghép sai](screenshots/ch01_l004/wrong_match.png), hoàn tác và làm lại.
- [Trả tạp dề và tìm thấy gói hạt](screenshots/ch01_l004/ending.png). Lưu sau khi hiệu ứng hoàn tất. Tiến độ cũ có ba màn hoàn thành tự mở màn 04.
- Godot 4.8 Metal Mobile, M1 Pro, 1280×720. 64 draw calls ở hiên nhà và 95 khi mở câu đố, 115 tại khung báo ghép sai. Đã thử với chuột của kịch bản kiểm thử, chưa thử trên điện thoại.

## ch01_l005 · Bản được duyệt

- [Khu vườn](screenshots/ch01_l005/garden.png), [góc xoay](screenshots/ch01_l005/view1.png), [góc thấp](screenshots/ch01_l005/view2.png), [bảng xếp chậu](screenshots/ch01_l005/puzzle.png) và [giọt nước](screenshots/ch01_l005/drop.png).
- Đổi chậu 1 với 2, rồi 2 với 3. Xoay lá ở chậu 1 và 3. Bốn cấp gợi ý hỗ trợ xem lại, hoàn tác và làm lại.
- Đã kiểm tra cả thao tác, hoàn tác trong cảnh hiện giọt nước và lưu tiến độ. Quay trực tiếp bằng Godot 4.8 Mobile Metal trên M1 Pro, 1280×720. Chưa thử trên điện thoại.

## ch01_l006 · Bản được duyệt

- [Giếng cạn](screenshots/ch01_l006/well.png), [góc xoay](screenshots/ch01_l006/view1.png), [góc thấp](screenshots/ch01_l006/view2.png), [bảng đong nước](screenshots/ch01_l006/measure.png) và [gói hạt mắc dưới gàu](screenshots/ch01_l006/reward.png).
- Lời giải từ đầu là múc đầy bình 5, rót vào bình 3, đổ bình 3, rót 2 cốc còn lại vào bình 3, múc đầy bình 5 rồi rót thêm 1 cốc vào bình 3. Bình lớn còn đúng 4 cốc.
- Đã thử cả 24 trạng thái tính gợi ý, nước đi không đổi mực nước, hoàn tác giữa cảnh nâng phao, tải lại tiến độ và chơi lại. Bản quay Godot 4.8 Mobile Metal trên M1 Pro ở 1280×720. Chưa thử trên điện thoại.

## ch01_l007 · Bản được duyệt

- [Luống hoa](screenshots/ch01_l007/bed.png), [góc xoay](screenshots/ch01_l007/view1.png), [góc thấp](screenshots/ch01_l007/view2.png), [bảng số nụ](screenshots/ch01_l007/clues.png) và [dấu chân mèo](screenshots/ch01_l007/paw.png).
- Kiểm tra bằng cách loại các mẫu hàng và cột không tương thích cho tới khi mỗi hàng còn đúng một mẫu. Đã thử gieo bằng chuột, đánh dấu ô bằng bàn phím, hoàn tác giữa cảnh nở hoa và chơi lại.
- Godot 4.8 Mobile Metal trên M1 Pro, 1280×720. 54 draw calls ở luống hoa, 104 khi mở bảng. Chưa thử cảm ứng thật.

## Bản sửa thao tác màn 05 và 06 · Chờ duyệt

- Màn 05 kéo chậu đến chậu khác hoặc chạm lần lượt hai chậu. Chạm trực tiếp lá để xoay. [Bảng xếp chậu](screenshots/ch01_l005/puzzle.png).
- Màn 06 kéo từ vòi vào bình để múc, từ bình sang bình để rót, từ bình đến chỗ thoát nước để đổ. Có thể chạm lần lượt nguồn và đích. Vạch 4 trên bình lớn chỉ mục tiêu. [Vòi được chọn](screenshots/ch01_l006/choose_jug.png).

- Bản sửa bố cục màn 06 đặt giếng ở khoảng sân bên lối đi, tách khỏi mái và tường nhà. Đã xem lại [góc chính](screenshots/ch01_l006/well.png), [góc xoay](screenshots/ch01_l006/view1.png), [góc thấp](screenshots/ch01_l006/view2.png) và [cảnh nâng gàu](screenshots/ch01_l006/reward.png) từ Godot trên Metal. Kiểm thử đong nước, nâng gàu và chơi lại vẫn PASS.

## ch01_l008 · Bản được duyệt

- [Mái thủng](screenshots/ch01_l008/roof.png), [góc xoay](screenshots/ch01_l008/view1.png), [góc thấp](screenshots/ch01_l008/view2.png), [miếng vá](screenshots/ch01_l008/puzzle.png) và [sợi len đỏ](screenshots/ch01_l008/yarn.png). Chụp Godot 4.8 Mobile Metal trên Mac M1 Pro.
- Đã thử kéo, lật, từ chối miếng úp sai, hoàn tác và lưu. Có bốn cấp gợi ý. Dùng tiếng giấy sẵn có cho thao tác. Chưa thử cảm ứng thật.
- Sửa màn 07 để [tờ giấy Số nụ](screenshots/ch01_l007/bed.png) hiển thị trong cảnh và mở được bảng gieo khi chạm.

## ch01_l009 · Bản được duyệt

- [Dấu móng](screenshots/ch01_l009/tracks.png), [sợi len](screenshots/ch01_l009/yarn.png), [góc xoay](screenshots/ch01_l009/view1.png), [góc thấp](screenshots/ch01_l009/view2.png) và [mèo trong giỏ](screenshots/ch01_l009/cat.png).
- Lựa chọn đúng là 2 → 1 → 3 trong 27 tuyến khả dĩ. Manh mối về hướng móng, quan hệ giữa các sợi len và sợi len dưới mái xác định đúng một tuyến. Kiểm thử chạm liên tục một vị trí, xác nhận sai, xác nhận đúng, hoàn tác, lưu và chơi lại. Ảnh chụp Godot 4.8 Mobile Metal trên M1 Pro, chưa thử cảm ứng.

## ch01_l010 · Bản chờ duyệt

- [Nhà trước khi sáng](screenshots/ch01_l010/house.png), [góc xoay](screenshots/ch01_l010/view1.png), [góc thấp](screenshots/ch01_l010/view2.png), [manh mối chưa xếp đèn](screenshots/ch01_l010/clues.png) và [bốn đèn đã sáng](screenshots/ch01_l010/awake.png). Chụp Godot 4.8 Mobile Metal trên M1 Pro.
- Dùng hai nét vòng cổ chọn chậu. Mỗi bóng cho một cặp đèn liền nhau từ gốc tới ngọn. Dấu vòng cổ đứng cuối. Kiểm tra 3 chậu × 24 thứ tự chỉ có một phương án hợp lệ. Chạm lặp một đèn không thêm lượt. Chọn sai chậu với đúng thứ tự vẫn thất bại.
- Kiểm thử xác nhận, hoàn tác khi đang thắp đèn, lưu và chơi lại. Lời thoại dùng tên tạm “bác An” cho người bán bánh. Chưa thử cảm ứng.

## Đi lại trên bản đồ làng

- [Lumi đi đến điểm đã chọn](screenshots/walking/direction.png), [camera theo Lumi](screenshots/walking/explore.png) và [qua cầu sau khi đã mở đường](screenshots/walking/crossing.png).
- Kiểm thử nhấp nền, WASD, camera theo, dừng khi mở bảng, vị trí xuất phát, nhà và cây chặn đường, không đi qua suối trước khi mở cầu và đi được sau đó. Chụp Godot 4.8 Mobile Metal trên M1 Pro, chưa thử cảm ứng.

## Cập nhật thiết kế Hành trình thế giới V2

Có [lộ trình vùng và cư dân cho 12 chương](narrative/CHAPTER_JOURNEYS.md) và [hồ sơ kể chuyện 50 màn Chương 01](CHAPTER_01.md). Bản chơi thử giữ mức 10/600 màn. Chương 02–12 chờ hồ sơ 550 màn riêng. Mốc triển khai tiếp theo là chuyển khu từ dãy mái đèn màn 10 đến chợ màn 11 và cho Cúc tiếp nối câu chuyện.
