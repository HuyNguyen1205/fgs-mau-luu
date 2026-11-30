// Cloudflare Pages Function: GET/PUT /api/db
// Lưu toàn bộ dữ liệu (JSON) vào Cloudflare KV, binding tên DB_KV, key "db".
const KEY = 'db';
const MAX_BYTES = 20 * 1024 * 1024; // KV cho phép tối đa 25 MB / value

const json = (obj, status = 200, extra = {}) =>
  new Response(JSON.stringify(obj), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', ...extra },
  });

export async function onRequestGet({ env }) {
  const { value, metadata } = await env.DB_KV.getWithMetadata(KEY, 'text');
  if (value === null) return json(null); // chưa có dữ liệu -> trang sẽ dùng dữ liệu seed và đẩy lên
  return new Response(value, {
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      'x-version': String(metadata?.version ?? 0),
    },
  });
}

export async function onRequestPut({ request, env }) {
  const body = await request.text();
  if (body.length > MAX_BYTES) return json({ error: 'Dữ liệu quá lớn' }, 413);
  let data;
  try { data = JSON.parse(body); } catch { return json({ error: 'JSON không hợp lệ' }, 400); }
  if (!data || !Array.isArray(data.sap)) return json({ error: 'Thiếu dữ liệu sap' }, 400);

  const cur = await env.DB_KV.getWithMetadata(KEY, 'text');
  const curVersion = cur.metadata?.version ?? 0;
  const base = request.headers.get('x-base-version');
  // Phát hiện ghi đè: client sửa trên bản cũ hơn bản đang có trên máy chủ
  if (base !== null && cur.value !== null && String(curVersion) !== base) {
    return json({ error: 'conflict', version: curVersion }, 409);
  }
  const version = curVersion + 1;
  await env.DB_KV.put(KEY, body, { metadata: { version, savedAt: Date.now() } });
  return json({ ok: true, version });
}
