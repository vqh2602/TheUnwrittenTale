# Hành trình thế giới V2 · Volume I

Lumi đi qua 12 vùng để tìm Người Kể Chuyện và hiểu vì sao cuốn sách đánh mất màu sắc, tên gọi và ký ức. Mỗi vùng có việc người dân đang cố làm khi Lumi đến, một thay đổi do các câu đố đem lại và lý do để cô đi tiếp. Giữ Lumi, thế giới giấy thủ công 3D, Godot và phạm vi 12 chương × 50 màn. Mỗi chương có năm hồi, với thử thách nhiều bước ở các màn 10, 20, 30, 40 và 50.

## Nguồn dùng khi triển khai

| Tài liệu | Phạm vi |
|---|---|
| [Hành trình 12 chương](CHAPTER_JOURNEYS.md) | Vùng đất, tuyến chính, tuyến phụ, mốc địa điểm, cư dân và cách rời từng vùng |
| [Chương 01](../CHAPTER_01.md) | Lộ trình chi tiết 50 màn, hồ sơ địa điểm và nhân vật, mốc gieo và giải đáp manh mối |
| [Hồ sơ kịch bản từng màn](LEVEL_NARRATIVE_BIBLE.md) | Trường dữ liệu, quy trình triển khai, điều kiện hoàn thành và độ phủ 600 màn |
| [Narrative System V3.1](NARRATIVE_SYSTEM_V3_1.md) | EM01–EM12, bí mật xuyên chương, số phận Pip, lựa chọn cuối và cảnh sau danh đề |
| [Puzzle System V2.0](../puzzle/PUZZLE_MECHANICS_CATALOG.md) | Mã cơ chế và tiêu chuẩn giải đố |

Hành trình V2 quyết định phân vùng, tuyến phụ và chuyển địa điểm. V3.1 quyết định nội dung đã chốt của EM01–EM12 và các kết thúc. Khi sửa Chương 01, lấy tên màn và thứ tự từ hồ sơ chương, giữ ID lưu đã có. Tên nhân vật và địa danh mới là tên làm việc. Xem [tiến độ thực tế](../PROGRESS.md) trước khi báo tình trạng trong game.

## Nhịp hành trình

- Mỗi chương có **8–12 địa điểm chính**, **6–12 NPC riêng biệt có vai trò**, **một tuyến chính và 3–5 tuyến phụ**. Địa điểm chính cần có chức năng, hình dáng hoặc cách chơi dễ phân biệt. Hiên, cửa và góc bàn có thể là các điểm trong cùng căn nhà.
- Sau khoảng **3–6 màn**, đổi khu vực, mục tiêu, người cùng hành động hoặc trạng thái thế giới. Chừa nhịp yên cho người chơi nhìn lại. Năm hồi cho phép các vùng có tiết tấu và loại biến cố khác nhau.
- Mỗi tuyến phụ có người muốn điều gì đó, dấu hiệu ban đầu, trở ngại, một lựa chọn của nhân vật và một kết quả thấy được. Cho người chơi nghe nhiều góc nhìn và tự đối chiếu vật chứng.
- NPC có hành động riêng. Họ có thể trao đồ cho nhau, đổi chỗ ở, đi cùng Lumi một đoạn hoặc quay lại khi tình thế thay đổi. Trong Chương 01, bà Mến dẫn vào làng và có tuyến hai tách trà. Nhu lo vườn, An lo lò bánh, Tín giữ đường thư, Cúc tổ chức chợ, Lành phụ trách tháp.
- Gieo chi tiết vui, yên bình và đời thường từ sớm. Dành hồi kết dài hơn cho những biến cố tích lũy qua nhiều màn. Cảnh buồn có thể kết bằng hành động nhỏ hoặc khoảng lặng. Giữ số phận bỏ ngỏ khi chỉ có vật chứng gián tiếp.
- Kể chuyện bằng vật thể, hành động NPC, thư, tranh, chuyển động và âm thanh. Một màn có thể hoàn toàn không thoại nếu ngữ cảnh và kết quả vẫn rõ. Gợi ý theo tình trạng hiện tại của câu đố và nhân vật có mặt.

## Từ địa điểm này sang địa điểm khác

Mỗi cạnh trong lộ trình có một lối ra nhìn thấy được, lý do người chơi dùng nó, điều kiện mở, cách đi và vị trí vào. Sau khi giải đố, cho người chơi thấy đường khôi phục, phương tiện sẵn sàng hoặc nhân vật mở lối. Dùng đi bộ tại khu liên thông. Với khu cần tải riêng, dùng phương tiện hoặc chuyển cảnh gắn với địa hình, như đi qua hầm, lên thuyền, lên toa giấy hoặc lật mép trang. Cho người chơi nhận hướng di chuyển và tên vùng khi đến.

Chương 01 đi từ **bờ suối → xóm hiên và vườn chung → dãy mái đèn → chợ → bưu cục và mương xay → xóm ven hồ → phòng bản đồ và hầm → xóm đón gió → trạm trú → quảng trường chuông → lầu sổ tên**. Đèn ở màn 10 soi ra lối tới chợ. Lumi đi theo lối ấy sau khi ngôi nhà sáng lên. Phản hồi sau câu đố xuất hiện ở nơi việc xảy ra hoặc nơi người bị ảnh hưởng đang có mặt. Một chuyến quay lại cần có phát hiện hay hậu quả mới.

## Trạng thái và ký ức

- Mỗi kết quả quan trọng có cờ ổn định. Cùng một cờ quyết định đạo cụ, thoại và lối đi khi quay lại. Tách trạng thái toàn hành trình khỏi trạng thái câu đố trong lần chơi.
- Ghi ID manh mối, nguồn, người biết, màn gieo, màn nhắc và lần phát huy tác dụng. Một tuyến phụ có thể đưa kết quả vào tuyến chính hoặc nối sang chương sau. Trạng thái NPC khi tái ngộ phản ánh điều họ đã trải qua.
- Sau màn 50, dành một hành động rời vùng cụ thể cho Lumi. Khi chơi lại từ nhật ký, mở phiên theo trạng thái lịch sử phù hợp. Giữ tiến độ chính và lựa chọn đã lưu.
- Sau EM11, chuyển nguồn gợi ý sang Lumi, ghi chú hoặc môi trường. EM03 vẫn để ngỏ số phận cô bé, EM10 vẫn giữ nhiều bản thảo của Lumi và EM12 vẫn là nơi công bố động cơ của Người Kể Chuyện. Ba kết thúc và cảnh sau danh đề theo V3.1.

## Thứ tự đưa vào game

1. Hoàn thiện đường nối từ màn 10 tới chợ ở màn 11. Kiểm tra đi tới lối ra, chuyển khu, gặp An và tải lại ở vị trí hợp lệ.
2. Mở rộng Chương 01 theo cụm địa điểm. Kiểm tra NPC và môi trường khi đi tiếp hoặc quay lại. Chỉ gọi chương hoàn chỉnh sau khi đủ 50 màn và QA.
3. Phát triển hồ sơ từng màn cho Chương 02–12 theo cụm có thể sản xuất. Cập nhật tiến độ theo từng màn có dữ liệu và bằng chứng.

## Những vật chứng đi cùng Lumi

| Gieo | Qua tay ai và dùng ở đâu | Điều vật chứng xác nhận |
|---|---|---|
| Ch01, chiếc lá bước ra từ ghế kể chuyện | Lumi và Pip theo tới cọc lá Ch02 | Rừng đang dịch chuyển. Chiếc ghế vẫn chưa có người ngồi. |
| Ch02, dấu đèn của Lộc và nếp gấp đồ chơi | Pip vẽ lại, Lumi so khi gặp bản thảo Ch08 | Có dấu một người đã từng hiện diện. Chưa đủ để nhận ra họ trong thành phố. |
| Ch03, thư của Lam | Khang giữ bản gốc, Vân đưa bản sao cho Lumi. Ch10 đối chiếu mục lục thư | Lam từng viết thư, chưa biết cô đã đi đâu. |
| Ch04, lịch chung đã dập | Đinh giao Lumi. Tép dùng lịch để đồng bộ tải và bệ nâng ở đầu Ch05 | Thời gian hai vùng có thể phối hợp bằng mốc chung. |
| Ch05, bảng tên tự chọn | Bông xin Lumi mang một bản sao. Ch08 dùng thí dụ đó khi cư dân quyết định danh sách của mình | Một người có thể tự chọn cách được gọi. |
| Ch06, sổ hạt và một gói giống đã chia | Rạ giữ sổ, Lưu chở gói giống tới vườn gió của Lụa ở Ch07 | Việc chăm sóc được tiếp tục sau khi Mai rời khu vườn. |
| Ch07, dấu neo phao | Uyên cài lên phao của Lumi, Sam đọc ở cửa triều Ch08 | Ai đánh dấu phương tiện và cửa triều nào nhận nó. |
| Ch08, thư chưa gửi | Vệt trao bản sao, Lumi dùng mép thư làm mốc cố định ở Ch09 | Một người ở dưới nước từng muốn gửi tin. Chưa rõ các trang thất lạc đã đi đâu. |
| Ch09, chữ ghép trong gương | Vành chép lại cho Lumi mang đến cổng Ch10 | Địa chỉ thư viện. Không xác nhận bản thảo nào là quá khứ thật của Lumi. |
| Ch10, các bản sao cùng gáy và lời hứa của Pip | Lumi giữ gáy. Ch11 giúp Nox đối chiếu nét bị đẩy ra rìa | Có nhiều bản về Lumi. Bằng chứng chưa giải thích nguồn gốc thật của cô. |
| Ch11, chiếc lông giấy | Lumi mang tới bàn chọn ở Ch12. Sau danh đề chiếc lông xuất hiện cạnh một cuốn sách khác | Pip đã giúp nối đường. Chiếc lông không xác nhận Pip được hồi sinh. |
