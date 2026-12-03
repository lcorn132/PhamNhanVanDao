# Phàm Nhân Vấn Đạo

Bản thử Rojo gồm một sân thiền nhỏ, bệ cấp 0 và cấp 1, HUD tiến trình và hồ sơ ProfileStore.

```powershell
rojo build default.project.json -o PhamNhanVanDao.rbxlx
lune run tests/cultivation
```

Mở bản build trong Roblox Studio và bấm Play. Tiến lại gần một bệ và nhấn E để ngồi hoặc dừng thiền. HUD cập nhật tầng, tu vi và hệ số do server tính.

**Thiết lập của bản thử.** Tốc độ gốc 1–13 TV/s và chia đều ngân sách tu vi giữa 20 tầng trong mỗi cảnh giới là cấu hình đề xuất. Sân chỉ có bệ cấp 0 và cấp 1. Bộ tính có quy tắc hệ số và trần cho các nguồn khác theo đặc tả. Đột phá riêng, Đạo Lực và các nguồn tăng tốc khác chưa triển khai.

**Dữ liệu.** Studio dùng `ProfileStore.Mock`, lưu giữa các lần mở hồ sơ trong cùng máy chủ. Đóng máy chủ Studio sẽ mất dữ liệu giả. Khi chạy trên máy chủ Roblox, bản này trỏ tới kho riêng `PhamNhanVanDao_Prototype_v1`. Cần kiểm tra vào lại và chuyển Place trên một môi trường test riêng trước khi triển khai lưu thật.

Nguồn ProfileStore và giấy phép nằm trong `src/server/Vendor`. Commit được ghi trong `ProfileStore.revision`.
