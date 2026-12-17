# Hồ sơ kịch bản từng màn · Volume I

## Độ phủ

| Chương | Phạm vi | Đã viết | Phần còn lại |
|---|---|---|---|
| 01 | 001–050 | Một hồ sơ kể chuyện cho mỗi màn, gồm nơi diễn ra, tình huống, hành động và hậu quả | Biên tập lời thoại và dữ kiện chi tiết theo cụm sản xuất. Tích hợp lộ trình mới vào Godot. |
| 02–12 | 051–600 | Mốc hành trình, địa điểm, cư dân, tuyến phụ và cao trào theo hồi | Viết từng màn riêng từ các mốc, kiểm tra trùng lặp và dựng thử từng cụm. |

Xem [Chương 01](../CHAPTER_01.md) và [Hành trình 12 chương](CHAPTER_JOURNEYS.md). Hồ sơ Chương 01 là bản thiết kế, còn độ phủ chơi được lấy từ [tiến độ](../PROGRESS.md). Các dải của Chương 02–12 là lịch biên soạn, chưa phải 550 kịch bản. Không tạo resource trống để tính là đã viết.

## Hợp đồng biên soạn

Mỗi màn dùng các trường dưới đây trong hồ sơ thiết kế. Khi chuyển vào game, gắn dữ liệu này vào LevelDefinition của màn và tham chiếu resource chương. Sự kiện, thoại, tuyến, địa điểm và NPC có ID ổn định riêng. Tên hiển thị có thể sửa mà không đổi ID. Khóa thoại chỉ trỏ tới bản dịch. Màn kể chuyện im lặng để trống khóa thoại và mô tả tín hiệu hình ảnh hoặc âm thanh.

| Trường | Nội dung |
|---|---|
| chapter_id, level_id, location_id, story_arc_id | Chương, màn, khu vực và tuyến chính của màn. Tuyến phụ có thể tham chiếu thêm qua sự kiện. |
| narrative_context, objective, puzzle_type | Điều vừa xảy ra, việc Lumi muốn làm và mã cơ chế xác định trong catalog. |
| active_npcs | Ai có mặt, đang làm gì và lý do họ ở đây. Xét cờ hoặc mốc tiến độ để khôi phục đúng trạng thái. |
| pre_dialogue, post_dialogue | Khóa thoại hoặc cảnh trước và sau. Ghi điểm người chơi có thể bỏ qua và nơi xem lại manh mối. |
| world_state_changes | Cờ chỉ ghi sau khi hoàn tất. Có thể mở cửa, đổi cảnh quan, chuyển NPC hoặc đưa vật chứng cho người khác. |
| unlock_conditions, next_location | Điều kiện vào. ID khu tiếp theo, điểm ra, điểm vào, cách đi và điều kiện mở cạnh bản đồ. |
| Manh mối, lời giải, gợi ý và thử lại | Vật chứng quan sát được, nghiệm hợp lệ, phản hồi khi sai, bốn cấp gợi ý, hoàn tác và làm lại. |
| Gieo và thu hoạch | Với mỗi biến cố quan trọng, nối lại ít nhất một hành động, vật thể hoặc quan hệ đã thấy ở màn trước. |
| Bằng chứng và kiểm thử | Nghiệm dương, nghiệm sai, trạng thái trước/sau, chơi lại, mở đường, tải lại và NPC đổi khu. |

Danh mục biên tập đề xuất tách theo loại để giữ một nguồn dữ liệu cho từng thực thể. Ví dụ ch01_market là địa điểm, npc_ch01_cuc là nhân vật, ch01_daily_bread là tuyến, evt_ch01_market_path_opened là sự kiện và dlg_ch01_l011_market_gate là khóa nhóm thoại. Thứ tự màn lấy từ manifest chương. Không suy điều kiện tiến trình từ tên hay vị trí tệp.

## Mẫu sẵn để triển khai · ch01_l011

| Trường | Đặc tả |
|---|---|
| chapter_id / level_id / location_id | ch01 / ch01_l011 / ch01_market |
| story_arc_id / active_npcs | ch01_daily_bread / npc_ch01_cuc đang căng lại bạt. An hiện qua thẻ quầy và xuất hiện trực tiếp ở màn 13. |
| narrative_context | Sau màn 10, ánh đèn soi rõ một biển với hình ổ bánh chuông. Lumi đi qua lối rời dãy mái và tới sân chợ. Biển tên các quầy đã trắng, ba vật trên quầy bị dời khi mái bạt đổ. |
| objective / puzzle_type | Chỉ đúng quầy từng của An bằng cách đối chiếu tranh ngày chợ với các quầy hiện tại. P083. |
| pre_dialogue | dlg_ch01_l011_market_gate. Cúc đang căng dây, chỉ lên bức tranh chợ rồi nói “Ta nhớ mùi bánh, còn cái quầy thì lẫn mất rồi.” |
| Dữ kiện và lời giải | Tranh ghi dấu ổ bánh dưới tấm bạt ba đường khâu. Cảnh có ba quầy với bạt lần lượt một, ba và hai đường khâu. Giỏ táo, cốc đong, bảng giá đều đã đổi quầy. Người chơi đánh dấu ba vật đã đổi, rồi chọn quầy bạt ba đường khâu. Thiết kế ba quầy khác nhau bằng đường khâu và hình dáng mép, dùng được cả khi tắt âm hoặc khó phân biệt màu. Chỉ quầy giữa khớp cả tranh lẫn biển từ màn 10. |
| Gợi ý và phản hồi | Nhìn phần mái còn nguyên → so giỏ, cốc và bảng → đường khâu là mốc cố định → đánh dấu ba vật rồi chọn quầy ở giữa. Thao tác sai không đổi cờ và cho sửa ngay. Nút xác nhận kiểm tra cả ba vật và quầy. |
| post_dialogue / world_state_changes | evt_ch01_baker_stall_found với chuyển động Cúc lật tấm bạt và chỉ cân. Bật ch01.baker_stall_found. Khi trở lại chợ sau này, quầy giữa vẫn có dấu ổ bánh. Thoại Cúc nhắc cân bị lệch nếu mục tiêu màn 12 chưa xong. |
| unlock_conditions / next_location | Đã hoàn thành ch01_l010 và đã mở lối chợ bằng đèn. Từ dãy mái đèn đi bộ đến biển lối chợ, chuyển tại cổng bạt vào điểm đến có tranh. Màn 12 ở ch01_market, người chơi đi tới bàn cân vừa lộ. |
| Kiểm thử | Hồ sơ cũ đã xong màn 10 mở đường mà không phải làm lại. Quầy sai và đánh dấu thiếu không hoàn thành. Xong màn 11, thoát rồi mở lại vào điểm chợ hợp lệ. Chơi lại màn 11 không đóng quầy trong hành trình chính. Cúc đứng ở nơi đang căng bạt, không trở về hiên Mến. |

## Chuẩn nghiệm thu biên kịch và tích hợp

1. Đọc hồ sơ trước và sau. Kiểm tra lần cuối NPC có mặt ở đâu, đã biết gì, có đồ gì và có thể tới khu mới bằng cách nào.
2. Kiểm tra lối ra có dấu hiệu hoặc sự kiện mở đường. Sau nỗ lực của người chơi, ít nhất một sự thay đổi có thể thấy hoặc nghe ngay trong cảnh. Bỏ qua thoại vẫn nắm được mục tiêu và có cách xem lại dữ kiện.
3. Kiểm tra duy nhất một lời giải khi câu đố yêu cầu suy luận duy nhất. Với câu đố nhiều bước, không thưởng cho việc bấm lặp và không tiết lộ đáp án bằng báo đúng từng bước khi manh mối yêu cầu suy luận cả chuỗi.
4. Kiểm tra trạng thái mới sau khi rời, quay lại, chơi lại, thoát và tải. Lưu theo ID ổn định. Chỉ nâng trạng thái tiến độ theo bằng chứng tương ứng.
