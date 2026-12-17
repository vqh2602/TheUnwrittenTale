# Tiến độ 17/12/2026

Phase 0 đã import và chạy boot. Phase 1 đang chỉnh mỹ thuật. ch01_l001 IMPLEMENTED ở mức prototype. Cảnh thử có thể chơi riêng. Chưa tính là màn hoàn chỉnh theo tiêu chí chiến dịch.

Kịch bản chi tiết 0/600, scene triển khai 1/600, màn chơi đủ quy trình 0/600, QA 0/600, chương hoàn chỉnh 0/12. Asset chính thức 0/5 mục kiểm kê theo nhóm. Chưa tạo các màn còn lại.

Godot 4.8 Metal Mobile trên M1 Pro, tests/prototype.gd trả mã 0, PASS cho đổi góc, ghép đường, đến nhà, hoàn tác sau khi đến và hủy giữa lượt. Ảnh 1280 × 720. Số draw call tại thời điểm ghi lần lượt 10, 10, 8, 10. Chưa đo tốc độ khung hình ổn định.

| Tiêu chí | Đánh giá | Bằng chứng |
|---|---|---|
| Hình khối giấy | PASS | [Góc xoay](screenshots/gameplay-rotated.png) thấy cạnh mái, lớp lá và mép cầu |
| Cây | FAIL | [Góc thấp](screenshots/forest-cinematic.png) có tán chồng nhưng thân lặp cùng đường bao và thiếu khe sâu so với ảnh 02 |
| Vật liệu | PASS | Mặt giấy mờ có hạt nhỏ, không bóng nhựa ở cả ba góc |
| Chiều sâu | FAIL | Rừng xa có sương, cây trước đổi vị trí tương đối khi xoay nhưng bóng tiếp xúc dưới bụi và chân cây còn yếu |
| Gameplay | PASS | [Góc rộng](screenshots/gameplay-wide.png) và góc xoay cho thấy Lumi, đường và cầu rõ như yêu cầu bố cục ảnh 01 |
| Cinematic | PASS | Hai thân cây đóng khung góc thấp, thấy lối đi và nhà sáng. Độ đa dạng lá còn kém ảnh 02 |
| Tương tác | PASS | [Sau khi ghép](screenshots/restored.png) cầu nối hai bờ, Lumi đến cửa, nút báo hoàn tác |
| Hiệu năng | NOT VERIFIED | Thiếu profile trên thiết bị đích |

Tiếp theo ưu tiên biến thể thân cây, khe vân và bóng tiếp xúc trước khi mở rộng vertical slice.
