# Môi trường

Godot Standard 4.8.stable.official.6b1d9928d, macOS Apple M1 Pro, Metal 4.0 Forward Mobile. Chưa thấy export templates trong thư mục mặc định. Khi export cần dùng templates khớp phiên bản 4.8 stable.

Chạy từ thư mục chứa project.godot.

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --import
"$GODOT" --headless --script tests/prototype.gd
"$GODOT" --script tests/prototype.gd
```

Lệnh cuối ghi lại bốn PNG trong docs/screenshots. Kiểm tra dòng PASS và lỗi engine. Script chạy boot, phát tín hiệu nút và gửi sự kiện chuột vào viewport. Tệp lưu kiểm thử riêng đặt trong /tmp trên macOS. Chưa thử cảm ứng thật.

Chạy `"$GODOT" --headless --script tests/memory_rules.gd` để kiểm tra 64 tập hợp nút đèn, 24 hoán vị con dấu và hoàn tác. Chỉ có một tập đèn cần đảo số lần lẻ, người chơi được phép thay đổi thứ tự bấm. Hai manh mối xác định một thứ tự con dấu duy nhất.
