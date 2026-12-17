# Môi trường

Godot Standard 4.8.stable.official.6b1d9928d, macOS Apple M1 Pro, Metal 4.0 Forward Mobile. Chưa thấy export templates trong thư mục mặc định. Khi export cần dùng templates khớp phiên bản 4.8 stable.

Chạy từ thư mục chứa project.godot.

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --import
"$GODOT" --headless --script tests/prototype.gd
"$GODOT" --script tests/prototype.gd
```

Lệnh cuối ghi lại bốn PNG trong docs/screenshots. Kiểm tra dòng PASS và lỗi engine. Script chạy scene boot và kích hoạt signal của nút trực tiếp. Đây chưa phải kiểm thử chạm trên thiết bị.
