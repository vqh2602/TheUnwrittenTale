# ART DIRECTION v1.1 — Layered Papercraft Woodland

## 1. Thứ tự ưu tiên ảnh

| File | Vai trò | Cần tái hiện |
|---|---|---|
| `references/01-gameplay-diorama.png` | Camera gameplay, tỷ lệ nhân vật/môi trường | Mô hình thu nhỏ, nhân vật giấy dựng đứng, nhà mái đỏ, đường giấy, ánh sáng ấm, cây cắt lắp ghép |
| `references/02-layered-forest.png` | Chuẩn chính cho vật liệu, hình khối, cây và bố cục rừng | Bìa màu matte, thân cây xếp lớp có khe vân, tán lá chồng, nhà mái giấy, đường cong, rừng nhiều tầng chiều sâu |

Ảnh 01 được cắt từ screenshot để loại bỏ giao diện Facebook và nút reaction; ảnh 02 giữ nguyên độ phân giải, chuyển PNG không thay nội dung. Hai ảnh là chuẩn kết hợp, không phải hai phong cách để chọn ngẫu nhiên. Không dựng game bằng cách chiếu ảnh lên plane. Không sao chép logo/giao diện Facebook.

## 2. Ngôn ngữ tạo hình

- Thân cây lớn: silhouette hữu cơ phân nhánh, 3–5 lớp giấy kraft có độ dày nhìn thấy, khe vân cắt thật hoặc relief có bóng; các lớp lệch nhẹ có chủ đích. Không dùng cylinder trơn làm thân cây hoàn thiện.
- Tán cây: cụm 3–6 silhouette lá/tán lớn xếp chồng, có lá riêng gân cắt làm điểm nhấn. Dùng nhiều sắc sage, olive, forest và xanh lạnh xa dần. Không dùng tán cầu/khối đa giác trơn.
- Cây thông: 2–3 tấm silhouette lắp chéo cho vùng phù hợp; không dùng duy nhất loại cây này.
- Dương xỉ, bụi, cỏ: các hình lá cắt có mép sắc, nhiều kích thước, chồng lớp ở gốc cây; để đường đi và vật tương tác thoáng. Lá có thể gấp nhẹ theo gân.
- Nhà: khối bìa gấp có cạnh thật, mái đỏ kiểu ảnh 01 hoặc vàng đất xếp vảy giấy kiểu ảnh 02, cửa sổ phát sáng nhẹ, cửa gỗ cắt giấy. Làm mô hình dùng được ở nhiều góc.
- Địa hình: nền bìa xanh/uốn nhẹ, đồi bằng lớp giấy và đường kem liền mạch, uốn lượn; tránh nền bàn cờ/island vuông lặp lại. Mép giấy sáng vừa phải, không viền trắng mọi vật thể.
- Nhân vật: silhouette giấy vẽ tay, khớp tay chân, mặt trước/sau phù hợp góc nhìn, áo đỏ dễ nhận biết. Không tạo nhân vật hình khối nhựa.
- Material: rough matte cardstock, vân sợi nhỏ, lệch màu nhẹ, mặt cắt sáng/tối theo giấy thật. Họa tiết chì vừa phải, không phủ noise dày toàn cảnh. Không metallic, không specular bóng.

Các số lớp là gợi ý tạo asset, không phải giới hạn cứng. Độ dày tham khảo 0,5–2% chiều cao mảnh giấy hoặc điều chỉnh theo scale/camera để đọc được mà không biến thành gỗ dày.

## 3. Bố cục và camera

Gameplay: nhìn chéo từ trên xuống như ảnh 01, tỷ lệ nhân vật nhỏ trước nhà/cây, đường dẫn mắt đến câu đố. Perspective FOV thấp (khởi điểm 30–45°), góc nhìn xuống 35–55°; có thể thử orthographic nhưng giữ parallax khi xoay. Cinematic: hạ camera, nhìn xuyên giữa hai thân cây lớn như ảnh 02, foreground framing bằng lá và thân cây, đường cong qua midground tới căn nhà/điểm sáng, hậu cảnh xanh dịu nhiều lớp. Không ép gameplay dùng góc cinematic nếu bị che manh mối. Cơ chế camera fade/ẩn vật che chỉ khi cần, không làm mất trạng thái puzzle.

Ánh sáng: một key light mềm, ambient dịu, contact shadow/AO tại chân cây và giữa lớp giấy. Không vàng toàn màn. Cửa sổ vàng cam làm điểm ấm, rừng xanh làm tương phản. Phân tầng xa gần bằng sắc độ và bố cục ngay cả khi tắt DOF. Chỉ dùng DOF được renderer hỗ trợ; ưu tiên đọc được puzzle và hiệu năng.

## 4. Godot asset pipeline

Blender hoặc mesh procedural có silhouette thiết kế rõ: curve/polygon -> triangulate -> extrude rất mỏng -> UV -> GLB/PackedScene. Tán và thân có các lớp mesh thật, cố định theo thế giới; không camera-facing billboard toàn rừng. Dùng opaque geometry khi hợp lý, alpha scissor cho chi tiết nhỏ, không alpha blend hàng loạt. Material atlas và shared paper shader; màu biến thể bằng instance parameters khi tương thích. MultiMesh theo cụm cho vật trang trí tĩnh, không gộp vật tương tác cần state/collision riêng. Bake AO/texture relief cho lớp xa, giữ cut edges và cấu trúc silhouette ở LOD. Giảm số lớp ở xa, không đổi cây thành primitive trơn. Shadow caster chọn lọc, tránh z-fighting và overdraw. Đo CPU/GPU/RAM/thermal trên thiết bị thật trước khi tăng mật độ lá.

Asset kit đầu tiên (mục tiêu prototype): 3 biến thể cây lớn nhiều lớp, 2 cây thông, 4 cụm tán, 6 bụi/dương xỉ/cỏ, 2 nhà mái khác nhau, đường cong/đồi giấy, Lumi, 1 NPC, 1 vật puzzle. Không tuyên bố hoàn thành nếu mới có danh mục hoặc placeholder.

## 5. Visual acceptance gate

Dựng cảnh 3D thật làng giáp rừng, đường cong, Lumi và vật puzzle tương tác. Chụp screenshot trực tiếp từ Godot: `gameplay-wide`, `gameplay-rotated`, `forest-cinematic`. Đánh dấu PASS/FAIL/NOT VERIFIED, kèm bằng chứng cho từng tiêu chí:

| Tiêu chí | Điều kiện đạt |
|---|---|
| Hình khối giấy | Thấy cạnh mỏng, các lớp chồng và khe cắt, kể cả khi đổi camera |
| Cây | Thân nhiều lớp có vân cắt, tán chồng tự nhiên; không phải hình nón/cầu hoặc toàn cây chữ thập |
| Vật liệu | Matte, vân giấy tinh tế, không nhựa/kim loại/texture nhiễu |
| Chiều sâu | Có tiền cảnh, trung cảnh, hậu cảnh, parallax thật, bóng tiếp xúc |
| Bố cục gameplay | Góc chơi đọc rõ Lumi, đường đi, vật tương tác, gần ảnh 01 |
| Bố cục cinematic | Góc thấp có khung cây, đường cong, nhà ấm, gần tinh thần ảnh 02 |
| Tương tác | Vật puzzle hoạt động, có phản hồi, không bị che khi thao tác |
| Hiệu năng | Profile theo ngân sách AGENTS.md; ghi thiết bị và renderer thực tế |

Nếu ảnh chưa đúng vibe, sửa silhouette/geometry và bố cục trước shader/hiệu ứng. Không dùng bloom/DOF để che asset chưa đạt. Không mở rộng nội dung hàng loạt nếu gate hình ảnh chưa đạt. Không gọi kết quả được duyệt nếu chưa có kiểm tra trực quan thực tế. Giữ screenshot baseline để so sánh các lần nâng cấp.
