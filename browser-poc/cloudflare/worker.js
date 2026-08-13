export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname.endsWith(".wasm")) {
      const accepted = request.headers.get("Accept-Encoding") ?? "";
      if (!accepted.split(",").some((value) => value.trim().startsWith("br"))) {
        return new Response("This browser must support Brotli encoding.", {
          status: 406,
        });
      }

      url.pathname = `${url.pathname}.br`;
      const compressed = await env.ASSETS.fetch(new Request(url, request));
      if (!compressed.ok) {
        return compressed;
      }

      const headers = new Headers(compressed.headers);
      headers.set("Cache-Control", "public, max-age=31536000, immutable, no-transform");
      headers.set("Content-Encoding", "br");
      headers.set("Content-Type", "application/wasm");
      headers.set("Vary", "Accept-Encoding");
      return new Response(compressed.body, {
        status: compressed.status,
        headers,
        encodeBody: "manual",
      });
    }

    return env.ASSETS.fetch(request);
  },
};
