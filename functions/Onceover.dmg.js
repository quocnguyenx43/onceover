// Counts a download, and then gives the file. It stores a day, a version and a number: no address, no cookie, nothing about the person.
export async function onRequestGet({ request, env, waitUntil }) {
  const range = request.headers.get('Range'), agent = request.headers.get('User-Agent') || '';
  // A download that continues after a break is not a new one.
  const isNew = !range || /^bytes=0-/.test(range);
  if (isNew && !/bot|crawl|spider|preview/i.test(agent)) waitUntil(count(env, request.url).catch(e => console.error(e)));
  return env.ASSETS.fetch(request);
}

async function count(env, url) {
  const version = (await (await env.ASSETS.fetch(new URL('/version.txt', url))).text()).trim();
  await env.DB.prepare("INSERT INTO downloads VALUES (date('now', '+7 hours'), ?, 1) ON CONFLICT (day, version) DO UPDATE SET count = count + 1").bind(version).run();
}
