# HotelBook

HotelBook là ứng dụng đặt phòng khách sạn viết bằng Java, Servlet/JSP, Maven và MySQL. Tài liệu này hướng dẫn dev cài môi trường, cấu hình database, build và chạy ứng dụng trên Windows.

## 1. Công nghệ và yêu cầu

- JDK 11.
- Apache Maven 3.8 trở lên.
- MySQL Server 8.0 trở lên; khuyến nghị MySQL 8.0.16+.
- Apache Tomcat 8.5 cho cấu hình hiện tại của dự án.
- Git và VS Code hoặc IDE Java khác (không bắt buộc).

Mã nguồn dùng `javax.servlet` / Servlet 3.1. Tomcat 10 trở lên dùng namespace `jakarta.servlet`, vì vậy không thể thay Tomcat 8.5 bằng Tomcat 10 mà không chuyển đổi tương thích trước. Khi triển khai production, cần chọn phiên bản Tomcat còn được hỗ trợ và lên kế hoạch nâng cấp nếu cần.

Kiểm tra Java và Maven trong PowerShell:

```powershell
java -version
mvn -version
```

Đảm bảo Maven đang chạy bằng JDK 11 và MySQL Server đã được cài đặt, khởi động.

## 2. Mở dự án và tạo cấu hình local

Mở thư mục gốc của repository trong terminal hoặc VS Code. Các lệnh bên dưới giả định terminal đang ở thư mục có `README.md`.

File cấu hình thật `com.hotelBooking/src/main/resources/db.properties` được Git bỏ qua để tránh đẩy thông tin máy cá nhân hoặc mật khẩu lên repository. Tạo file này từ mẫu một lần:

```powershell
$config = ".\com.hotelBooking\src\main\resources\db.properties"
if (-not (Test-Path $config)) {
    Copy-Item ".\com.hotelBooking\config\db.properties.example" $config
}
```

Mở `db.properties`, đặt `db.username` và `db.password` theo tài khoản MySQL local. Không để nguyên mật khẩu mẫu `CHANGE_ME`. Các giá trị environment variable bên dưới có độ ưu tiên cao hơn file này.

> Ứng dụng Java không tự đọc file `.env`. Nếu dùng biến môi trường, hãy đặt chúng trong terminal trước khi chạy Tomcat hoặc cấu hình trong môi trường chạy của IDE.

## 3. Tạo database phát triển

### Cài mới trên database rỗng

`database/hotel_schema.sql` tạo database `hotel_booking`, tạo bảng và nạp dữ liệu mẫu. Script có các lệnh `DROP TABLE`; chỉ chạy cho môi trường phát triển mới hoặc database có thể xóa hoàn toàn.

Trong **Command Prompt (cmd.exe)**, tại thư mục gốc dự án, chạy:

```bat
mysql -u root -p < database\hotel_schema.sql
```

Nhập mật khẩu MySQL `root` khi được hỏi. Script sẽ tạo database `hotel_booking`.

Tạo tài khoản riêng để ứng dụng kết nối local thay vì dùng `root`:

```bat
mysql -u root -p
```

Tại dấu nhắc MySQL, chạy (thay mật khẩu mẫu bằng mật khẩu local của bạn):

```sql
CREATE USER IF NOT EXISTS 'hotel_app'@'localhost' IDENTIFIED BY 'THAY_BANG_MAT_KHAU_LOCAL';
GRANT ALL PRIVILEGES ON hotel_booking.* TO 'hotel_app'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

Nếu tài khoản `hotel_app` đã tồn tại và cần đổi mật khẩu, chạy `ALTER USER 'hotel_app'@'localhost' IDENTIFIED BY 'MAT_KHAU_MOI';` trước khi tiếp tục.

### Database đã có dữ liệu

Không import `hotel_schema.sql` lên database đang có dữ liệu cần giữ. Sao lưu database trước, sau đó chạy lần lượt các script trong `database/migrations/` theo thứ tự phiên bản:

```bat
mysql -u hotel_app -p hotel_booking < database\migrations\V1__admin_revenue.sql
mysql -u hotel_app -p hotel_booking < database\migrations\V2__booking_room_assignments.sql
```

Nếu MySQL user ứng dụng không có quyền tạo bảng/trigger, chạy migration bằng một tài khoản quản trị database. Không chạy lại migration đã áp dụng nếu chưa kiểm tra trạng thái schema và tác động của câu lệnh.

## 4. Cấu hình kết nối và dịch vụ ngoài

### Kết nối MySQL

Trong file `com.hotelBooking/src/main/resources/db.properties`, cấu hình:

```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/hotel_booking?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false
db.username=hotel_app
db.password=MAT_KHAU_MYSQL_LOCAL
```

Hoặc dùng environment variable trong PowerShell hiện tại (có thể bỏ phần cấu hình username/password trong file vì biến môi trường được ưu tiên):

```powershell
$env:HOTELBOOK_DB_USERNAME = "hotel_app"
$env:HOTELBOOK_DB_PASSWORD = "MAT_KHAU_MYSQL_LOCAL"
# Chỉ đặt URL nếu MySQL không dùng host/port/database mặc định:
$env:HOTELBOOK_DB_URL = "jdbc:mysql://localhost:3306/hotel_booking?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false"
```

Cấu hình được đọc theo thứ tự: **Java system properties → environment variables → giá trị mặc định trong file cấu hình**. Ví dụ system property `-Dhotelbook.db.username=hotel_app` tương ứng với `HOTELBOOK_DB_USERNAME`.

### Tích hợp tùy chọn

Các tích hợp này không cần thiết để khởi động trang web cơ bản. Chỉ cấu hình khi muốn kiểm thử tính năng tương ứng:

| Environment variable | Dùng cho | Ghi chú |
| --- | --- | --- |
| `HOTELBOOK_VNPAY_TMN_CODE` | Mã merchant VNPay | Lấy từ cấu hình merchant |
| `HOTELBOOK_VNPAY_HASH_SECRET` | Khóa ký VNPay | Giữ bí mật, không commit |
| `HOTELBOOK_VNPAY_URL` | Cổng thanh toán VNPay | Mặc định dùng sandbox |
| `HOTELBOOK_VNPAY_RETURN_URL` | URL callback thanh toán khách hàng | Ví dụ `http://localhost:8080/hotelBooking/customer/payment/vnpay-return`; production cần URL public đúng với cấu hình VNPay |
| `HOTELBOOK_GOOGLE_CLIENT_ID` | Google OAuth client ID | Tạo OAuth client trong Google Cloud |
| `HOTELBOOK_GOOGLE_CLIENT_SECRET` | Google OAuth client secret | Không commit |
| `HOTELBOOK_GOOGLE_REDIRECT_URI` | URL callback Google OAuth | Ví dụ `http://localhost:8080/hotelBooking/auth/google/callback`; phải đăng ký đúng URL trong Google Cloud |
| `HOTELBOOK_GROQ_API_KEY` | Chatbot | Không đặt key thì API chatbot trả về 503 |
| `HOTELBOOK_SMTP_HOST` | Máy chủ gửi email | Mặc định `localhost` |
| `HOTELBOOK_SMTP_PORT` | Cổng SMTP | Mặc định `587` |
| `HOTELBOOK_SMTP_USERNAME` | Tài khoản SMTP | Tùy chọn theo nhà cung cấp |
| `HOTELBOOK_SMTP_PASSWORD` | Mật khẩu SMTP | Không commit |
| `HOTELBOOK_SMTP_FROM` | Địa chỉ gửi email | Tùy chọn theo nhà cung cấp |

Đặt các biến cho phiên PowerShell hiện tại giống ví dụ DB, ví dụ:

```powershell
$env:HOTELBOOK_VNPAY_TMN_CODE = "MA_MERCHANT_SANDBOX"
$env:HOTELBOOK_VNPAY_HASH_SECRET = "KHOA_SANDBOX"
```

Không dùng thông tin sandbox trong production. Sau reverse proxy, phải cấu hình URL callback public chính xác; không dựa vào URL nội bộ do request tự suy ra.

Trong bước đặt phòng của khách hàng, hiện chỉ bật **VNPay** và **thanh toán tiền mặt tại khách sạn**. VNPay cần cấu hình merchant ở trên; tiền mặt được khách sạn xác nhận thủ công. MoMo và chuyển khoản ngân hàng chưa có luồng thanh toán/đối soát được bật trong checkout.

## 5. Build và chạy test

Tại thư mục gốc repository:

```powershell
mvn -f .\com.hotelBooking\pom.xml clean verify
```

Lệnh này biên dịch ứng dụng, chạy unit test và đóng gói WAR. WAR được tạo tại:

```text
com.hotelBooking\target\hotelBooking.war
```

Nếu chỉ muốn build nhanh, có thể chạy `mvn -f .\com.hotelBooking\pom.xml package`.

## 6. Chạy ứng dụng trên Tomcat

1. Cài/giải nén Tomcat 8.5 và xác định thư mục Tomcat.
2. Trong cùng PowerShell, đặt biến DB nếu chưa cấu hình trong `db.properties`.
3. Copy WAR vào thư mục `webapps` và chạy Tomcat ở foreground:

```powershell
$env:CATALINA_HOME = "C:\tools\apache-tomcat-8.5.x"
Copy-Item ".\com.hotelBooking\target\hotelBooking.war" "$env:CATALINA_HOME\webapps\hotelBooking.war" -Force
& "$env:CATALINA_HOME\bin\catalina.bat" run
```

Thay đường dẫn `CATALINA_HOME` bằng thư mục Tomcat thực tế. Nếu chọn environment variable thay cho `db.properties`, phải đặt chúng trong terminal **trước khi chạy Tomcat**.

Khi log báo ứng dụng đã deploy, mở:

```text
http://localhost:8080/hotelBooking/
```

Tomcat thường dùng cổng `8080`. Nếu cổng đã bị ứng dụng khác sử dụng, đổi cổng Connector trong `conf/server.xml` rồi khởi động lại. Dừng Tomcat foreground bằng `Ctrl+C`.

## 7. Kiểm tra nhanh và xử lý lỗi

- **Không kết nối được MySQL:** kiểm tra dịch vụ MySQL, host/port trong JDBC URL, database `hotel_booking`, username/password và quyền user.
- **Báo thiếu `db.properties`:** thực hiện bước tạo file local ở mục 2; không tạo file này trong Git.
- **`Access denied`:** kiểm tra mật khẩu, host của MySQL user (`localhost`) và quyền trên `hotel_booking.*`. Environment variable có thể đang ghi đè giá trị trong file.
- **Tomcat trả 404:** đợi WAR deploy xong, kiểm tra WAR nằm trong `webapps`, context URL `/hotelBooking/` và log trong `logs/`.
- **Google OAuth/VNPay không hoạt động:** kiểm tra credentials, URL callback đã đăng ký và URL public nếu chạy sau proxy. Các tính năng này cần cấu hình dịch vụ tương ứng.
- **Build không tìm thấy Maven/JDK:** mở terminal mới sau khi cài, kiểm tra `mvn -version` hiển thị JDK 11.

## 8. Quy tắc cấu hình và dữ liệu

- Không commit `db.properties`, `.env`, mật khẩu, API key, OAuth client secret, khóa VNPay hay credential SMTP.
- Git theo dõi `db.properties.example` làm mẫu; file `db.properties` thật và cấu hình máy cá nhân đã được thêm vào `.gitignore`.
- Nếu `db.properties` đã được Git theo dõi từ trước, `.gitignore` không tự bỏ theo dõi file đó. Chỉ khi cần giữ file trên máy nhưng bỏ khỏi Git, chạy `git rm --cached -- com.hotelBooking/src/main/resources/db.properties`, rồi kiểm tra lại nội dung staged trước khi commit.
- Nếu credential từng được lưu trong source/configuration, hãy thu hồi hoặc đổi credential tại nhà cung cấp; xóa khỏi Git không làm credential cũ hết hiệu lực.
- Với production, dùng secret manager/environment variables, tài khoản DB riêng có quyền tối thiểu, HTTPS và cấu hình TLS database phù hợp. Không dùng cấu hình local `useSSL=false`.
- `database/hotel_schema.sql` dùng cho cài mới trên database phát triển trống; migrations dùng để nâng cấp database đang có dữ liệu.
