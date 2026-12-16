# HotelBook

HotelBook là ứng dụng đặt phòng khách sạn viết bằng Java, Servlet/JSP, Maven và MySQL. Tài liệu này hướng dẫn dev cài môi trường, cấu hình database, build và chạy ứng dụng trên Windows.

## 1. Công nghệ và yêu cầu

- JDK 17.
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

### Tạo file db.properties từ mẫu

File cấu hình thật `com.hotelBooking/src/main/resources/db.properties` được Git bỏ qua để tránh đẩy thông tin máy cá nhân hoặc mật khẩu lên repository. Tạo file này từ mẫu một lần bằng powershell:

```powershell
$config = ".\com.hotelBooking\src\main\resources\db.properties"
if (-not (Test-Path $config)) {
    Copy-Item ".\db.properties.example" $config
}
```

Mở `db.properties`, đặt `db.username` và `db.password` theo tài khoản MySQL local. Không để nguyên mật khẩu mẫu `CHANGE_ME`. Các giá trị environment variable bên dưới có độ ưu tiên cao hơn file này.

> Ứng dụng Java không tự đọc file `.env`. Nếu dùng biến môi trường, hãy đặt chúng trong terminal trước khi chạy Tomcat hoặc cấu hình trong môi trường chạy của IDE.

### Nội dung file mẫu (db.properties.example)

Đây là nội dung file `db.properties.example` ở thư mục gốc để tham khảo:

```properties
# Copy file nay sang src/main/resources/db.properties va dien thong tin local.
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/hotel_booking?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false&allowPublicKeyRetrieval=true
db.username=hotel_app
db.password=CHANGE_ME
```

Sau khi copy sang `db.properties`, thay `hotel_app` và `CHANGE_ME` bằng username/password MySQL thực tế trên máy bạn.

## 3. Tạo database phát triển

> [!WARNING]
> `database/hotel_schema.sql` có các lệnh `DROP TABLE IF EXISTS`. Chỉ chạy cho môi trường phát triển mới hoặc database có thể xóa hoàn toàn. Không chạy trên database đang có dữ liệu cần giữ.

### Dùng MySQL Workbench

[MySQL Workbench](https://dev.mysql.com/downloads/workbench/) là công cụ GUI chính thức của MySQL, phù hợp khi cài MySQL Server độc lập (không dùng XAMPP).

#### Cài mới (lần đầu)

1. Mở MySQL Workbench, kết nối vào server local (thường là `root@localhost`).
2. Vào menu **File > Open SQL Script**, chọn file `database/hotel_schema.sql` trong thư mục dự án.
3. Nhấn nút **Execute** (sét vàng ⚡) hoặc `Ctrl+Shift+Enter` để chạy toàn bộ script.
4. Workbench tự tạo database `hotel_booking`, toàn bộ bảng và dữ liệu mẫu.
5. Kiểm tra kết quả: ở panel **Schemas** bên trái, refresh và xem database `hotel_booking` vừa xuất hiện với đầy đủ bảng.

#### Tạo user riêng cho ứng dụng

1. Vào menu **Server > Users and Privileges**.
2. Nhấn **Add Account**, điền:
   - **Login Name:** `hotel_app`
   - **Password / Confirm Password:** mật khẩu local của bạn
   - **Limit to Hosts Matching:** `localhost`
3. Chuyển tab **Schema Privileges**, nhấn **Add Entry**, chọn schema `hotel_booking`.
4. Tích **SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, INDEX, ALTER**, nhấn **Apply**.

#### Chạy migrations

Dùng migrations khi database đang có dữ liệu và chỉ cần áp dụng thêm thay đổi schema mới.

**Danh sách migrations hiện có:**

| File | Nội dung |
|------|----------|
| `V1__admin_revenue.sql` | Tạo bảng `admin_revenue` theo dõi doanh thu |
| `V2__booking_room_assignments.sql` | Tạo bảng `booking_rooms` cho gán phòng vào đặt phòng |
| `V3__hotel_types_remove_rooms.sql` | Thêm loại hình khách sạn và xóa mô hình gán phòng vật lý (`rooms`, `booking_rooms`) |

1. Trong Workbench, vào **Server > Data Export**, xuất backup database `hotel_booking` trước khi chạy.
2. Vào **File > Open SQL Script**, mở từng file migration theo thứ tự (V1 trước, V2 sau).
3. Đảm bảo đang kết nối đúng schema `hotel_booking` (chọn từ dropdown **Default Schema** trên thanh toolbar hoặc chạy `USE hotel_booking;` ở đầu script).
4. Nhấn **Execute** (⚡) để chạy.
5. Kiểm tra bảng mới trong panel **Schemas** sau khi chạy xong.

> [!IMPORTANT]
> Không chạy lại migration đã áp dụng. Các bảng dùng `CREATE TABLE IF NOT EXISTS` nên sẽ bỏ qua nếu đã tồn tại, nhưng vẫn nên kiểm tra trước.

---

### Dùng phpMyAdmin (XAMPP)

Nếu đang dùng **XAMPP**, MySQL đã được tích hợp sẵn và quản lý qua phpMyAdmin.

#### Khởi động MySQL trong XAMPP

1. Mở **XAMPP Control Panel**.
2. Nhấn **Start** ở hàng **MySQL** (và **Apache** nếu cần dùng phpMyAdmin qua trình duyệt).
3. Mở trình duyệt vào `http://localhost/phpmyadmin`.

#### Cài mới (lần đầu)

1. Trong phpMyAdmin, chọn tab **Import** ở thanh menu trên cùng (không chọn database nào trước).
2. Nhấn **Choose File**, chọn `database/hotel_schema.sql` trong thư mục dự án.
3. Giữ nguyên các tùy chọn mặc định (Character set: `utf8mb4`), nhấn **Import**.
4. phpMyAdmin tự tạo database `hotel_booking` cùng toàn bộ bảng và dữ liệu mẫu.
5. Kiểm tra: database `hotel_booking` xuất hiện ở danh sách bên trái.

#### Tạo user riêng cho ứng dụng

1. Vào **User accounts** (tab trên cùng) > **Add user account**.
2. Điền:
   - **User name:** `hotel_app`
   - **Host name:** `localhost`
   - **Password / Re-type:** mật khẩu local của bạn
3. Kéo xuống phần **Database for user account**, tích **Grant all privileges on database `hotel_booking`**.
4. Nhấn **Go** để tạo.

#### Chạy migrations

1. Ở danh sách bên trái, click vào database **hotel_booking** để chọn.
2. Chọn tab **Import** trên thanh menu.
3. Nhấn **Choose File**, chọn file migration theo thứ tự:
   - Lần 1: `database/migrations/V1__admin_revenue.sql`
   - Lần 2: `database/migrations/V2__booking_room_assignments.sql`
4. Nhấn **Import** sau mỗi file.
5. Kiểm tra bảng mới xuất hiện ở danh sách bên trái sau khi import.

> [!NOTE]
> XAMPP mặc định không có mật khẩu cho user `root`. Khi tạo `hotel_app`, hãy đặt mật khẩu và dùng thông tin đó trong `db.properties`. Không dùng `root` không có mật khẩu cho kết nối ứng dụng.

## 4. Cấu hình kết nối và dịch vụ ngoài

### Kết nối MySQL

Trong file `com.hotelBooking/src/main/resources/db.properties`, cấu hình:

```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/hotel_booking?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false&allowPublicKeyRetrieval=true
db.username=hotel_app
db.password=MAT_KHAU_MYSQL_LOCAL
```

Hoặc dùng environment variable trong PowerShell hiện tại (có thể bỏ phần cấu hình username/password trong file vì biến môi trường được ưu tiên):

```powershell
$env:HOTELBOOK_DB_USERNAME = "hotel_app"
$env:HOTELBOOK_DB_PASSWORD = "MAT_KHAU_MYSQL_LOCAL"
# Chỉ đặt URL nếu MySQL không dùng host/port/database mặc định:
$env:HOTELBOOK_DB_URL = "jdbc:mysql://localhost:3306/hotel_booking?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false&allowPublicKeyRetrieval=true"
```

Cấu hình được đọc theo thứ tự: **Java system properties → environment variables → `secrets.properties` → giá trị mặc định**. Ví dụ system property `-Dhotelbook.db.username=hotel_app` tương ứng với `HOTELBOOK_DB_USERNAME`.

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
| `HOTELBOOK_GROQ_MODEL` | Model Groq cho chatbot | Mặc định `llama-3.3-70b-versatile`; có thể đổi sang model Groq đang hoạt động |
=======
| `HOTELBOOK_GROQ_MODEL` | Chatbot | Tùy chọn; mặc định `llama-3.1-8b-instant` |
| `HOTELBOOK_SMTP_HOST` | Máy chủ gửi email | Mặc định `localhost` |
| `HOTELBOOK_SMTP_PORT` | Cổng SMTP | Mặc định `587` |
| `HOTELBOOK_SMTP_USERNAME` | Tài khoản SMTP | Tùy chọn theo nhà cung cấp |
| `HOTELBOOK_SMTP_PASSWORD` | Mật khẩu SMTP | Không commit |
| `HOTELBOOK_SMTP_FROM` | Địa chỉ gửi email | Tùy chọn theo nhà cung cấp |
| `HOTELBOOK_UPLOAD_DIR` | Thư mục lưu ảnh upload | Mặc định `${user.home}/hotelbook-uploads` |

Đặt các biến cho phiên PowerShell hiện tại giống ví dụ DB, ví dụ:

```powershell
$env:HOTELBOOK_VNPAY_TMN_CODE = "MA_MERCHANT_SANDBOX"
$env:HOTELBOOK_VNPAY_HASH_SECRET = "KHOA_SANDBOX"
```

Với chatbot, đặt `HOTELBOOK_GROQ_API_KEY` trong file `com.hotelBooking/src/main/resources/secrets.properties` (sao chép từ `secrets.properties.example` trước), hoặc đặt biến môi trường cùng tên trước khi khởi động Tomcat. Chỉ sửa file `secrets.properties`; file `.example` là mẫu và không được ứng dụng nạp. Sau khi đổi biến môi trường hoặc thay file trong bản WAR đã đóng gói, hãy khởi động lại/redeploy ứng dụng.

### Thư mục lưu ảnh upload (`HOTELBOOK_UPLOAD_DIR`)

Mặc định ứng dụng lưu ảnh phòng và khách sạn tại `${user.home}/hotelbook-uploads` (ví dụ `C:\Users\<TenUser>\hotelbook-uploads`) để chạy được trên mọi máy mà không phụ thuộc đường dẫn ổ đĩa.

Các ảnh phòng/khách sạn mẫu được đóng gói cùng ứng dụng tại `com.hotelBooking/src/main/webapp/static/images/hotel-images` và được phục vụ qua URL `/hotel-images/...`, nên không phụ thuộc đường dẫn ổ đĩa hay tên tài khoản Windows. Ảnh upload mới vẫn nằm trong `HOTELBOOK_UPLOAD_DIR`; để chia sẻ chúng giữa các máy, cần dùng thư mục lưu trữ dùng chung hoặc chuyển/copy ảnh vào thư mục ảnh tĩnh và phân phối cùng mã nguồn.

Nếu cả nhóm muốn lưu ảnh vào thư mục `webcontent/hotel-images` nằm trong thư mục dự án (đã được `.gitignore` bỏ qua, không đẩy ảnh lên Git):

- **Khi chạy Tomcat bằng PowerShell** (đứng tại thư mục gốc repository):

```powershell
$env:HOTELBOOK_UPLOAD_DIR = "$PWD\webcontent\hotel-images"
```

- **Khi chạy trên Eclipse** (tự động nhận đúng thư mục trên mọi máy, không cần sửa tay ổ `C:`/`D:`):
  1. Trong tab **Servers**, double-click vào server Tomcat -> bấm **Open launch configuration**.
  2. Chuyển sang tab **Arguments**, tại ô **VM arguments** thêm vào cuối:

```text
-Dhotelbook.upload.dir="${workspace_loc}/webcontent/hotel-images"
```

  3. Nhấn **Apply** -> **OK** và **Restart** lại Tomcat.

> [!NOTE]
> Biến `${workspace_loc}` của Eclipse chỉ hoạt động khi Eclipse Workspace của bạn là thư mục gốc chứa `webcontent`. Nếu đặt workspace ở thư mục khác, hãy điền đường dẫn tuyệt đối tới `webcontent\hotel-images` trên máy bạn.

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

## 7. Chạy ứng dụng trên Eclipse

Eclipse (phiên bản **Eclipse IDE for Enterprise Java and Web Developers**) tích hợp sẵn Tomcat server, giúp deploy và debug dễ hơn so với chạy Tomcat thủ công.

### Yêu cầu

- Eclipse IDE for Enterprise Java and Web Developers (2023-06 trở lên khuyến nghị).
- JDK 11 đã cài và cấu hình trong Eclipse.
- Apache Tomcat 8.5 đã giải nén (ví dụ: `C:\tools\apache-tomcat-8.5.x`).
- MySQL Server đang chạy và database `hotel_booking` đã được tạo (xem mục 3).
- File `db.properties` đã được tạo (xem mục 2).

### Bước 1: Import dự án vào Eclipse

1. Mở Eclipse, chọn workspace (ví dụ `d:\WorkSpace\hotelBooking_WS`).
2. Vào **File > Import > Maven > Existing Maven Projects**.
3. Tại **Root Directory**, trỏ đến thư mục `com.hotelBooking` (nơi chứa `pom.xml`).
4. Tích chọn project `com.hotelBooking` trong danh sách, nhấn **Finish**.
5. Đợi Eclipse tải dependencies Maven (kiểm tra tiến trình ở thanh status bar phía dưới).

### Bước 2: Thêm Tomcat Server vào Eclipse

1. Mở **Window > Show View > Servers** (hoặc tab **Servers** ở phần dưới màn hình).
2. Nếu chưa có server, nhấn link **No servers are available. Click this link to create a new server...**
3. Chọn **Apache > Tomcat v8.5 Server**, nhấn **Next**.
4. Tại **Tomcat installation directory**, trỏ đến thư mục Tomcat 8.5 (ví dụ `C:\tools\apache-tomcat-8.5.x`).
5. Chọn **JRE** là JDK 11, nhấn **Finish**.

### Bước 3: Cấu hình biến môi trường trong Eclipse (nếu cần)

Nếu dùng biến môi trường thay cho `db.properties`, cần thêm vào cấu hình Tomcat trong Eclipse:

1. Trong tab **Servers**, double-click vào server Tomcat vừa tạo.
2. Chọn tab **Environment** (hoặc **Launch Configuration**).
3. Nhấn **Add**, thêm từng biến (tùy nhu cầu):
   - `HOTELBOOK_DB_USERNAME` = `hotel_app`
   - `HOTELBOOK_DB_PASSWORD` = `mat_khau_cua_ban`
   - `HOTELBOOK_UPLOAD_DIR` = `${workspace_loc}/webcontent/hotel-images` (nếu muốn lưu ảnh trong thư mục `webcontent/hotel-images` của workspace)
4. Lưu và đóng editor server.

> Nếu dùng file `db.properties` với thông tin đúng, bước này không cần thiết.

### Bước 4: Deploy và chạy ứng dụng

1. Trong tab **Servers**, chuột phải vào Tomcat server, chọn **Add and Remove...**.
2. Chuyển `com.hotelBooking` từ **Available** sang **Configured**, nhấn **Finish**.
3. Chuột phải vào Tomcat server, chọn **Start** (hoặc nhấn nút Start màu xanh).
4. Theo dõi log trong tab **Console** ở Eclipse.
5. Khi log báo deploy thành công, mở trình duyệt tại:

```text
http://localhost:8080/hotelBooking/
```

### Bước 5: Debug ứng dụng

1. Chuột phải vào Tomcat server, chọn **Debug** thay vì **Start**.
2. Đặt breakpoint trong code Java bằng cách double-click vào lề trái của dòng code.
3. Thực hiện thao tác trên trình duyệt, Eclipse sẽ dừng tại breakpoint.

### Xử lý lỗi thường gặp trong Eclipse

| Lỗi | Nguyên nhân | Cách xử lý |
|-----|-------------|------------|
| `Project facets` mismatch | Phiên bản Java/Dynamic Web Module sai | Chuột phải project > **Properties > Project Facets**, đặt Java 11 và Dynamic Web Module 3.1 |
| Build path lỗi | Thiếu dependency Maven | Chuột phải project > **Maven > Update Project** (Alt+F5) |
| `db.properties not found` | File chưa được tạo | Thực hiện bước tạo file ở mục 2 |
| Port 8080 bị chiếm | Ứng dụng khác dùng cổng này | Trong editor server, đổi port tại **Ports > HTTP/1.1** |
| ClassNotFoundException MySQL driver | Thiếu connector JAR | Kiểm tra dependency `mysql-connector-j` trong `pom.xml` và chạy Maven Update |

## 8. Kiểm tra nhanh và xử lý lỗi

- **Không kết nối được MySQL:** kiểm tra dịch vụ MySQL, host/port trong JDBC URL, database `hotel_booking`, username/password và quyền user.
- **Báo thiếu `db.properties`:** thực hiện bước tạo file local ở mục 2; không tạo file này trong Git.
- **`Access denied`:** kiểm tra mật khẩu, host của MySQL user (`localhost`) và quyền trên `hotel_booking.*`. Environment variable có thể đang ghi đè giá trị trong file.
- **Tomcat trả 404:** đợi WAR deploy xong, kiểm tra WAR nằm trong `webapps`, context URL `/hotelBooking/` và log trong `logs/`.
- **Google OAuth/VNPay không hoạt động:** kiểm tra credentials, URL callback đã đăng ký và URL public nếu chạy sau proxy. Các tính năng này cần cấu hình dịch vụ tương ứng.
- **Build không tìm thấy Maven/JDK:** mở terminal mới sau khi cài, kiểm tra `mvn -version` hiển thị JDK 11.

## 9. Quy tắc cấu hình và dữ liệu

- Không commit `db.properties`, `.env`, mật khẩu, API key, OAuth client secret, khóa VNPay hay credential SMTP.
- Git theo dõi `db.properties.example` làm mẫu; file `db.properties` thật và cấu hình máy cá nhân đã được thêm vào `.gitignore`.
- Nếu `db.properties` đã được Git theo dõi từ trước, `.gitignore` không tự bỏ theo dõi file đó. Chỉ khi cần giữ file trên máy nhưng bỏ khỏi Git, chạy `git rm --cached -- com.hotelBooking/src/main/resources/db.properties`, rồi kiểm tra lại nội dung staged trước khi commit.
- Nếu credential từng được lưu trong source/configuration, hãy thu hồi hoặc đổi credential tại nhà cung cấp; xóa khỏi Git không làm credential cũ hết hiệu lực.
- Với production, dùng secret manager/environment variables, tài khoản DB riêng có quyền tối thiểu, HTTPS và cấu hình TLS database phù hợp. Không dùng cấu hình local `useSSL=false&allowPublicKeyRetrieval=true`.
- `database/hotel_schema.sql` dùng cho cài mới trên database phát triển trống; migrations dùng để nâng cấp database đang có dữ liệu.
