# dylib-block-ads

Thư viện động (**dylib**) hỗ trợ chặn quảng cáo in-app trên các ứng dụng, được xây dựng nhằm chia sẻ cách thức hoạt động, kỹ thuật can thiệp và hướng dẫn áp dụng cho các ứng dụng cần thiết.

Đã thử nghiệm thực tế trên một số ứng dụng như **Chess.com** và **Chicken Invaders 4** với tỷ lệ chặn quảng cáo ghi nhận đạt **100%** trong môi trường thử nghiệm.

---

## Mục đích dự án

- Chia sẻ kiến thức và nguyên lý về cách quảng cáo được tải, gọi hoặc hiển thị bên trong ứng dụng.
- Cung cấp ví dụ thực tế để nghiên cứu, kiểm thử và áp dụng kỹ thuật chặn quảng cáo lên các ứng dụng mục tiêu.
- Giúp lập trình viên hiểu rõ luồng hoạt động của `dylib` khi nạp vào tiến trình ứng dụng.



## Ứng dụng đã thử nghiệm

| Ứng dụng | Trạng thái | Kết quả ghi nhận | Ghi chú |
| :--- | :--- | :--- | :--- |
| **Chess.com** | Đã thử nghiệm | Chặn 100% | Không hiển thị quảng cáo trong phiên test |
| **Chicken Invaders 4** | Đã thử nghiệm | Chặn 100% | Loại bỏ quảng cáo xuất hiện trong quá trình chơi |

> Lưu ý: Hiệu quả thực tế có thể phụ thuộc vào phiên bản ứng dụng, cách tích hợp SDK quảng cáo và cơ chế bảo vệ/ký số của nền tảng.

## Miễn trừ trách nhiệm
Dự án dylib-block-ads được tạo ra với mục đích nghiên cứu, học tập và chia sẻ kỹ thuật.

- Tác giả không chịu trách nhiệm đối với bất kỳ thiệt hại trực tiếp, gián tiếp, mất dữ liệu, lỗi ứng dụng, khóa tài khoản hoặc hậu quả pháp lý nào phát sinh từ việc sử dụng hoặc sửa đổi mã nguồn này.
- Người sử dụng tự chịu hoàn toàn trách nhiệm đảm bảo việc thử nghiệm và áp dụng tuân thủ pháp luật hiện hành, điều khoản dịch vụ của bên thứ ba và quyền sở hữu trí tuệ liên quan.
- Không sử dụng dự án cho các hành vi vi phạm pháp luật hoặc gây hại cho hệ thống của người khác.
