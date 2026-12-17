# Kiến trúc bản thử nghiệm

Dự án ban đầu chỉ có cấu hình Mobile và icon Godot, không có thư mục Git. Giữ renderer và icon. Tên hiển thị tạm lấy từ tên thư mục. Giữ ảnh tham chiếu ngoài luồng import bằng docs/.gdignore.

Boot nạp content/chapters/ch01/levels/l001.tscn. game/village.gd điều phối camera, ánh sáng, ghép đường và hoàn tác. Trạng thái chỉ tồn tại trong phiên. Lệnh hoàn tác hủy tween hiện tại trước khi trả Lumi và cầu về vị trí ban đầu.

game/art/woodland.gd dựng cảnh bằng các đường bao tự thiết kế. systems/rendering/paper.gd đùn hai mặt và mép, dùng chung shader giấy. Gộp phần tĩnh thành một mesh cho cảnh nhỏ. Cầu và Lumi có mesh riêng để chuyển động độc lập. Tách luật, bản địa hóa và LevelDefinition trước khi nhân rộng.

Có thể gỡ bản thử bằng cách bỏ run/main_scene, khôi phục tên dự án và kích thước viewport mặc định. Các scene và script mới không được autoload.

## Cập nhật giai đoạn 2

Thay luồng thử một màn ở trên bằng ba trạng thái màn dùng chung scene l001.tscn để giữ nguyên rừng và ánh sáng khi chuyển màn. game/chapter.gd giữ ID, lời kể và gợi ý tiếng Việt tạm. game/village.gd điều phối hai thao tác mỗi màn, dựng lại trạng thái khi undo, chặn nhận lệnh lặp khi tween chạy. systems/save/progress.gd lưu ID hoàn thành theo phiên bản, ghi tệp tạm rồi đổi tên và giữ bản sao. Tệp sai phiên bản không bị ghi đè.

Lớp xa và lá phụ dùng một mặt giấy hiển thị hai phía. Mép đùn giữ ở lớp gần. MultiMesh đặt bóng tiếp xúc mềm dưới gốc cây, nhà và bụi. Đèn chính dùng một bản đồ bóng trực giao cho vùng chơi nhỏ.

## Ba câu đố ký ức

Giữ ID và dữ liệu mở khóa cũ để người chơi có thể chọn lại các màn đã hoàn thành. Đổi quy trình hai thao tác thành mở trang, giải câu đố và nhận kết quả trong cảnh. systems/puzzle/memory.gd quản lý trạng thái và lịch sử từng nước. game/memory_page.gd vẽ trang theo trạng thái và nhận lựa chọn. game/village.gd chỉ cho Lumi đi tiếp sau khi giải đúng, ghi tiến độ sau khi hoạt cảnh kết thúc. Chọn Xem làng giữ nguyên nước đi hiện tại trong phiên. Làm lại khôi phục đề ban đầu.

## Nút trong màn chơi

PaperButton vẽ biểu tượng bằng nét mực trên nền kem. Hành động chính giữ nhãn chữ ở góc phải dưới. Góc trái dưới dành cho lịch sử, chỉ hiện khi có thể hoàn tác. Chạm lời thoại để ẩn. Trên mobile dùng nút tối thiểu 80 đơn vị canvas và thu trang ghép theo vùng an toàn.

## Mở sách và tiếng bấm

Boot tải tài nguyên làng bằng ResourceLoader trên luồng nền. Bìa hiển thị trạng thái tải, cho chạm hoặc nhấn Enter để rút ngắn hoạt ảnh và chặn thao tác vào làng đến khi chuyển cảnh xong. Giữ phần tạo node và mesh trên luồng chính.

Hai âm thanh tổng hợp bằng Python chuẩn, tạo lại với `python3 tools/synthesize_audio.py` rồi import Godot. Nhạc mở sách dùng bus Music. Nút, phím tắt và ô giải đố dùng chung tiếng gõ 130 ms trên bus UI, tối đa ba tiếng đồng thời. Tách thao tác người chơi khỏi việc tự đặt lại màn để tránh phát hai lần.

## Tiếp tục hành trình

Sau bìa sách, chọn ID đầu tiên chưa hoàn thành theo thứ tự LEVELS trong tệp lưu v1. Khi hết nội dung thử, khôi phục vị trí sau cổng mở. Chơi lại giữ nguyên danh sách hoàn thành. Nhật ký chỉ hiện kết truyện cho màn đã qua. Xem trang khác giữ trạng thái câu đố cho đến khi người chơi xác nhận đổi màn.

## Lời dẫn và lật chương

Lưu cờ tùy chọn `intro_seen` trong hồ sơ v1 sau khi người chơi xác nhận Bắt đầu, kể cả khi chưa giải màn nào. Hồ sơ cũ có màn hoàn thành tiếp tục như trước. Không ghi đè phiên bản lưu chưa hỗ trợ. Mở nhật ký luôn trở về chương đang chơi. Lật trang chỉ thay đổi phần đang đọc và giữ nguyên lựa chọn khi lật lại.

## Chương I · Cô bé giấy

Đề xuất một chú chim giấy ở bờ suối làm NPC tùy chọn. Chạm chim để xem manh mối bằng chữ kể cả khi tắt tiếng. Giữ cuộc gặp người hàng xóm ở màn 04. Tên Lumi hiện trên mặt sau khi ghép xong P073. Sáu đèn vẽ trên giấy báo trước màn 02. Lưu khi cảnh kết thúc để người chơi có thể hoàn tác trong lúc lật tranh. Dùng một kênh phát hiệu ứng và một kênh nhạc riêng trong cảnh để giới hạn âm thanh chồng lên nhau.

## Chương I · Lối đi đầu tiên

Cho chim giấy đi cùng Lumi đến bờ suối và gợi ý bằng chữ. Giữ luật đảo trạng thái đèn kề nhau. Mũi chỉ xuất hiện theo thứ tự từ bờ gần đến bờ xa rồi Lumi mới sang suối. Chỉ lưu tiến độ sau khi Lumi qua bờ. Hoàn tác trong cảnh trả cả Lumi, đèn và cây cầu về trạng thái trước nước đi cuối.

## Chương I · Cánh cổng gãy

Dùng hai lời khắc của P082 để suy ra Lá → Chuông → Trăng → Sao. Bản duyệt cho người lạ xuất hiện thoáng bên hiên sau khi cổng mở. Giữ câu hỏi về tên và dành cuộc trò chuyện cho màn 04. Cảnh có thoại bằng chữ và âm thanh tương tác. Lời giải cấp bốn giữ phần đầu đã xếp đúng và chỉ rõ những dấu còn phải rút hoặc đặt.

## Gió trong cảnh làng

Gán độ uốn theo độ cao từng đỉnh để giữ gốc cây, bụi và hoa cố định trên nền. Dùng shader chung cho mesh cảnh làng và một MultiMesh chứa 12 lá giấy tái sử dụng. Cơn đầu xuất hiện sau khoảng 6 giây ngắm cảnh. Các cơn sau nghỉ 14–23 giây. Dừng đếm khi xem nhật ký, giải đố hoặc trong đoạn chuyển cảnh. Tiếng gió phát riêng qua kênh Ambience.

## Chương I · Người hàng xóm

Dùng P081. Người chơi đọc lời kể và đối chiếu những món đồ trùng giữa ba túi. Hạt giống xác định chiếc tạp dề. Dây buộc và khăn kẻ phân biệt hai áo còn lại. Hai tách trà và ghế trống gieo chi tiết cho EM01. Gói hạt gợi đường đến khu vườn. Lời người hàng xóm hiển thị bằng chữ.

## Chương I · Khu vườn lộn xộn

Dùng P019 trong khu vườn cạnh làng. Mỗi chậu có hai hướng xoay. Bóng được tính từ cùng đường viền lá và hệ số thu chiều ngang, rồi vẽ trên tường và bảng thao tác. Điều kiện hoàn thành dựa vào thứ tự và hướng chậu để không phụ thuộc độ phân giải bóng của renderer. Dùng lại âm thanh giấy và đổi cao độ cho thao tác chậu.

## Chương I · Chiếc giếng cạn

Thiết kế theo P025 và P027. Hai bình chứa 3 và 5 cốc, rót đến khi nguồn cạn hoặc bình nhận đầy. Điều kiện nâng phao là đúng 4 cốc trong bình 5. Gợi ý cuối tìm nước đi đầu tiên trên đường giải ngắn nhất từ lượng nước hiện tại. Nước trong giếng, phao và gàu chuyển động sau khi giải đúng. Hoàn tác trong đoạn này trả lại lượng nước trước khi rót lần cuối và hạ phao.

## Chương I · Những bông hoa trắng

Dùng biến thể P081 với các nhóm nụ liền nhau ở đầu hàng và cột. Luống 7×6 có một cách gieo. Các ô có thể gieo hoặc đánh dấu trống. Việc đánh dấu hỗ trợ suy luận, còn mục tiêu chỉ xét những ô có mầm. Sau khi giải, các bông hoa trắng nở thành dấu chân mèo để dẫn sang tuyến tìm mèo. Giữ cùng cảnh làng và nhân vật hướng dẫn bằng chữ.

## Thao tác trực tiếp ở vườn và giếng

Dùng phần lá làm vùng xoay, thân chậu làm vùng đổi chỗ. Ở giếng, đồ vật chọn trước là nguồn. Điểm đến khả dụng được viền nhẹ. Có thể kéo một lượt hoặc chạm nguồn rồi đích. Giữ các hành động nội bộ để tiếp tục dùng hoàn tác, phát lại và gợi ý hiện tại.

- Màn 08 dùng P003. Ba lỗ trên mái và các miếng ngói dùng chung đường viền. Chạm ↻ để lật hoặc kéo miếng vào lỗ. Vân trên nền sáng làm dấu đối chiếu. Sợi len đỏ dẫn sang màn 09.
- Màn 07 đặt bản ghi số nụ ở cạnh trái luống. Bảng trong cảnh và giao diện gieo dùng chung dữ liệu.
- Màn 09 dùng P081. Người chơi chạm trực tiếp dấu trên nền. Đọc hướng móng và đối chiếu kiểu sợi len giữa cả ba ngã rẽ. Chỉ xác nhận cả tuyến, không trả lời đúng sai từng lối. Vòng cổ mèo gieo manh mối cho màn 10.
- Màn 10 kết hợp P023 và P082. Vòng cổ xác định cả hình và vết khía trên chậu. Hai bóng là hai cặp liên tiếp theo chiều gốc tới ngọn. Dấu vòng cổ nằm ở cuối tuyến đèn. Chỉ báo sai khi xác nhận toàn bộ. Đèn lặp không thêm lượt và chỉ sáng thật khi phương án đúng.

## Đi lại trong cảnh làng

Dùng lưới tìm đường phủ lên cảnh 3D hiện tại. Đánh dấu chân cây và mặt bằng nhà lúc tạo cảnh, cộng các vật cản theo màn. Giữ giới hạn lòng suối và cổng theo trạng thái giải đố. Chạm trống để đi, còn chạm đạo cụ vẫn gọi tương tác. Tạm dừng bộ điều khiển khi mở bảng, nhật ký hoặc cảnh dựng. Camera theo độ dịch của Lumi từ bố cục ban đầu và giữ hướng góc hiện tại.

## Hành trình thế giới V2

Chọn bản đồ gồm các khu theo cụm màn, nối bằng lối ra có điều kiện và được nhìn thấy trong cảnh. Chương 01 chuyển từ bàn trà sang mạng cư dân làm vườn, làm bánh, đưa thư và giữ chuông. Bảo toàn EM01, các mốc V3.1, ID màn và save hiện tại. Màn 11 là lát cắt đầu của chuyển khu mới. Hồ sơ 50 màn đầu là bản thiết kế, các chương còn lại có hành trình và phân hồi để viết tiếp.
