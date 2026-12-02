# Bài làm DevOps – ShopLite

Họ tên: Trần Hoàng Duy
Mã sinh viên: PTIT-HCM-047
Lớp: CNTT1
Repository: https://github.com/thduy190426/HCM_K24_Lop01_DevOps_DanhGiaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose -f junior/docker-compose.yml up -d --build` báo không tìm thấy thư mục build `./app` | `build: ./app` trong `junior/docker-compose.yml` tính đường dẫn tương đối từ thư mục `junior/` nên tìm `junior/app` không tồn tại | Sửa `build: ./app` thành `build: ../app` | `docker compose -f junior/docker-compose.yml build` |
| 2 | `api` báo lỗi `UnknownHostException: postgres` trong `docker compose logs api` | `postgres` nằm ở network `data`, còn `api` và `gateway` nằm ở network `backend`, nên `api` không phân giải được tên dịch vụ `postgres` | Cho `api` tham gia cả 2 network `data` và `backend` | `docker compose -f junior/docker-compose.yml ps` và `curl -s http://127.0.0.1:8090/actuator/health` |
| 3 | `api` báo `Connection refused` tới `postgres:5433` trong `docker compose logs api` | `api` cấu hình `DB_PORT: "5433"` trong khi container `postgres:16-alpine` lắng nghe ở cổng mặc định `5432` | Sửa `DB_PORT` của `api` từ `"5433"` thành `"5432"` | `curl -s http://127.0.0.1:8090/actuator/health` (`db.status` trả `UP`) |
| 4 | Truy cập `http://localhost:8090` bị `Connection reset` / không phản hồi | `gateway` ánh xạ `"8090:8080"` trong khi `junior/nginx/default.conf` cấu hình `listen 80;` | Sửa `ports` của `gateway` thành `"8090:80"` | `curl -i http://127.0.0.1:8090/api/products` trả `200 OK` |
| 5 | Khi khởi động lần đầu trên volume trống, `api` lỗi kết nối DB và restart loop | `api` chỉ dùng `depends_on: [postgres]` (chỉ chờ container start, chưa chờ DB sẵn sàng) và chưa có `healthcheck` cho `postgres`, `api` | Thêm `healthcheck` cho `postgres` (`pg_isready`) và `api` (`wget /actuator/health`), đặt `depends_on: condition: service_healthy` cho `api` và `gateway` | `docker compose -f junior/docker-compose.yml down -v && docker compose -f junior/docker-compose.yml up -d --build`, kiểm tra `ps` cả `postgres` và `api` đều `healthy` và `RestartCount` của `api` bằng `0` |

### Pipeline phát hành (release.yml): lỗi đã sửa

1. Sửa `runs-on: ubuntu-lastest` (sai chính tả) thành `runs-on: ubuntu-latest`.
2. Bổ sung `permissions: contents: read, packages: write` để job có quyền đăng nhập và đẩy image lên GitHub Container Registry (GHCR).
3. Sửa bước `Test`: thêm `working-directory: ./app` để chạy `./gradlew test --no-daemon` đúng thư mục chứa `gradlew` (nếu test fail sẽ dừng pipeline, không đẩy image).
4. Sửa `registry: ghcr.com` thành `ghcr.io` ở bước `docker/login-action@v3`.
5. Sửa `file: Dockerfile` thành `file: ./app/Dockerfile` ở bước `docker/build-push-action@v6`; bổ sung `build-args: APP_VERSION=${{ github.ref_name }}` và gắn thêm tag `latest`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Cách chẩn đoán và sửa toàn bộ lỗi khiến `junior/docker-compose.yml` không chạy được khi `up -d --build` | Chỉ ra 5 lỗi: đường dẫn `build: ./app`, tách network `data`/`backend`, sai `DB_PORT=5433`, sai port map `gateway` `8090:8080`, và thiếu `healthcheck` + `condition: service_healthy` | Giữ toàn bộ vì đối chiếu trực tiếp với `junior/docker-compose.yml` và `junior/nginx/default.conf` đều khớp chính xác; đã kiểm chứng bằng `docker compose -f junior/docker-compose.yml down -v && up -d --build` thấy `postgres` và `api` lên `healthy`, `gateway` trả `200 OK` ở `:8090`. |
| 2 | Cách kiểm tra `healthcheck` cho `api` khi dùng base image `alpine:3.20` | Dùng `wget -qO- http://localhost:8080/actuator/health | grep -q '"status":"UP"'` | Giữ vì `alpine:3.20` có sẵn `wget` trong BusyBox nên không cần cài thêm `curl` vào image; đã kiểm chứng trạng thái `(healthy)` trong `docker compose ps`. |
| 3 | Cách sửa `.github/workflows/release.yml` để đẩy image public lên GHCR và hỗ trợ `/api/version` theo tên tag | Sửa `ubuntu-latest`, `permissions`, `working-directory: ./app`, `ghcr.io`, `file: ./app/Dockerfile`, thêm tag `latest` và `build-args: APP_VERSION=${{ github.ref_name }}` | Giữ và cố định tên tài khoản chữ thường `thduy190426` trong tag `ghcr.io/thduy190426/shoplite-api` để đảm bảo đúng chuẩn GHCR. |
