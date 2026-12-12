// Moi trang deu giu duoi .html tren link (Cloudflare Pages mac dinh bo .html).
//  - /            -> chuyen sang /index.html
//  - /x.html      -> tra thang noi dung file, link giu .html
//  - /x (html)    -> chuyen sang /x.html
// /api/* khong bi dong toi.
export async function onRequest(context) {
  const { request, env, next } = context;
  const url = new URL(request.url);
  const p = url.pathname;
  if (p.startsWith("/api/")) return next();

  const asset = (path) => {
    const u = new URL(url);
    u.pathname = path;
    return env.ASSETS.fetch(new Request(u.toString(), { method: request.method, headers: request.headers, redirect: "manual" }));
  };
  const go = (path) => {
    const u = new URL(url);
    u.pathname = path;
    return Response.redirect(u.toString(), 302);
  };

  if (p.toLowerCase().endsWith(".html")) {
    const pretty = p.endsWith("/index.html") ? p.slice(0, -"index.html".length) : p.slice(0, -".html".length);
    const res = await asset(pretty);
    if (res.status === 200 || res.status === 304) return res;
    return next();
  }

  if (p.endsWith("/")) {
    const res = await asset(p);
    if (res.status === 200 || res.status === 304) return go(p + "index.html");
    return next();
  }

  const last = p.slice(p.lastIndexOf("/") + 1);
  if (!last.includes(".")) {
    const res = await asset(p);
    const loc = res.headers.get("location") || "";
    if (res.status >= 300 && res.status < 400 && new URL(loc, url).pathname === p + "/") return go(p + "/index.html");
    if (res.status === 200 && (res.headers.get("content-type") || "").includes("text/html")) return go(p + ".html");
  }
  return next();
}
