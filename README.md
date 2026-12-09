# Kiếm hiệp 2009 – bản thử nghiệm 0.1

Game kiếm hiệp offline độc lập, lấy cảm hứng từ game PC cổ điển. Đồ họa Canvas tự dựng, không sử dụng tài nguyên gốc Kiếm Thế. Không cần tài khoản hay kết nối mạng.

## APK
Mở Actions > Build Android APK, chọn lượt chạy thành công và tải artifact Kiem-Hiep-2009-APK; giải nén app-debug.apk rồi cài đặt trên Android.

## Chơi thử
Mở app/src/main/assets/index.html trong Chrome. Xoay ngang màn hình. Dùng joystick, đánh, võ công, auto, nói chuyện và hành trang. Gặp Trưởng thôn nhận nhiệm vụ săn 5 quái phía đông rồi quay lại nhận thưởng.

Bản demo có một bản đồ, một môn phái, hai loại quái, EXP, bạc, nhặt đồ, cường hóa và lưu offline. Chưa có 12 môn phái hoặc đồ họa hoàn chỉnh. APK debug cần kiểm thử trên thiết bị thật.

## 0.2 · Đào Khê Trấn

Màn chơi thử độc lập được thiết kế lại: bản đồ góc nhìn chéo, ảnh nhân vật,
NPC và lợn rừng mới, nhiệm vụ đầu tại Tử Thư Thanh, tiệm thuốc, minimap và
điều khiển cảm ứng. Hình ảnh tạo riêng cho demo; không bao gồm dữ liệu
client, mã máy chủ, nhạc hay sprite của Kiếm Thế PC. Tọa độ trong demo
phục vụ bố cục màn chơi, không phải tọa độ nguyên gốc.

Mở `app/src/main/assets/index.html` trong Chromium để thử ngoại tuyến
(bàn phím WASD, E nói chuyện, Q dùng võ công). Trên Android, app không đòi
quyền Internet. APK Đào Khê dùng package riêng để cài song song, không
ghi đè ứng dụng và bản lưu của 0.1.
