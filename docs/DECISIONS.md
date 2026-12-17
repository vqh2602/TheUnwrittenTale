# Kiến trúc bản thử nghiệm

Dự án ban đầu chỉ có cấu hình Mobile và icon Godot, không có thư mục Git. Giữ renderer và icon. Tên hiển thị tạm lấy từ tên thư mục. Giữ ảnh tham chiếu ngoài luồng import bằng docs/.gdignore.

Boot nạp content/chapters/ch01/levels/l001.tscn. game/village.gd điều phối camera, ánh sáng, ghép đường và hoàn tác. Trạng thái chỉ tồn tại trong phiên. Lệnh hoàn tác hủy tween hiện tại trước khi trả Lumi và cầu về vị trí ban đầu.

game/art/woodland.gd dựng cảnh bằng các đường bao tự thiết kế. systems/rendering/paper.gd đùn hai mặt và mép, dùng chung shader giấy. Gộp phần tĩnh thành một mesh cho cảnh nhỏ. Cầu và Lumi có mesh riêng để chuyển động độc lập. Tách luật, bản địa hóa và LevelDefinition trước khi nhân rộng.

Có thể gỡ bản thử bằng cách bỏ run/main_scene, khôi phục tên dự án và kích thước viewport mặc định. Các scene và script mới không được autoload.
