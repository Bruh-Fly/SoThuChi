# Chính sách Quyền riêng tư — Sổ thu chi

*Cập nhật lần cuối: 2026-11-22*

Ứng dụng **Sổ thu chi** tôn trọng tuyệt đối quyền riêng tư tài chính của người dùng.

## 1. Dữ liệu được lưu trữ ở đâu?
- Toàn bộ dữ liệu bạn nhập (giao dịch thu/chi/chuyển khoản, ví/tài khoản, danh mục, ngân sách, tỷ giá tùy chỉnh và cài đặt ứng dụng) được lưu **hoàn toàn cục bộ trên thiết bị của bạn** (sử dụng cơ sở dữ liệu Hive trong vùng lưu trữ riêng của ứng dụng).
- Ứng dụng **không** thu thập, không tải lên máy chủ từ xa và không chia sẻ dữ liệu tài chính của bạn với bất kỳ bên thứ ba nào.

## 2. Quảng cáo và theo dõi
- Ứng dụng không chứa quảng cáo và không tích hợp SDK theo dõi hành vi người dùng.

## 3. Khóa PIN và Sinh trắc học (Vân tay / Face ID)
- Mã PIN (nếu bạn bật) được lưu trên thiết bị dưới dạng mã băm SHA-256 kèm salt ngẫu nhiên.
- Tính năng mở khóa bằng vân tay / Face ID sử dụng API bảo mật gốc của hệ điều hành Android/iOS. Ứng dụng chỉ nhận kết quả xác thực thành công/thất bại và **không bao giờ** truy cập hay lưu trữ dữ liệu sinh trắc học của bạn.

## 4. Sao lưu JSON và Xuất Excel
- Khi bạn chủ động chọn **Sao lưu dữ liệu (JSON)** hoặc **Xuất Excel**, ứng dụng tạo tệp ngay trên thiết bị và mở trình chia sẻ của hệ điều hành để bạn tự chọn nơi lưu trữ.

## 5. Xóa dữ liệu
- Bạn có thể xóa từng giao dịch/ví/ngân sách trong ứng dụng hoặc xóa toàn bộ dữ liệu bằng cách gỡ cài đặt ứng dụng (hoặc Xóa dữ liệu trong Cài đặt thiết bị).

## 6. Liên hệ
- Nếu có câu hỏi về quyền riêng tư, vui lòng liên hệ nhà phát triển qua địa chỉ email hỗ trợ được công bố trên trang cửa hàng ứng dụng.
