# Hướng dẫn nâng cấp bảo mật – HĐND xã Hà Linh

## Trạng thái
Website hiện là **DEMO** lưu localStorage. Không sử dụng cho hồ sơ thật. File SQL chỉ là nền tảng thiết kế, **chưa hoàn thiện để đưa vào sản xuất**.

## Kiến trúc
- GitHub Pages: giao diện công khai, không lưu khóa bí mật.
- Supabase Auth: tài khoản cán bộ do quản trị cấp; không bật tự đăng ký cán bộ.
- PostgreSQL + RLS: phân quyền dữ liệu theo tài khoản, vai trò và hồ sơ được giao.
- Edge Function: tiếp nhận công khai qua CAPTCHA, giới hạn tốc độ, xác minh mã tra cứu; không truy vấn trực tiếp bảng chứa dữ liệu cá nhân từ trình duyệt.
- Storage riêng tư cho tài liệu, kiểm tra loại/kích thước file và quyền truy cập.

## Phân quyền dự kiến
- admin: quản lý người dùng, phân quyền và cấu hình.
- thuong_truc: xem toàn bộ, giám sát, giao việc, thống kê.
- van_phong: tiếp nhận, phân loại, chuyển xử lý.
- ban_hdnd: xem và giám sát hồ sơ, không tự sửa kết quả.
- co_quan_xu_ly: xem hồ sơ được giao, cập nhật tiến độ và văn bản trả lời.
- cử tri: không có tài khoản nội bộ; gửi và tra cứu bằng mã + mã xác minh, không hiển thị thông tin người gửi.

## Việc bắt buộc trước khi chạy thật
1. Xác định đơn vị chịu trách nhiệm quản lý dữ liệu, quy chế phân quyền, thời hạn lưu trữ và quy trình tiếp nhận.
2. Tạo dự án Supabase thuộc tài khoản cơ quan; cấu hình Auth, MFA cho cán bộ quản trị, sao lưu và nhật ký.
3. Rà soát và triển khai SQL; bổ sung kiểm soát cột, không cho cán bộ xử lý sửa hồ sơ gốc hoặc tự đổi người phụ trách.
4. Xây dựng Edge Function tiếp nhận và tra cứu an toàn, CAPTCHA, rate limit và chống đoán mã.
5. Xây dựng giao diện đăng nhập thực, phiên làm việc, quên mật khẩu, kiểm soát quyền cả giao diện lẫn máy chủ.
6. Kiểm thử phân quyền, rò rỉ dữ liệu, tải file, sao lưu/phục hồi và khả năng xuất dữ liệu.
7. Kiểm tra tuân thủ pháp luật về bảo vệ dữ liệu cá nhân, an toàn thông tin và quy định quản lý hồ sơ của cơ quan.

Không đưa service_role key, mật khẩu hoặc khóa bí mật lên GitHub Pages.
