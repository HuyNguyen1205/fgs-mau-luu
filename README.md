# Quản lý mẫu lưu – FGs 2026

Trang web tĩnh (`index.html`) + backend Cloudflare Pages Function (`functions/api/db.js`).

- `GET /api/db` – trả về toàn bộ dữ liệu (JSON) đang lưu trong Cloudflare KV.
- `PUT /api/db` – lưu toàn bộ dữ liệu. Header `x-base-version` dùng để phát hiện hai người sửa cùng lúc (trả về 409).
- Lần đầu chạy (KV trống), trang dùng dữ liệu seed nhúng trong `index.html` và tự đẩy lên KV.
- Mở file trực tiếp (file://) thì trang vẫn chạy, lưu trong localStorage như cũ.

## Triển khai trên Cloudflare Pages

1. Workers & Pages → Create → Pages → Connect to Git → chọn repo này.
2. Build command: để trống. Build output directory: `/`.
3. Storage → KV → tạo namespace (vd. `fgs-mau-luu`).
4. Project → Settings → Bindings → Add → KV namespace: tên biến `DB_KV`, chọn namespace vừa tạo.
5. Deploy lại (Deployments → Retry deployment) để binding có hiệu lực.

Trang chạy tại https://fgs-mau-luu.pages.dev

## Tự động cập nhật

`tools/autosync.ps1` chạy nền trên mỗi máy (cài bằng `tools/setup-may-moi.ps1`): file thay đổi → sau ~10 giây tự commit + push lên GitHub → Cloudflare Pages tự deploy; đồng thời mỗi 60 giây kéo thay đổi từ máy khác về. Chi tiết trong [HANDOFF.md](HANDOFF.md).
