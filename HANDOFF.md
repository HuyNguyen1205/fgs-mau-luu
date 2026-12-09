# HANDOFF – Quản lý mẫu lưu – FGs 2026

Tài liệu bàn giao: dự án gồm những gì, chạy thế nào, cài trên máy mới / chuyển thư mục ra sao.
**Cập nhật lần cuối: 09/12/2026** (thêm mục 2a Trạng thái hiện tại, mục 2b Dùng offline / đem sang dự án khác).
File này nằm **trong repo**, nên mọi máy chạy autosync đều tự nhận bản mới nhất (sửa ở máy nào cũng được).

> Repo là **public** và trang web phục vụ toàn bộ thư mục gốc, nên file này cũng xem được tại
> https://fgs-mau-luu.pages.dev/HANDOFF.md. **Không ghi mật khẩu, token hay thông tin bí mật vào đây.**

---

## 1. Tóm tắt

| Mục | Giá trị |
|---|---|
| Trang web | https://fgs-mau-luu.pages.dev |
| Repo GitHub | https://github.com/HuyNguyen1205/fgs-mau-luu (public, nhánh `main`) |
| Cloudflare Pages | dự án `fgs-mau-luu`, tự deploy mỗi khi `main` thay đổi |
| Cloudflare KV | namespace `fgs-mau-luu`, gắn vào Pages với tên biến `DB_KV` (key `db`) |
| Tự đồng bộ | `tools/autosync.ps1` (chạy nền trên mỗi máy, 2 chiều) |
| Cài trên máy | `tools/setup-may-moi.ps1` |
| Log trên mỗi máy | `%LOCALAPPDATA%\fgs-mau-luu-autosync\autosync.log` |
| Máy đang dùng | ILDDT019 – thư mục `D:\app\fgs-mau-luu` (có autosync); ILDDT016 – bản clone để xem/sửa tay (chưa bật autosync) |
| App liên quan | QA Form https://qa-form.pages.dev (repo `HuyNguyen1205/QA_Form`) – nút **Nhập KQ** mở app này |

Quyết định của chủ dự án: repo **public**, trang **không cần đăng nhập** (ai có link đều xem/sửa được).

## 2. Cấu trúc repo

```
index.html              giao diện + dữ liệu seed SAP nhúng sẵn (~2 MB)
functions/api/db.js     backend Cloudflare Pages Function: GET/PUT /api/db ↔ KV
tools/autosync.ps1      tự đồng bộ thư mục ↔ GitHub
tools/setup-may-moi.ps1 cài autosync chạy khi khởi động Windows
README.md               mô tả ngắn + cách triển khai Cloudflare
HANDOFF.md              tài liệu này
```

## 2a. Trạng thái hiện tại (09/12/2026)

- Commit mới nhất trên `main`: `5c4a9aa` (06/12/2026) "Tab Mẫu lưu: đổi tên, mở là ở cuối bảng". Bản trên Cloudflare khớp với repo.
- Dữ liệu trên máy chủ (KV, `x-version` = 12): 612 lô SAP (FGs), 32 lô RW, 288 mã FGs, 260 mã RW, 235 dòng Shipping. Nguồn ban đầu: file Excel `2026 - MASTER SAP.xlsm` (**không** nằm trong repo).
- Tính năng đang có:
  - Tab **Tổng quan**: số lô, sản lượng, lô chưa xong kiểm nghiệm, mẫu PSS / Retention quá hạn hoặc sắp huỷ, PSS chờ xuất hàng, lô Rework, biểu đồ số lô theo tháng, bảng kiểm nghiệm SAP.
  - Tab **Mẫu lưu**: bảng lô (lọc / sắp xếp theo cột, sửa trực tiếp), **Thêm lô** loại FGs hoặc RW (tra Item Code theo danh mục, thêm mã mới; lô RW: Retention/PSS luôn NA, có PO). Mở tab là cuộn tới cuối bảng.
  - Nút **✎ Nhập KQ** mỗi lô: mở QA Form, tự điền lô (Batch code, SSCC mẫu lưu, PO). Địa chỉ QA Form mặc định `https://qa-form.pages.dev/`, đổi được (lưu ở localStorage `appFormUrl`).
  - Tab **Danh mục mã**: mã FGs / RW.
  - **Nhập Excel** (nạp lại toàn bộ từ MASTER SAP) và **Xuất Excel**: dùng thư viện SheetJS tải từ `cdn.sheetjs.com` → **cần Internet** cho 2 nút này.
- Lịch sử tạo trang: bản đầu tạo bằng script `_dev/master_sap.py` + `_dev/master-sap.template.html` (nằm trong dự án QA_Form, không trong repo này). Từ 06/12/2026 `index.html` được **sửa trực tiếp**; template cũ đã lạc hậu, không dùng để tạo lại.

## 2b. Dùng offline / đem sang dự án khác

`index.html` là **1 file tự chạy**: giao diện + code + dữ liệu seed nằm hết trong file, không cần build.

- **Lấy file**: GitHub → `index.html` → nút *Download raw file*, hoặc `git clone` repo.
- **Mở trực tiếp** (nhấp đúp, `file://`): chạy đủ tính năng, dữ liệu lưu trong localStorage của trình duyệt (key `ild_sample_mgmt_v1`) → mỗi máy / mỗi trình duyệt một bản riêng, xoá dữ liệu trình duyệt là mất. Nhập / Xuất Excel cần Internet (SheetJS CDN).
- **Đặt lên web tĩnh bất kỳ** (IIS, Nginx, GitHub Pages…): giống mở trực tiếp; trang gọi `/api/db`, không có thì tự dùng localStorage.
- **Muốn nhiều người dùng chung dữ liệu**: cần backend trả lời `GET/PUT /api/db` như `functions/api/db.js` (JSON toàn bộ DB, header `x-version` / `x-base-version`, 409 khi xung đột). Cách nhanh nhất: một dự án Cloudflare Pages mới làm theo README (KV binding `DB_KV`). Dự án mới bắt đầu bằng dữ liệu seed trong `index.html`; muốn mang theo dữ liệu đang có thì tải JSON ở `https://fgs-mau-luu.pages.dev/api/db` rồi `PUT` nguyên nội dung đó lên `/api/db` của trang mới (KV trang mới còn trống thì không cần header `x-base-version`).
- Dữ liệu seed và dữ liệu KV là dữ liệu sản xuất thật (lô, PO, SSCC) → chỉ gửi trong nội bộ công ty.

## 3. Kiến trúc

```
Người dùng ──► https://fgs-mau-luu.pages.dev
                 ├─ index.html
                 └─ /api/db  (functions/api/db.js)
                        GET → đọc toàn bộ DB (JSON) từ KV, header x-version
                        PUT → ghi toàn bộ DB; header x-base-version phát hiện 2 người sửa
                              cùng lúc (409 → trang hỏi tải bản mới / ghi đè)
                        └─ Cloudflare KV  DB_KV / key "db"
```

- Mở trang: tải DB từ `/api/db`; KV trống thì dùng seed trong `index.html` và đẩy lên.
- Mỗi lần sửa trên web: lưu localStorage + PUT lên máy chủ sau ~0,6 giây. Dữ liệu web **không** đi qua GitHub.
- Mở file trực tiếp (file://): chạy offline, chỉ lưu localStorage.
- Hạn chế: KV đồng bộ giữa các vùng có thể chậm ~60 s; trang không tự làm mới khi người khác sửa (F5); "Nhập Excel" thay toàn bộ dữ liệu cho mọi người.

## 4. Tự đồng bộ giữa các máy

```
Máy A sửa file ─► autosync (10 s không sửa thêm) ─► commit + push ─► GitHub ─► Cloudflare deploy (~30 s)
                                                                       │
Máy B, C… ◄── autosync kéo về mỗi 60 s (pull --rebase --autostash) ◄───┘
```

- Script tự tìm thư mục repo (thư mục cha của `tools`), nên chuyển thư mục không cần sửa script.
- Mỗi máy chỉ chạy 1 bản (mutex `Global\fgs-mau-luu-autosync`).
- Commit ghi tên máy: `Tự động cập nhật (TÊN-MÁY): <file>`.
- Hai máy sửa **cùng một file cùng lúc** có thể xung đột: log ghi "pull LỖI (xung đột?)"; khi đó mở terminal trong thư mục repo, chạy `git status` và xử lý tay (hoặc nhờ Claude).
- Script mới kéo về chỉ có hiệu lực sau khi autosync khởi động lại (đăng xuất/đăng nhập, hoặc chạy lại `setup-may-moi.ps1`).

## 5. Cài trên một máy mới

1. Cài **Git for Windows**: https://git-scm.com/download/win (mặc định là được).
2. Mở PowerShell, clone repo về thư mục tuỳ chọn (ví dụ `D:\app`):

   ```powershell
   git clone https://github.com/HuyNguyen1205/fgs-mau-luu.git D:\app\fgs-mau-luu
   ```

3. Đặt tên/email cho commit (dùng email noreply của GitHub để không lộ email thật):

   ```powershell
   git -C D:\app\fgs-mau-luu config user.name "HuyNguyen1205"
   ```

   ```powershell
   git -C D:\app\fgs-mau-luu config user.email "362626383+HuyNguyen1205@users.noreply.github.com"
   ```

4. Đăng nhập GitHub cho Git (chỉ lần đầu; cửa sổ trình duyệt sẽ mở ra):

   ```powershell
   git -C D:\app\fgs-mau-luu push --dry-run
   ```

5. Bật tự đồng bộ:

   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\app\fgs-mau-luu\tools\setup-may-moi.ps1
   ```

6. Thử: sửa nhẹ `README.md`, chờ ~20 s, xem log có "push OK", và các máy khác sau ≤ 60 s có "pull OK".

## 6. Chuyển dự án sang thư mục khác (cùng máy)

1. Đóng mọi file đang mở trong thư mục dự án.
2. Di chuyển cả thư mục (giữ thư mục ẩn `.git`), ví dụ:

   ```powershell
   Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -match 'autosync\.ps1' } | ForEach-Object { Stop-Process -Id $_.ProcessId }
   ```

   ```powershell
   Copy-Item D:\app\fgs-mau-luu E:\du-an\fgs-mau-luu -Recurse
   ```

3. Chạy setup ở chỗ mới (tự dừng bản cũ, trỏ lối tắt khởi động sang chỗ mới, chạy lại):

   ```powershell
   powershell -ExecutionPolicy Bypass -File E:\du-an\fgs-mau-luu\tools\setup-may-moi.ps1
   ```

4. Đổi tên thư mục cũ thành `fgs-mau-luu_old`; xoá sau khi chỗ mới chạy ổn vài ngày.
5. Cập nhật dòng "Máy đang dùng" ở mục 1 của file này.

## 7. Việc có thể làm tiếp

- Bật **Cloudflare Zero Trust → Access** cho `fgs-mau-luu.pages.dev` để giới hạn người dùng theo email.
- Chuyển repo sang **private** (Cloudflare vẫn deploy được) nếu không muốn lộ dữ liệu SAP seed và tài liệu này.
- Tự làm mới dữ liệu định kỳ trên trang, hoặc chuyển sang D1 nếu nhiều người sửa cùng lúc.

## 8. Xử lý sự cố

| Triệu chứng | Kiểm tra |
|---|---|
| Sửa file mà web không đổi | Log autosync; autosync còn chạy không (chạy lại `setup-may-moi.ps1`) |
| Log "push LỖI … Authentication" | Chạy `git push` trong terminal ở thư mục repo để đăng nhập lại |
| Log "pull LỖI (xung đột?)" | `git status` trong thư mục repo, sửa xung đột rồi commit |
| Trang báo "Không lưu được lên máy chủ" | Cloudflare → fgs-mau-luu → Settings → Bindings còn `DB_KV`; deploy lại |
| Trang báo dữ liệu bị người khác thay đổi | OK = tải bản mới; Cancel = ghi đè bằng bản của mình |
