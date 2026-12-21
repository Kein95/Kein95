// Sends http:// and www. visitors to the canonical host.
const CANONICAL = "luonvuituoi.work";

export default {
  fetch(request) {
    const url = new URL(request.url);
    url.protocol = "https:";
    url.hostname = CANONICAL;
    return Response.redirect(url.href, 301);
  },
};
